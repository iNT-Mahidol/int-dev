import { err, ok, type Result } from "@/shared/result";
import { ALL_SCOPE, SUPER_ADMIN_ONLY, SUPER_ADMIN_ROLE, isPermission, type Permission } from "../permissions";
import type { Actor } from "../types";
import { can } from "./can";

// แก้ grant ของ role: ห้ามแก้ role ที่ตัวเองถือ, ให้ได้เฉพาะ permission ที่ตัวเองมีทั้งองค์กร (role ไม่มี scope จึงมีผลทุกหน่วย)
export function checkSetRoleGrants(actor: Actor, roleCode: string, permissions: readonly string[]): Result<Permission[]> {
  if (roleCode === SUPER_ADMIN_ROLE) return err("INVARIANT", "สิทธิ์ของ super admin มาจากโค้ด แก้ไม่ได้");
  if (actor.roleCodes.includes(roleCode)) return err("FORBIDDEN"); // กันแก้ของตัวเอง ไม่ใช่การตัดสินสิทธิ์จากชื่อ role
  const unknown = permissions.filter((p) => !isPermission(p));
  if (unknown.length) return err("VALIDATION", `ไม่รู้จัก permission: ${unknown.join(", ")}`);
  const perms = permissions as Permission[];
  if (perms.some((p) => SUPER_ADMIN_ONLY.includes(p))) return err("INVARIANT", "permission นี้ให้ผ่าน role ไม่ได้");
  if (perms.some((p) => !can(actor, p, ALL_SCOPE))) return err("FORBIDDEN");
  return ok([...new Set(perms)]);
}

// มอบ role: ห้ามมอบให้ตัวเอง, super_admin มอบได้เฉพาะ super admin, ให้ได้เฉพาะ permission และ scope ที่ตัวเองมี
export function checkAssignRole(
  actor: Actor,
  input: { userId: string; roleCode: string; scope: string; rolePermissions: readonly Permission[] },
): Result<true> {
  if (input.userId === actor.userId) return err("FORBIDDEN");
  if (input.roleCode === SUPER_ADMIN_ROLE) {
    if (!actor.isSuperAdmin) return err("FORBIDDEN");
    return input.scope === ALL_SCOPE ? ok(true) : err("VALIDATION", "super admin ต้องมี scope ทั้งองค์กร");
  }
  if (!can(actor, "role:assign", input.scope)) return err("FORBIDDEN");
  if (input.rolePermissions.some((p) => !can(actor, p, input.scope))) return err("FORBIDDEN");
  return ok(true);
}

// ถอน role: ห้ามถอนของตัวเอง, ต้องมี role:assign ใน scope ของแถวนั้น
export function checkRevokeRole(actor: Actor, assignment: { userId: string; roleCode: string; scope: string }): Result<true> {
  if (assignment.userId === actor.userId) return err("FORBIDDEN");
  if (assignment.roleCode === SUPER_ADMIN_ROLE) return actor.isSuperAdmin ? ok(true) : err("FORBIDDEN");
  return can(actor, "role:assign", assignment.scope) ? ok(true) : err("FORBIDDEN");
}

export function checkNotLastSuperAdmin(remainingActiveSuperAdmins: number): Result<true> {
  return remainingActiveSuperAdmins > 0 ? ok(true) : err("INVARIANT", "ต้องมี super admin ที่ใช้งานได้อย่างน้อยหนึ่งคน");
}
