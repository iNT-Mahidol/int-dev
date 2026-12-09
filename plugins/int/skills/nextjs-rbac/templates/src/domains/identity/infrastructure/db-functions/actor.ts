import "server-only";
import { cache } from "react";
import { isPermission, SUPER_ADMIN_ROLE } from "@/domains/identity/domain/permissions";
import type { Actor, Grant } from "@/domains/identity/domain/types";
import { prisma } from "@/shared/db/prisma";

// อ่าน status และ grant จาก DB ทุก request (ASVS 8.3.2) cache ได้แค่ภายใน request เดียว
export const loadActor = cache(async (userId: string): Promise<Actor | null> => {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: {
      status: true,
      userRoles: {
        where: { role: { isActive: true } },
        select: { scope: true, roleCode: true, role: { select: { permissions: { select: { permission: true } } } } },
      },
    },
  });
  if (!user || user.status !== "active") return null;

  const grants: Grant[] = [];
  for (const ur of user.userRoles) {
    for (const { permission } of ur.role.permissions) {
      if (isPermission(permission)) grants.push({ permission, scope: ur.scope }); // รหัสที่ไม่รู้จักข้าม (authz.md)
    }
  }
  return { userId, isSuperAdmin: user.userRoles.some((ur) => ur.roleCode === SUPER_ADMIN_ROLE), grants };
});
