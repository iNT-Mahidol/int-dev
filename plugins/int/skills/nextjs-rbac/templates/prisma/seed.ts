import { pathToFileURL } from "node:url";
import { DEFAULT_ROLES } from "../src/domains/identity/domain/default-roles";
import { ALL_SCOPE, SUPER_ADMIN_ROLE } from "../src/domains/identity/domain/permissions";
import { prisma } from "../src/shared/db/prisma";

// idempotent: สร้างเฉพาะที่ยังไม่มี ไม่ทับ grant ที่ผู้ดูแลแก้แล้ว
export async function seedRbac(superAdminEmail = process.env.SEED_SUPER_ADMIN_EMAIL) {
  for (const r of DEFAULT_ROLES) {
    const existing = await prisma.role.findUnique({ where: { code: r.code }, select: { code: true } });
    if (existing) continue;
    await prisma.role.create({ data: { code: r.code, nameTh: r.nameTh, sortOrder: r.sortOrder } });
    if (r.permissions.length) await prisma.rolePermission.createMany({ data: r.permissions.map((permission) => ({ roleCode: r.code, permission })) });
  }
  if (!superAdminEmail) return;
  // user สร้างโดย Better Auth ตอน login ครั้งแรก รัน seed ซ้ำหลังจากนั้น
  const user = await prisma.user.findUnique({ where: { email: superAdminEmail }, select: { id: true } });
  if (!user) return;
  await prisma.userRole.upsert({
    where: { userId_roleCode_scope: { userId: user.id, roleCode: SUPER_ADMIN_ROLE, scope: ALL_SCOPE } },
    create: { userId: user.id, roleCode: SUPER_ADMIN_ROLE, scope: ALL_SCOPE },
    update: {},
  });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  seedRbac().finally(() => prisma.$disconnect());
}
