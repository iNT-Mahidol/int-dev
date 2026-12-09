"use client";
import { EllipsisIcon, LockIcon, PlusIcon } from "lucide-react";
import { useRef, useState, useTransition } from "react";
import { Field } from "@/components/int/field";
import { ConfirmDialog, FormDialog } from "@/components/int/form-dialog";
import { PageHeader } from "@/components/int/page-header";
import { runAction } from "@/components/lib/action";
import { cn } from "@/components/lib/utils";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuTrigger } from "@/components/ui/dropdown-menu";
import { Input, Textarea } from "@/components/ui/input";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { createRoleAction, updateRoleAction, updateRoleGrantsAction } from "@/domains/identity/application/actions/rbac";
import { PERMISSION_GROUPS, PERMISSIONS, SUPER_ADMIN_ONLY, SUPER_ADMIN_ROLE, isSensitive, type Permission } from "@/domains/identity/domain/permissions";
import type { RolesMatrixData } from "@/domains/identity/application/use-cases/admin-queries";
import { FormError, useFocusError } from "../form-error";
import { failure, unwrap, type ActionResult } from "../result";

type Role = RolesMatrixData["roles"][number];
type Failure = Extract<ActionResult, { ok: false }>;

const ALL = Object.keys(PERMISSIONS) as Permission[];
const GROUPS = (Object.keys(PERMISSION_GROUPS) as (keyof typeof PERMISSION_GROUPS)[]).map((g) => ({ key: g, label: PERMISSION_GROUPS[g], perms: ALL.filter((p) => PERMISSIONS[p].group === g) }));
const LOCKED_CAPTION = "กำหนดในโค้ด · แก้ไม่ได้";
const GRANT_FIELDS = { reason: "grants-reason" };
const ROLE_FIELDS = { code: "role-code", nameTh: "role-name", reason: "role-reason" };

