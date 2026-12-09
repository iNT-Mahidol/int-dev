// permission ประกาศในโค้ดที่เดียว (authz.md) role และ grant อยู่ใน DB
export const PERMISSIONS = {
  "project:read": "ดูโครงการ",
  "project:write": "สร้างและแก้โครงการ",
  "role:manage": "สร้าง role และแก้ grant",
  "role:assign": "มอบและถอน role ให้ user",
  "user:manage": "ปิด user (super admin เท่านั้น)",
} as const;

export type Permission = keyof typeof PERMISSIONS;

// มาจากโค้ดเสมอ ห้ามมีแถว grant (authz.md)
export const SUPER_ADMIN_ONLY: readonly Permission[] = ["user:manage"];

export const SUPER_ADMIN_ROLE = "super_admin";
export const ALL_SCOPE = "all";

export function isPermission(value: string): value is Permission {
  return Object.hasOwn(PERMISSIONS, value);
}
