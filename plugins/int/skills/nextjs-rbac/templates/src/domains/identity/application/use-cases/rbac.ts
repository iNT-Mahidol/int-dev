import "server-only";
import { ALL_SCOPE } from "@/domains/identity/domain/permissions";
import { can } from "@/domains/identity/domain/policies/can";
import { checkAssignRole, checkRevokeRole, checkSetRoleGrants } from "@/domains/identity/domain/policies/grant-guard";
import type { Actor } from "@/domains/identity/domain/types";
import * as db from "@/domains/identity/infrastructure/db-functions/rbac";
import { logAccessDenied } from "@/shared/log/access-denied";
import { err, type Result } from "@/shared/result";
import { validationError } from "@/shared/validation";
import { assignRoleSchema, deactivateUserSchema, revokeRoleSchema, updateRoleGrantsSchema } from "../validation/rbac";

// ลำดับ: validate → authorize → invariant → db-functions (actions.md)
function denied<T>(actor: Actor, permission: string, resource: string, r: Result<T>): Result<T> {
  if (!r.ok && (r.code === "FORBIDDEN" || r.code === "NOT_FOUND")) logAccessDenied({ actorId: actor.userId, permission, resource, result: r.code });
  return r;
}

export async function updateRoleGrants(actor: Actor, input: unknown) {
  const parsed = updateRoleGrantsSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const { roleCode, permissions } = parsed.data;
  if (!can(actor, "role:manage", ALL_SCOPE)) return denied(actor, "role:manage", `role:${roleCode}`, err("FORBIDDEN"));
  const checked = checkSetRoleGrants(actor, roleCode, permissions);
  if (!checked.ok) return denied(actor, "role:manage", `role:${roleCode}`, checked);
  return db.setRoleGrants(actor.userId, roleCode, checked.value);
}

export async function assignRole(actor: Actor, input: unknown) {
  const parsed = assignRoleSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const { userId, roleCode, scope } = parsed.data;
  const resource = `user:${userId}`;
  if (!can(actor, "role:assign", scope)) return denied(actor, "role:assign", resource, err("FORBIDDEN"));
  const role = await db.getRole(roleCode);
  if (!role) return err("NOT_FOUND");
  if (!role.isActive) return err("INVARIANT", "role นี้ปิดใช้งานแล้ว");
  const checked = checkAssignRole(actor, { userId, roleCode, scope, rolePermissions: role.permissions });
  if (!checked.ok) return denied(actor, "role:assign", resource, checked);
  return db.assignRole(actor.userId, { userId, roleCode, scope });
}

export async function revokeRole(actor: Actor, input: unknown) {
  const parsed = revokeRoleSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const ur = await db.getUserRole(parsed.data.userRoleId);
  // ไม่มีสิทธิ์ใน scope นั้นตอบ NOT_FOUND เหมือนไม่มีแถว (authz.md)
  if (!ur || !can(actor, "role:assign", ur.scope)) return denied(actor, "role:assign", `user_role:${parsed.data.userRoleId}`, err("NOT_FOUND"));
  const checked = checkRevokeRole(actor, ur);
  if (!checked.ok) return denied(actor, "role:assign", `user_role:${ur.id}`, checked);
  return db.revokeRole(actor.userId, ur.id);
}

export async function deactivateUser(actor: Actor, input: unknown) {
  const parsed = deactivateUserSchema.safeParse(input);
  if (!parsed.success) return validationError(parsed.error);
  const { userId } = parsed.data;
  if (!can(actor, "user:manage")) return denied(actor, "user:manage", `user:${userId}`, err("FORBIDDEN"));
  if (userId === actor.userId) return denied(actor, "user:manage", `user:${userId}`, err("FORBIDDEN"));
  return db.disableUser(actor.userId, userId);
}
