import { afterAll, beforeEach, describe, expect, it, vi } from "vitest";
import type { Actor } from "@/domains/identity/domain/types";
import { loadActor } from "@/domains/identity/infrastructure/db-functions/actor";
import { prisma } from "@/shared/db/prisma";
import { seedRbac } from "../../../../../prisma/seed";
import { getAssignOptions, getRolesMatrix, getUserDetail, listAudit, listUsers, userListPermissions } from "./admin-queries";
import { assignRole, createRole, deactivateUser, reactivateUser, updateRole, updateRoleGrants } from "./rbac";

// test ของ use-case ที่หน้าตั้งค่าสิทธิ์ใช้ ทุกตัวมีกรณีมีสิทธิ์และไม่มีสิทธิ์ (authz.md)
let n = 0;
async function user(name = `ผู้ใช้ ${++n}`) {
  return prisma.user.create({ data: { id: crypto.randomUUID(), email: `u${n}-${crypto.randomUUID()}@example.com`, name } });
}
async function give(userId: string, roleCode: string, unitCode = "all") {
  return prisma.userRole.create({ data: { userId, roleCode, unitCode } });
}
async function actorOf(userId: string): Promise<Actor> {
  const a = await loadActor(userId);
  if (!a) throw new Error("no actor");
  return a;
}
async function superAdmin() {
  const s = await user("ผู้ดูแลสูงสุด");
  await give(s.id, "super_admin");
  return { s, a: await actorOf(s.id) };
}
const grantsOf = async (roleCode: string) =>
  (await prisma.rolePermission.findMany({ where: { roleCode }, select: { permission: true } })).map((p) => p.permission).sort();

beforeEach(async () => {
  await prisma.$executeRaw`TRUNCATE TABLE audit_log, user_role, role_permission, role, unit, "user", session, account, verification CASCADE`;
  await seedRbac();
  await prisma.unit.createMany({ data: [{ code: "unit-a", nameTh: "หน่วย ก" }, { code: "unit-b", nameTh: "หน่วย ข" }, { code: "unit-old", nameTh: "หน่วยเก่า", isActive: false }] });
  await prisma.role.create({ data: { code: "unit_manager", nameTh: "ผู้จัดการหน่วย" } });
  await prisma.rolePermission.createMany({ data: ["project:read", "user:read", "role:assign"].map((permission) => ({ roleCode: "unit_manager", permission })) });
  await prisma.role.create({ data: { code: "role_admin", nameTh: "ผู้ดูแลบทบาท" } });
  await prisma.rolePermission.createMany({ data: ["role:manage", "project:read", "project:write"].map((permission) => ({ roleCode: "role_admin", permission })) });
});
afterAll(() => prisma.$disconnect());

describe("updateRoleGrants หลายบทบาท", () => {
  it("บันทึกทุกบทบาทใน transaction เดียว ลง audit พร้อมเหตุผล", async () => {
    const { a } = await superAdmin();
    const r = await updateRoleGrants(a, { changes: [{ roleCode: "viewer", permissions: ["project:read", "project:write"] }, { roleCode: "admin", permissions: ["project:read"] }], reason: "ปรับสิทธิ์" });
    expect(r).toMatchObject({ ok: true });
    expect(await grantsOf("viewer")).toEqual(["project:read", "project:write"]);
    expect(await prisma.auditLog.count({ where: { action: "role.grants.set", reason: "ปรับสิทธิ์" } })).toBe(2);
  });
  it("บทบาทหนึ่งไม่ผ่าน ไม่บันทึกบทบาทใดเลย", async () => {
    const m = await user();
    await give(m.id, "role_admin");
    const r = await updateRoleGrants(await actorOf(m.id), { changes: [{ roleCode: "viewer", permissions: ["project:read", "project:write"] }, { roleCode: "admin", permissions: ["audit:read"] }], reason: "r" });
    expect(r).toMatchObject({ code: "FORBIDDEN" });
    expect(await grantsOf("viewer")).toEqual(["project:read"]);
    expect(await prisma.auditLog.count({ where: { action: "role.grants.set" } })).toBe(0);
  });
  it("เพิ่มสิทธิ์อ่อนไหวต้องยืนยันคำเตือน เอาออกไม่ต้อง", async () => {
    const { a } = await superAdmin();
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "viewer", permissions: ["project:read", "audit:read"] }], reason: "r" })).toMatchObject({ code: "VALIDATION" });
    expect(await grantsOf("viewer")).toEqual(["project:read"]);
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "viewer", permissions: ["project:read", "audit:read"] }], reason: "r", acknowledgeSensitive: true })).toMatchObject({ ok: true });
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "admin", permissions: ["project:read"] }], reason: "r" })).toMatchObject({ ok: true });
  });
  it("ไม่มีเหตุผลได้ VALIDATION", async () => {
    const { a } = await superAdmin();
    expect(await updateRoleGrants(a, { changes: [{ roleCode: "viewer", permissions: [] }], reason: " " })).toMatchObject({ code: "VALIDATION" });
  });
});

