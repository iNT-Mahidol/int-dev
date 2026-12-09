"use server";
import { revalidatePath } from "next/cache";
import { requireActor } from "@/domains/identity/infrastructure/auth/require-actor";
import * as uc from "../use-cases/rbac";

// endpoint สาธารณะ: requireActor → use-case → revalidate ไม่ตรวจสิทธิ์เอง use-case ตรวจ (actions.md)
async function run<T>(useCase: (actor: Parameters<typeof uc.assignRole>[0], input: unknown) => Promise<T>, input: unknown) {
  const actor = await requireActor();
  if (!actor.ok) return actor;
  const result = await useCase(actor.value, input);
  if ((result as { ok?: boolean }).ok) revalidatePath("/admin", "layout");
  return result;
}

export async function assignRoleAction(input: unknown) {
  return run(uc.assignRole, input);
}
export async function revokeRoleAction(input: unknown) {
  return run(uc.revokeRole, input);
}
export async function deactivateUserAction(input: unknown) {
  return run(uc.deactivateUser, input);
}
export async function reactivateUserAction(input: unknown) {
  return run(uc.reactivateUser, input);
}
export async function updateRoleGrantsAction(input: unknown) {
  return run(uc.updateRoleGrants, input);
}
export async function createRoleAction(input: unknown) {
  return run(uc.createRole, input);
}
export async function updateRoleAction(input: unknown) {
  return run(uc.updateRole, input);
}
