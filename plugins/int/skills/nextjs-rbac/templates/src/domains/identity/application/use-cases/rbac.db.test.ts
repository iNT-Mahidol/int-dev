import { afterAll, beforeEach, describe, expect, it, vi } from "vitest";
import { loadActor } from "@/domains/identity/infrastructure/db-functions/actor";
import type { Actor } from "@/domains/identity/domain/types";
import { prisma } from "@/shared/db/prisma";
import { seedRbac } from "../../../../../prisma/seed";
import * as db from "@/domains/identity/infrastructure/db-functions/rbac";
import { assignRole, deactivateUser, revokeRole, updateRoleGrants } from "./rbac";

let n = 0;
async function user(email = `u${++n}@example.com`) {
  return prisma.user.create({ data: { id: crypto.randomUUID(), email, name: email } });
}
async function give(userId: string, roleCode: string, scope = "all") {
  return prisma.userRole.create({ data: { userId, roleCode, unitCode: scope } });
}
async function actorOf(userId: string): Promise<Actor> {
  const a = await loadActor(userId);
  if (!a) throw new Error("no actor");
  return a;
}

beforeEach(async () => {
  await prisma.$executeRaw`TRUNCATE TABLE audit_log, user_role, role_permission, role, unit, "user", session, account, verification CASCADE`;
  await seedRbac();
  await prisma.unit.createMany({ data: [{ code: "unit-a", nameTh: "หน่วย ก" }, { code: "unit-b", nameTh: "หน่วย ข" }] });
  await prisma.role.create({ data: { code: "unit_manager", nameTh: "ผู้จัดการหน่วย" } });
  await prisma.rolePermission.createMany({ data: ["project:read", "role:assign"].map((permission) => ({ roleCode: "unit_manager", permission })) });
});
afterAll(() => prisma.$disconnect());

describe("loadActor", () => {
  it("อ่าน grant จาก DB และข้ามรหัสที่ไม่รู้จัก", async () => {
    const u = await user();
    await give(u.id, "viewer", "unit-a");
    await prisma.rolePermission.create({ data: { roleCode: "viewer", permission: "legacy:thing" } });
    expect((await actorOf(u.id)).grants).toEqual([{ permission: "project:read", scope: "unit-a" }]);
  });
  it("role ที่ปิดแล้วไม่ให้สิทธิ์", async () => {
    const u = await user();
    await give(u.id, "viewer");
    await prisma.role.update({ where: { code: "viewer" }, data: { isActive: false } });
    expect((await actorOf(u.id)).grants).toEqual([]);
  });
  it("แถว super_admin ที่ scope ไม่ใช่ all ไม่ให้สิทธิ์ super admin", async () => {
    const u = await user();
    await give(u.id, "super_admin", "unit-a");
    expect((await actorOf(u.id)).isSuperAdmin).toBe(false);
  });
  it("user ที่ปิดแล้วไม่มี actor", async () => {
    const u = await user();
    await prisma.user.update({ where: { id: u.id }, data: { status: "disabled" } });
    expect(await loadActor(u.id)).toBeNull();
  });
  it("เปลี่ยน grant มีผลทันทีใน request ถัดไป", async () => {
    const u = await user();
    await give(u.id, "viewer");
    await prisma.rolePermission.deleteMany({ where: { roleCode: "viewer" } });
    expect((await actorOf(u.id)).grants).toEqual([]);
  });
});

