"use client";
import { EmptyState } from "@/components/int/empty-state";
import { Button } from "@/components/ui/button";

export default function AdminError({ reset }: { error: Error & { digest?: string }; reset: () => void }) {
  return (
    <div role="alert">
      <h1 className="sr-only">โหลดข้อมูลไม่สำเร็จ</h1>
      <EmptyState title="โหลดข้อมูลไม่สำเร็จ" description="ลองอีกครั้ง ถ้ายังไม่ได้ให้แจ้งผู้ดูแลระบบ" action={<Button onClick={reset}>ลองอีกครั้ง</Button>} />
    </div>
  );
}
