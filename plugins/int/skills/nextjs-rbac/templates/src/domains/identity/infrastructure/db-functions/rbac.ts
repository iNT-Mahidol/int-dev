import "server-only";
import { ALL_SCOPE, SUPER_ADMIN_ROLE, isPermission, type Permission } from "@/domains/identity/domain/permissions";
import { checkNotLastSuperAdmin } from "@/domains/identity/domain/policies/grant-guard";
import { Prisma } from "@/generated/prisma/client";
import { prisma } from "@/shared/db/prisma";
import { err, ok, type Result } from "@/shared/result";

type Tx = Prisma.TransactionClient;

// audit อยู่ใน transaction เดียวกับการเปลี่ยน (authz.md) เก็บแค่ id/code/permission
function audit(tx: Tx, actorId: string, action: string, targetType: string, targetRef: string, before: unknown, after: unknown) {
  return tx.auditLog.create({
    data: {
      action,
      targetType,
      targetRef,
      before: before ?? Prisma.DbNull,
      after: after ?? Prisma.DbNull,
      createdById: actorId,
    } as Prisma.AuditLogUncheckedCreateInput,
  });
}

function mapKnown(e: unknown): Result<never> {
  if (e instanceof Prisma.PrismaClientKnownRequestError) {
    if (e.code === "P2002") return err("CONFLICT");
    if (e.code === "P2025") return err("NOT_FOUND");
  }
  throw e;
}

// super admin ที่ยังใช้งานได้ ไม่นับ user ที่ระบุ (ใช้ก่อนถอดหรือปิด)
function countOtherActiveSuperAdmins(tx: Tx, excludeUserId: string, excludeUserRoleId?: string) {
  return tx.userRole.count({
    where: {
      roleCode: SUPER_ADMIN_ROLE,
      scope: ALL_SCOPE,
      user: { status: "active" },
      ...(excludeUserRoleId ? { id: { not: excludeUserRoleId } } : { userId: { not: excludeUserId } }),
    },
  });
}

export async function getRole(code: string) {
  const role = await prisma.role.findUnique({
    where: { code },
    select: { code: true, isActive: true, permissions: { select: { permission: true } } },
  });
  if (!role) return null;
  return { code: role.code, isActive: role.isActive, permissions: role.permissions.map((p) => p.permission).filter(isPermission) };
}

export async function getUserRole(id: string) {
  return prisma.userRole.findUnique({ where: { id }, select: { id: true, userId: true, roleCode: true, scope: true } });
}

export async function setRoleGrants(actorId: string, roleCode: string, permissions: readonly Permission[]) {
  try {
    return await prisma.$transaction(async (tx) => {
      const role = await tx.role.findUnique({ where: { code: roleCode }, select: { code: true } });
      if (!role) return err("NOT_FOUND");
      const before = (await tx.rolePermission.findMany({ where: { roleCode }, select: { permission: true } })).map((p) => p.permission).sort();
      await tx.rolePermission.deleteMany({ where: { roleCode } });
      await tx.rolePermission.createMany({ data: permissions.map((permission) => ({ roleCode, permission, createdById: actorId, updatedById: actorId })) });
      await tx.role.update({ where: { code: roleCode }, data: { updatedById: actorId } });
      await audit(tx, actorId, "role.grants.set", "role", roleCode, { permissions: before }, { permissions: [...permissions].sort() });
      return ok({ roleCode });
    });
  } catch (e) {
    return mapKnown(e);
  }
}

export async function assignRole(actorId: string, input: { userId: string; roleCode: string; scope: string }) {
  try {
    return await prisma.$transaction(async (tx) => {
      if (!(await tx.user.findUnique({ where: { id: input.userId }, select: { id: true } }))) return err("NOT_FOUND");
      const ur = await tx.userRole.create({ data: { ...input, createdById: actorId, updatedById: actorId }, select: { id: true } });
      await audit(tx, actorId, "user_role.create", "user_role", ur.id, null, input);
      return ok(ur);
    });
  } catch (e) {
    return mapKnown(e);
  }
}

export async function revokeRole(actorId: string, userRoleId: string) {
  return prisma.$transaction(async (tx) => {
    const ur = await tx.userRole.findUnique({ where: { id: userRoleId }, select: { userId: true, roleCode: true, scope: true } });
    if (!ur) return err("NOT_FOUND");
    if (ur.roleCode === SUPER_ADMIN_ROLE) {
      const guard = checkNotLastSuperAdmin(await countOtherActiveSuperAdmins(tx, ur.userId, userRoleId));
      if (!guard.ok) return guard;
    }
    await tx.userRole.delete({ where: { id: userRoleId } });
    await audit(tx, actorId, "user_role.delete", "user_role", userRoleId, ur, null);
    return ok({ id: userRoleId });
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable }).catch(mapKnown); // กันถอด super admin สองคนสุดท้ายพร้อมกัน
}

// ปิด user: status (ด่านหลัก) + ลบ session + audit ใน transaction เดียว (authz.md)
export async function disableUser(actorId: string, userId: string) {
  return prisma.$transaction(async (tx) => {
    const user = await tx.user.findUnique({ where: { id: userId }, select: { status: true } });
    if (!user) return err("NOT_FOUND");
    const isSuper = (await tx.userRole.count({ where: { userId, roleCode: SUPER_ADMIN_ROLE, scope: ALL_SCOPE } })) > 0;
    if (isSuper) {
      const guard = checkNotLastSuperAdmin(await countOtherActiveSuperAdmins(tx, userId));
      if (!guard.ok) return guard;
    }
    await tx.user.update({ where: { id: userId }, data: { status: "disabled" } });
    const { count } = await tx.session.deleteMany({ where: { userId } });
    await audit(tx, actorId, "user.disable", "user", userId, { status: user.status }, { status: "disabled" });
    return ok({ revokedSessions: count });
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable }).catch(mapKnown);
}
