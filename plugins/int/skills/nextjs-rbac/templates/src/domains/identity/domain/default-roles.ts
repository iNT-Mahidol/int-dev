import { SUPER_ADMIN_ROLE, type Permission } from "./permissions";

// role → permission ในโค้ดใช้เป็น seed เท่านั้น (authz.md) หลังจากนี้แก้ในหน้าจัดการ role
export const DEFAULT_ROLES: { code: string; nameTh: string; sortOrder: number; permissions: Permission[] }[] = [
  { code: SUPER_ADMIN_ROLE, nameTh: "ผู้ดูแลระบบสูงสุด", sortOrder: 0, permissions: [] }, // สิทธิ์มาจากโค้ด
  { code: "admin", nameTh: "ผู้ดูแล", sortOrder: 10, permissions: ["project:read", "project:write", "role:assign"] },
  { code: "viewer", nameTh: "ผู้ดู", sortOrder: 20, permissions: ["project:read"] },
];
