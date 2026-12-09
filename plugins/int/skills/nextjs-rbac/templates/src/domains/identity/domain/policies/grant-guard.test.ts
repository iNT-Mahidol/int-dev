import { describe, expect, it } from "vitest";
import type { Actor } from "../types";
import { checkAssignRole, checkEditRole, checkNotLastSuperAdmin, checkRevokeRole, checkSetRoleGrants, firstMissingPermission } from "./grant-guard";

const manager: Actor = {
  userId: "m",
  isSuperAdmin: false,
  roleCodes: ["manager"],
  grants: [
    { permission: "role:manage", scope: "all" },
    { permission: "project:read", scope: "all" },
    { permission: "role:assign", scope: "unit-a" },
  ],
};
const superAdmin: Actor = { userId: "s", isSuperAdmin: true, roleCodes: ["super_admin"], grants: [] };

describe("checkSetRoleGrants", () => {
  it("ให้ได้เฉพาะ permission ที่ตัวเองมี", () => {
    expect(checkSetRoleGrants(manager, "viewer", ["project:read"])).toMatchObject({ ok: true });
    expect(checkSetRoleGrants(manager, "viewer", ["project:write"])).toMatchObject({ ok: false, code: "FORBIDDEN" });
  });
  it("แก้ grant ของ role ที่ตัวเองถือไม่ได้", () =>
    expect(checkSetRoleGrants(manager, "manager", ["project:read"])).toMatchObject({ ok: false, code: "FORBIDDEN" }));
  it("role super_admin แก้ไม่ได้แม้เป็น super admin", () =>
    expect(checkSetRoleGrants(superAdmin, "super_admin", [])).toMatchObject({ ok: false, code: "INVARIANT" }));
  it("super-admin-only ให้ผ่าน role ไม่ได้", () =>
    expect(checkSetRoleGrants(superAdmin, "admin", ["user:manage"])).toMatchObject({ ok: false, code: "INVARIANT" }));
  it("รหัสที่ไม่รู้จักคืน VALIDATION", () =>
    expect(checkSetRoleGrants(superAdmin, "admin", ["x:y"])).toMatchObject({ ok: false, code: "VALIDATION" }));
});

describe("checkAssignRole", () => {
  const base = { userId: "t", roleCode: "viewer", scope: "unit-a", rolePermissions: ["project:read" as const] };
  it("มอบใน scope ของตัวเองได้", () => expect(checkAssignRole(manager, base)).toMatchObject({ ok: true }));
  it("นอก scope ไม่ได้", () => expect(checkAssignRole(manager, { ...base, scope: "unit-b" })).toMatchObject({ ok: false, code: "FORBIDDEN" }));
  it("มอบ all ไม่ได้ถ้ามีแค่หน่วยเดียว", () => expect(checkAssignRole(manager, { ...base, scope: "all" })).toMatchObject({ ok: false, code: "FORBIDDEN" }));
  it("role ที่มี permission เกินที่ตัวเองมีไม่ได้", () =>
    expect(checkAssignRole(manager, { ...base, rolePermissions: ["project:write"] })).toMatchObject({ ok: false, code: "FORBIDDEN" }));
  it("มอบให้ตัวเองไม่ได้", () => expect(checkAssignRole(manager, { ...base, userId: "m" })).toMatchObject({ ok: false, code: "FORBIDDEN" }));
  it("super_admin มอบได้เฉพาะ scope ทั้งองค์กร", () =>
    expect(checkAssignRole(superAdmin, { userId: "x", roleCode: "super_admin", scope: "unit-a", rolePermissions: [] })).toMatchObject({ ok: false, code: "VALIDATION" }));
  it("super_admin มอบได้เฉพาะ super admin", () => {
    expect(checkAssignRole(manager, { ...base, roleCode: "super_admin", scope: "all", rolePermissions: [] })).toMatchObject({ ok: false });
    expect(checkAssignRole(superAdmin, { ...base, roleCode: "super_admin", scope: "all", rolePermissions: [] })).toMatchObject({ ok: true });
  });
});

describe("checkRevokeRole / checkNotLastSuperAdmin", () => {
  it("ถอนของตัวเองไม่ได้", () => expect(checkRevokeRole(manager, { userId: "m", roleCode: "viewer", scope: "unit-a" })).toMatchObject({ ok: false }));
  it("ถอน super_admin ได้เฉพาะ super admin", () =>
    expect(checkRevokeRole(manager, { userId: "x", roleCode: "super_admin", scope: "all" })).toMatchObject({ ok: false, code: "FORBIDDEN" }));
  it("เหลือ 0 คนไม่ได้", () => expect(checkNotLastSuperAdmin(0)).toMatchObject({ ok: false, code: "INVARIANT" }));
});

describe("checkEditRole / firstMissingPermission", () => {
  it("แก้บทบาท super_admin ไม่ได้ แก้บทบาทของตัวเองไม่ได้", () => {
    expect(checkEditRole(manager, "super_admin")).toMatchObject({ code: "INVARIANT" });
    expect(checkEditRole(manager, "manager")).toMatchObject({ code: "FORBIDDEN" });
    expect(checkEditRole(manager, "viewer")).toMatchObject({ ok: true });
  });
  it("บอก permission แรกที่ผู้มอบไม่ได้ถือใน scope นั้น", () => {
    expect(firstMissingPermission(manager, ["project:read"], "unit-a")).toBeNull();
    expect(firstMissingPermission(manager, ["project:read", "project:write"], "unit-a")).toBe("project:write");
    expect(firstMissingPermission(superAdmin, ["project:write"], "unit-a")).toBeNull();
  });
});