describe("createRole / updateRole", () => {
  it("สร้างบทบาทใหม่ได้โดยไม่แก้โค้ด และลง audit", async () => {
    const m = await user();
    await give(m.id, "role_admin");
    const a = await actorOf(m.id);
    expect(await createRole(a, { code: "approver", nameTh: "ผู้อนุมัติ", reason: "เพิ่มขั้นอนุมัติ" })).toMatchObject({ ok: true });
    expect(await createRole(a, { code: "approver", nameTh: "ซ้ำ", reason: "r" })).toMatchObject({ code: "CONFLICT" });
    expect(await createRole(a, { code: "Approver X", nameTh: "ผิดรูปแบบ", reason: "r" })).toMatchObject({ code: "VALIDATION" });
    expect(await prisma.auditLog.count({ where: { action: "role.create", targetRef: "approver" } })).toBe(1);
  });
  it("ไม่มี role:manage สร้างไม่ได้", async () => {
    const u = await user();
    await give(u.id, "admin");
    expect(await createRole(await actorOf(u.id), { code: "approver", nameTh: "ผู้อนุมัติ", reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
  });
  it("แก้ชื่อและปิดบทบาทได้ key ไม่เปลี่ยน บทบาทที่ปิดไม่ให้สิทธิ์", async () => {
    const m = await user();
    await give(m.id, "role_admin");
    const t = await user();
    await give(t.id, "viewer");
    const a = await actorOf(m.id);
    expect(await updateRole(a, { roleCode: "viewer", nameTh: "ผู้อ่าน", reason: "เปลี่ยนชื่อ" })).toMatchObject({ ok: true });
    expect(await updateRole(a, { roleCode: "viewer", isActive: false, reason: "เลิกใช้" })).toMatchObject({ ok: true });
    expect(await prisma.role.findUniqueOrThrow({ where: { code: "viewer" } })).toMatchObject({ nameTh: "ผู้อ่าน", isActive: false });
    expect((await actorOf(t.id)).grants).toEqual([]);
    expect(await prisma.auditLog.count({ where: { action: "role.update", targetRef: "viewer" } })).toBe(2);
  });
  it("บทบาท super_admin และบทบาทของตัวเองแก้ไม่ได้", async () => {
    const m = await user();
    await give(m.id, "role_admin");
    const a = await actorOf(m.id);
    expect(await updateRole(a, { roleCode: "super_admin", isActive: false, reason: "r" })).toMatchObject({ code: "INVARIANT" });
    expect(await updateRole(a, { roleCode: "role_admin", nameTh: "x", reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
  });
});

describe("assignRole กับหน่วยงาน", () => {
  it("เก็บเหตุผลใน audit หน่วยงานที่ไม่มีได้ NOT_FOUND ที่ปิดได้ INVARIANT", async () => {
    const { a } = await superAdmin();
    const t = await user();
    expect(await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "unit-a", reason: "ย้ายมาหน่วย ก" })).toMatchObject({ ok: true });
    expect(await prisma.auditLog.findFirstOrThrow({ where: { action: "user_role.create" } })).toMatchObject({ reason: "ย้ายมาหน่วย ก" });
    expect(await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "unit-x", reason: "r" })).toMatchObject({ code: "NOT_FOUND" });
    expect(await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "unit-old", reason: "r" })).toMatchObject({ code: "INVARIANT" });
  });
});

