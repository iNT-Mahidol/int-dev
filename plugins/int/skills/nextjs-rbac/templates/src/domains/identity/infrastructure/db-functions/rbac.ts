import "server-only";
import { ALL_SCOPE, SUPER_ADMIN_ROLE, isPermission, type Permission } from "@/domains/identity/domain/permissions";
import { checkNotLastSuperAdmin } from "@/domains/identity/domain/policies/grant-guard";
import { Prisma } from "@/generated/prisma/client";
import { prisma } from "@/shared/db/prisma";
import { err, ok, type Result } from "@/shared/result";

type Tx = Prisma.TransactionClient;

// audit อยู่ใน transaction เดียวกับการเปลี่ยน (authz.md) before/after เก็บแค่ id/code/permission
function audit(tx: Tx, actorId: string, action: string, target: { type: string; ref: string }, before: unknown, after: unknown, reason: string) {
  return tx.auditLog.create({
    data: {
      action,
      targetType: target.type,
      targetRef: target.ref,
      before: before ?? Prisma.DbNull,
      after: after ?? Prisma.DbNull,
      reason,
      subjectUserId: subjectOf(target, before, after),
      createdById: actorId,
    } as Prisma.AuditLogUncheckedCreateInput,
  });
}

function subjectOf(target: { type: string; ref: string }, before: unknown, after: unknown) {
  if (target.type === "user") return target.ref;
  const id = ((after ?? before) as { userId?: unknown } | null)?.userId;
  return typeof id === "string" ? id : null;
}

// role ใน changes ไม่มีอยู่: throw ใน transaction ให้ rollback ทั้งชุด แล้วแปลงเป็น NOT_FOUND ข้างนอก
class RoleNotFound extends Error {}

// data.md: แปลงเฉพาะ P2002/P2025 ที่เหลือ throw ต่อ
function mapKnown(e: unknown): Result<never> {
  if (e instanceof Prisma.PrismaClientKnownRequestError) {
    if (e.code === "P2002") return err("CONFLICT");
    if (e.code === "P2025") return err("NOT_FOUND");
  }
  throw e;
}

// super admin ที่ยังใช้งานได้ ไม่นับ user ที่ระบุ (ใช้ก่อนถอดหรือปิด)
function countOtherActiveSuperAdmins(tx: Tx, excludeUserId: string, excludeUserRoleId?: string) {
  return tx.userRole.count({
    where: {
      roleCode: SUPER_ADMIN_ROLE,
      unitCode: ALL_SCOPE,
      user: { status: "active" },
      ...(excludeUserRoleId ? { id: { not: excludeUserRoleId } } : { userId: { not: excludeUserId } }),
    },
  });
}

const SERIALIZABLE = { isolationLevel: Prisma.TransactionIsolationLevel.Serializable };

export async function getRole(code: string) {
  const role = await prisma.role.findUnique({
    where: { code },
    select: { code: true, isActive: true, permissions: { select: { permission: true } } },
  });
  if (!role) return null;
  return { code: role.code, isActive: role.isActive, permissions: role.permissions.map((p) => p.permission).filter(isPermission) };
}

export async function getUnit(code: string) {
  return prisma.unit.findUnique({ where: { code }, select: { code: true, isActive: true } });
}

export async function getUserRole(id: string) {
  const ur = await prisma.userRole.findUnique({ where: { id }, select: { id: true, userId: true, roleCode: true, unitCode: true } });
  return ur && { id: ur.id, userId: ur.userId, roleCode: ur.roleCode, scope: ur.unitCode };
}

// แก้ grant หลาย role ด้วยเหตุผลเดียวใน transaction เดียว (หน้าบทบาทและสิทธิ์บันทึกทีเดียว)
export async function setRoleGrants(actorId: string, changes: readonly { roleCode: string; permissions: readonly Permission[] }[], reason: string) {
  try {
    return await prisma.$transaction(async (tx) => {
      for (const { roleCode, permissions } of changes) {
        if (!(await tx.role.findUnique({ where: { code: roleCode }, select: { code: true } }))) throw new RoleNotFound();
        const before = (await tx.rolePermission.findMany({ where: { roleCode }, select: { permission: true } })).map((p) => p.permission).sort();
        const after = [...permissions].sort();
        // shortcut: เขียนใหม่ทั้งชุด grant ที่ไม่เปลี่ยนจึงได้ created_at ใหม่ เปลี่ยนเป็น diff ถ้าโปรเจกต์ต้องรู้วันที่ให้แต่ละสิทธิ์
        await tx.rolePermission.deleteMany({ where: { roleCode } });
        await tx.rolePermission.createMany({ data: after.map((permission) => ({ roleCode, permission, createdById: actorId, updatedById: actorId })) });
        await tx.role.update({ where: { code: roleCode }, data: { updatedById: actorId } });
        await audit(tx, actorId, "role.grants.set", { type: "role", ref: roleCode }, { permissions: before }, { permissions: after }, reason);
      }
      return ok({ roleCodes: changes.map((c) => c.roleCode) });
    });
  } catch (e) {
    if (e instanceof RoleNotFound) return err("NOT_FOUND");
    return mapKnown(e);
  }
}

