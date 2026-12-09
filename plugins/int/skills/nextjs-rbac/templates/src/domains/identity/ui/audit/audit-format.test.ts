import { describe, expect, it } from "vitest";
import { changeLabel, targetLabel, type AuditRow } from "./audit-format";

const l = { userNames: { u1: "มานี" }, roleNames: { admin: "ผู้ดูแล" }, unitNames: { all: "ทั้งองค์กร" } };
const row = (r: Partial<AuditRow>): AuditRow => ({ id: "1", action: "", targetType: "user_role", targetRef: "ur1", before: null, after: null, reason: "x", createdAt: new Date(), createdBy: { name: "a" }, ...r });

describe("audit-format", () => {
  it("มอบบทบาท: ไม่มี → บทบาท · หน่วยงาน และเป้าหมายเป็นชื่อผู้ใช้", () => {
    const r = row({ action: "user_role.create", after: { userId: "u1", roleCode: "admin", scope: "all" } });
    expect(changeLabel(r, l)).toEqual({ from: "ไม่มี", to: "ผู้ดูแล · ทั้งองค์กร" });
    expect(targetLabel(r, l)).toBe("มานี");
  });
  it("แก้สิทธิ์ของบทบาท: แสดงเฉพาะที่เพิ่มและเอาออก", () => {
    const r = row({ action: "role.grants.set", targetType: "role", targetRef: "admin", before: { permissions: ["a", "b"] }, after: { permissions: ["b", "c"] } });
    expect(changeLabel(r, l)).toEqual({ from: "ไม่มี c, มี a", to: "มี c, ไม่มี a" });
    expect(targetLabel(r, l)).toBe("ผู้ดูแล (admin)");
  });
  it("ปิดใช้บัญชี: บอกจำนวน session ที่เพิกถอน", () => {
    const r = row({ action: "user.disable", targetType: "user", targetRef: "u1", before: { status: "active" }, after: { status: "disabled", revokedSessions: 2 } });
    expect(changeLabel(r, l)).toEqual({ from: "ใช้งาน", to: "ปิดใช้ · เพิกถอน session 2 รายการ" });
  });
  it("เพิกถอนบทบาท: บทบาท · หน่วยงาน → ไม่มี", () => {
    const r = row({ action: "user_role.delete", before: { userId: "u1", roleCode: "admin", scope: "all" } });
    expect(changeLabel(r, l)).toEqual({ from: "ผู้ดูแล · ทั้งองค์กร", to: "ไม่มี" });
  });
});
