import { describe, expect, it } from "vitest";
import type { Actor } from "../types";
import { can, scopesFor } from "./can";

const actor = (grants: Actor["grants"], isSuperAdmin = false): Actor => ({ userId: "u1", isSuperAdmin, roleCodes: [], grants });

describe("can", () => {
  it("ไม่มี grant = ไม่มีสิทธิ์", () => expect(can(actor([]), "project:read")).toBe(false));
  it("super admin ผ่านทุก permission", () => expect(can(actor([], true), "user:manage")).toBe(true));
  it("super-admin-only ให้ผ่าน grant ไม่ได้", () => expect(can(actor([{ permission: "user:manage", scope: "all" }]), "user:manage")).toBe(false));
  it("scope ตรงหรือ all ผ่าน", () => {
    const a = actor([{ permission: "project:read", scope: "unit-a" }]);
    expect(can(a, "project:read", "unit-a")).toBe(true);
    expect(can(a, "project:read", "unit-b")).toBe(false);
    expect(can(actor([{ permission: "project:read", scope: "all" }]), "project:read", "unit-b")).toBe(true);
  });
  it("grant ที่ scope หน่วยเดียวไม่ผ่านการตรวจระดับทั้งองค์กร", () =>
    expect(can(actor([{ permission: "role:manage", scope: "unit-a" }]), "role:manage", "all")).toBe(false));
});

describe("scopesFor", () => {
  it("รวม scope ไม่ซ้ำ", () =>
    expect(scopesFor(actor([{ permission: "project:read", scope: "a" }, { permission: "project:read", scope: "a" }, { permission: "project:read", scope: "b" }]), "project:read")).toEqual(["a", "b"]));
  it("มี all คืน all", () => expect(scopesFor(actor([{ permission: "project:read", scope: "all" }]), "project:read")).toBe("all"));
  it("ไม่มี grant คืนว่าง", () => expect(scopesFor(actor([]), "project:read")).toEqual([]));
  it("super admin คืน all", () => expect(scopesFor(actor([], true), "project:read")).toBe("all"));
});
