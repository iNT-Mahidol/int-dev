import { ALL_SCOPE, SUPER_ADMIN_ROLE, type Permission } from "./permissions";

// role → permission ในโค้ดใช้เป็น seed เท่านั้น (authz.md) หลังจากนี้แก้ในหน้าบทบาทและสิทธิ์
export const DEFAULT_ROLES: { code: string; nameTh: string; sortOrder: number; permissions: Permission[] }[] = [
  { code: SUPER_ADMIN_ROLE, nameTh: "ผู้ดูแลระบบสูงสุด", sortOrder: 0, permissions: [] }, // สิทธิ์มาจากโค้ด
  { code: "admin", nameTh: "ผู้ดูแล", sortOrder: 10, permissions: ["project:read", "project:write", "user:read", "role:assign"] },
  { code: "viewer", nameTh: "ผู้ดู", sortOrder: 20, permissions: ["project:read"] },
];

// หน่วยงานตั้งต้น: all ต้องมีเสมอ หน่วยงานจริงของระบบเพิ่มใน seed ของโปรเจกต์
export const DEFAULT_UNITS: { code: string; nameTh: string; sortOrder: number }[] = [{ code: ALL_SCOPE, nameTh: "ทั้งองค์กร", sortOrder: 0 }];
