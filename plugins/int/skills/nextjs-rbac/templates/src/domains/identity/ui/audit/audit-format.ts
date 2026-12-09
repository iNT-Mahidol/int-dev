// แปลงแถว audit (เก็บแค่ id/code) เป็นข้อความบนหน้าจอ ชื่อมาจาก lookup ที่ use-case ส่งมา
export type AuditRow = {
  id: string;
  action: string;
  targetType: string;
  targetRef: string;
  before: unknown;
  after: unknown;
  reason: string;
  createdAt: Date;
  createdBy: { name: string };
};
export type Lookup = { userNames: Record<string, string>; roleNames: Record<string, string>; unitNames: Record<string, string> };

export const ACTION_LABEL: Record<string, string> = {
  "user_role.create": "มอบบทบาท",
  "user_role.delete": "เพิกถอนบทบาท",
  "role.grants.set": "แก้สิทธิ์ของบทบาท",
  "role.create": "เพิ่มบทบาท",
  "role.update": "แก้บทบาท",
  "user.disable": "ปิดใช้บัญชี",
  "user.enable": "เปิดใช้บัญชี",
};

type Obj = Record<string, unknown>;
const obj = (v: unknown): Obj => (v && typeof v === "object" ? (v as Obj) : {});
const str = (v: unknown) => (typeof v === "string" ? v : "");
const perms = (v: unknown) => (Array.isArray(obj(v).permissions) ? (obj(v).permissions as unknown[]).filter((p): p is string => typeof p === "string") : []);

export function targetLabel(r: AuditRow, l: Lookup) {
  if (r.targetType === "role") return `${l.roleNames[r.targetRef] ?? r.targetRef} (${r.targetRef})`;
  const userId = r.targetType === "user" ? r.targetRef : str(obj(r.after).userId) || str(obj(r.before).userId);
  return l.userNames[userId] ?? userId;
}

function assignment(v: unknown, l: Lookup) {
  const o = obj(v);
  const role = str(o.roleCode);
  const unit = str(o.scope);
  return `${l.roleNames[role] ?? role} · ${l.unitNames[unit] ?? unit}`;
}

function status(v: unknown) {
  return str(obj(v).status) === "active" ? "ใช้งาน" : "ปิดใช้";
}

function roleState(v: unknown) {
  const o = obj(v);
  return [typeof o.nameTh === "string" ? o.nameTh : null, o.isActive === false ? "ปิดใช้" : "ใช้งาน"].filter(Boolean).join(" · ");
}

// ค่าเดิม → ค่าใหม่ ฝั่งที่ไม่มีค่าเขียน "ไม่มี"
export function changeLabel(r: AuditRow, l: Lookup): { from: string; to: string } {
  switch (r.action) {
    case "user_role.create":
      return { from: "ไม่มี", to: assignment(r.after, l) };
    case "user_role.delete":
      return { from: assignment(r.before, l), to: "ไม่มี" };
    case "role.grants.set": {
      const before = new Set(perms(r.before));
      const after = new Set(perms(r.after));
      const added = [...after].filter((p) => !before.has(p));
      const removed = [...before].filter((p) => !after.has(p));
      if (added.length + removed.length === 0) return { from: "ไม่เปลี่ยน", to: "ไม่เปลี่ยน" };
      return {
        from: [...added.map((p) => `ไม่มี ${p}`), ...removed.map((p) => `มี ${p}`)].join(", "),
        to: [...added.map((p) => `มี ${p}`), ...removed.map((p) => `ไม่มี ${p}`)].join(", "),
      };
    }
    case "role.create":
      return { from: "ไม่มี", to: str(obj(r.after).nameTh) };
    case "role.update":
      return { from: roleState(r.before), to: roleState(r.after) };
    case "user.disable": {
      const n = obj(r.after).revokedSessions;
      return { from: status(r.before), to: typeof n === "number" ? `ปิดใช้ · เพิกถอน session ${n} รายการ` : "ปิดใช้" };
    }
    case "user.enable":
      return { from: status(r.before), to: status(r.after) };
    default:
      return { from: JSON.stringify(r.before ?? null), to: JSON.stringify(r.after ?? null) };
  }
}