describe("updateRoleGrants", () => {
  it("แก้ grant ของ role ที่ตัวเองถือไม่ได้ แม้ role นั้นปิดอยู่", async () => {
    await prisma.role.create({ data: { code: "manager", nameTh: "ผู้จัดการ", isActive: false } });
    await prisma.role.create({ data: { code: "editor", nameTh: "ผู้แก้" } });
    await prisma.rolePermission.createMany({ data: ["role:manage", "project:read"].map((permission) => ({ roleCode: "editor", permission })) });
    const m = await user();
    await give(m.id, "editor");
    await give(m.id, "manager");
    const a = await actorOf(m.id);
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "editor", permissions: ["project:read"] }], reason: "r", acknowledgeSensitive: true })).toMatchObject({ ok: false, code: "FORBIDDEN" });
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "manager", permissions: ["project:read"] }], reason: "r", acknowledgeSensitive: true })).toMatchObject({ ok: false, code: "FORBIDDEN" });
    expect(await prisma.rolePermission.count({ where: { roleCode: "editor" } })).toBe(2);
    expect(await prisma.auditLog.count()).toBe(0);
  });

  it("super admin แก้ได้และลง audit", async () => {
    const s = await user();
    await give(s.id, "super_admin");
    expect(await updateRoleGrants(await actorOf(s.id), { changes: [{ roleCode: "viewer", permissions: ["project:read", "project:write"] }], reason: "r", acknowledgeSensitive: true })).toMatchObject({ ok: true });
    const log = await prisma.auditLog.findFirstOrThrow({ where: { action: "role.grants.set", targetRef: "viewer" } });
    expect(log).toMatchObject({ createdById: s.id, before: { permissions: ["project:read"] }, after: { permissions: ["project:read", "project:write"] } });
  });
  it("ไม่มี role:manage ได้ FORBIDDEN", async () => {
    const u = await user();
    await give(u.id, "admin");
    expect(await updateRoleGrants(await actorOf(u.id), { changes: [{ roleCode: "viewer", permissions: [] }], reason: "r", acknowledgeSensitive: true })).toMatchObject({ ok: false, code: "FORBIDDEN" });
  });
  it("ให้ permission ที่ตัวเองไม่มีไม่ได้", async () => {
    await prisma.role.create({ data: { code: "role_admin", nameTh: "ผู้ดูแล role" } });
    await prisma.rolePermission.createMany({ data: ["role:manage", "project:read"].map((permission) => ({ roleCode: "role_admin", permission })) });
    const u = await user();
    await give(u.id, "role_admin");
    const a = await actorOf(u.id);
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "viewer", permissions: ["project:write"] }], reason: "r", acknowledgeSensitive: true })).toMatchObject({ ok: false, code: "FORBIDDEN" });
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "viewer", permissions: ["project:read"] }], reason: "r", acknowledgeSensitive: true })).toMatchObject({ ok: true });
  });
  it("grant ของ super_admin และ super-admin-only ถูกปฏิเสธ", async () => {
    const s = await user();
    await give(s.id, "super_admin");
    const a = await actorOf(s.id);
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "super_admin", permissions: ["project:read"] }], reason: "r", acknowledgeSensitive: true })).toMatchObject({ code: "INVARIANT" });
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "admin", permissions: ["user:manage"] }], reason: "r", acknowledgeSensitive: true })).toMatchObject({ code: "INVARIANT" });
    expect(await prisma.rolePermission.count({ where: { OR: [{ roleCode: "super_admin" }, { permission: "user:manage" }] } })).toBe(0);
  });
});

