import { notFound, redirect } from "next/navigation";
import { PageHeader } from "@/components/int/page-header";
import { getAssignOptions, listUsers } from "@/domains/identity/application/use-cases/admin-queries";
import { listUsersSchema } from "@/domains/identity/application/validation/rbac";
import { can, scopesFor } from "@/domains/identity/domain/policies/can";
import { requireActor } from "@/domains/identity/infrastructure/auth/require-actor";
import { UsersTable } from "@/domains/identity/ui/users/users-table";

export default async function UsersPage({ searchParams }: PageProps<"/admin/users">) {
  const actor = await requireActor();
  if (!actor.ok) redirect("/login");
  const sp = await searchParams;
  // ค่าที่ผิดกลับเป็นค่าเริ่มต้น คำค้นไม่มาจาก URL (ห้ามข้อมูลส่วนบุคคลใน query string)
  const filters = listUsersSchema.parse({ roleCode: sp.role, unitCode: sp.unit, status: sp.status, page: sp.page });
  delete filters.q;
  const [r, options] = await Promise.all([listUsers(actor.value, filters), getAssignOptions(actor.value)]);
  if (!r.ok) notFound();
  const { roles, units, ...initial } = r.value;
  const assignable = scopesFor(actor.value, "role:assign");
  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="ผู้ใช้งาน"
        description="ผู้ใช้หนึ่งคนมีได้หลายบทบาท แต่ละบทบาทต้องระบุขอบเขต (ทั้งองค์กรหรือหน่วยงาน) ลบผู้ใช้ไม่ได้ ปิดใช้ได้อย่างเดียว และทุกการเปลี่ยนแปลงถูกบันทึกในประวัติ"
      />
      <UsersTable
        initial={initial}
        filters={filters}
        actorId={actor.value.userId}
        roles={roles}
        units={units}
        canAssign={assignable === "all" || assignable.length > 0}
        canSetStatus={can(actor.value, "user:manage")}
        assignOptions={options.ok ? options.value : null}
      />
    </div>
  );
}
