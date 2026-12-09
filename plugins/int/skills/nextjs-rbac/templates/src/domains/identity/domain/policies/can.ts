import { ALL_SCOPE, SUPER_ADMIN_ONLY, type Permission } from "../permissions";
import type { Actor } from "../types";

export function isSuperAdmin(actor: Actor): boolean {
  return actor.isSuperAdmin;
}

// deny by default: ไม่มี grant = ไม่มีสิทธิ์ scope ไม่ระบุ = มีสิทธิ์ที่ scope ใดก็ได้
// scope ไม่ส่ง = ถือ permission นี้ใน scope ใดก็ได้ ใช้ได้แค่ตอนเลือกว่าจะแสดงเมนู ข้อมูลของหน่วยงานต้องส่ง scope หรือกรองด้วย scopesFor()
export function can(actor: Actor, permission: Permission, scope?: string): boolean {
  if (actor.isSuperAdmin) return true;
  if (SUPER_ADMIN_ONLY.includes(permission)) return false;
  return actor.grants.some(
    (g) => g.permission === permission && (scope === undefined || g.scope === ALL_SCOPE || g.scope === scope),
  );
}

// ใช้กรอง query: "all" = ไม่กรอง, [] = ไม่เห็นอะไรเลย
export function scopesFor(actor: Actor, permission: Permission): typeof ALL_SCOPE | string[] {
  if (actor.isSuperAdmin) return ALL_SCOPE;
  if (SUPER_ADMIN_ONLY.includes(permission)) return [];
  const scopes = actor.grants.filter((g) => g.permission === permission).map((g) => g.scope);
  return scopes.includes(ALL_SCOPE) ? ALL_SCOPE : [...new Set(scopes)];
}
