"use client";
import { useEffect } from "react";
import { errorText, type ActionResult } from "./result";

type Failure = Extract<ActionResult, { ok: false }>;
const FOCUSABLE = "input:not([disabled]),textarea:not([disabled]),button:not([disabled]),[tabindex]";

// error ที่ไม่ผูกกับช่องในฟอร์ม (react-hook-form.md): code อื่นที่ไม่ใช่ VALIDATION หรือ fieldErrors ของ key ที่ไม่มีช่อง
export function FormError({ id, result, fields }: { id: string; result: Failure | null; fields: readonly string[] }) {
  if (!result) return null;
  const other = result.fieldErrors ? Object.entries(result.fieldErrors).filter(([k]) => !fields.includes(k)).flatMap(([, v]) => v) : [errorText(result)];
  if (other.length === 0) return null;
  return (
    <div id={id} role="alert" tabIndex={-1} className="rounded-md border border-destructive p-3 text-sm text-destructive outline-hidden">
      {other.join(" ")}
    </div>
  );
}

// submit ไม่ผ่าน: โฟกัสช่องแรกที่ผิด ไม่มีช่องให้โฟกัสกล่อง error ด้านบน
export function useFocusError(result: Failure | null, fieldIds: Record<string, string>, alertId: string) {
  useEffect(() => {
    if (!result) return;
    const key = Object.keys(fieldIds).find((k) => result.fieldErrors?.[k]);
    focusById(key ? fieldIds[key] : alertId);
  }, [result, fieldIds, alertId]);
}

// โฟกัส element ตาม id หรือตัวแรกข้างในที่โฟกัสได้ (เช่น radio ตัวแรกที่ไม่ disabled)
export function focusById(id: string) {
  const el = document.getElementById(id);
  const target = el?.matches(FOCUSABLE) ? el : el?.querySelector<HTMLElement>(FOCUSABLE);
  target?.focus();
}
