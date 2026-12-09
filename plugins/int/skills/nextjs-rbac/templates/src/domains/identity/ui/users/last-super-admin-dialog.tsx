"use client";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";

// ปิดใช้หรือเพิกถอนผู้ดูแลระบบสูงสุดคนสุดท้ายไม่ได้ มีปุ่มเดียวจึงใช้ AlertDialog แทน ConfirmDialog
export function LastSuperAdminDialog({ open, onOpenChange, name, kind }: { open: boolean; onOpenChange: (open: boolean) => void; name: string; kind: "disable" | "revoke" }) {
  return (
    <AlertDialog open={open} onOpenChange={onOpenChange}>
      <AlertDialogContent>
        <AlertDialogHeader>
          <AlertDialogTitle>{kind === "disable" ? `ปิดใช้บัญชี ${name} ไม่ได้` : `เพิกถอนบทบาทของ ${name} ไม่ได้`}</AlertDialogTitle>
          <AlertDialogDescription>
            {name} เป็นผู้ดูแลระบบสูงสุดที่ยังใช้งานอยู่คนสุดท้าย ถ้าปิดใช้หรือเอาบทบาทนี้ออก จะไม่มีใครจัดการผู้ใช้และสิทธิ์ของระบบได้อีก
          </AlertDialogDescription>
        </AlertDialogHeader>
        <div className="flex flex-col gap-2 rounded-lg bg-muted p-4 text-sm">
          <h3 className="font-medium">ทำต่ออย่างไร</h3>
          <ol className="list-decimal pl-5">
            <li>ให้ผู้ดูแลระบบสูงสุดมอบบทบาทนี้ให้ผู้ใช้อีกคนก่อน</li>
            <li>{kind === "disable" ? "จากนั้นจึงกลับมาปิดใช้บัญชีนี้อีกครั้ง" : "จากนั้นจึงกลับมาเพิกถอนบทบาทนี้อีกครั้ง"}</li>
          </ol>
        </div>
        <AlertDialogFooter>
          <AlertDialogAction>รับทราบ</AlertDialogAction>
        </AlertDialogFooter>
      </AlertDialogContent>
    </AlertDialog>
  );
}