// ตาราง role × permission ตารางนี้เป็นฟอร์ม (checkbox ต่อช่อง) ไม่ใช่รายการข้อมูล จึงไม่ใช้ tanstack
export function RolesMatrix({ data }: { data: RolesMatrixData }) {
  const roles = data.roles.filter((r) => r.code !== SUPER_ADMIN_ROLE);
  const holds = (p: Permission) => data.grants === "all" || data.grants.includes(p);
  const [draft, setDraft] = useState<Record<string, Set<string>>>({});
  const [reason, setReason] = useState("");
  const [result, setResult] = useState<Failure | null>(null);
  const [warn, setWarn] = useState<string[] | null>(null);
  const [pending, startTransition] = useTransition();
  const [dialog, setDialogState] = useState<{ kind: "create" } | { kind: "rename" | "toggle"; role: Role } | null>(null);
  const returnTo = useRef<HTMLElement | null>(null);
  useFocusError(result, GRANT_FIELDS, "grants-error");
  // dialog ที่เปิดจากเมนูคืน focus ให้ปุ่มที่เปิดเมนู
  const setDialog = (next: NonNullable<typeof dialog>) => {
    returnTo.current = document.querySelector<HTMLElement>('[aria-haspopup="menu"][aria-expanded="true"]') ?? (document.activeElement as HTMLElement | null);
    setDialogState(next);
  };
  const closeDialog = () => {
    setDialogState(null);
    requestAnimationFrame(() => returnTo.current?.focus());
  };

  // คอลัมน์ที่แก้ไม่ได้ทั้งคอลัมน์ และเหตุผล (ตรงกับ checkSetRoleGrants ฝั่ง server ซึ่งตรวจซ้ำทุกครั้ง)
  const columnLock = (r: Role) =>
    data.heldRoles.includes(r.code) ? "บทบาทของคุณ · แก้ไม่ได้" : r.permissions.some((p) => !holds(p as Permission)) ? "มีสิทธิ์ที่คุณไม่ได้ถือ · แก้ไม่ได้" : null;
  const rowLock = (p: Permission) => (SUPER_ADMIN_ONLY.includes(p) ? "ให้ได้เฉพาะผู้ดูแลระบบสูงสุด" : !holds(p) ? "คุณไม่ได้ถือสิทธิ์นี้ทั้งองค์กร" : null);
  const current = (r: Role) => draft[r.code] ?? new Set(r.permissions);

  const changes = roles.flatMap((r) => {
    const next = draft[r.code];
    if (!next) return [];
    const before = new Set<string>(r.permissions);
    const added = [...next].filter((p) => !before.has(p));
    const removed = r.permissions.filter((p) => !next.has(p));
    return added.length + removed.length ? [{ role: r, next, added, removed }] : [];
  });
  const count = changes.reduce((n, c) => n + c.added.length + c.removed.length, 0);
  const affected = changes.reduce((n, c) => n + c.role.activeUsers, 0);

  function toggle(r: Role, p: Permission, on: boolean) {
    const next = new Set(current(r));
    if (on) next.add(p);
    else next.delete(p);
    setDraft({ ...draft, [r.code]: next });
  }

  function save(acknowledgeSensitive: boolean) {
    const sensitive = changes.flatMap((c) => c.added.filter((p) => isSensitive(p as Permission)).map((p) => `${c.role.nameTh}: ${PERMISSIONS[p as Permission].label}`));
    if (sensitive.length && !acknowledgeSensitive) return setWarn(sensitive);
    startTransition(async () => {
      try {
        await runAction(unwrap(updateRoleGrantsAction({ changes: changes.map((c) => ({ roleCode: c.role.code, permissions: [...c.next] })), reason, acknowledgeSensitive })), {
          loading: "กำลังบันทึกการเปลี่ยนแปลง…",
          success: "บันทึกการเปลี่ยนแปลงแล้ว",
        });
        setDraft({});
        setReason("");
        setResult(null);
      } catch (e) {
        setResult(failure(e));
      }
    });
  }

  return (
    <div className={cn("flex flex-col gap-6", count > 0 && "pb-64 sm:pb-40")}>
      <PageHeader
        title="บทบาทและสิทธิ์"
        description="สิทธิ์กำหนดในโค้ดในรูปแบบ domain:action ส่วนบทบาทและการให้สิทธิ์เก็บในฐานข้อมูล ผู้ดูแลระบบสูงสุดได้สิทธิ์จัดการผู้ใช้และสิทธิ์จากโค้ด จึงแก้ในตารางนี้ไม่ได้"
        actions={<Button variant="outline" onClick={() => setDialog({ kind: "create" })}><PlusIcon aria-hidden />เพิ่มบทบาท</Button>}
      />
      <div className="overflow-x-auto rounded-lg border border-border bg-card">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead scope="col">สิทธิ์</TableHead>
              <TableHead scope="col">
                <div className="flex flex-col gap-0.5 py-1">
                  <span className="inline-flex items-center gap-1">
                    <LockIcon aria-hidden className="size-3.5" />
                    ผู้ดูแลระบบสูงสุด
                  </span>
                  <span className="text-xs font-normal text-muted-foreground">{LOCKED_CAPTION}</span>
                </div>
              </TableHead>
              {roles.map((r) => {
                const lock = columnLock(r);
                return (
                  <TableHead key={r.code} scope="col">
                    <div className="flex items-start gap-1 py-1">
                      <div className="flex flex-col gap-0.5">
                        <span className="inline-flex items-center gap-1">{r.nameTh}{!r.isActive && <Badge variant="outline">ปิดใช้</Badge>}</span>
                        <code className="font-mono text-xs font-normal text-muted-foreground">{r.code}</code>
                        {lock && <span className="text-xs font-normal text-muted-foreground">{lock}</span>}
                      </div>
                      {!data.heldRoles.includes(r.code) && (
                        <DropdownMenu modal={false}>
                          <DropdownMenuTrigger asChild>
                            <Button variant="ghost" size="icon-sm" aria-label={`การกระทำของบทบาท ${r.nameTh}`}><EllipsisIcon aria-hidden /></Button>
                          </DropdownMenuTrigger>
                          <DropdownMenuContent align="end">
                            <DropdownMenuItem onSelect={() => setDialog({ kind: "rename", role: r })}>เปลี่ยนชื่อ</DropdownMenuItem>
                            <DropdownMenuItem variant={r.isActive ? "destructive" : "default"} onSelect={() => setDialog({ kind: "toggle", role: r })}>
                              {r.isActive ? "ปิดใช้บทบาท" : "เปิดใช้บทบาท"}
                            </DropdownMenuItem>
                          </DropdownMenuContent>
                        </DropdownMenu>
                      )}
                    </div>
                  </TableHead>
                );
              })}
            </TableRow>
          </TableHeader>
          {GROUPS.map((g) => (
              <TableBody key={g.key}>
                <TableRow className="bg-muted">
                  <TableHead scope="rowgroup" colSpan={roles.length + 2} className="text-xs">{g.label}</TableHead>
                </TableRow>
                {g.perms.map((p) => {
                  const rl = rowLock(p);
                  return (
                    <TableRow key={p}>
                      <TableHead scope="row" className="font-normal">
                        <div className="flex flex-col">
                          <span>{PERMISSIONS[p].label}</span>
                          <code className="font-mono text-xs text-muted-foreground">{p}</code>
                          {rl && <span className="text-xs text-muted-foreground">{rl}</span>}
                        </div>
                      </TableHead>
                      <TableCell><Checkbox checked disabled aria-label={`${PERMISSIONS[p].label} ของ ผู้ดูแลระบบสูงสุด`} /></TableCell>
                      {roles.map((r) => {
                        const was = r.permissions.includes(p);
                        const now = current(r).has(p);
                        const changed = was !== now;
                        return (
                          <TableCell key={r.code}>
                            <div className={cn("inline-flex items-center gap-1 rounded-md border border-transparent p-1", changed && "border-primary bg-accent")}>
                              <Checkbox
                                checked={now}
                                disabled={Boolean(columnLock(r) || rl) || pending}
                                onCheckedChange={(v: boolean | "indeterminate") => toggle(r, p, v === true)}
                                aria-label={`${PERMISSIONS[p].label} ของ ${r.nameTh}`}
                              />
                              {changed && <span className="text-xs">{now ? "เพิ่ม" : "เอาออก"}</span>}
                            </div>
                          </TableCell>
                        );
                      })}
                    </TableRow>
                  );
                })}
              </TableBody>
            ))}
        </Table>
      </div>
      {roles.length === 0 && <p className="text-sm text-muted-foreground">ยังไม่มีบทบาทอื่นนอกจากผู้ดูแลระบบสูงสุด กด &quot;เพิ่มบทบาท&quot; เพื่อสร้างบทบาทแรก</p>}
      {count > 0 && (
        <section role="region" aria-label="การเปลี่ยนแปลงที่ยังไม่บันทึก" className="sticky bottom-4 flex flex-col gap-4 rounded-lg border border-border bg-card p-4 shadow-(--shadow-overlay)">
          <FormError id="grants-error" result={result} fields={Object.keys(GRANT_FIELDS)} />
          <div className="flex flex-col gap-1 text-sm">
            <span className="font-medium">มีการเปลี่ยนแปลงที่ยังไม่บันทึก {count} รายการ</span>
            <span className="text-muted-foreground">
              {changes.flatMap((c) => [...c.added.map((p) => `${c.role.nameTh}: เพิ่ม ${PERMISSIONS[p as Permission]?.label ?? p}`), ...c.removed.map((p) => `${c.role.nameTh}: เอาออก ${PERMISSIONS[p as Permission]?.label ?? p}`)]).join(" · ")}
            </span>
            <span className="text-muted-foreground">มีผลกับผู้ใช้ {affected} คนทันทีที่บันทึก</span>
          </div>
          <div className="flex flex-wrap items-end gap-2">
            <Field id="grants-reason" label="เหตุผล" help="จำเป็นต้องกรอก บันทึกไว้ในประวัติ" error={result?.fieldErrors?.reason?.[0]} className="min-w-64 flex-1">
              <Input value={reason} onChange={(e: React.ChangeEvent<HTMLInputElement>) => setReason(e.target.value)} maxLength={500} />
            </Field>
            <Button variant="outline" disabled={pending} onClick={() => { setDraft({}); setResult(null); }}>ยกเลิก</Button>
            <Button disabled={pending} onClick={() => save(false)}>{pending ? "กำลังบันทึกการเปลี่ยนแปลง…" : "บันทึกการเปลี่ยนแปลง"}</Button>
          </div>
        </section>
      )}
      <ConfirmDialog
        open={warn !== null}
        onOpenChange={(o) => !o && setWarn(null)}
        title="ให้สิทธิ์ที่อ่อนไหว?"
        description={`สิทธิ์เหล่านี้เปลี่ยนสิทธิ์ของคนอื่นหรือดูประวัติได้: ${warn?.join(", ") ?? ""} ตรวจให้แน่ใจก่อนบันทึก`}
        confirmLabel="ให้สิทธิ์และบันทึก"
        onConfirm={() => { setWarn(null); save(true); }}
      />
      {dialog && <RoleDialog dialog={dialog} onClose={closeDialog} />}
    </div>
  );
}

