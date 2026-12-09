import "server-only";
import { ALL_SCOPE, SUPER_ADMIN_ROLE, isPermission } from "@/domains/identity/domain/permissions";
import type { Prisma } from "@/generated/prisma/client";
import { prisma } from "@/shared/db/prisma";

export const PAGE_SIZE = 50;
type Scopes = typeof ALL_SCOPE | readonly string[];

// ผู้ดูระดับหน่วยงานเห็นผู้ใช้ที่มีบทบาทในหน่วยงานของตัวเอง และผู้ใช้ที่ยังไม่มีบทบาท (เพื่อมอบบทบาทแรกได้)
function visibleUsers(scopes: Scopes): Prisma.UserWhereInput {
  if (scopes === ALL_SCOPE) return {};
  return { OR: [{ userRoles: { some: { unitCode: { in: [...scopes] } } } }, { userRoles: { none: {} } }] };
}
// บทบาทที่แสดง: ผู้ดูระดับหน่วยงานเห็นเฉพาะบทบาทในหน่วยงานของตัวเอง
function visibleRoles(scopes: Scopes): Prisma.UserRoleWhereInput {
  return scopes === ALL_SCOPE ? {} : { unitCode: { in: [...scopes] } };
}

const assignmentSelect = {
  id: true,
  roleCode: true,
  unitCode: true,
  createdAt: true,
  role: { select: { nameTh: true } },
  unit: { select: { nameTh: true } },
  createdBy: { select: { name: true } },
} satisfies Prisma.UserRoleSelect;

export async function listUsers(
  scopes: Scopes,
  f: { roleCode?: string; unitCode?: string; status?: "active" | "disabled"; q?: string; page: number },
) {
  const where: Prisma.UserWhereInput = {
    AND: [
      visibleUsers(scopes),
      f.roleCode ? { userRoles: { some: { roleCode: f.roleCode, ...visibleRoles(scopes) } } } : {},
      f.unitCode ? { userRoles: { some: { unitCode: f.unitCode, ...visibleRoles(scopes) } } } : {},
      f.status ? { status: f.status } : {},
      f.q ? { OR: [{ name: { contains: f.q, mode: "insensitive" } }, { email: { contains: f.q, mode: "insensitive" } }] } : {},
    ],
  };
  const [rows, total] = await Promise.all([
    prisma.user.findMany({
      where,
      orderBy: [{ name: "asc" }, { id: "asc" }],
      skip: (f.page - 1) * PAGE_SIZE,
      take: PAGE_SIZE,
      select: {
        id: true,
        name: true,
        email: true,
        status: true,
        userRoles: { where: visibleRoles(scopes), select: assignmentSelect, orderBy: { createdAt: "asc" } },
        sessions: { select: { createdAt: true }, orderBy: { createdAt: "desc" }, take: 1 },
      },
    }),
    prisma.user.count({ where }),
  ]);
  return { rows: rows.map(({ sessions, ...u }) => ({ ...u, lastLoginAt: sessions.at(0)?.createdAt ?? null })), total };
}

export async function getUserDetail(scopes: Scopes, userId: string) {
  const u = await prisma.user.findFirst({
    where: { AND: [{ id: userId }, visibleUsers(scopes)] },
    select: {
      id: true,
      name: true,
      email: true,
      status: true,
      createdAt: true,
      userRoles: { where: visibleRoles(scopes), select: assignmentSelect, orderBy: { createdAt: "asc" } },
      accounts: { select: { providerId: true } },
      sessions: { select: { createdAt: true, expiresAt: true }, orderBy: { createdAt: "desc" } },
    },
  });
  if (!u) return null;
  // เหตุผลของการมอบอยู่ใน audit ของแถวนั้น
  const reasons = await prisma.auditLog.findMany({
    where: { action: "user_role.create", targetType: "user_role", targetRef: { in: u.userRoles.map((r) => r.id) } },
    select: { targetRef: true, reason: true },
  });
  const reasonOf = new Map(reasons.map((r) => [r.targetRef, r.reason]));
  const now = new Date();
  return {
    id: u.id,
    name: u.name,
    email: u.email,
    status: u.status,
    createdAt: u.createdAt,
    providers: [...new Set(u.accounts.map((a) => a.providerId))],
    lastLoginAt: u.sessions.at(0)?.createdAt ?? null,
    openSessions: u.sessions.filter((s) => s.expiresAt > now).length,
    assignments: u.userRoles.map((r) => ({ ...r, reason: reasonOf.get(r.id) ?? null })),
  };
}

