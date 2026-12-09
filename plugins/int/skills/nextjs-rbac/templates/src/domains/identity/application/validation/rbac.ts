import { z } from "zod";

// รูปแบบเท่านั้น กฎสิทธิ์อยู่ใน domain/policies (actions.md) ความยาวจำกัดที่ trust boundary
const TOO_LONG = "ยาวเกิน 100 ตัวอักษร";
const code = (msg: string) => z.string().trim().min(1, msg).max(100, TOO_LONG);
// เหตุผลบันทึกใน audit_log ทุกการเปลี่ยน
const reason = z.string().trim().min(1, "กรอกเหตุผล").max(500, "ยาวเกิน 500 ตัวอักษร");

export const updateRoleGrantsSchema = z.object({
  changes: z
    .array(z.object({ roleCode: code("เลือกบทบาท"), permissions: z.array(z.string().max(100, TOO_LONG)).max(200) }))
    .min(1, "ไม่มีการเปลี่ยนแปลง")
    .max(50),
  reason,
  // ผู้ใช้ยืนยันคำเตือนก่อนให้สิทธิ์อ่อนไหวแล้ว (authz.md)
  acknowledgeSensitive: z.boolean().default(false),
});
export const createRoleSchema = z.object({
  code: z.string().trim().regex(/^[a-z][a-z0-9_]{1,49}$/, "ใช้ a-z, 0-9 และ _ ขึ้นต้นด้วยตัวอักษร 2–50 ตัว"),
  nameTh: z.string().trim().min(1, "กรอกชื่อบทบาท").max(100, TOO_LONG),
  reason,
});
export const updateRoleSchema = z
  .object({
    roleCode: code("เลือกบทบาท"),
    nameTh: z.string().trim().min(1, "กรอกชื่อบทบาท").max(100, TOO_LONG).optional(),
    isActive: z.boolean().optional(),
    reason,
  })
  .refine((v) => v.nameTh !== undefined || v.isActive !== undefined, { message: "ไม่มีการเปลี่ยนแปลง" });
export const assignRoleSchema = z.object({
  userId: code("เลือกผู้ใช้"),
  roleCode: code("เลือกบทบาท"),
  scope: code("เลือกขอบเขต"),
  reason,
});
export const revokeRoleSchema = z.object({ userRoleId: z.uuid("รหัสไม่ถูกต้อง"), reason });
export const setUserStatusSchema = z.object({ userId: code("เลือกผู้ใช้"), reason });

// searchParams: ค่าไม่ถูกต้องใช้ค่าเริ่มต้น (app-router.md) คำค้นชื่อ/อีเมลไม่อยู่ใน URL จึงแยกเป็น q
const page = z.coerce.number().int().min(1).max(10_000).catch(1);
const optionalCode = z.string().trim().min(1).max(100).optional().catch(undefined);
export const listUsersSchema = z.object({
  roleCode: optionalCode,
  unitCode: optionalCode,
  status: z.enum(["active", "disabled"]).optional().catch(undefined),
  q: z.string().trim().max(100).optional().catch(undefined),
  page,
});
const day = z.iso.date().optional().catch(undefined);
export const listAuditSchema = z.object({ from: day, to: day, actorId: optionalCode, target: optionalCode, page });
