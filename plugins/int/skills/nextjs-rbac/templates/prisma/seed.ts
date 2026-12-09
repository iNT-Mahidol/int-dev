import { pathToFileURL } from "node:url";
import { DEFAULT_ROLES, DEFAULT_UNITS } from "../src/domains/identity/domain/default-roles";
import { ALL_SCOPE, SUPER_ADMIN_ROLE } from "../src/domains/identity/domain/permissions";
import { Prisma } from "../src/generated/prisma/client";
import { prisma } from "../src/shared/db/prisma";

// idempotent: สร้างเฉพาะที่ยังไม่มี ไม่ทับ grant ที่ผู้ดูแลแก้แล้ว
export async function seedRbac(superAdminEmail = process.env.SEED_SUPER_ADMIN_EMAIL) {
  for (const u of DEFAULT_UNITS) {
    await prisma.unit.upsert({ where: { code: u.code }, create: u, update: {} });
  }
  for (const r of DEFAULT_ROLES) {
    // role กับ grant ใน transaction เดียว: seed ล้มกลางทางแล้วไม่เหลือ role ที่ไม่มี grant
    await prisma.$transaction(async (tx) => {
      if (await tx.role.findUnique({ where: { code: r.code }, select: { code: true } })) return;
      await tx.role.create({ data: { code: r.code, nameTh: r.nameTh, sortOrder: r.sortOrder } });
      if (r.permissions.length) await tx.rolePermission.createMany({ data: r.permissions.map((permission) => ({ roleCode: r.code, permission })) });
    });
  }
  if (!superAdminEmail) return;
  // super admin คนแรกครั้งเดียว: มีแถว super_admin แล้วไม่มอบอีก (ถอนแล้วรัน seed ซ้ำต้องไม่คืนสิทธิ์)
  // user สร้างโดย Better Auth ตอน login ครั้งแรก รัน seed ซ้ำหลังจากนั้น
  await prisma.$transaction(async (tx) => {
    if (await tx.userRole.findFirst({ where: { roleCode: SUPER_ADMIN_ROLE }, select: { id: true } })) return;
    const user = await tx.user.findUnique({ where: { email: superAdminEmail }, select: { id: true } });
    if (!user) return;
    const data = { userId: user.id, roleCode: SUPER_ADMIN_ROLE, scope: ALL_SCOPE };
    const ur = await tx.userRole.create({ data: { userId: user.id, roleCode: SUPER_ADMIN_ROLE, unitCode: ALL_SCOPE }, select: { id: true } });
    // ไม่มีผู้มอบ จึงลง audit ในชื่อผู้รับ (bootstrap) ตาม authz.md ที่ทุกการมอบต้องมี audit
    await tx.auditLog.create({
      data: { action: "user_role.create", targetType: "user_role", targetRef: ur.id, before: Prisma.DbNull, after: data, reason: "ตั้งผู้ดูแลระบบสูงสุดคนแรกจาก seed", subjectUserId: user.id, createdById: user.id },
    });
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  seedRbac().finally(() => prisma.$disconnect());
}
