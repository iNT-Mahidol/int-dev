"use client";
import { zodResolver } from "@hookform/resolvers/zod";
import { InfoIcon } from "lucide-react";
import { useEffect, useState, useTransition } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import type { z } from "zod";
import { Field } from "@/components/int/field";
import { FormDialog } from "@/components/int/form-dialog";
import { runAction } from "@/components/lib/action";
import { Textarea } from "@/components/ui/input";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { assignRoleAction } from "@/domains/identity/application/actions/rbac";
import { assignRoleSchema } from "@/domains/identity/application/validation/rbac";
import { ALL_SCOPE } from "@/domains/identity/domain/permissions";
import type { AssignOptions } from "@/domains/identity/application/use-cases/admin-queries";
import { focusById } from "../form-error";
import { errorText, failure, unwrap } from "../result";

type Input = z.input<typeof assignRoleSchema>;
const FIELD_IDS = { roleCode: "assign-role", scope: "assign-scope", reason: "assign-reason" } as const;
const FIELDS = Object.keys(FIELD_IDS) as (keyof typeof FIELD_IDS)[];
const UNIT_ID = "assign-scope-unit";

function summary(perms: string[]) {
  if (perms.length === 0) return "ยังไม่มีสิทธิ์";
  return perms.length <= 3 ? `${perms.length} สิทธิ์: ${perms.join(", ")}` : `${perms.length} สิทธิ์ รวม ${perms.slice(0, 2).join(", ")}`;
}

