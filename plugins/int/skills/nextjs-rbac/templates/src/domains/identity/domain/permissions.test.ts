import { describe, expect, it } from "vitest";
import { DEFAULT_ROLES } from "./default-roles";
import { PERMISSIONS, SUPER_ADMIN_ONLY } from "./permissions";

// test matrix: snapshot ของ role → permission ตั้งต้น (authz.md) เปลี่ยนแล้วต้องแก้ docs/permission-matrix.md ด้วย
describe("permission matrix", () => {
  it("role ตั้งต้น", () => {
    expect(Object.fromEntries(DEFAULT_ROLES.map((r) => [r.code, r.permissions]))).toMatchInlineSnapshot(`
      {
        "admin": [
          "project:read",
          "project:write",
          "user:read",
          "role:assign",
        ],
        "super_admin": [],
        "viewer": [
          "project:read",
        ],
      }
    `);
  });
  it("seed ไม่มี super-admin-only และรหัสที่ไม่รู้จัก", () => {
    for (const r of DEFAULT_ROLES) for (const p of r.permissions) {
      expect(SUPER_ADMIN_ONLY).not.toContain(p);
      expect(Object.keys(PERMISSIONS)).toContain(p);
    }
  });
});