function RoleDialog({ dialog, onClose }: { dialog: { kind: "create" } | { kind: "rename" | "toggle"; role: Role }; onClose: () => void }) {
  const [pending, startTransition] = useTransition();
  const [result, setResult] = useState<Failure | null>(null);
  const fe = result?.fieldErrors;
  useFocusError(result, ROLE_FIELDS, "role-error");

  function submit(promise: () => Promise<ActionResult>, msg: { loading: string; success: string }) {
    startTransition(async () => {
      try {
        await runAction(unwrap(promise()), msg);
        onClose();
      } catch (e) {
        setResult(failure(e));
      }
    });
  }

  if (dialog.kind === "toggle") {
    const r = dialog.role;
    return (
      <ConfirmDialog
        open
        onOpenChange={(o) => !o && onClose()}
        title={r.isActive ? `ปิดใช้บทบาท ${r.nameTh}?` : `เปิดใช้บทบาท ${r.nameTh}?`}
        description={r.isActive ? "มอบบทบาทนี้เพิ่มไม่ได้ ผู้ที่ถืออยู่ยังคงมีสิทธิ์จนกว่าจะเพิกถอน" : "มอบบทบาทนี้ให้ผู้ใช้ได้อีกครั้ง"}
        confirmLabel={r.isActive ? "ปิดใช้บทบาท" : "เปิดใช้บทบาท"}
        requireReason
        onConfirm={(reason) =>
          submit(() => updateRoleAction({ roleCode: r.code, isActive: !r.isActive, reason }), r.isActive ? { loading: "กำลังปิดใช้บทบาท…", success: "ปิดใช้บทบาทแล้ว" } : { loading: "กำลังเปิดใช้บทบาท…", success: "เปิดใช้บทบาทแล้ว" })
        }
      />
    );
  }
  const create = dialog.kind === "create";
  return (
    <FormDialog
      open
      onOpenChange={(o) => !o && onClose()}
      title={create ? "เพิ่มบทบาท" : `เปลี่ยนชื่อบทบาท ${dialog.role.nameTh}`}
      description={create ? "รหัสบทบาทเปลี่ยนภายหลังไม่ได้ ชื่อเปลี่ยนได้" : "รหัสบทบาทไม่เปลี่ยน"}
      submitLabel={create ? "เพิ่มบทบาท" : "เปลี่ยนชื่อ"}
      pending={pending}
      onSubmit={(fd) => {
        const nameTh = String(fd.get("nameTh") ?? "");
        const reason = String(fd.get("reason") ?? "");
        if (create) submit(() => createRoleAction({ code: String(fd.get("code") ?? ""), nameTh, reason }), { loading: "กำลังเพิ่มบทบาท…", success: "เพิ่มบทบาทแล้ว" });
        else submit(() => updateRoleAction({ roleCode: dialog.role.code, nameTh, reason }), { loading: "กำลังเปลี่ยนชื่อ…", success: "เปลี่ยนชื่อแล้ว" });
      }}
    >
      <FormError id="role-error" result={result} fields={Object.keys(ROLE_FIELDS)} />
      {create && (
        <Field id="role-code" label="รหัสบทบาท" help="a-z, 0-9 และ _ เช่น report_viewer" error={fe?.code?.[0]}>
          <Input name="code" maxLength={50} autoComplete="off" />
        </Field>
      )}
      <Field id="role-name" label="ชื่อบทบาท" error={fe?.nameTh?.[0]}>
        <Input name="nameTh" maxLength={100} defaultValue={create ? "" : dialog.role.nameTh} />
      </Field>
      <Field id="role-reason" label="เหตุผล" help="จำเป็นต้องกรอก บันทึกไว้ในประวัติ" error={fe?.reason?.[0]}>
        <Textarea name="reason" maxLength={500} />
      </Field>
    </FormDialog>
  );
}
