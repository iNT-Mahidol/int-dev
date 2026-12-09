import { notFound, redirect } from "next/navigation";
import { getAssignOptions, getUserDetail } from "@/domains/identity/application/use-cases/admin-queries";
import { requireActor } from "@/domains/identity/infrastructure/auth/require-actor";
import { UserDetail } from "@/domains/identity/ui/users/user-detail";

export default async function UserPage({ params }: PageProps<"/admin/users/[userId]">) {
  const actor = await requireActor();
  if (!actor.ok) redirect("/login");
  const { userId } = await params;
  const [r, options] = await Promise.all([getUserDetail(actor.value, userId), getAssignOptions(actor.value)]);
  if (!r.ok) notFound();
  return <UserDetail data={r.value} assignOptions={options.ok ? options.value : null} />;
}