// super admin ที่ใช้งานอยู่คนสุดท้าย: หน้าจอแสดงกล่อง "ทำไม่ได้" ก่อนกดแทนการแปลข้อความ error
export async function isLastActiveSuperAdmin(userId: string) {
  const where = { roleCode: SUPER_ADMIN_ROLE, unitCode: ALL_SCOPE, user: { status: "active" as const } };
  const [mine, others] = await Promise.all([
    prisma.userRole.count({ where: { ...where, userId } }),
    prisma.userRole.count({ where: { ...where, userId: { not: userId } } }),
  ]);
  return mine > 0 && others === 0;
}

export async function listRoles() {
  const [roles, holders] = await Promise.all([
    prisma.role.findMany({
      orderBy: [{ sortOrder: "asc" }, { code: "asc" }],
      select: { code: true, nameTh: true, isActive: true, permissions: { select: { permission: true } } },
    }),
    // shortcut: นับผู้ใช้ต่อ role ในหน่วยความจำ เปลี่ยนเป็น SQL count(distinct) ถ้าผู้ใช้เกินหลักหมื่น
    prisma.userRole.findMany({ where: { user: { status: "active" } }, select: { roleCode: true, userId: true } }),
  ]);
  const users = new Map<string, Set<string>>();
  for (const h of holders) users.set(h.roleCode, (users.get(h.roleCode) ?? new Set()).add(h.userId));
  return roles.map((r) => ({
    code: r.code,
    nameTh: r.nameTh,
    isActive: r.isActive,
    permissions: r.permissions.map((p) => p.permission).filter(isPermission),
    activeUsers: users.get(r.code)?.size ?? 0,
  }));
}

export async function listUnits() {
  return prisma.unit.findMany({ where: { isActive: true }, orderBy: [{ sortOrder: "asc" }, { code: "asc" }], select: { code: true, nameTh: true } });
}

// ประวัติ: กรองตามวัน ผู้ทำ และเป้าหมาย (id ของ user, user_role หรือ code ของ role ไม่ใช่ชื่อ)
export async function listAudit(f: { from?: string; to?: string; actorId?: string; target?: string; page: number }) {
  const createdAt: Prisma.DateTimeFilter = {};
  if (f.from) createdAt.gte = new Date(`${f.from}T00:00:00+07:00`);
  if (f.to) createdAt.lt = new Date(new Date(`${f.to}T00:00:00+07:00`).getTime() + 86_400_000);
  const where: Prisma.AuditLogWhereInput = {
    ...(f.from || f.to ? { createdAt } : {}),
    ...(f.actorId ? { createdById: f.actorId } : {}),
    ...(f.target
      ? { OR: [{ targetRef: f.target }, { after: { path: ["userId"], equals: f.target } }, { before: { path: ["userId"], equals: f.target } }] }
      : {}),
  };
  const [rows, total] = await Promise.all([
    prisma.auditLog.findMany({
      where,
      orderBy: [{ createdAt: "desc" }, { id: "desc" }],
      skip: (f.page - 1) * PAGE_SIZE,
      take: PAGE_SIZE,
      select: { id: true, action: true, targetType: true, targetRef: true, before: true, after: true, reason: true, createdAt: true, createdById: true, createdBy: { select: { name: true } } },
    }),
    prisma.auditLog.count({ where }),
  ]);
  // ชื่อของ user ที่เป็นเป้าหมาย (audit เก็บแค่ id)
  const ids = new Set<string>();
  for (const r of rows) {
    if (r.targetType === "user") ids.add(r.targetRef);
    for (const v of [r.before, r.after]) {
      const id = (v as { userId?: unknown } | null)?.userId;
      if (typeof id === "string") ids.add(id);
    }
  }
  const names = await prisma.user.findMany({ where: { id: { in: [...ids] } }, select: { id: true, name: true } });
  return { rows, total, userNames: Object.fromEntries(names.map((n) => [n.id, n.name])) };
}

export async function listAuditActors() {
  const actors = await prisma.auditLog.findMany({ distinct: ["createdById"], select: { createdBy: { select: { id: true, name: true } } } });
  return actors.map((a) => a.createdBy).sort((a, b) => a.name.localeCompare(b.name, "th"));
}
