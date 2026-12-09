import "server-only";
import { ALL_SCOPE, SUPER_ADMIN_ROLE } from "@/domains/identity/domain/permissions";
import { can, scopesFor } from "@/domains/identity/domain/policies/can";
import { firstMissingPermission } from "@/domains/identity/domain/policies/grant-guard";
import type { Actor } from "@/domains/identity/domain/types";
import * as q from "@/domains/identity/infrastructure/db-functions/admin-queries";
import { logAccessDenied } from "@/shared/log/access-denied";
import { err, ok, type Result } from "@/shared/result";
import { validationError } from "@/shared/validation";
import { listAuditSchema, listUsersSchema } from "../validation/rbac";

const hasScope = (s: ReturnType<typeof scopesFor>) => s === ALL_SCOPE || s.length > 0;

// อ่านข้อมูลของหน้าตั้งค่าสิทธิ์ ทุกตัวตรวจ can() เอง (layout ไม่นับเป็นการป้องกัน authz.md)
function denied<T>(actor: Actor, permission: string, resource: string, r: Result<T>): Result<T> {
  if (!r.ok && (r.code === "FORBIDDEN" || r.code === "NOT_FOUND")) logAccessDenied({ actorId: actor.userId, permission, resource, result: r.code });
  return r;
}

// เมนูตั้งค่าระบบ: แสดงเฉพาะหน้าที่เปิดได้
export function adminMenu(actor: Actor) {
  return {
    users: can(actor, "user:read"),
    roles: can(actor, "role:manage", ALL_SCOPE),
    audit: can(actor, "audit:read", ALL_SCOPE),
  };
}

export async function listUsers(actor: Actor, input: unknown) {
  const scopes = scopesFor(actor, "user:read");
  if (!hasScope(scopes)) return denied(actor, "user:read", "user:*", err("FORBIDDEN"));
  // ค่า field ที่ผิดกลับเป็นค่าเริ่มต้น (searchParams) แต่ body ที่ไม่ใช่ object เป็น VALIDATION
  const parsed = listUsersSchema.safeParse(input ?? {});
  if (!parsed.success) return validationError(parsed.error);
  const f = parsed.data;
  const [page, roles, units] = await Promise.all([q.listUsers(scopes, f), q.listRoles(), q.listUnits()]);
  // ตัวเลือกของตัวกรอง: หน่วยงานเฉพาะที่ผู้ดูเห็น
  return ok({
    ...page,
    roles: roles.map((r) => ({ code: r.code, nameTh: r.nameTh })),
    units: scopes === ALL_SCOPE ? units : units.filter((u) => scopes.includes(u.code)),
  });
}

export async function getUserDetail(actor: Actor, userId: string) {
  const scopes = scopesFor(actor, "user:read");
  const user = hasScope(scopes) ? await q.getUserDetail(scopes, userId) : null;
  if (!user) return denied(actor, "user:read", `user:${userId}`, err("NOT_FOUND"));
  const self = userId === actor.userId;
  const history = can(actor, "audit:read", ALL_SCOPE) ? await auditWithNames({ target: userId, page: 1 }, 5) : null;
  return ok({
    user,
    self,
    history,
    canAssign: !self && hasScope(scopesFor(actor, "role:assign")),
    // เพิกถอนได้เฉพาะแถวที่อยู่ใน scope ของตัวเอง และ super_admin โดย super admin
    revocable: self ? [] : user.assignments.filter((a) => (a.roleCode === SUPER_ADMIN_ROLE ? actor.isSuperAdmin : can(actor, "role:assign", a.unitCode))).map((a) => a.id),
    canSetStatus: !self && can(actor, "user:manage"),
    lastSuperAdmin: await q.isLastActiveSuperAdmin(userId),
  });
}

// ตัวเลือกของหน้ามอบบทบาท: หน่วยงานใน scope ของผู้มอบ และต่อบทบาท permission แรกที่ผู้มอบไม่ได้ถือในแต่ละหน่วยงาน
export async function getAssignOptions(actor: Actor) {
  const scopes = scopesFor(actor, "role:assign");
  if (!hasScope(scopes)) return denied(actor, "role:assign", "role:*", err("FORBIDDEN"));
  const [roles, units] = await Promise.all([q.listRoles(), q.listUnits()]);
  const allowedUnits = scopes === ALL_SCOPE ? units : units.filter((u) => scopes.includes(u.code));
  const options = roles
    .filter((r) => r.isActive && (r.code !== SUPER_ADMIN_ROLE || actor.isSuperAdmin))
    .map((r) => ({
      code: r.code,
      nameTh: r.nameTh,
      permissions: r.permissions,
      superAdmin: r.code === SUPER_ADMIN_ROLE,
      missing: Object.fromEntries(allowedUnits.map((u) => [u.code, r.code === SUPER_ADMIN_ROLE ? null : firstMissingPermission(actor, r.permissions, u.code)])),
    }));
  return ok({ roles: options, units: allowedUnits });
}

export async function getRolesMatrix(actor: Actor) {
  if (!can(actor, "role:manage", ALL_SCOPE)) return denied(actor, "role:manage", "role:*", err("FORBIDDEN"));
  const roles = await q.listRoles();
  return ok({ roles, heldRoles: actor.roleCodes, grants: actor.isSuperAdmin ? ("all" as const) : actor.grants.filter((g) => g.scope === ALL_SCOPE).map((g) => g.permission) });
}

export async function listAudit(actor: Actor, input: unknown) {
  if (!can(actor, "audit:read", ALL_SCOPE)) return denied(actor, "audit:read", "audit:*", err("FORBIDDEN"));
  const parsed = listAuditSchema.safeParse(input ?? {});
  if (!parsed.success) return validationError(parsed.error);
  const f = parsed.data;
  const [page, actors] = await Promise.all([auditWithNames(f), q.listAuditActors()]);
  return ok({ ...page, actors });
}

// audit เก็บแค่ code จึงเติมชื่อบทบาทและหน่วยงานให้หน้าจอ
async function auditWithNames(f: Parameters<typeof q.listAudit>[0], limit?: number) {
  const [page, roles, units] = await Promise.all([q.listAudit(f), q.listRoles(), q.listUnits()]);
  return {
    ...page,
    rows: limit ? page.rows.slice(0, limit) : page.rows,
    roleNames: Object.fromEntries(roles.map((r) => [r.code, r.nameTh])),
    unitNames: Object.fromEntries(units.map((u) => [u.code, u.nameTh])),
  };
}

// type ของข้อมูลที่หน้าจอได้รับ (import type ฝั่ง client ได้ ไม่ดึงโค้ด server)
type Value<F extends (...a: never[]) => unknown> = Extract<Awaited<ReturnType<F>>, { ok: true; value: unknown }>["value"];
export type UserList = Value<typeof listUsers>;
export type UserDetailData = Value<typeof getUserDetail>;
export type AssignOptions = Value<typeof getAssignOptions>;
export type RolesMatrixData = Value<typeof getRolesMatrix>;
export type AuditPage = Value<typeof listAudit>;
