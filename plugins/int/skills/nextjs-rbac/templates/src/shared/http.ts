import type { Result } from "./result";

// route handler แปลง Result เป็น HTTP (actions.md) ใช้เฉพาะเมื่อโปรเจกต์ยังไม่มี
const STATUS = { VALIDATION: 400, UNAUTHENTICATED: 401, FORBIDDEN: 403, NOT_FOUND: 404, CONFLICT: 409, INVARIANT: 422, UNEXPECTED: 500 } as const;

export function toResponse<T>(result: Result<T>): Response {
  // ผลอาจมีข้อมูลส่วนบุคคล ห้าม cache (data-protection.md)
  const headers = { "cache-control": "no-store" };
  if (result.ok) return Response.json(result.value, { headers });
  return Response.json(result, { status: STATUS[result.code], headers });
}
