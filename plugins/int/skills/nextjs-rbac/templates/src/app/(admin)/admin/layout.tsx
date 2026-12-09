import { notFound, redirect } from "next/navigation";
import type { ReactNode } from "react";
import { adminMenu } from "@/domains/identity/application/use-cases/admin-queries";
import { requireActor } from "@/domains/identity/infrastructure/auth/require-actor";
import { AdminNav } from "@/domains/identity/ui/admin-nav";

// gate ทางเข้าเท่านั้น ทุกหน้าและ use-case ตรวจสิทธิ์เองอีกครั้ง (authz.md)
export default async function AdminLayout({ children }: { children: ReactNode }) {
  const actor = await requireActor();
  if (!actor.ok) redirect("/login");
  const menu = adminMenu(actor.value);
  if (!menu.users && !menu.roles && !menu.audit) notFound();
  return (
    <div className="mx-auto flex w-full max-w-7xl flex-col gap-6 p-6">
      <AdminNav menu={menu} />
      {children}
    </div>
  );
}
