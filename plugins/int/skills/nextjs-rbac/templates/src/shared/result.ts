export type ErrorCode = "VALIDATION" | "UNAUTHENTICATED" | "FORBIDDEN" | "NOT_FOUND" | "CONFLICT" | "INVARIANT" | "UNEXPECTED";
export type Result<T> = { ok: true; value: T } | { ok: false; code: ErrorCode; message?: string };
export const ok = <T>(value: T): Result<T> => ({ ok: true, value });
export const err = (code: ErrorCode, message?: string): Result<never> => ({ ok: false, code, message });