describe("assignRole / revokeRole", () => {
  it("มอบใน scope ตัวเองได้ นอก scope ไม่ได้", async () => {
    const m = await user();
    await give(m.id, "unit_manager", "unit-a");
    const t = await user();
    const a = await actorOf(m.id);
    expect(await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "unit-a", reason: "r" })).toMatchObject({ ok: true });
    expect(await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "unit-b", reason: "r" })).toMatchObject({ ok: false, code: "FORBIDDEN" });
    expect(await prisma.auditLog.count({ where: { action: "user_role.create" } })).toBe(1);
  });
  it("มอบ role ที่มี permission เกินที่ตัวเองมีไม่ได้", async () => {
    const m = await user();
    await give(m.id, "unit_manager", "unit-a");
    const t = await user();
    expect(await assignRole(await actorOf(m.id), { userId: t.id, roleCode: "admin", scope: "unit-a", reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
  });
  it("มอบให้ตัวเองไม่ได้", async () => {
    const m = await user();
    await give(m.id, "unit_manager", "unit-a");
    expect(await assignRole(await actorOf(m.id), { userId: m.id, roleCode: "viewer", scope: "unit-a", reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
  });
  it("role ที่ปิดแล้วมอบไม่ได้", async () => {
    const s = await user();
    await give(s.id, "super_admin");
    const t = await user();
    await prisma.role.update({ where: { code: "viewer" }, data: { isActive: false } });
    expect(await assignRole(await actorOf(s.id), { userId: t.id, roleCode: "viewer", scope: "all", reason: "r" })).toMatchObject({ code: "INVARIANT" });
  });
  it("scope ว่างได้ VALIDATION", async () => {
    const s = await user();
    await give(s.id, "super_admin");
    expect(await assignRole(await actorOf(s.id), { userId: "x", roleCode: "viewer", scope: " ", reason: "r" })).toMatchObject({ code: "VALIDATION" });
  });
  it("มอบซ้ำได้ CONFLICT และไม่มี audit เกิน", async () => {
    const s = await user();
    await give(s.id, "super_admin");
    const t = await user();
    const a = await actorOf(s.id);
    await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "all", reason: "r" });
    expect(await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "all", reason: "r" })).toMatchObject({ code: "CONFLICT" });
    expect(await prisma.auditLog.count({ where: { action: "user_role.create" } })).toBe(1);
  });
  it("ถอนแถวนอก scope ได้ NOT_FOUND", async () => {
    const m = await user();
    await give(m.id, "unit_manager", "unit-a");
    const t = await user();
    const ur = await give(t.id, "viewer", "unit-b");
    expect(await revokeRole(await actorOf(m.id), { userRoleId: ur.id, reason: "r" })).toMatchObject({ code: "NOT_FOUND" });
  });
  it("ถอนของตัวเองไม่ได้ แม้เป็น super admin", async () => {
    const s1 = await user();
    const ur1 = await give(s1.id, "super_admin");
    await give((await user()).id, "super_admin");
    expect(await revokeRole(await actorOf(s1.id), { userRoleId: ur1.id, reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
  });

});

describe("deactivateUser", () => {
  it("super admin ปิด user ได้ session หายและลง audit", async () => {
    const s = await user();
    await give(s.id, "super_admin");
    const t = await user();
    await prisma.session.create({ data: { id: "s1", token: "tok", userId: t.id, expiresAt: new Date(Date.now() + 3600_000) } });
    expect(await deactivateUser(await actorOf(s.id), { userId: t.id, reason: "r" })).toMatchObject({ ok: true, value: { revokedSessions: 1 } });
    expect(await prisma.session.count({ where: { userId: t.id } })).toBe(0);
    expect(await loadActor(t.id)).toBeNull();
    expect(await prisma.auditLog.count({ where: { action: "user.disable", targetRef: t.id } })).toBe(1);
  });
  it("ไม่ใช่ super admin ได้ FORBIDDEN แม้มี grant user:manage ใน DB", async () => {
    const u = await user();
    await give(u.id, "admin");
    await prisma.rolePermission.create({ data: { roleCode: "admin", permission: "user:manage" } });
    const t = await user();
    expect(await deactivateUser(await actorOf(u.id), { userId: t.id, reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
  });
  it("ปิดตัวเองไม่ได้", async () => {
    const s = await user();
    await give(s.id, "super_admin");
    expect(await deactivateUser(await actorOf(s.id), { userId: s.id, reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
  });

});

describe("seed", () => {
  it("รันซ้ำได้ผลเท่าเดิมและไม่ทับ grant ที่แก้แล้ว", async () => {
    await prisma.rolePermission.deleteMany({ where: { roleCode: "viewer" } });
    const before = [await prisma.role.count(), await prisma.rolePermission.count()];
    await seedRbac();
    await seedRbac();
    expect([await prisma.role.count(), await prisma.rolePermission.count()]).toEqual(before);
  });
  it("มอบ super admin ให้อีเมลจาก env แบบไม่ซ้ำ", async () => {
    const u = await user("first@example.com");
    await seedRbac("first@example.com");
    await seedRbac("first@example.com");
    expect(await prisma.userRole.count({ where: { userId: u.id, roleCode: "super_admin" } })).toBe(1);
    expect(await prisma.auditLog.count({ where: { action: "user_role.create", createdById: u.id } })).toBe(1);
  });
  it("มอบครั้งเดียวตอนยังไม่มี super admin: ถอนแล้วรัน seed ซ้ำไม่คืนสิทธิ์", async () => {
    const first = await user("first@example.com");
    await seedRbac("first@example.com");
    const s2 = await user();
    await give(s2.id, "super_admin");
    const row = await prisma.userRole.findFirstOrThrow({ where: { userId: first.id, roleCode: "super_admin" } });
    expect(await db.revokeRole(s2.id, row.id, "r")).toMatchObject({ ok: true });
    await seedRbac("first@example.com");
    expect(await prisma.userRole.count({ where: { userId: first.id, roleCode: "super_admin" } })).toBe(0);
  });
});

// ด่านสุดท้ายใน db-function: use-case กันการแก้ตัวเองไว้แล้ว จึงทดสอบตรงที่ transaction
describe("super admin คนสุดท้าย (db-function)", () => {
  it("ถอน role super admin ของคนสุดท้ายที่ใช้งานได้ไม่ได้", async () => {
    const s1 = await user();
    const s2 = await user();
    const ur1 = await give(s1.id, "super_admin");
    await give(s2.id, "super_admin");
    await prisma.user.update({ where: { id: s2.id }, data: { status: "disabled" } });
    expect(await db.revokeRole(s2.id, ur1.id, "r")).toMatchObject({ ok: false, code: "INVARIANT" });
    expect(await prisma.userRole.count({ where: { id: ur1.id } })).toBe(1);
    expect(await prisma.auditLog.count()).toBe(0);
  });
  it("ปิด super admin คนสุดท้ายที่ใช้งานได้ไม่ได้", async () => {
    const s1 = await user();
    await give(s1.id, "super_admin");
    const other = await user();
    expect(await db.disableUser(other.id, s1.id, "r")).toMatchObject({ ok: false, code: "INVARIANT" });
    expect((await prisma.user.findUniqueOrThrow({ where: { id: s1.id } })).status).toBe("active");
  });
  it("มี super admin อีกคนที่ใช้งานได้ ปิดได้", async () => {
    const s1 = await user();
    const s2 = await user();
    await give(s1.id, "super_admin");
    await give(s2.id, "super_admin");
    expect(await db.disableUser(s2.id, s1.id, "r")).toMatchObject({ ok: true });
  });
});

describe("audit อยู่ใน transaction เดียวกับการเปลี่ยน", () => {
  // actor ที่ไม่มีอยู่ทำให้ insert audit ชน FK created_by_id: throw (data.md) และการเปลี่ยนก่อนหน้าต้องถอยกลับ
  const ghost = crypto.randomUUID();
  it("setRoleGrants", async () => {
    const before = await prisma.rolePermission.findMany({ where: { roleCode: "viewer" }, select: { permission: true } });
    await expect(db.setRoleGrants(ghost, [{ roleCode: "viewer", permissions: ["project:read", "project:write"] }], "r")).rejects.toThrow();
    expect(await prisma.rolePermission.findMany({ where: { roleCode: "viewer" }, select: { permission: true } })).toEqual(before);
  });
  it("assignRole", async () => {
    const u = await user();
    await expect(db.assignRole(ghost, { userId: u.id, roleCode: "viewer", scope: "unit-a" }, "r")).rejects.toThrow();
    expect(await prisma.userRole.count({ where: { userId: u.id } })).toBe(0);
  });
  it("revokeRole", async () => {
    const u = await user();
    const ur = await give(u.id, "viewer");
    await expect(db.revokeRole(ghost, ur.id, "r")).rejects.toThrow();
    expect(await prisma.userRole.count({ where: { id: ur.id } })).toBe(1);
  });
  it("setRoleGrants หลาย role: ตัวไหนก็ไม่เปลี่ยน", async () => {
    const before = await prisma.rolePermission.findMany({ where: { roleCode: { in: ["viewer", "admin"] } }, select: { roleCode: true, permission: true }, orderBy: [{ roleCode: "asc" }, { permission: "asc" }] });
    await expect(
      db.setRoleGrants(ghost, [{ roleCode: "viewer", permissions: ["project:write"] }, { roleCode: "admin", permissions: ["project:read"] }], "r"),
    ).rejects.toThrow();
    expect(await prisma.rolePermission.findMany({ where: { roleCode: { in: ["viewer", "admin"] } }, select: { roleCode: true, permission: true }, orderBy: [{ roleCode: "asc" }, { permission: "asc" }] })).toEqual(before);
  });
  it("setRoleGrants: role ที่ไม่มีอยู่ในชุด ได้ NOT_FOUND และไม่บันทึก role ก่อนหน้า", async () => {
    const s = await user();
    const before = await prisma.rolePermission.findMany({ where: { roleCode: "viewer" }, select: { permission: true } });
    expect(await db.setRoleGrants(s.id, [{ roleCode: "viewer", permissions: ["project:write"] }, { roleCode: "no_such_role", permissions: [] }], "r")).toMatchObject({ ok: false, code: "NOT_FOUND" });
    expect(await prisma.rolePermission.findMany({ where: { roleCode: "viewer" }, select: { permission: true } })).toEqual(before);
    expect(await prisma.auditLog.count({ where: { action: "role.grants.set" } })).toBe(0);
  });
  it("createRole", async () => {
    await expect(db.createRole(ghost, { code: "ghost_role", nameTh: "ผี" }, "r")).rejects.toThrow();
    expect(await prisma.role.count({ where: { code: "ghost_role" } })).toBe(0);
  });
  it("updateRole", async () => {
    await expect(db.updateRole(ghost, "viewer", { nameTh: "เปลี่ยน", isActive: false }, "r")).rejects.toThrow();
    expect(await prisma.role.findUniqueOrThrow({ where: { code: "viewer" } })).toMatchObject({ isActive: true });
    expect((await prisma.role.findUniqueOrThrow({ where: { code: "viewer" } })).nameTh).not.toBe("เปลี่ยน");
  });
  it("enableUser", async () => {
    const u = await user();
    await prisma.user.update({ where: { id: u.id }, data: { status: "disabled" } });
    await expect(db.enableUser(ghost, u.id, "r")).rejects.toThrow();
    expect((await prisma.user.findUniqueOrThrow({ where: { id: u.id } })).status).toBe("disabled");
  });
  it("disableUser", async () => {
    const u = await user();
    await prisma.session.create({ data: { id: crypto.randomUUID(), token: crypto.randomUUID(), userId: u.id, expiresAt: new Date(Date.now() + 60_000) } });
    await expect(db.disableUser(ghost, u.id, "r")).rejects.toThrow();
    expect((await prisma.user.findUniqueOrThrow({ where: { id: u.id } })).status).toBe("active");
    expect(await prisma.session.count({ where: { userId: u.id } })).toBe(1);
  });
});

describe("validation", () => {
  it("ค่าที่ยาวเกินได้ VALIDATION ก่อนตรวจสิทธิ์", async () => {
    const s = await user();
    await give(s.id, "super_admin");
    const a = await actorOf(s.id);
    expect(await assignRole(a, { userId: s.id, roleCode: "x".repeat(101), scope: "all", reason: "r" })).toMatchObject({ code: "VALIDATION" });
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "viewer", permissions: ["p".repeat(101)] }], reason: "r", acknowledgeSensitive: true })).toMatchObject({ code: "VALIDATION" });
  });
});

describe("assignRole db-function", () => {
  it("user ที่ไม่มีอยู่ได้ NOT_FOUND", async () => {
    const s = await user();
    expect(await db.assignRole(s.id, { userId: crypto.randomUUID(), roleCode: "viewer", scope: "unit-a" }, "r")).toMatchObject({ ok: false, code: "NOT_FOUND" });
  });
});

describe("revokeRole สำเร็จ", () => {
  it("unit_manager ถอน viewer ของคนอื่นใน scope ได้พร้อม audit", async () => {
    const m = await user();
    await give(m.id, "unit_manager", "unit-a");
    const t = await user();
    const ur = await give(t.id, "viewer", "unit-a");
    expect(await revokeRole(await actorOf(m.id), { userRoleId: ur.id, reason: "ย้ายหน่วยงาน" })).toMatchObject({ ok: true });
    expect(await prisma.userRole.count({ where: { id: ur.id } })).toBe(0);
    expect(await prisma.auditLog.findMany({ where: { action: "user_role.delete", targetRef: ur.id }, select: { reason: true } })).toEqual([{ reason: "ย้ายหน่วยงาน" }]);
  });
  it("super admin ถอน super_admin ของอีกคนได้เมื่อยังเหลือ super admin", async () => {
    const s = await user();
    await give(s.id, "super_admin");
    const t = await user();
    const ur = await give(t.id, "super_admin");
    expect(await revokeRole(await actorOf(s.id), { userRoleId: ur.id, reason: "r" })).toMatchObject({ ok: true });
    expect(await prisma.userRole.count({ where: { id: ur.id } })).toBe(0);
    expect(await prisma.auditLog.count({ where: { action: "user_role.delete", targetRef: ur.id } })).toBe(1);
  });
});

describe("log ของ FORBIDDEN และ NOT_FOUND", () => {
  it("ลง JSON หนึ่งบรรทัดต่อครั้ง ไม่มีอีเมล", async () => {
    const lines: string[] = [];
    const spy = vi.spyOn(process.stderr, "write").mockImplementation((chunk) => (lines.push(String(chunk)), true));
    try {
      const m = await user("manager@example.com");
      await give(m.id, "unit_manager", "unit-a");
      const t = await user("target@example.com");
      const other = await give(t.id, "viewer", "unit-b");
      const a = await actorOf(m.id);
      expect(await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "unit-b", reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
      expect(await revokeRole(a, { userRoleId: other.id, reason: "r" })).toMatchObject({ code: "NOT_FOUND" });
    } finally {
      spy.mockRestore();
    }
    const logs = lines.filter((l) => l.includes("access_denied"));
    expect(logs).toHaveLength(2);
    for (const l of logs) {
      expect(l.endsWith("\n")).toBe(true);
      expect(Object.keys(JSON.parse(l)).sort()).toEqual(["actorId", "at", "event", "permission", "resource", "result"]);
      expect(l).not.toMatch(/@example\.com/);
    }
    expect(logs.map((l) => JSON.parse(l).result)).toEqual(["FORBIDDEN", "NOT_FOUND"]);
  });
});

describe("role key ไม่เปลี่ยน", () => {
  it("DB ปฏิเสธการแก้ role.code ที่มี grant หรือคนถืออยู่", async () => {
    const u = await user();
    await give(u.id, "viewer");
    await expect(prisma.role.update({ where: { code: "viewer" }, data: { code: "viewer2" } })).rejects.toThrow();
    await expect(prisma.role.update({ where: { code: "admin" }, data: { code: "admin2" } })).rejects.toThrow();
    expect(await prisma.role.count({ where: { code: { in: ["viewer2", "admin2"] } } })).toBe(0);
  });
});

describe("audit_log เพิ่มได้อย่างเดียว", () => {
  it("DB ปฏิเสธ UPDATE และ DELETE", async () => {
    const u = await user("first@example.com");
    await seedRbac("first@example.com");
    await expect(prisma.auditLog.updateMany({ data: { action: "x" } })).rejects.toThrow();
    await expect(prisma.auditLog.deleteMany({})).rejects.toThrow();
    expect(await prisma.auditLog.count({ where: { createdById: u.id } })).toBe(1);
  });
});
