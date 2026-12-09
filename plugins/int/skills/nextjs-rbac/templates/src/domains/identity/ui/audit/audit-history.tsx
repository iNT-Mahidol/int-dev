import { Badge } from "@/components/ui/badge";
import { formatThaiDateTime } from "@/components/lib/thai";
import { ACTION_LABEL, changeLabel, targetLabel, type AuditRow, type Lookup } from "./audit-format";

export function ActionBadge({ action }: { action: string }) {
  return <Badge variant={action === "user_role.create" ? "secondary" : "outline"}>{ACTION_LABEL[action] ?? action}</Badge>;
}

// ประวัติย่อในหน้ารายละเอียดผู้ใช้ ใหม่สุดก่อน
export function AuditHistory({ rows, lookup }: { rows: AuditRow[]; lookup: Lookup }) {
  if (rows.length === 0) return <p className="text-sm text-muted-foreground">ยังไม่มีประวัติการเปลี่ยนสิทธิ์</p>;
  return (
    <ul className="flex flex-col divide-y divide-border">
      {rows.map((r) => {
        const c = changeLabel(r, lookup);
        return (
          <li key={r.id} className="grid gap-1 py-3 text-sm sm:grid-cols-[10rem_1fr]">
            <span className="tabular-nums text-muted-foreground">{formatThaiDateTime(r.createdAt)}</span>
            <div className="flex flex-col gap-1">
              <span className="inline-flex flex-wrap items-center gap-2">{r.createdBy.name} · <ActionBadge action={r.action} /> {targetLabel(r, lookup)}</span>
              <span>{c.from} → {c.to}</span>
              <span className="text-muted-foreground">เหตุผล: {r.reason}</span>
            </div>
          </li>
        );
      })}
    </ul>
  );
}
