import Link from "next/link";
import { EmptyState } from "@/components/int/empty-state";

export default function UserNotFound() {
  return (
    <>
      <h1 className="sr-only">ไม่พบผู้ใช้นี้</h1>
      <EmptyState title="ไม่พบผู้ใช้นี้" description="ผู้ใช้อาจไม่มีอยู่ หรืออยู่นอกขอบเขตที่ดูได้" action={<Link href="/admin/users" className="text-sm font-medium text-primary hover:underline">กลับไปหน้าผู้ใช้งาน</Link>} />
    </>
  );
}
