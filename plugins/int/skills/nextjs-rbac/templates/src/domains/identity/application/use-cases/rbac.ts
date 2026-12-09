import "server-only";
import { ALL_SCOPE, isPermission, isSensitive } from "@/domains/identity/domain/permissions";
import { can } from "@/domains/identity/domain/policies/can";
import { checkAssignRole, checkEditRole, checkRevokeRole, checkSetRoleGrants } from "@/domains/identity/domain/policies/grant-guard";
import type { Actor } from "@/domains/identity/domain/types";
import * as db from "@/domains/identity/infrastructure/db-functions/rbac";
import { logAccessDenied } from "@/shared/log/access-denied";
import { err, type Result } from "@/shared/result";
import { validationError } from "@/shared/validation";
import {
  assignRoleSchema,
  createRoleSchema,
  revokeRoleSchema,
  setUserStatusSchema,
  updateRoleGrantsSchema,
  updateRoleSchema,
} from "../validation/rbac";

// ลำดับ: validate → authorize → invariant → db-functions (actions.md)
function denied<T>(actor: Actor, permission: string, resource: string, r: Result<T>): Result<T> {
  if (!r.ok && (r.code === "FORBIDDEN" || r.code === "NOT_FOUND")) logAccessDenied({ actorId: actor.userId, permission, resource, result: r.code });
  return r;
}

// แก้ grant หลาย role ทีเดียวด้วยเหตุผลเดียว ให้สิทธิ์อ่อนไหวเพิ่มต้องยืนยันคำเตือนก่อน (authz.md)
export async function updateRoleGrants(actor: Actor, input: unknown) {
  const parsed = updateRoleGrantsSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const { changes, reason, acknowledgeSensitive } = parsed.data;
  const resource = `role:${changes.map((c) => c.roleCode).join(",")}`;
  if (!can(actor, "role:manage", ALL_SCOPE)) return denied(actor, "role:manage", resource, err("FORBIDDEN"));
  const checked = [];
  for (const c of changes) {
    const r = checkSetRoleGrants(actor, c.roleCode, c.permissions);
    if (!r.ok) return denied(actor, "role:manage", `role:${c.roleCode}`, r);
    checked.push({ roleCode: c.roleCode, permissions: r.value });
  }
  if (!acknowledgeSensitive) {
    for (const c of checked) {
      const role = await db.getRole(c.roleCode);
      if (!role) return err("NOT_FOUND");
      const added = c.permissions.filter((p) => !role.permissions.includes(p));
      if (added.some((p) => isPermission(p) && isSensitive(p))) return err("VALIDATION", "ยืนยันการให้สิทธิ์ที่อ่อนไหวก่อนบันทึก");
    }
  }
  return db.setRoleGrants(actor.userId, checked, reason);
}

export async function createRole(actor: Actor, input: unknown) {
  const parsed = createRoleSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const { code, nameTh, reason } = parsed.data;
  if (!can(actor, "role:manage", ALL_SCOPE)) return denied(actor, "role:manage", `role:${code}`, err("FORBIDDEN"));
  return db.createRole(actor.userId, { code, nameTh }, reason);
}

// แก้ชื่อหรือปิด/เปิด role key เปลี่ยนไม่ได้ (authz.md)
export async function updateRole(actor: Actor, input: unknown) {
  const parsed = updateRoleSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const { roleCode, nameTh, isActive, reason } = parsed.data;
  if (!can(actor, "role:manage", ALL_SCOPE)) return denied(actor, "role:manage", `role:${roleCode}`, err("FORBIDDEN"));
  const checked = checkEditRole(actor, roleCode);
  if (!checked.ok) return denied(actor, "role:manage", `role:${roleCode}`, checked);
  // เปิดบทบาทกลับ = ให้สิทธิ์ของบทบาทกับผู้ถือทุกคนอีกครั้ง ผู้ทำต้องถือทุกสิทธิ์นั้นทั้งองค์กร (authz.md)
  if (isActive === true) {
    const role = await db.getRole(roleCode);
    if (!role) return err("NOT_FOUND");
    if (role.permissions.some((p) => !can(actor, p, ALL_SCOPE))) return denied(actor, "role:manage", `role:${roleCode}`, err("FORBIDDEN"));
  }
  return db.updateRole(actor.userId, roleCode, { nameTh, isActive }, reason);
}

export async function assignRole(actor: Actor, input: unknown) {
  const parsed = assignRoleSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const { userId, roleCode, scope, reason } = parsed.data;
  const resource = `user:${userId}`;
  if (!can(actor, "role:assign", scope)) return denied(actor, "role:assign", resource, err("FORBIDDEN"));
  const [role, unit] = await Promise.all([db.getRole(roleCode), db.getUnit(scope)]);
  if (!role || !unit) return err("NOT_FOUND");
  if (!role.isActive) return err("INVARIANT", "บทบาทนี้ปิดใช้แล้ว");
  if (!unit.isActive) return err("INVARIANT", "หน่วยงานนี้ปิดใช้แล้ว");
  const checked = checkAssignRole(actor, { userId, roleCode, scope, rolePermissions: role.permissions });
  if (!checked.ok) return denied(actor, "role:assign", resource, checked);
  return db.assignRole(actor.userId, { userId, roleCode, scope }, reason);
}

export async function revokeRole(actor: Actor, input: unknown) {
  const parsed = revokeRoleSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const { userRoleId, reason } = parsed.data;
  const ur = await db.getUserRole(userRoleId);
  // ไม่มีสิทธิ์ใน scope นั้นตอบ NOT_FOUND เหมือนไม่มีแถว (authz.md)
  if (!ur || !can(actor, "role:assign", ur.scope)) return denied(actor, "role:assign", `user_role:${userRoleId}`, err("NOT_FOUND"));
  const checked = checkRevokeRole(actor, ur);
  if (!checked.ok) return denied(actor, "role:assign", `user_role:${ur.id}`, checked);
  return db.revokeRole(actor.userId, ur.id, reason);
}

// ปิดและเปิดใช้บัญชี: super admin เท่านั้น (user:manage อยู่ใน SUPER_ADMIN_ONLY) ห้ามทำกับตัวเอง
export async function deactivateUser(actor: Actor, input: unknown) {
  const parsed = setUserStatusSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const { userId, reason } = parsed.data;
  if (!can(actor, "user:manage") || userId === actor.userId) return denied(actor, "user:manage", `user:${userId}`, err("FORBIDDEN"));
  return db.disableUser(actor.userId, userId, reason);
}

export async function reactivateUser(actor: Actor, input: unknown) {
  const parsed = setUserStatusSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const { userId, reason } = parsed.data;
  if (!can(actor, "user:manage") || userId === actor.userId) return denied(actor, "user:manage", `user:${userId}`, err("FORBIDDEN"));
  return db.enableUser(actor.userId, userId, reason);
}
