import type { ErrorCode } from "@/shared/result";

export type ActionResult<T = unknown> =
  | { ok: true; value: T }
  | { ok: false; code: ErrorCode; message?: string; fieldErrors?: Record<string, string[]> };

const FALLBACK: Record<ErrorCode, string> = {
  VALIDATION: "ข้อมูลไม่ครบหรือไม่ถูกต้อง ตรวจช่องที่แจ้งไว้",
  UNAUTHENTICATED: "หมดเวลาเข้าสู่ระบบ เข้าสู่ระบบใหม่แล้วลองอีกครั้ง",
  FORBIDDEN: "ไม่มีสิทธิ์ทำรายการนี้",
  NOT_FOUND: "ไม่พบข้อมูลนี้ อาจถูกเปลี่ยนไปแล้ว โหลดหน้าใหม่แล้วลองอีกครั้ง",
  CONFLICT: "ข้อมูลนี้มีอยู่แล้วหรือถูกเปลี่ยนไปแล้ว โหลดหน้าใหม่แล้วลองอีกครั้ง",
  INVARIANT: "ทำรายการนี้ไม่ได้",
  UNEXPECTED: "ทำรายการไม่สำเร็จ ลองอีกครั้ง",
};

export function errorText(r: { code: ErrorCode; message?: string }) {
  return r.message ?? FALLBACK[r.code];
}

export class ResultError extends Error {
  constructor(readonly result: Extract<ActionResult, { ok: false }>) {
    super(errorText(result));
  }
}

// ให้ runAction แสดง toast error เมื่อ Result ไม่ ok (runAction ฟังแค่ promise reject) ผู้เรียก catch แล้วอ่าน e.result
export async function unwrap<T>(promise: Promise<ActionResult<T>>): Promise<T> {
  const r = await promise;
  if (!r.ok) throw new ResultError(r);
  return r.value;
}

export function failure(e: unknown): Extract<ActionResult, { ok: false }> {
  return e instanceof ResultError ? e.result : { ok: false, code: "UNEXPECTED" };
}
