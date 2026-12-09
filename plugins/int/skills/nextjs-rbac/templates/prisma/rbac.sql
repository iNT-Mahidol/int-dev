-- วางท้าย migration.sql ที่ prisma migrate dev --create-only สร้างจาก identity.prisma (Prisma ไม่สร้าง CHECK และ COMMENT ให้)
ALTER TABLE "user_role" ADD CONSTRAINT "user_role_scope_not_blank" CHECK (btrim("scope") <> '');
ALTER TABLE "role_permission" ADD CONSTRAINT "role_permission_permission_format" CHECK ("permission" ~ '^[a-z][a-z0-9-]*:[a-z][a-z0-9-]*$');

COMMENT ON TABLE "role" IS 'role (lookup) เพิ่มได้โดยไม่ deploy code super_admin สงวนในโค้ด';
COMMENT ON COLUMN "role"."is_active" IS 'role ที่ปิดแล้วไม่ให้สิทธิ์ใดๆ';
COMMENT ON TABLE "role_permission" IS 'grant: role ได้ permission ใด รหัสมาจาก PERMISSIONS ในโค้ด';
COMMENT ON TABLE "user_role" IS 'assignment: user มี role ใน scope ใด';
COMMENT ON COLUMN "user_role"."scope" IS 'หน่วยงานที่ role มีผล all = ทั้งองค์กร';
COMMENT ON TABLE "audit_log" IS 'การเปลี่ยนสิทธิ์ เพิ่มแถวอย่างเดียว';
COMMENT ON COLUMN "user"."status" IS 'active หรือ disabled ทุก request ตรวจ';

-- audit_log เพิ่มได้อย่างเดียว (authz.md, OWASP A09): DB ปฏิเสธ UPDATE และ DELETE ทุกแถว
CREATE FUNCTION audit_log_append_only() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'audit_log เพิ่มได้อย่างเดียว';
END;
$$;
CREATE TRIGGER audit_log_append_only BEFORE UPDATE OR DELETE ON audit_log
  FOR EACH ROW EXECUTE FUNCTION audit_log_append_only();
