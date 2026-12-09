import { z } from "zod";

// รูปแบบเท่านั้น กฎสิทธิ์อยู่ใน domain/policies (actions.md) ความยาวจำกัดที่ trust boundary
const code = (msg: string) => z.string().trim().min(1, msg).max(100, "ยาวเกิน 100 ตัวอักษร");
export const updateRoleGrantsSchema = z.object({
  roleCode: code("ระบุ role"),
  permissions: z.array(z.string().max(100, "ยาวเกิน 100 ตัวอักษร")).max(200),
});
export const assignRoleSchema = z.object({
  userId: code("ระบุผู้ใช้"),
  roleCode: code("ระบุ role"),
  scope: code("ระบุหน่วยงาน"),
});
export const revokeRoleSchema = z.object({ userRoleId: z.uuid("รหัสไม่ถูกต้อง") });
export const deactivateUserSchema = z.object({ userId: code("ระบุผู้ใช้") });
