import { notFound, redirect } from "next/navigation";
import { PageHeader } from "@/components/int/page-header";
import { listAudit } from "@/domains/identity/application/use-cases/admin-queries";
import { listAuditSchema } from "@/domains/identity/application/validation/rbac";
import { requireActor } from "@/domains/identity/infrastructure/auth/require-actor";
import { AuditTable } from "@/domains/identity/ui/audit/audit-table";

export default async function AuditPage({ searchParams }: PageProps<"/admin/audit">) {
  const actor = await requireActor();
  if (!actor.ok) redirect("/login");
  const sp = await searchParams;
  const filters = listAuditSchema.parse({ from: sp.from, to: sp.to, actorId: sp.actor, target: sp.target, page: sp.page });
  const r = await listAudit(actor.value, filters);
  if (!r.ok) notFound();
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="ประวัติการเปลี่ยนสิทธิ์"
        description="ทุกการมอบ เพิกถอน แก้สิทธิ์ของบทบาท และปิดใช้บัญชี ถูกบันทึกที่นี่ แก้หรือลบประวัติไม่ได้"
      />
      <AuditTable data={r.value} filters={filters} />
    </div>
  );
}
