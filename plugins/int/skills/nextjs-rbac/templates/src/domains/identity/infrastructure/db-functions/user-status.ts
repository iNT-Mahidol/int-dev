import "server-only";
import { prisma } from "@/shared/db/prisma";

export async function isUserActive(userId: string): Promise<boolean> {
  const u = await prisma.user.findUnique({ where: { id: userId }, select: { status: true } });
  return u?.status === "active";
}
