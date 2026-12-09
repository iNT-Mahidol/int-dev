import { notFound, redirect } from "next/navigation";
import { getRolesMatrix } from "@/domains/identity/application/use-cases/admin-queries";
import { requireActor } from "@/domains/identity/infrastructure/auth/require-actor";
import { RolesMatrix } from "@/domains/identity/ui/roles/roles-matrix";

export default async function RolesPage() {
  const actor = await requireActor();
  if (!actor.ok) redirect("/login");
  const r = await getRolesMatrix(actor.value);
  if (!r.ok) notFound();
  return <RolesMatrix data={r.value} />;
}
