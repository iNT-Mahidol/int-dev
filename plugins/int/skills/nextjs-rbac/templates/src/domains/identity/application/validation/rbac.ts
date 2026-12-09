import { z } from "zod";

// รูปแบบเท่านั้น กฎสิทธิ์อยู่ใน domain/policies (actions.md)
export const updateRoleGrantsSchema = z.object({
  roleCode: z.string().min(1, "ระบุ role"),
  permissions: z.array(z.string()).max(200),
});
export const assignRoleSchema = z.object({
  userId: z.string().min(1, "ระบุผู้ใช้"),
  roleCode: z.string().min(1, "ระบุ role"),
  scope: z.string().trim().min(1, "ระบุหน่วยงาน"),
});
export const revokeRoleSchema = z.object({ userRoleId: z.uuid("รหัสไม่ถูกต้อง") });
export const deactivateUserSchema = z.object({ userId: z.string().min(1, "ระบุผู้ใช้") });