export async function createRole(actorId: string, input: { code: string; nameTh: string }, reason: string) {
  try {
    return await prisma.$transaction(async (tx) => {
      const last = await tx.role.aggregate({ _max: { sortOrder: true } });
      const data = { ...input, sortOrder: (last._max.sortOrder ?? 0) + 10 };
      await tx.role.create({ data: { ...data, createdById: actorId, updatedById: actorId } });
      await audit(tx, actorId, "role.create", { type: "role", ref: input.code }, null, data, reason);
      return ok({ code: input.code });
    });
  } catch (e) {
    return mapKnown(e);
  }
}

export async function updateRole(actorId: string, code: string, input: { nameTh?: string; isActive?: boolean }, reason: string) {
  try {
    return await prisma.$transaction(async (tx) => {
      const before = await tx.role.findUnique({ where: { code }, select: { nameTh: true, isActive: true } });
      if (!before) return err("NOT_FOUND");
      const after = { ...before, ...input };
      await tx.role.update({ where: { code }, data: { ...input, updatedById: actorId } });
      await audit(tx, actorId, "role.update", { type: "role", ref: code }, before, after, reason);
      return ok({ code });
    });
  } catch (e) {
    return mapKnown(e);
  }
}

export async function assignRole(actorId: string, input: { userId: string; roleCode: string; scope: string }, reason: string) {
  try {
    return await prisma.$transaction(async (tx) => {
      if (!(await tx.user.findUnique({ where: { id: input.userId }, select: { id: true } }))) return err("NOT_FOUND");
      const data = { userId: input.userId, roleCode: input.roleCode, unitCode: input.scope };
      const ur = await tx.userRole.create({ data: { ...data, createdById: actorId, updatedById: actorId }, select: { id: true } });
      await audit(tx, actorId, "user_role.create", { type: "user_role", ref: ur.id }, null, input, reason);
      return ok(ur);
    });
  } catch (e) {
    return mapKnown(e);
  }
}

// Serializable กันถอด super admin สองคนสุดท้ายพร้อมกัน ชนกันได้ P2034 ซึ่ง throw ต่อ (data.md)
export async function revokeRole(actorId: string, userRoleId: string, reason: string) {
  return prisma.$transaction(async (tx) => {
    const row = await tx.userRole.findUnique({ where: { id: userRoleId }, select: { userId: true, roleCode: true, unitCode: true } });
    if (!row) return err("NOT_FOUND");
    if (row.roleCode === SUPER_ADMIN_ROLE) {
      const guard = checkNotLastSuperAdmin(await countOtherActiveSuperAdmins(tx, row.userId, userRoleId));
      if (!guard.ok) return guard;
    }
    await tx.userRole.delete({ where: { id: userRoleId } });
    const before = { userId: row.userId, roleCode: row.roleCode, scope: row.unitCode };
    await audit(tx, actorId, "user_role.delete", { type: "user_role", ref: userRoleId }, before, null, reason);
    return ok({ id: userRoleId });
  }, SERIALIZABLE).catch(mapKnown);
}

// ปิด user: status (ด่านหลัก) + ลบ session + audit ใน transaction เดียว (authz.md)
export async function disableUser(actorId: string, userId: string, reason: string) {
  return prisma.$transaction(async (tx) => {
    const user = await tx.user.findUnique({ where: { id: userId }, select: { status: true } });
    if (!user) return err("NOT_FOUND");
    if (user.status === "disabled") return err("CONFLICT", "บัญชีนี้ปิดใช้อยู่แล้ว");
    const isSuper = (await tx.userRole.count({ where: { userId, roleCode: SUPER_ADMIN_ROLE, unitCode: ALL_SCOPE } })) > 0;
    if (isSuper) {
      const guard = checkNotLastSuperAdmin(await countOtherActiveSuperAdmins(tx, userId));
      if (!guard.ok) return guard;
    }
    await tx.user.update({ where: { id: userId }, data: { status: "disabled" } });
    const { count } = await tx.session.deleteMany({ where: { userId } });
    await audit(tx, actorId, "user.disable", { type: "user", ref: userId }, { status: user.status }, { status: "disabled", revokedSessions: count }, reason);
    return ok({ revokedSessions: count });
  }, SERIALIZABLE).catch(mapKnown);
}

export async function enableUser(actorId: string, userId: string, reason: string) {
  return prisma.$transaction(async (tx) => {
    const user = await tx.user.findUnique({ where: { id: userId }, select: { status: true } });
    if (!user) return err("NOT_FOUND");
    if (user.status === "active") return err("CONFLICT", "บัญชีนี้ใช้งานอยู่แล้ว");
    await tx.user.update({ where: { id: userId }, data: { status: "active" } });
    await audit(tx, actorId, "user.enable", { type: "user", ref: userId }, { status: user.status }, { status: "active" }, reason);
    return ok({ id: userId });
  }, SERIALIZABLE).catch(mapKnown);
}
