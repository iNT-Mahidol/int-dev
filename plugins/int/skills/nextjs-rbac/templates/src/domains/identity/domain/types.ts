import type { Permission } from "./permissions";

export type Grant = { permission: Permission; scope: string };

// ผู้กระทำของ request นี้ อ่านจาก DB ทุก request (loadActor)
export type Actor = { userId: string; isSuperAdmin: boolean; grants: readonly Grant[] };
