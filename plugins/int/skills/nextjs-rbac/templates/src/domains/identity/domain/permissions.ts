// permission ประกาศในโค้ดที่เดียว (authz.md) role และ grant อยู่ใน DB
// label และ group ใช้ในหน้าบทบาทและสิทธิ์ sensitive = หน้าจอเตือนก่อนให้ (authz.md)
export const PERMISSION_GROUPS = {
  project: "โครงการ",
  user: "ผู้ใช้งาน",
  role: "บทบาทและสิทธิ์",
  audit: "ประวัติ",
} as const;

type PermissionMeta = { label: string; group: keyof typeof PERMISSION_GROUPS; sensitive?: true };

export const PERMISSIONS = {
  "project:read": { label: "ดูโครงการ", group: "project" },
  "project:write": { label: "สร้างและแก้โครงการ", group: "project" },
  "user:read": { label: "ดูผู้ใช้", group: "user" },
  "user:manage": { label: "ปิดและเปิดใช้บัญชี", group: "user" },
  "role:assign": { label: "มอบและเพิกถอนบทบาท", group: "role", sensitive: true },
  "role:manage": { label: "จัดการบทบาทและสิทธิ์", group: "role", sensitive: true },
  "audit:read": { label: "ดูประวัติการเปลี่ยนสิทธิ์", group: "audit", sensitive: true },
} as const satisfies Record<string, PermissionMeta>;

export type Permission = keyof typeof PERMISSIONS;

// มาจากโค้ดเสมอ ห้ามมีแถว grant (authz.md)
export const SUPER_ADMIN_ONLY: readonly Permission[] = ["user:manage"];

export const SUPER_ADMIN_ROLE = "super_admin";
export const ALL_SCOPE = "all";

export function isPermission(value: string): value is Permission {
  return Object.hasOwn(PERMISSIONS, value);
}

export function isSensitive(p: Permission): boolean {
  return "sensitive" in PERMISSIONS[p];
}
