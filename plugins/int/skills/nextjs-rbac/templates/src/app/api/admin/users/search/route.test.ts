import { beforeEach, describe, expect, it, vi } from "vitest";

const m = vi.hoisted(() => ({ requireActor: vi.fn(), listUsers: vi.fn() }));
vi.mock("@/domains/identity/infrastructure/auth/require-actor", () => ({ requireActor: m.requireActor }));
vi.mock("@/domains/identity/application/use-cases/admin-queries", () => ({ listUsers: m.listUsers }));

const { POST } = await import("./route");
const post = (body: string) => POST(new Request("http://localhost/api/admin/users/search", { method: "POST", body, headers: { "content-type": "application/json" } }));

beforeEach(() => vi.clearAllMocks());

describe("POST /api/admin/users/search", () => {
  it("ไม่ได้ login ได้ 401 และไม่เรียก use-case", async () => {
    m.requireActor.mockResolvedValue({ ok: false, code: "UNAUTHENTICATED" });
    expect((await post("{}")).status).toBe(401);
    expect(m.listUsers).not.toHaveBeenCalled();
  });

  it("ส่ง actor และ body ให้ use-case แล้วแปลง Result เป็น HTTP", async () => {
    m.requireActor.mockResolvedValue({ ok: true, value: { userId: "a1" } });
    m.listUsers.mockResolvedValue({ ok: false, code: "FORBIDDEN" });
    const res = await post('{"q":"มานี"}');
    expect(res.status).toBe(403);
    expect(res.headers.get("cache-control")).toBe("no-store");
    expect(m.listUsers).toHaveBeenCalledWith({ userId: "a1" }, { q: "มานี" });
  });

  it("body ที่ไม่ใช่ JSON ส่งต่อเป็น {} ให้ use-case ตัดสิน", async () => {
    m.requireActor.mockResolvedValue({ ok: true, value: { userId: "a1" } });
    m.listUsers.mockResolvedValue({ ok: true, value: { rows: [], total: 0 } });
    expect((await post("not json")).status).toBe(200);
    expect(m.listUsers).toHaveBeenCalledWith({ userId: "a1" }, {});
  });

  it("body ที่ไม่ใช่ object ได้ 400 จาก VALIDATION ของ use-case", async () => {
    m.requireActor.mockResolvedValue({ ok: true, value: { userId: "a1" } });
    m.listUsers.mockResolvedValue({ ok: false, code: "VALIDATION", fieldErrors: { "": ["Invalid input"] } });
    for (const body of ["[]", '"x"']) expect((await post(body)).status).toBe(400);
    expect(m.listUsers.mock.calls.map((c) => c[1])).toEqual([[], "x"]);
  });
});
