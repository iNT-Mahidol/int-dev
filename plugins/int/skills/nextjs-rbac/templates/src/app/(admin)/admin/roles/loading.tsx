import { Skeleton } from "@/components/ui/misc";

export default function Loading() {
  return (
    <div className="flex flex-col gap-6" role="status" aria-busy="true">
      <span className="sr-only">กำลังโหลดบทบาทและสิทธิ์…</span>
      <Skeleton className="h-9 w-56" />
      <div className="grid grid-cols-4 gap-2 rounded-lg border border-border p-4">
        {Array.from({ length: 24 }, (_, i) => <Skeleton key={i} className="h-8 w-full" />)}
      </div>
    </div>
  );
}
