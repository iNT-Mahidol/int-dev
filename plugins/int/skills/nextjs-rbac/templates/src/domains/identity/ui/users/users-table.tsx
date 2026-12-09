"use client";
import { createColumnHelper, flexRender, getCoreRowModel, useReactTable } from "@tanstack/react-table";
import { EllipsisIcon, FilterXIcon } from "lucide-react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { EmptyState } from "@/components/int/empty-state";
import { ListPagination } from "@/components/int/pagination";
import { StatusBadge } from "@/components/int/status-badge";
import { formatThaiDateTime, maskEmail } from "@/components/lib/thai";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger } from "@/components/ui/dropdown-menu";
import { Input } from "@/components/ui/input";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import type { AssignOptions, UserList } from "@/domains/identity/application/use-cases/admin-queries";
import { useUserDialogs } from "./user-dialogs";

type UserRow = UserList["rows"][number];
type Filters = { roleCode?: string; unitCode?: string; status?: "active" | "disabled"; page: number };
type Page = { rows: UserRow[]; total: number };

const ANY = "__any";
const col = createColumnHelper<UserRow>();

// ค้นชื่อหรืออีเมลส่งผ่าน POST ไม่ขึ้น URL (app-router.md) ตัวกรองอื่นอยู่ใน searchParams
export function UsersTable(props: {
  initial: Page;
  filters: Filters;
  actorId: string;
  roles: { code: string; nameTh: string }[];
  units: { code: string; nameTh: string }[];
  canAssign: boolean;
  canSetStatus: boolean;
  assignOptions: AssignOptions | null;
}) {
  const router = useRouter();
  const [q, setQ] = useState("");
  const [searched, setSearched] = useState<{ q: string; page: Page; pageNo: number } | null>(null);
  const [searchError, setSearchError] = useState(false);
  const [pending, startTransition] = useTransition();
  const { open, dialogs } = useUserDialogs(props.assignOptions);
  const data = searched?.page ?? props.initial;
  const pageNo = searched?.pageNo ?? props.filters.page;
  const filtered = Boolean(props.filters.roleCode || props.filters.unitCode || props.filters.status || searched);

  function go(next: Partial<Filters>) {
    const f = { ...props.filters, page: 1, ...next };
    const params = new URLSearchParams();
    if (f.roleCode) params.set("role", f.roleCode);
    if (f.unitCode) params.set("unit", f.unitCode);
    if (f.status) params.set("status", f.status);
    if (f.page > 1) params.set("page", String(f.page));
    setSearched(null);
    setQ("");
    router.push(`/admin/users?${params.toString()}`);
  }

  function search(text: string, page = 1) {
    if (!text.trim()) return setSearched(null);
    startTransition(async () => {
      const res = await fetch("/api/admin/users/search", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ ...props.filters, q: text, page }),
      });
      if (!res.ok) return setSearchError(true);
      setSearchError(false);
      const body = (await res.json()) as { rows: (UserRow & { lastLoginAt: string | null })[]; total: number };
      setSearched({ q: text, pageNo: page, page: { total: body.total, rows: body.rows.map((r) => ({ ...r, lastLoginAt: r.lastLoginAt ? new Date(r.lastLoginAt) : null })) } });
    });
  }

  const columns = [
    col.accessor("name", {
      header: "ชื่อ / อีเมล",
      cell: ({ row: { original: u } }) => (
        <div className="flex flex-col">
          <Link href={`/admin/users/${u.id}`} className="font-medium text-primary underline-offset-4 hover:underline">
            {u.name}
            {u.id === props.actorId && <span className="font-normal text-muted-foreground"> (คุณ)</span>}
          </Link>
          <span className="text-sm text-muted-foreground">{maskEmail(u.email)}</span>
        </div>
      ),
    }),
    col.accessor("userRoles", {
      header: "บทบาท",
      cell: ({ getValue }) => {
        const roles = getValue();
        if (roles.length === 0) return <span className="text-sm text-muted-foreground">ยังไม่มีบทบาท</span>;
        return (
          <div className="flex flex-wrap gap-1">
            {roles.map((r) => <Badge key={r.id} variant="secondary">{r.role.nameTh} · {r.unit.nameTh}</Badge>)}
          </div>
        );
      },
    }),
    col.accessor("status", { header: "สถานะ", cell: ({ getValue }) => <StatusBadge status={getValue() === "active" ? "active" : "inactive"} /> }),
    col.accessor("lastLoginAt", {
      header: "เข้าใช้ล่าสุด",
      cell: ({ getValue }) => {
        const v = getValue();
        return <span className="tabular-nums">{v ? formatThaiDateTime(v) : "ยังไม่เคยเข้าใช้"}</span>;
      },
    }),
    col.display({
      id: "actions",
      header: () => <span className="sr-only">การกระทำ</span>,
      cell: ({ row: { original: u } }) => {
        const self = u.id === props.actorId;
        const target = { id: u.id, name: u.name };
        return (
          <DropdownMenu modal={false}>
            <DropdownMenuTrigger asChild>
              <Button variant="ghost" size="icon" aria-label={`การกระทำของ ${u.name}`}><EllipsisIcon aria-hidden /></Button>
            </DropdownMenuTrigger>
            <DropdownMenuContent align="end">
              <DropdownMenuItem asChild><Link href={`/admin/users/${u.id}`}>ดูรายละเอียด</Link></DropdownMenuItem>
              {props.canAssign && !self && <DropdownMenuItem onSelect={() => open({ kind: "assign", user: target })}>มอบบทบาท</DropdownMenuItem>}
              {props.canSetStatus && !self && u.status === "active" && (
                <DropdownMenuItem variant="destructive" onSelect={() => open({ kind: "disable", user: target })}>ปิดใช้บัญชี</DropdownMenuItem>
              )}
              {props.canSetStatus && !self && u.status === "disabled" && (
                <DropdownMenuItem onSelect={() => open({ kind: "enable", user: target })}>เปิดใช้บัญชี</DropdownMenuItem>
              )}
            </DropdownMenuContent>
          </DropdownMenu>
        );
      },
    }),
  ];
  const table = useReactTable({ data: data.rows, columns, getCoreRowModel: getCoreRowModel(), getRowId: (r) => r.id });

  return (
    <div className="flex flex-col gap-4">
      <form
        role="search"
        className="flex flex-wrap items-center gap-2"
        onSubmit={(e) => {
          e.preventDefault();
          search(q);
        }}
      >
        <Input type="search" value={q} onChange={(e: React.ChangeEvent<HTMLInputElement>) => setQ(e.target.value)} placeholder="ค้นหาชื่อหรืออีเมล" aria-label="ค้นหาชื่อหรืออีเมล" maxLength={100} className="w-64" />
        <Select value={props.filters.roleCode ?? ANY} onValueChange={(v) => go({ roleCode: v === ANY ? undefined : v })}>
          <SelectTrigger aria-label="บทบาท" className="w-44"><SelectValue placeholder="ทุกบทบาท" /></SelectTrigger>
          <SelectContent>
            <SelectItem value={ANY}>ทุกบทบาท</SelectItem>
            {props.roles.map((r) => <SelectItem key={r.code} value={r.code}>{r.nameTh}</SelectItem>)}
          </SelectContent>
        </Select>
        <Select value={props.filters.unitCode ?? ANY} onValueChange={(v) => go({ unitCode: v === ANY ? undefined : v })}>
          <SelectTrigger aria-label="หน่วยงาน" className="w-44"><SelectValue placeholder="ทุกหน่วยงาน" /></SelectTrigger>
          <SelectContent>
            <SelectItem value={ANY}>ทุกหน่วยงาน</SelectItem>
            {props.units.map((u) => <SelectItem key={u.code} value={u.code}>{u.nameTh}</SelectItem>)}
          </SelectContent>
        </Select>
        <Select value={props.filters.status ?? ANY} onValueChange={(v) => go({ status: v === ANY ? undefined : (v as "active" | "disabled") })}>
          <SelectTrigger aria-label="สถานะ" className="w-36"><SelectValue placeholder="ทุกสถานะ" /></SelectTrigger>
          <SelectContent>
            <SelectItem value={ANY}>ทุกสถานะ</SelectItem>
            <SelectItem value="active">ใช้งาน</SelectItem>
            <SelectItem value="disabled">ปิดใช้</SelectItem>
          </SelectContent>
        </Select>
        <Button type="button" variant="ghost" disabled={!filtered} onClick={() => go({ roleCode: undefined, unitCode: undefined, status: undefined })}>
          <FilterXIcon aria-hidden />ล้างตัวกรอง
        </Button>
      </form>
      {searchError && <div role="alert" className="text-sm text-destructive">ค้นหาไม่สำเร็จ ลองอีกครั้ง</div>}
      <p role="status" className="sr-only">{searched ? `พบ ${searched.page.total} คน` : ""}</p>
      {data.rows.length === 0 ? (
        filtered ? (
          <EmptyState title="ไม่พบผู้ใช้ที่ตรงกับตัวกรอง" description="ลองเปลี่ยนคำค้นหรือล้างตัวกรอง" />
        ) : (
          <EmptyState title="ยังไม่มีผู้ใช้" description="ผู้ใช้จะปรากฏที่นี่หลังเข้าสู่ระบบครั้งแรก" />
        )
      ) : (
        <div className="overflow-x-auto rounded-lg border border-border bg-card" aria-busy={pending}>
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
      <ListPagination page={pageNo} total={data.total} onPageChange={(p) => (searched ? search(searched.q, p) : go({ page: p }))} />
      {dialogs}
    </div>
  );
}