describe("deactivateUser / reactivateUser", () => {
  it("เปิดใช้บัญชีที่ปิดอยู่ได้ ทำซ้ำได้ CONFLICT", async () => {
    const { a } = await superAdmin();
    const t = await user();
    expect(await deactivateUser(a, { userId: t.id, reason: "ลาออก" })).toMatchObject({ ok: true });
    expect(await deactivateUser(a, { userId: t.id, reason: "r" })).toMatchObject({ code: "CONFLICT" });
    expect(await reactivateUser(a, { userId: t.id, reason: "กลับมาทำงาน" })).toMatchObject({ ok: true });
    expect(await reactivateUser(a, { userId: t.id, reason: "r" })).toMatchObject({ code: "CONFLICT" });
    expect((await prisma.user.findUniqueOrThrow({ where: { id: t.id } })).status).toBe("active");
    expect(await prisma.auditLog.count({ where: { action: "user.enable", targetRef: t.id, reason: "กลับมาทำงาน" } })).toBe(1);
  });
  it("ไม่ใช่ super admin หรือทำกับตัวเองไม่ได้", async () => {
    const { s, a } = await superAdmin();
    const m = await user();
    await give(m.id, "admin");
    const t = await user();
    await prisma.user.update({ where: { id: t.id }, data: { status: "disabled" } });
    expect(await reactivateUser(await actorOf(m.id), { userId: t.id, reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
    expect(await reactivateUser(a, { userId: s.id, reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
  });
});

describe("listUsers / getUserDetail", () => {
  it("ผู้ดูระดับหน่วยงานเห็นผู้ใช้ในหน่วยงานตัวเองและผู้ที่ยังไม่มีบทบาท เห็นบทบาทเฉพาะในหน่วยงานตัวเอง", async () => {
    const m = await user("ผู้จัดการ");
    await give(m.id, "unit_manager", "unit-a");
    const inA = await user("ในหน่วย ก");
    await give(inA.id, "viewer", "unit-a");
    await give(inA.id, "viewer", "unit-b");
    const inB = await user("ในหน่วย ข");
    await give(inB.id, "viewer", "unit-b");
    const fresh = await user("ยังไม่มีบทบาท");
    const r = await listUsers(await actorOf(m.id), { page: "1" });
    if (!r.ok) throw new Error(r.code);
    const ids = r.value.rows.map((u) => u.id);
    expect(ids).toEqual(expect.arrayContaining([m.id, inA.id, fresh.id]));
    expect(ids).not.toContain(inB.id);
    expect(r.value.rows.find((u) => u.id === inA.id)?.userRoles.map((x) => x.unitCode)).toEqual(["unit-a"]);
    const detail = await getUserDetail(await actorOf(m.id), inB.id);
    expect(detail).toMatchObject({ ok: false, code: "NOT_FOUND" });
  });
  it("กรองสถานะและคำค้น ค่า page ผิดใช้หน้าแรก ไม่มี user:read ได้ FORBIDDEN", async () => {
    const { a } = await superAdmin();
    const t = await user("สมหญิง ทดสอบ");
    await prisma.user.update({ where: { id: t.id }, data: { status: "disabled" } });
    const r = await listUsers(a, { status: "disabled", q: "สมหญิง", page: "abc" });
    expect(r).toMatchObject({ ok: true, value: { total: 1, rows: [{ id: t.id }] } });
    const v = await user();
    await give(v.id, "viewer");
    expect(await listUsers(await actorOf(v.id), {})).toMatchObject({ code: "FORBIDDEN" });
  });
  it("รายละเอียด: เหตุผลของการมอบ, session ที่เปิดอยู่, ตัวเอง และ super admin คนสุดท้าย", async () => {
    const { s, a } = await superAdmin();
    const t = await user();
    await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "unit-a", reason: "เริ่มงาน" });
    await prisma.session.create({ data: { id: crypto.randomUUID(), token: crypto.randomUUID(), userId: t.id, expiresAt: new Date(Date.now() + 60_000) } });
    const r = await getUserDetail(a, t.id);
    expect(r).toMatchObject({ ok: true, value: { self: false, canAssign: true, canSetStatus: true, lastSuperAdmin: false, user: { openSessions: 1, assignments: [{ roleCode: "viewer", reason: "เริ่มงาน" }] } } });
    if (r.ok) expect(r.value.history?.rows[0]).toMatchObject({ action: "user_role.create" });
    // หน้าของตัวเองทำอะไรไม่ได้ จึงไม่ต้องบอกว่าเป็นคนสุดท้าย คนอื่นที่ปิดใช้ได้จึงเห็น
    expect(await getUserDetail(a, s.id)).toMatchObject({ ok: true, value: { self: true, canAssign: false, canSetStatus: false, revocable: [], lastSuperAdmin: false } });
    const s2 = await user();
    await give(s2.id, "super_admin");
    expect(await getUserDetail(await actorOf(s2.id), s.id)).toMatchObject({ ok: true, value: { lastSuperAdmin: false } });
  });
});

describe("userListPermissions", () => {
  it("ผู้จัดการหน่วยมอบบทบาทได้แต่ปิดบัญชีไม่ได้ super admin ได้ทั้งสอง ผู้ดูอย่างเดียวไม่ได้เลย", async () => {
    const m = await user();
    await give(m.id, "unit_manager", "unit-a");
    expect(userListPermissions(await actorOf(m.id))).toEqual({ canAssign: true, canSetStatus: false });
    const { a } = await superAdmin();
    expect(userListPermissions(a)).toEqual({ canAssign: true, canSetStatus: true });
    const v = await user();
    await give(v.id, "viewer");
    expect(userListPermissions(await actorOf(v.id))).toEqual({ canAssign: false, canSetStatus: false });
  });
});

describe("getAssignOptions", () => {
  it("ผู้จัดการหน่วยเห็นเฉพาะหน่วยงานของตัวเอง บทบาทเกินสิทธิ์บอก permission ที่ขาด ไม่เห็น super_admin", async () => {
    const m = await user();
    await give(m.id, "unit_manager", "unit-a");
    const r = await getAssignOptions(await actorOf(m.id));
    if (!r.ok) throw new Error(r.code);
    expect(r.value.units.map((u) => u.code)).toEqual(["unit-a"]);
    expect(r.value.roles.find((x) => x.code === "viewer")?.missing).toEqual({ "unit-a": null });
    expect(r.value.roles.find((x) => x.code === "admin")?.missing["unit-a"]).toBe("project:write");
    expect(r.value.roles.some((x) => x.code === "super_admin")).toBe(false);
  });
  it("ไม่มี role:assign ได้ FORBIDDEN", async () => {
    const v = await user();
    await give(v.id, "viewer");
    expect(await getAssignOptions(await actorOf(v.id))).toMatchObject({ code: "FORBIDDEN" });
  });
});

describe("getRolesMatrix / listAudit", () => {
  it("matrix นับผู้ใช้ที่ใช้งานอยู่ต่อบทบาท ไม่มี role:manage ได้ FORBIDDEN", async () => {
    const { a } = await superAdmin();
    const t = await user();
    await give(t.id, "viewer", "unit-a");
    await give(t.id, "viewer", "unit-b");
    const r = await getRolesMatrix(a);
    if (!r.ok) throw new Error(r.code);
    expect(r.value.roles.find((x) => x.code === "viewer")?.activeUsers).toBe(1);
    expect(r.value.grants).toBe("all");
    const v = await user();
    await give(v.id, "admin");
    expect(await getRolesMatrix(await actorOf(v.id))).toMatchObject({ code: "FORBIDDEN" });
  });
  it("ประวัติกรองตามเป้าหมาย แสดงชื่อผู้ใช้ ไม่มี audit:read ได้ FORBIDDEN", async () => {
    const { a } = await superAdmin();
    const t = await user("เป้าหมาย");
    const o = await user("คนอื่น");
    await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "unit-a", reason: "r1" });
    await assignRole(a, { userId: o.id, roleCode: "viewer", scope: "unit-a", reason: "r2" });
    await deactivateUser(a, { userId: t.id, reason: "r3" });
    const r = await listAudit(a, { target: t.id });
    if (!r.ok) throw new Error(r.code);
    expect(r.value.rows.map((x) => x.reason)).toEqual(["r3", "r1"]);
    expect(r.value.userNames[t.id]).toBe("เป้าหมาย");
    expect(r.value.unitNames["unit-a"]).toBe("หน่วย ก");
    const v = await user();
    await give(v.id, "admin");
    expect(await listAudit(await actorOf(v.id), {})).toMatchObject({ code: "FORBIDDEN" });
  });
});

describe("input ที่ไม่ใช่ object", () => {
  it("listUsers และ listAudit ได้ VALIDATION ไม่ throw", async () => {
    const { a } = await superAdmin();
    for (const bad of [[], "x", 1]) {
      expect(await listUsers(a, bad)).toMatchObject({ ok: false, code: "VALIDATION" });
      expect(await listAudit(a, bad)).toMatchObject({ ok: false, code: "VALIDATION" });
    }
  });
});

describe("log ของ FORBIDDEN และ NOT_FOUND ในหน้าตั้งค่าสิทธิ์", () => {
  it("ทุก query ที่ถูกปฏิเสธลง access_denied หนึ่งบรรทัด ไม่มีอีเมล", async () => {
    const v = await user();
    await give(v.id, "viewer");
    const m = await user();
    await give(m.id, "unit_manager", "unit-a");
    const inB = await user();
    await give(inB.id, "viewer", "unit-b");
    const [va, ma] = [await actorOf(v.id), await actorOf(m.id)];
    const lines: string[] = [];
    const spy = vi.spyOn(process.stderr, "write").mockImplementation((chunk) => (lines.push(String(chunk)), true));
    try {
      expect(await listUsers(va, {})).toMatchObject({ code: "FORBIDDEN" });
      expect(await getAssignOptions(va)).toMatchObject({ code: "FORBIDDEN" });
      expect(await getRolesMatrix(va)).toMatchObject({ code: "FORBIDDEN" });
      expect(await listAudit(va, {})).toMatchObject({ code: "FORBIDDEN" });
      expect(await getUserDetail(ma, inB.id)).toMatchObject({ code: "NOT_FOUND" });
    } finally {
      spy.mockRestore();
    }
    const logs = lines.filter((l) => l.includes("access_denied")).map((l) => JSON.parse(l));
    expect(logs.map((l) => [l.permission, l.result])).toEqual([
      ["user:read", "FORBIDDEN"],
      ["role:assign", "FORBIDDEN"],
      ["role:manage", "FORBIDDEN"],
      ["audit:read", "FORBIDDEN"],
      ["user:read", "NOT_FOUND"],
    ]);
    expect(lines.join("")).not.toMatch(/@example\.com/);
  });
});

describe("log ของ mutation ที่ถูกปฏิเสธ", () => {
  it("createRole, updateRole, updateRoleGrants, reactivateUser ลง access_denied ไม่มีอีเมล", async () => {
    const v = await user();
    await give(v.id, "viewer");
    const m = await user();
    await give(m.id, "role_admin");
    const t = await user();
    const [va, ma] = [await actorOf(v.id), await actorOf(m.id)];
    const lines: string[] = [];
    const spy = vi.spyOn(process.stderr, "write").mockImplementation((chunk) => (lines.push(String(chunk)), true));
    try {
      expect(await createRole(va, { code: "approver", nameTh: "ผู้อนุมัติ", reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
      expect(await updateRole(va, { roleCode: "viewer", nameTh: "x", reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
      expect(await updateRole(ma, { roleCode: "role_admin", nameTh: "x", reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
      expect(await updateRoleGrants(va, { changes: [{ roleCode: "viewer", permissions: [] }], reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
      expect(await reactivateUser(va, { userId: t.id, reason: "r" })).toMatchObject({ code: "FORBIDDEN" });
    } finally {
      spy.mockRestore();
    }
    const logs = lines.filter((l) => l.includes("access_denied")).map((l) => JSON.parse(l));
    expect(logs.map((l) => [l.permission, l.resource])).toEqual([
      ["role:manage", "role:approver"],
      ["role:manage", "role:viewer"],
      ["role:manage", "role:role_admin"],
      ["role:manage", "role:viewer"],
      ["user:manage", `user:${t.id}`],
    ]);
    expect(lines.join("")).not.toMatch(/@example\.com/);
  });
});

describe("วงจรของ role", () => {
  it("เปิดบทบาทกลับแล้วผู้ถือได้สิทธิ์คืนพร้อม audit และลบบทบาทที่มีคนถือไม่ได้", async () => {
    const m = await user();
    await give(m.id, "role_admin");
    const t = await user();
    await give(t.id, "viewer");
    const a = await actorOf(m.id);
    expect(await updateRole(a, { roleCode: "viewer", isActive: false, reason: "พัก" })).toMatchObject({ ok: true });
    expect((await actorOf(t.id)).grants).toEqual([]);
    expect(await updateRole(a, { roleCode: "viewer", isActive: true, reason: "ใช้ต่อ" })).toMatchObject({ ok: true });
    expect((await actorOf(t.id)).grants.map((g) => g.permission)).toContain("project:read");
    expect(await prisma.auditLog.findMany({ where: { action: "role.update", targetRef: "viewer" }, select: { reason: true }, orderBy: { createdAt: "asc" } })).toEqual([{ reason: "พัก" }, { reason: "ใช้ต่อ" }]);
    await prisma.rolePermission.deleteMany({ where: { roleCode: "viewer" } });
    await expect(prisma.role.delete({ where: { code: "viewer" } })).rejects.toThrow();
    expect(await prisma.role.count({ where: { code: "viewer" } })).toBe(1);
  });
});

describe("listAudit กรองตามวันและผู้ทำ", () => {
  it("วันนับตามเวลาไทย และผู้ทำได้เฉพาะแถวของคนนั้น", async () => {
    const x = await user();
    const y = await user();
    const row = (createdById: string, createdAt: string, ref: string) => ({
      action: "role.update",
      targetType: "role",
      targetRef: ref,
      before: { isActive: true },
      after: { isActive: false },
      reason: "r",
      createdById,
      createdAt: new Date(createdAt),
    });
    await prisma.auditLog.createMany({
      data: [row(x.id, "2026-03-01T23:30:00+07:00", "late"), row(x.id, "2026-03-02T00:30:00+07:00", "early"), row(y.id, "2026-03-02T12:00:00+07:00", "noon")],
    });
    const { a } = await superAdmin();
    const day = await listAudit(a, { from: "2026-03-02", to: "2026-03-02" });
    expect(day.ok && day.value.rows.map((r) => r.targetRef).sort()).toEqual(["early", "noon"]);
    const byX = await listAudit(a, { actorId: x.id });
    expect(byX.ok && byX.value.rows.map((r) => r.targetRef).sort()).toEqual(["early", "late"]);
    const both = await listAudit(a, { from: "2026-03-01", to: "2026-03-01", actorId: x.id });
    expect(both.ok && both.value.rows.map((r) => r.targetRef)).toEqual(["late"]);
  });
});

describe("ข้อมูลที่ส่งให้หน้าจอ", () => {
  it("อีเมลปิดบังจาก server, เหตุผลของการมอบต้องมี audit:read, คนสุดท้ายไม่บอกผู้ที่ทำอะไรไม่ได้", async () => {
    const { s, a } = await superAdmin();
    const m = await user("ผู้จัดการ");
    await give(m.id, "unit_manager", "unit-a");
    const t = await user();
    await assignRole(a, { userId: t.id, roleCode: "viewer", scope: "unit-a", reason: "เริ่มงาน" });
    const list = await listUsers(a, {});
    expect(list.ok && list.value.rows.every((u) => /^.\*\*\*@/.test(u.email))).toBe(true);
    const asManager = await getUserDetail(await actorOf(m.id), t.id);
    expect(asManager).toMatchObject({ ok: true, value: { history: null, user: { assignments: [{ reason: null }] } } });
    expect(asManager.ok && asManager.value.user.email).toMatch(/^.\*\*\*@example\.com$/);
    const aboutAdmin = await getUserDetail(await actorOf(m.id), s.id);
    expect(aboutAdmin.ok ? aboutAdmin.value.lastSuperAdmin : "not found").not.toBe(true);
  });
});

describe("เปิดบทบาทกลับต้องถือทุกสิทธิ์ของบทบาท", () => {
  it("role_admin ที่ไม่มี audit:read เปิดบทบาทที่มี audit:read ไม่ได้ แต่เปิดบทบาทที่ตัวเองถือสิทธิ์ครบได้", async () => {
    const { a } = await superAdmin();
    await createRole(a, { code: "auditor", nameTh: "ผู้ตรวจ", reason: "r" });
    await updateRoleGrants(a, { changes: [{ roleCode: "auditor", permissions: ["audit:read"] }], reason: "r", acknowledgeSensitive: true });
    await updateRole(a, { roleCode: "auditor", isActive: false, reason: "พัก" });
    await updateRole(a, { roleCode: "viewer", isActive: false, reason: "พัก" });
    const m = await user();
    await give(m.id, "role_admin");
    const ma = await actorOf(m.id);
    expect(await updateRole(ma, { roleCode: "auditor", isActive: true, reason: "ใช้ต่อ" })).toMatchObject({ ok: false, code: "FORBIDDEN" });
    expect((await prisma.role.findUniqueOrThrow({ where: { code: "auditor" } })).isActive).toBe(false);
    expect(await updateRole(ma, { roleCode: "viewer", isActive: true, reason: "ใช้ต่อ" })).toMatchObject({ ok: true });
  });
});
