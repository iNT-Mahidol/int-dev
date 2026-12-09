"use client";
import { createColumnHelper, flexRender, getCoreRowModel, useReactTable } from "@tanstack/react-table";
import { FilterXIcon } from "lucide-react";
import { useRouter } from "next/navigation";
import { EmptyState } from "@/components/int/empty-state";
import { Field } from "@/components/int/field";
import { ListPagination } from "@/components/int/pagination";
import { formatThaiDateTime } from "@/components/lib/thai";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import type { AuditPage } from "@/domains/identity/application/use-cases/admin-queries";
import { changeLabel, targetLabel, type AuditRow } from "./audit-format";
import { ActionBadge } from "./audit-history";

type Filters = { from?: string; to?: string; actorId?: string; target?: string; page: number };

const ANY = "__any";
const col = createColumnHelper<AuditRow>();

// ตัวกรองอยู่ใน searchParams เป้าหมายเป็น id หรือรหัสบทบาทเท่านั้น ไม่ใช่ชื่อ (app-router.md)
export function AuditTable({ data, filters }: { data: AuditPage; filters: Filters }) {
  const router = useRouter();
  const filtered = Boolean(filters.from || filters.to || filters.actorId || filters.target);

  function go(next: Partial<Filters>) {
    const f = { ...filters, page: 1, ...next };
    const params = new URLSearchParams();
    for (const k of ["from", "to", "actorId", "target"] as const) if (f[k]) params.set(k === "actorId" ? "actor" : k, f[k]);
    if (f.page > 1) params.set("page", String(f.page));
    router.push(`/admin/audit?${params.toString()}`);
  }

  const columns = [
    col.accessor("createdAt", { header: "เวลา", cell: ({ getValue }) => <span className="whitespace-nowrap tabular-nums">{formatThaiDateTime(getValue())}</span> }),
    col.accessor((r) => r.createdBy.name, { id: "actor", header: "ผู้ทำ" }),
    col.accessor("action", { header: "การกระทำ", cell: ({ getValue }) => <ActionBadge action={getValue()} /> }),
    col.display({ id: "target", header: "เป้าหมาย", cell: ({ row }) => targetLabel(row.original, data) }),
    col.display({
      id: "change",
      header: "ค่าเดิม → ค่าใหม่",
      cell: ({ row }) => {
        const c = changeLabel(row.original, data);
        return <span className="block min-w-48 max-w-80 whitespace-normal">{c.from} → {c.to}</span>;
      },
    }),
    col.accessor("reason", { header: "เหตุผล", cell: ({ getValue }) => <span className="block min-w-40 max-w-72 whitespace-normal">{getValue()}</span> }),
  ];
  const table = useReactTable({ data: data.rows, columns, getCoreRowModel: getCoreRowModel(), getRowId: (r) => r.id });

  return (
    <div className="flex flex-col gap-4">
      <form
        role="search"
        className="flex flex-wrap items-end gap-2"
        onSubmit={(e) => {
          e.preventDefault();
          const fd = new FormData(e.currentTarget);
          const v = (k: string) => String(fd.get(k) ?? "").trim() || undefined;
          go({ from: v("from"), to: v("to"), target: v("target") });
        }}
      >
        <Field id="audit-from" label="ตั้งแต่วันที่"><Input type="date" name="from" defaultValue={filters.from} /></Field>
        <Field id="audit-to" label="ถึงวันที่"><Input type="date" name="to" defaultValue={filters.to} /></Field>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="audit-actor">ผู้ทำ</Label>
          <Select value={filters.actorId ?? ANY} onValueChange={(v) => go({ actorId: v === ANY ? undefined : v })}>
            <SelectTrigger id="audit-actor" className="w-44"><SelectValue placeholder="ทุกคน" /></SelectTrigger>
            <SelectContent>
              <SelectItem value={ANY}>ทุกคน</SelectItem>
              {data.actors.map((a) => <SelectItem key={a.id} value={a.id}>{a.name}</SelectItem>)}
            </SelectContent>
          </Select>
        </div>
        <Field id="audit-target" label="เป้าหมาย">
          <Input type="search" name="target" defaultValue={filters.target} maxLength={100} placeholder="รหัสผู้ใช้หรือรหัสบทบาท" />
        </Field>
        <Button type="submit" variant="outline">กรอง</Button>
        {filtered && (
          <Button type="button" variant="ghost" onClick={() => go({ from: undefined, to: undefined, actorId: undefined, target: undefined })}>
            <FilterXIcon aria-hidden />ล้างตัวกรอง
          </Button>
        )}
      </form>
      {data.rows.length === 0 ? (
        filtered ? (
          <EmptyState title="ไม่พบประวัติที่ตรงกับตัวกรอง" description="ลองขยายช่วงวันที่หรือล้างตัวกรอง" />
        ) : (
          <EmptyState title="ยังไม่มีประวัติการเปลี่ยนสิทธิ์" description="การมอบ เพิกถอน และแก้สิทธิ์ทุกครั้งจะแสดงที่นี่" />
        )
      ) : (
        <div className="overflow-x-auto rounded-lg border border-border bg-card">
          <Table>
            <TableHeader>
              {table.getHeaderGroups().map((g) => (
                <TableRow key={g.id}>{g.headers.map((h) => <TableHead key={h.id}>{flexRender(h.column.columnDef.header, h.getContext())}</TableHead>)}</TableRow>
              ))}
            </TableHeader>
            <TableBody>
              {table.getRowModel().rows.map((r) => (
                <TableRow key={r.id}>{r.getVisibleCells().map((c) => <TableCell key={c.id}>{flexRender(c.column.columnDef.cell, c.getContext())}</TableCell>)}</TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      )}
      <ListPagination page={filters.page} total={data.total} onPageChange={(p) => go({ page: p })} />
    </div>
  );
}
