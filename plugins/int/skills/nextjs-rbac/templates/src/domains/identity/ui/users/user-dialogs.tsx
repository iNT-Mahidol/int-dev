"use client";
import { useRef, useState } from "react";
import { ConfirmDialog } from "@/components/int/form-dialog";
import { runAction } from "@/components/lib/action";
import { deactivateUserAction, reactivateUserAction, revokeRoleAction } from "@/domains/identity/application/actions/rbac";
import { LAST_SUPER_ADMIN } from "@/domains/identity/domain/policies/grant-guard";
import { failure, unwrap } from "../result";
import type { AssignOptions } from "@/domains/identity/application/use-cases/admin-queries";
import { AssignRoleForm } from "./assign-role-form";
import { LastSuperAdminDialog } from "./last-super-admin-dialog";

type Target = { id: string; name: string };
type Open =
  | { kind: "assign"; user: Target }
  | { kind: "disable"; user: Target }
  | { kind: "enable"; user: Target }
  | { kind: "revoke"; user: Target; assignment: { id: string; label: string } }
  | { kind: "last-admin"; user: Target; for: "disable" | "revoke" };

// dialog ของการกระทำต่อผู้ใช้ ใช้ร่วมกันระหว่างหน้ารายการและหน้ารายละเอียด
export function useUserDialogs(assignOptions: AssignOptions | null) {
  const [open, setOpenState] = useState<Open | null>(null);
  // dialog ที่เปิดจากเมนูคืน focus ให้ปุ่มที่เปิดเมนู เพราะ item ของเมนูหายไปแล้ว
  const returnTo = useRef<HTMLElement | null>(null);
  const setOpen = (next: Open) => {
    if (!open) returnTo.current = document.querySelector<HTMLElement>('[aria-haspopup="menu"][aria-expanded="true"]') ?? (document.activeElement as HTMLElement | null);
    setOpenState(next);
  };
  const close = (next: boolean) => {
    if (next) return;
    setOpenState(null);
    requestAnimationFrame(() => returnTo.current?.focus());
  };

  // ผู้ดูแลระบบสูงสุดคนสุดท้าย: เทียบกับข้อความคงที่ของ domain ไม่แปลข้อความเอง
  async function run(p: Promise<unknown>, msg: { loading: string; success: string }, user: Target, kind: "disable" | "revoke") {
    try {
      await runAction(p, msg);
      // ปุ่มที่เปิด dialog อาจหายไปหลังเปลี่ยน (เพิกถอนแล้ว ปิดใช้แล้ว) ให้ focus หัวข้อของหน้าแทน
      requestAnimationFrame(() => {
        if (returnTo.current?.isConnected) return;
        const h = document.querySelector<HTMLElement>("h1");
        h?.setAttribute("tabindex", "-1");
        h?.focus();
      });
    } catch (e) {
      const r = failure(e);
      if (r.code === "INVARIANT" && r.message === LAST_SUPER_ADMIN) setOpen({ kind: "last-admin", user, for: kind });
    }
  }

  const dialogs = (
    <>
      {open?.kind === "assign" && assignOptions && <AssignRoleForm open onOpenChange={close} user={open.user} options={assignOptions} />}
      {open?.kind === "disable" && (
        <ConfirmDialog
          open
          onOpenChange={close}
          title={`ปิดใช้บัญชี ${open.user.name}?`}
          description="ระบบเพิกถอน session ทุกอุปกรณ์ทันที ผู้ใช้จะถูกออกจากระบบและเข้าใช้ไม่ได้จนกว่าจะเปิดใช้อีกครั้ง บทบาทเดิมยังเก็บไว้"
          confirmLabel="ปิดใช้บัญชี"
          requireReason
          onConfirm={(reason) => run(unwrap(deactivateUserAction({ userId: open.user.id, reason })), { loading: "กำลังปิดใช้บัญชี…", success: "ปิดใช้บัญชีแล้ว" }, open.user, "disable")}
        />
      )}
      {open?.kind === "enable" && (
        <ConfirmDialog
          open
          onOpenChange={close}
          title={`เปิดใช้บัญชี ${open.user.name}?`}
          description="ผู้ใช้เข้าระบบได้อีกครั้งด้วยบทบาทเดิม"
          confirmLabel="เปิดใช้บัญชี"
          requireReason
          onConfirm={(reason) => run(unwrap(reactivateUserAction({ userId: open.user.id, reason })), { loading: "กำลังเปิดใช้บัญชี…", success: "เปิดใช้บัญชีแล้ว" }, open.user, "disable")}
        />
      )}
      {open?.kind === "revoke" && (
        <ConfirmDialog
          open
          onOpenChange={close}
          title={`เพิกถอน ${open.assignment.label} ของ ${open.user.name}?`}
          description="สิทธิ์ของบทบาทนี้หมดผลทันทีที่เพิกถอน และถูกบันทึกในประวัติพร้อมเหตุผล"
          confirmLabel="เพิกถอน"
          requireReason
          onConfirm={(reason) => run(unwrap(revokeRoleAction({ userRoleId: open.assignment.id, reason })), { loading: "กำลังเพิกถอนบทบาท…", success: "เพิกถอนบทบาทแล้ว" }, open.user, "revoke")}
        />
      )}
      {open?.kind === "last-admin" && <LastSuperAdminDialog open onOpenChange={close} name={open.user.name} kind={open.for} />}
    </>
  );
  return { open: setOpen, dialogs };
}
