import { listUsers } from "@/domains/identity/application/use-cases/admin-queries";
import { requireActor } from "@/domains/identity/infrastructure/auth/require-actor";
import { toResponse } from "@/shared/http";

// ค้นชื่อหรืออีเมลผ่าน POST เพราะห้ามข้อมูลส่วนบุคคลใน query string (app-router.md) และ Server Action ใช้กับ mutation เท่านั้น
export async function POST(request: Request) {
  const actor = await requireActor();
  if (!actor.ok) return toResponse(actor);
  const body: unknown = await request.json().catch(() => ({}));
  return toResponse(await listUsers(actor.value, body));
}
