import type { Permission } from "./permissions";

export type Grant = { permission: Permission; scope: string };

// ผู้กระทำของ request นี้ อ่านจาก DB ทุก request (loadActor)
// roleCodes: ทุก role ที่ถือ รวม role ที่ปิดอยู่ (ใช้กันแก้ grant ของตัวเอง) grants มาจาก role ที่เปิดเท่านั้น
export type Actor = { userId: string; isSuperAdmin: boolean; roleCodes: readonly string[]; grants: readonly Grant[] };
