import "server-only";

// log แบบมีโครงสร้างของ FORBIDDEN/NOT_FOUND จากสิทธิ์ (authz.md) ไม่มีข้อมูลส่วนบุคคล
// shortcut: เขียนลง stderr เป็น JSON, เปลี่ยนเป็น logger ของโปรเจกต์เมื่อ plan ตัดสินเรื่อง logging แล้ว
export function logAccessDenied(entry: { actorId: string; permission: string; resource: string; result: "FORBIDDEN" | "NOT_FOUND" }) {
  process.stderr.write(`${JSON.stringify({ event: "access_denied", at: new Date().toISOString(), ...entry })}\n`);
}
