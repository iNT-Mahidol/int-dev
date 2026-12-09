import { beforeEach, describe, expect, it, vi } from "vitest";

const m = vi.hoisted(() => ({ requireActor: vi.fn(), revalidatePath: vi.fn(), useCase: vi.fn() }));
vi.mock("next/cache", () => ({ revalidatePath: m.revalidatePath }));
vi.mock("@/domains/identity/infrastructure/auth/require-actor", () => ({ requireActor: m.requireActor }));
vi.mock("../use-cases/rbac", () =>
  Object.fromEntries(["assignRole", "revokeRole", "deactivateUser", "reactivateUser", "updateRoleGrants", "createRole", "updateRole"].map((k) => [k, (...a: unknown[]) => m.useCase(k, ...a)])),
);

const actions = await import("./rbac");
const actor = { userId: "a1" };

beforeEach(() => vi.clearAllMocks());

describe("server action ของ RBAC", () => {
  it.each([
    ["assignRoleAction", "assignRole"],
    ["revokeRoleAction", "revokeRole"],
    ["deactivateUserAction", "deactivateUser"],
    ["reactivateUserAction", "reactivateUser"],
    ["updateRoleGrantsAction", "updateRoleGrants"],
    ["createRoleAction", "createRole"],
    ["updateRoleAction", "updateRole"],
  ] as const)("%s: requireActor แล้วส่งต่อ use-case %s และ revalidate", async (action, useCase) => {
    m.requireActor.mockResolvedValue({ ok: true, value: actor });
    m.useCase.mockResolvedValue({ ok: true, value: 1 });
    expect(await actions[action]({ x: 1 })).toEqual({ ok: true, value: 1 });
    expect(m.useCase).toHaveBeenCalledWith(useCase, actor, { x: 1 });
    expect(m.revalidatePath).toHaveBeenCalledWith("/admin", "layout");
  });

  it("use-case ไม่ผ่าน: คืนผลเดิมและไม่ revalidate", async () => {
    m.requireActor.mockResolvedValue({ ok: true, value: actor });
    m.useCase.mockResolvedValue({ ok: false, code: "FORBIDDEN" });
    expect(await actions.revokeRoleAction({})).toEqual({ ok: false, code: "FORBIDDEN" });
    expect(m.revalidatePath).not.toHaveBeenCalled();
  });

  it("ไม่ได้ login: ไม่เรียก use-case และไม่ revalidate", async () => {
    m.requireActor.mockResolvedValue({ ok: false, code: "UNAUTHENTICATED" });
    expect(await actions.assignRoleAction({})).toEqual({ ok: false, code: "UNAUTHENTICATED" });
    expect(m.useCase).not.toHaveBeenCalled();
    expect(m.revalidatePath).not.toHaveBeenCalled();
  });
});
