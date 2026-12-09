import "server-only";
import { cache } from "react";
import { ALL_SCOPE, isPermission, SUPER_ADMIN_ROLE } from "@/domains/identity/domain/permissions";
import type { Actor, Grant } from "@/domains/identity/domain/types";
import { prisma } from "@/shared/db/prisma";

// อ่าน status และ grant จาก DB ทุก request (ASVS 8.3.2) cache ได้แค่ภายใน request เดียว
export const loadActor = cache(async (userId: string): Promise<Actor | null> => {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: {
      status: true,
      userRoles: {
        select: { unitCode: true, roleCode: true, role: { select: { isActive: true, permissions: { select: { permission: true } } } } },
      },
    },
  });
  if (!user || user.status !== "active") return null;

  const grants: Grant[] = [];
  for (const ur of user.userRoles) {
    if (!ur.role.isActive) continue; // role ที่ปิดแล้วไม่ให้สิทธิ์
    for (const { permission } of ur.role.permissions) {
      if (isPermission(permission)) grants.push({ permission, scope: ur.unitCode }); // รหัสที่ไม่รู้จักข้าม (authz.md)
    }
  }
  const roleCodes = [...new Set(user.userRoles.map((ur) => ur.roleCode))];
  // super admin นับเฉพาะแถว scope all (checkAssignRole ไม่ให้มอบแบบอื่น)
  const isSuperAdmin = user.userRoles.some((ur) => ur.roleCode === SUPER_ADMIN_ROLE && ur.unitCode === ALL_SCOPE);
  return { userId, isSuperAdmin, roleCodes, grants };
});
