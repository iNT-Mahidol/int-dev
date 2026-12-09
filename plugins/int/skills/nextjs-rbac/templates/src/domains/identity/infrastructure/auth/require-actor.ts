import "server-only";
import type { Actor } from "@/domains/identity/domain/types";
import { loadActor } from "@/domains/identity/infrastructure/db-functions/actor";
import { err, ok, type Result } from "@/shared/result";
import { getSessionUser } from "./session";

// บรรทัดแรกของทุก action และ route handler (actions.md) ไม่ตรวจ permission ที่นี่ use-case ตรวจ
export async function requireActor(): Promise<Result<Actor>> {
  const user = await getSessionUser();
  if (!user) return err("UNAUTHENTICATED");
  const actor = await loadActor(user.id);
  return actor ? ok(actor) : err("UNAUTHENTICATED");
}
