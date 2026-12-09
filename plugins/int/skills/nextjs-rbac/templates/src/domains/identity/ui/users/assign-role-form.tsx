"use client";
import { InfoIcon } from "lucide-react";
import { useState, useTransition } from "react";
import { Field } from "@/components/int/field";
import { FormDialog } from "@/components/int/form-dialog";
import { runAction } from "@/components/lib/action";
import { Textarea } from "@/components/ui/input";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { assignRoleAction } from "@/domains/identity/application/actions/rbac";
import { ALL_SCOPE } from "@/domains/identity/domain/permissions";
import type { AssignOptions } from "@/domains/identity/application/use-cases/admin-queries";
import { FormError, useFocusError } from "../form-error";
import { failure, unwrap, type ActionResult } from "../result";


const FIELD_IDS = { roleCode: "assign-role", scope: "assign-scope", reason: "assign-reason" };

function summary(perms: string[]) {
  if (perms.length === 0) return "ยังไม่มีสิทธิ์";
  return perms.length <= 3 ? `${perms.length} สิทธิ์: ${perms.join(", ")}` : `${perms.length} สิทธิ์ รวม ${perms.slice(0, 2).join(", ")}`;
}

// มอบบทบาท: ใช้ schema เดียวกับ use-case ผ่าน action ไม่เชื่อค่า disabled ฝั่ง client (react-hook-form.md)
export function AssignRoleForm({ open, onOpenChange, user, options }: { open: boolean; onOpenChange: (open: boolean) => void; user: { id: string; name: string }; options: AssignOptions }) {
  const [pending, startTransition] = useTransition();
  const [roleCode, setRoleCode] = useState("");
  const [scopeKind, setScopeKind] = useState<"" | "all" | "unit">("");
  const [unitCode, setUnitCode] = useState("");
  const [result, setResult] = useState<Extract<ActionResult, { ok: false }> | null>(null);
  const units = options.units.filter((u) => u.code !== ALL_SCOPE);
  const canAll = options.units.some((u) => u.code === ALL_SCOPE);
  const scope = scopeKind === "all" ? ALL_SCOPE : scopeKind === "unit" ? unitCode : "";
  const fe = result?.fieldErrors;
  useFocusError(result, FIELD_IDS, "assign-error");
  // permission แรกที่ผู้มอบไม่ได้ถือในขอบเขตที่เลือก ยังไม่เลือกขอบเขต: ปิดเฉพาะบทบาทที่เกินทุกขอบเขต
  const missingFor = (r: AssignOptions["roles"][number]) => {
    if (scope) return r.missing[scope] ?? null;
    const all = Object.values(r.missing);
    return all.length > 0 && all.every(Boolean) ? all[0] : null;
  };

  function reset(next: boolean) {
    if (!next) {
      setRoleCode("");
      setScopeKind("");
      setUnitCode("");
      setResult(null);
    }
    onOpenChange(next);
  }

  function submit(data: FormData) {
    startTransition(async () => {
      const input = { userId: user.id, roleCode, scope, reason: String(data.get("reason") ?? "") };
      try {
        await runAction(unwrap(assignRoleAction(input)), { loading: "กำลังมอบบทบาท…", success: "มอบบทบาทแล้ว" });
        reset(false);
      } catch (e) {
        setResult(failure(e));
      }
    });
  }

  return (
    <FormDialog
      open={open}
      onOpenChange={reset}
      title={`มอบบทบาทให้ ${user.name}`}
      description="บทบาทใหม่มีผลทันทีที่บันทึก และถูกบันทึกในประวัติพร้อมเหตุผล"
      submitLabel="มอบบทบาท"
      pending={pending}
      onSubmit={submit}
    >
      <FormError id="assign-error" result={result} fields={Object.keys(FIELD_IDS)} />
      <p className="text-sm text-muted-foreground">แสดงเฉพาะบทบาทที่อยู่ในสิทธิ์ของคุณ คุณมอบได้เฉพาะสิทธิ์ที่คุณถืออยู่ และในขอบเขตไม่เกินขอบเขตของคุณ</p>
      <fieldset className="flex flex-col gap-2">
        <legend id="assign-role-label" className="mb-2 text-sm font-medium">บทบาท</legend>
        <RadioGroup id="assign-role" aria-labelledby="assign-role-label" value={roleCode} onValueChange={setRoleCode} aria-invalid={fe?.roleCode ? true : undefined} aria-describedby={fe?.roleCode ? "assign-role-error" : undefined}>
          {options.roles.map((r) => {
            const missing = missingFor(r);
            const id = `assign-role-${r.code}`;
            return (
              <div key={r.code} className={missing ? "flex items-start gap-3 rounded-lg border border-dashed border-border bg-muted p-3" : "flex items-start gap-3 rounded-lg border border-border p-3"}>
                <RadioGroupItem id={id} value={r.code} disabled={Boolean(missing)} aria-describedby={missing ? `${id}-why` : `${id}-sum`} />
                <div className="flex flex-col gap-1 text-sm">
                  <label htmlFor={id} className="font-medium">
                    {r.nameTh} <code className="font-mono text-xs text-muted-foreground">{r.code}</code>
                  </label>
                  <span id={`${id}-sum`} className="text-muted-foreground">{r.superAdmin ? "ทุกสิทธิ์ (กำหนดในโค้ด)" : summary(r.permissions)}</span>
                  {missing && (
                    <span id={`${id}-why`} className="inline-flex items-center gap-1 text-muted-foreground">
                      <InfoIcon aria-hidden className="size-3.5" />
                      เกินสิทธิ์ของคุณ: บทบาทนี้มี {missing} ซึ่งคุณไม่ได้ถือ
                    </span>
                  )}
                </div>
              </div>
            );
          })}
        </RadioGroup>
        {fe?.roleCode && <p id="assign-role-error" className="text-sm text-destructive">{fe.roleCode[0]}</p>}
      </fieldset>
      <fieldset className="flex flex-col gap-2">
        <legend id="assign-scope-label" className="mb-2 text-sm font-medium">
          ขอบเขต <span className="font-normal text-muted-foreground">(ต้องเลือก ไม่มีค่าเริ่มต้น)</span>
        </legend>
        <RadioGroup id="assign-scope" aria-labelledby="assign-scope-label" value={scopeKind} onValueChange={(v) => setScopeKind(v as "all" | "unit")} aria-invalid={fe?.scope ? true : undefined} aria-describedby={fe?.scope ? "assign-scope-error" : undefined} className="flex flex-wrap gap-4">
          {canAll && (
            <label className="inline-flex items-center gap-2 text-sm"><RadioGroupItem value="all" />ทั้งองค์กร</label>
          )}
          {units.length > 0 && (
            <label className="inline-flex items-center gap-2 text-sm"><RadioGroupItem value="unit" />เฉพาะหน่วยงาน</label>
          )}
        </RadioGroup>
        {scopeKind === "unit" && (
          <Select value={unitCode} onValueChange={setUnitCode}>
            <SelectTrigger aria-label="หน่วยงาน" aria-invalid={fe?.scope ? true : undefined} aria-describedby={fe?.scope ? "assign-scope-error" : undefined}><SelectValue placeholder="เลือกหน่วยงาน" /></SelectTrigger>
            <SelectContent>
              {units.map((u) => <SelectItem key={u.code} value={u.code}>{u.nameTh}</SelectItem>)}
            </SelectContent>
          </Select>
        )}
        {fe?.scope && <p id="assign-scope-error" className="text-sm text-destructive">{fe.scope[0]}</p>}
      </fieldset>
      <Field id="assign-reason" label="เหตุผล" help="จำเป็นต้องกรอก บันทึกไว้ในประวัติการเปลี่ยนสิทธิ์" error={fe?.reason?.[0]}>
        <Textarea name="reason" maxLength={500} />
      </Field>
    </FormDialog>
  );
}
