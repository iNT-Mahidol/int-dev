-- วางท้าย migration.sql ที่ prisma migrate dev --create-only สร้างจาก identity.prisma (Prisma ไม่สร้าง CHECK และ COMMENT ให้)
ALTER TABLE "role" ADD CONSTRAINT "role_code_format" CHECK ("code" ~ '^[a-z][a-z0-9_]*$');
ALTER TABLE "unit" ADD CONSTRAINT "unit_code_format" CHECK ("code" ~ '^[a-z0-9][a-z0-9_-]*$');
ALTER TABLE "audit_log" ADD CONSTRAINT "audit_log_reason_not_blank" CHECK (btrim("reason") <> '' AND char_length("reason") <= 500);
ALTER TABLE "audit_log" ADD CONSTRAINT "audit_log_target_type" CHECK ("target_type" IN ('user', 'user_role', 'role'));
ALTER TABLE "role_permission" ADD CONSTRAINT "role_permission_permission_format" CHECK ("permission" ~ '^[a-z][a-z0-9-]*:[a-z][a-z0-9-]*$');

COMMENT ON TABLE "role" IS 'role (lookup) เพิ่มได้โดยไม่ deploy code super_admin สงวนในโค้ด';
COMMENT ON COLUMN "role"."is_active" IS 'role ที่ปิดแล้วไม่ให้สิทธิ์ใดๆ';
COMMENT ON TABLE "role_permission" IS 'grant: role ได้ permission ใด รหัสมาจาก PERMISSIONS ในโค้ด';
COMMENT ON TABLE "unit" IS 'หน่วยงาน (lookup) ที่เป็น scope ของ assignment แถว all = ทั้งองค์กร';
COMMENT ON TABLE "user_role" IS 'assignment: user มี role ในหน่วยงานใด';
COMMENT ON COLUMN "user_role"."unit_code" IS 'หน่วยงานที่ role มีผล (scope) all = ทั้งองค์กร';
COMMENT ON TABLE "audit_log" IS 'การเปลี่ยนสิทธิ์ เพิ่มแถวอย่างเดียว';
COMMENT ON COLUMN "audit_log"."target_ref" IS 'id หรือ code ของเป้าหมาย ความหมายตาม target_type (user, user_role, role)';
COMMENT ON COLUMN "audit_log"."before" IS 'ค่าก่อนเปลี่ยน (id, code, permission เท่านั้น) null เมื่อสร้างใหม่';
COMMENT ON COLUMN "audit_log"."after" IS 'ค่าหลังเปลี่ยน (id, code, permission เท่านั้น) null เมื่อลบ';
COMMENT ON COLUMN "audit_log"."subject_user_id" IS 'user ที่ได้รับผล (target_type user หรือ user_role) ใช้กรองประวัติ null เมื่อเป้าหมายเป็น role';
COMMENT ON COLUMN "audit_log"."reason" IS 'เหตุผลที่ผู้ทำกรอก ข้อความอิสระ ห้ามลง log';
COMMENT ON COLUMN "user"."status" IS 'active หรือ disabled ทุก request ตรวจ';

-- audit_log เพิ่มได้อย่างเดียว (authz.md, OWASP A09): DB ปฏิเสธ UPDATE และ DELETE ทุกแถว
CREATE FUNCTION audit_log_append_only() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'audit_log เพิ่มได้อย่างเดียว';
END;
$$;
CREATE TRIGGER audit_log_append_only BEFORE UPDATE OR DELETE ON audit_log
  FOR EACH ROW EXECUTE FUNCTION audit_log_append_only();