// มอบบทบาท: react-hook-form + zodResolver ใช้ schema เดียวกับ use-case ไม่เชื่อค่า disabled ฝั่ง client (react-hook-form.md)
export function AssignRoleForm({ open, onOpenChange, user, options }: { open: boolean; onOpenChange: (open: boolean) => void; user: { id: string; name: string }; options: AssignOptions }) {
  const [pending, startTransition] = useTransition();
  const blank: Input = { userId: user.id, roleCode: "", scope: "", reason: "" };
  const form = useForm<Input, unknown, z.output<typeof assignRoleSchema>>({ resolver: zodResolver(assignRoleSchema), defaultValues: blank });
  const errors = form.formState.errors;
  // "ทั้งองค์กร"/"เฉพาะหน่วยงาน" เป็นสถานะของหน้าจอ ค่าที่ส่งคือ scope (ALL_SCOPE หรือรหัสหน่วยงาน)
  const [scopeKind, setScopeKind] = useState<"" | "all" | "unit">("");
  const units = options.units.filter((u) => u.code !== ALL_SCOPE);
  const canAll = options.units.some((u) => u.code === ALL_SCOPE);
  const scope = useWatch({ control: form.control, name: "scope" });
  // error ที่ไม่ผูกกับช่องและไม่มีช่องที่ผิด: โฟกัสกล่อง alert (ช่องที่ผิด RHF โฟกัสเองผ่าน field.ref)
  const rootError = errors.root?.server;
  useEffect(() => {
    if (rootError && !FIELDS.some((k) => form.getFieldState(k).error)) focusById("assign-error");
  }, [rootError, form]);
  // permission แรกที่ผู้มอบไม่ได้ถือในขอบเขตที่เลือก ยังไม่เลือกขอบเขต: ปิดเฉพาะบทบาทที่เกินทุกขอบเขต
  const missingFor = (r: AssignOptions["roles"][number]) => {
    if (scope) return r.missing[scope] ?? null;
    const all = Object.values(r.missing);
    return all.length > 0 && all.every(Boolean) ? all[0] : null;
  };

  function reset(next: boolean) {
    if (!next) {
      form.reset(blank);
      setScopeKind("");
    }
    onOpenChange(next);
  }

  const submit = form.handleSubmit(
    (input) =>
      startTransition(async () => {
        try {
          await runAction(unwrap(assignRoleAction(input)), { loading: "กำลังมอบบทบาท…", success: "มอบบทบาทแล้ว" });
          reset(false);
        } catch (e) {
          const r = failure(e);
          // VALIDATION เข้าช่องด้วย setError ที่ไม่มีช่อง (และ code อื่น) ไป root.server
          FIELDS.filter((k) => r.fieldErrors?.[k]).forEach((k, i) => form.setError(k, { type: "server", message: r.fieldErrors![k][0] }, { shouldFocus: i === 0 }));
          const other = r.fieldErrors ? Object.entries(r.fieldErrors).filter(([k]) => !(k in FIELD_IDS)).flatMap(([, v]) => v) : [errorText(r)];
          if (other.length > 0) form.setError("root.server", { type: r.code, message: other.join(" ") });
        }
      }),
  );

  return (
    <FormDialog
      open={open}
      onOpenChange={reset}
      title={`มอบบทบาทให้ ${user.name}`}
      description="บทบาทใหม่มีผลทันทีที่บันทึก และถูกบันทึกในประวัติพร้อมเหตุผล"
      submitLabel="มอบบทบาท"
      pending={pending}
      onSubmit={() => void submit()}
    >
      {errors.root?.server && (
        <div id="assign-error" role="alert" tabIndex={-1} className="rounded-md border border-destructive p-3 text-sm text-destructive outline-hidden">
          {errors.root.server.message}
        </div>
      )}
      <p className="text-sm text-muted-foreground">แสดงเฉพาะบทบาทที่อยู่ในสิทธิ์ของคุณ คุณมอบได้เฉพาะสิทธิ์ที่คุณถืออยู่ และในขอบเขตไม่เกินขอบเขตของคุณ</p>
      <fieldset className="flex flex-col gap-2">
        <legend id="assign-role-label" className="mb-2 text-sm font-medium">บทบาท</legend>
        <Controller control={form.control} name="roleCode" render={({ field }) => (
        <RadioGroup ref={(el) => field.ref(el && { focus: () => focusById(FIELD_IDS.roleCode) })} id="assign-role" aria-labelledby="assign-role-label" value={field.value} onValueChange={field.onChange} onBlur={field.onBlur} aria-invalid={errors.roleCode ? true : undefined} aria-describedby={errors.roleCode ? "assign-role-error" : undefined}>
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
        )} />
        {errors.roleCode && <p id="assign-role-error" className="text-sm text-destructive">{errors.roleCode.message}</p>}
      </fieldset>
      <fieldset className="flex flex-col gap-2">
        <legend id="assign-scope-label" className="mb-2 text-sm font-medium">
          ขอบเขต <span className="font-normal text-muted-foreground">(ต้องเลือก ไม่มีค่าเริ่มต้น)</span>
        </legend>
        <Controller control={form.control} name="scope" render={({ field }) => (
        <>
        <RadioGroup ref={(el) => field.ref(el && { focus: () => focusById(document.getElementById(UNIT_ID) ? UNIT_ID : FIELD_IDS.scope) })} onBlur={field.onBlur} id="assign-scope" aria-labelledby="assign-scope-label" value={scopeKind} onValueChange={(v) => { setScopeKind(v as "all" | "unit"); field.onChange(v === "all" ? ALL_SCOPE : ""); }} aria-invalid={errors.scope ? true : undefined} aria-describedby={errors.scope ? "assign-scope-error" : undefined} className="flex flex-wrap gap-4">
          {canAll && (
            <label className="inline-flex items-center gap-2 text-sm"><RadioGroupItem value="all" />ทั้งองค์กร</label>
          )}
          {units.length > 0 && (
            <label className="inline-flex items-center gap-2 text-sm"><RadioGroupItem value="unit" />เฉพาะหน่วยงาน</label>
          )}
        </RadioGroup>
        {scopeKind === "unit" && (
          <Select value={field.value} onValueChange={field.onChange}>
            <SelectTrigger id={UNIT_ID} onBlur={field.onBlur} aria-label="หน่วยงาน" aria-invalid={errors.scope ? true : undefined} aria-describedby={errors.scope ? "assign-scope-error" : undefined}><SelectValue placeholder="เลือกหน่วยงาน" /></SelectTrigger>
            <SelectContent>
              {units.map((u) => <SelectItem key={u.code} value={u.code}>{u.nameTh}</SelectItem>)}
            </SelectContent>
          </Select>
        )}
        </>
        )} />
        {errors.scope && <p id="assign-scope-error" className="text-sm text-destructive">{errors.scope.message}</p>}
      </fieldset>
      <Field id="assign-reason" label="เหตุผล" help="จำเป็นต้องกรอก บันทึกไว้ในประวัติการเปลี่ยนสิทธิ์" error={errors.reason?.message}>
        <Textarea {...form.register("reason")} maxLength={500} />
      </Field>
    </FormDialog>
  );
}
