import { Skeleton } from "@/components/ui/misc";

export default function Loading() {
  return (
    <div className="flex flex-col gap-6" role="status" aria-busy="true">
      <span className="sr-only">กำลังโหลดรายชื่อผู้ใช้…</span>
      <Skeleton className="h-9 w-48" />
      <Skeleton className="h-9 w-full max-w-2xl" />
      <div className="flex flex-col gap-2 rounded-lg border border-border p-4">
        {Array.from({ length: 8 }, (_, i) => <Skeleton key={i} className="h-10 w-full" />)}
      </div>
    </div>
  );
}
