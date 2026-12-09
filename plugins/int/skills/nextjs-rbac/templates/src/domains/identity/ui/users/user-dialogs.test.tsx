// @vitest-environment jsdom
import { cleanup, render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, describe, expect, it, vi } from "vitest";
import { ALL_SCOPE } from "@/domains/identity/domain/permissions";
import { assignRoleSchema } from "@/domains/identity/application/validation/rbac";
import { LAST_SUPER_ADMIN } from "@/domains/identity/domain/policies/grant-guard";
import { validationError } from "@/shared/validation";
import { AssignRoleForm } from "./assign-role-form";
import { UserDetail } from "./user-detail";

// action จริงเรียก requireActor และฐานข้อมูล ในเทสต์นี้ใช้ schema จริงตรวจ input แทน
const actions = vi.hoisted(() => ({
  assignRoleAction: vi.fn(),
  deactivateUserAction: vi.fn(),
  reactivateUserAction: vi.fn(),
  revokeRoleAction: vi.fn(),
}));
vi.mock("@/domains/identity/application/actions/rbac", () => actions);
vi.mock("sonner", () => ({ toast: { promise: vi.fn() } }));

globalThis.ResizeObserver ??= class {
  observe() {}
  unobserve() {}
  disconnect() {}
} as unknown as typeof ResizeObserver;

afterEach(() => {
  cleanup();
  vi.clearAllMocks();
});

const options = {
  units: [{ code: "all", nameTh: "ทั้งองค์กร" }, { code: "unit-a", nameTh: "หน่วย ก" }],
  roles: [
    { code: "viewer", nameTh: "ผู้ดู", permissions: ["project:read"] as const, superAdmin: false, missing: { all: null, "unit-a": null } },
    { code: "approver", nameTh: "ผู้อนุมัติ", permissions: ["project:write"] as const, superAdmin: false, missing: { all: "project:write", "unit-a": "project:write" } },
  ],
};

describe("AssignRoleForm", () => {
  it("บทบาทที่เกินสิทธิ์ผู้มอบเลือกไม่ได้และบอกเหตุผล", () => {
    render(<AssignRoleForm open onOpenChange={() => {}} user={{ id: "u1", name: "มานี" }} options={options as never} />);
    expect(screen.getByRole("radio", { name: /ผู้อนุมัติ/ })).toHaveProperty("disabled", true);
    expect(screen.getByText(/เกินสิทธิ์ของคุณ: บทบาทนี้มี project:write/)).toBeTruthy();
    expect(screen.getByRole("radio", { name: /ผู้ดู/ })).toHaveProperty("disabled", false);
  });

  it("ขอบเขตไม่มีค่าเริ่มต้น ส่งโดยไม่เลือกได้ error ใต้ช่องขอบเขต", async () => {
    actions.assignRoleAction.mockImplementation(async (input: unknown) => {
      const p = assignRoleSchema.safeParse(input);
      return p.success ? { ok: true, value: { id: "x" } } : validationError(p.error);
    });
    const user = userEvent.setup();
    render(<AssignRoleForm open onOpenChange={() => {}} user={{ id: "u1", name: "มานี" }} options={options as never} />);
    expect(screen.getByRole("radio", { name: "ทั้งองค์กร" }).getAttribute("aria-checked")).toBe("false");
    await user.click(screen.getByRole("radio", { name: /ผู้ดู/ }));
    await user.type(screen.getByLabelText("เหตุผล"), "เริ่มงาน");
    await user.click(screen.getByRole("button", { name: "มอบบทบาท" }));
    await waitFor(() => expect(screen.getByText("เลือกขอบเขต")).toBeTruthy());
    // โฟกัสไปช่องแรกที่ผิด (ขอบเขต) และช่องนั้นบอกว่าผิด
    await waitFor(() => expect(document.activeElement).toBe(screen.getByRole("radio", { name: "ทั้งองค์กร" })));
    expect(document.getElementById("assign-scope")?.getAttribute("aria-invalid")).toBe("true");
    // zodResolver ตรวจก่อนส่ง จึงไม่เรียก action
    expect(actions.assignRoleAction).not.toHaveBeenCalled();
  });

  it("ระหว่างส่งปุ่มถูกปิด ปิด dialog แล้วฟอร์มกลับเป็นค่าว่าง", async () => {
    // React รวม async transition ที่ค้างไว้ด้วยกัน จึงต้อง resolve ก่อนจบ test
    let finish!: (v: unknown) => void;
    actions.assignRoleAction.mockReturnValueOnce(new Promise((r) => (finish = r)));
    const onOpenChange = vi.fn();
    const user = userEvent.setup();
    const ui = (n: string) => <AssignRoleForm open onOpenChange={onOpenChange} user={{ id: "u1", name: n }} options={options as never} />;
    render(ui("มานี"));
    await user.click(screen.getByRole("radio", { name: /ผู้ดู/ }));
    await user.click(screen.getByRole("radio", { name: "ทั้งองค์กร" }));
    await user.type(screen.getByLabelText("เหตุผล"), "เริ่มงาน");
    await user.click(screen.getByRole("button", { name: "มอบบทบาท" }));
    await waitFor(() => expect(screen.getByRole("button", { name: "กำลังมอบบทบาท…" })).toHaveProperty("disabled", true));
    finish({ ok: false, code: "CONFLICT" });
    await waitFor(() => expect(screen.getByRole("button", { name: "มอบบทบาท" })).toHaveProperty("disabled", false));
    cleanup();
    // ปิดด้วยปุ่มยกเลิก: ค่าที่กรอกและขอบเขตถูกล้าง
    const second = render(ui("มานี"));
    await user.click(screen.getByRole("radio", { name: /ผู้ดู/ }));
    await user.click(screen.getByRole("radio", { name: "ทั้งองค์กร" }));
    await user.type(screen.getByLabelText("เหตุผล"), "เริ่มงาน");
    await user.click(screen.getByRole("button", { name: "ยกเลิก" }));
    expect(onOpenChange).toHaveBeenLastCalledWith(false);
    second.rerender(ui("มานี"));
    expect(screen.getByLabelText("เหตุผล")).toHaveProperty("value", "");
    expect(screen.getByRole("radio", { name: "ทั้งองค์กร" }).getAttribute("aria-checked")).toBe("false");
    expect(screen.getByRole("radio", { name: /ผู้ดู/ }).getAttribute("aria-checked")).toBe("false");
  });

  it("error จาก server: fieldErrors ลงใต้ช่อง code อื่นขึ้นกล่อง alert", async () => {
    actions.assignRoleAction.mockResolvedValueOnce({ ok: false, code: "VALIDATION", fieldErrors: { reason: ["เหตุผลยาวเกิน"] } });
    actions.assignRoleAction.mockResolvedValueOnce({ ok: false, code: "CONFLICT" });
    const user = userEvent.setup();
    render(<AssignRoleForm open onOpenChange={() => {}} user={{ id: "u1", name: "มานี" }} options={options as never} />);
    await user.click(screen.getByRole("radio", { name: /ผู้ดู/ }));
    await user.click(screen.getByRole("radio", { name: "ทั้งองค์กร" }));
    await user.type(screen.getByLabelText("เหตุผล"), "เริ่มงาน");
    await user.click(screen.getByRole("button", { name: "มอบบทบาท" }));
    await waitFor(() => expect(screen.getByText("เหตุผลยาวเกิน")).toBeTruthy());
    expect(actions.assignRoleAction).toHaveBeenCalledWith({ userId: "u1", roleCode: "viewer", scope: ALL_SCOPE, reason: "เริ่มงาน" });
    await waitFor(() => expect(document.activeElement).toBe(screen.getByLabelText("เหตุผล")));
    await user.click(screen.getByRole("button", { name: "มอบบทบาท" }));
    await waitFor(() => expect(screen.getByRole("alert").textContent).toBe("ข้อมูลนี้มีอยู่แล้วหรือถูกเปลี่ยนไปแล้ว โหลดหน้าใหม่แล้วลองอีกครั้ง"));
    expect(document.activeElement).toBe(screen.getByRole("alert"));
  });
});

const detail = (lastSuperAdmin: boolean) => ({
  user: {
    id: "u2",
    name: "สมชาย",
    email: "somchai@example.com",
    status: "active" as const,
    createdAt: new Date("2026-01-01"),
    providers: ["credential"],
    lastLoginAt: null,
    openSessions: 1,
    assignments: [],
  },
  self: false,
  history: null,
  canAssign: false,
  revocable: [],
  canSetStatus: true,
  lastSuperAdmin,
});

const superRow = { id: "ur1", roleCode: "super_admin", unitCode: "all", createdAt: new Date("2026-01-01"), role: { nameTh: "ผู้ดูแลระบบสูงสุด" }, unit: { nameTh: "ทั้งองค์กร" }, createdBy: null, reason: null };

describe("ปิดใช้บัญชีและเพิกถอน", () => {
  it("ผู้ดูแลระบบสูงสุดคนสุดท้าย: มีแค่ปุ่มรับทราบ ไม่มีปุ่มยืนยัน", async () => {
    const user = userEvent.setup();
    render(<UserDetail data={detail(true) as never} assignOptions={null} />);
    await user.click(screen.getByRole("button", { name: "ปิดใช้บัญชี" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(dialog.textContent).toContain("ปิดใช้บัญชี สมชาย ไม่ได้");
    expect(screen.getAllByRole("button").filter((b) => dialog.contains(b)).map((b) => b.textContent)).toEqual(["รับทราบ"]);
    expect(actions.deactivateUserAction).not.toHaveBeenCalled();
  });

  it("server ตอบว่าเป็นคนสุดท้าย (ข้อมูลบนหน้าเก่า): เปิดกล่องเดียวกันแทน", async () => {
    actions.deactivateUserAction.mockResolvedValue({ ok: false, code: "INVARIANT", message: LAST_SUPER_ADMIN });
    const user = userEvent.setup();
    render(<UserDetail data={detail(false) as never} assignOptions={null} />);
    await user.click(screen.getByRole("button", { name: "ปิดใช้บัญชี" }));
    await user.type(await screen.findByLabelText("เหตุผล"), "ลาออก");
    const confirm = screen.getAllByRole("button", { name: "ปิดใช้บัญชี" }).at(-1)!;
    await user.click(confirm);
    await waitFor(() => expect(screen.getByText("ปิดใช้บัญชี สมชาย ไม่ได้")).toBeTruthy());
    expect(actions.deactivateUserAction).toHaveBeenCalledWith({ userId: "u2", reason: "ลาออก" });
  });

  it("เพิกถอนบทบาทของผู้ดูแลระบบสูงสุดคนสุดท้าย: กล่องรับทราบ ไม่เรียก action", async () => {
    const user = userEvent.setup();
    render(<UserDetail data={{ ...detail(true), revocable: ["ur1"], user: { ...detail(true).user, assignments: [superRow] } } as never} assignOptions={null} />);
    await user.click(screen.getByRole("button", { name: "เพิกถอน ผู้ดูแลระบบสูงสุด · ทั้งองค์กร" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(dialog.textContent).toContain("เพิกถอนบทบาทของ สมชาย ไม่ได้");
    expect(screen.getAllByRole("button").filter((b) => dialog.contains(b)).map((b) => b.textContent)).toEqual(["รับทราบ"]);
    expect(actions.revokeRoleAction).not.toHaveBeenCalled();
  });

  it("server ตอบว่าเป็นคนสุดท้ายตอนเพิกถอน: เปิดกล่องเดียวกัน", async () => {
    actions.revokeRoleAction.mockResolvedValue({ ok: false, code: "INVARIANT", message: LAST_SUPER_ADMIN });
    const user = userEvent.setup();
    render(<UserDetail data={{ ...detail(false), revocable: ["ur1"], user: { ...detail(false).user, assignments: [superRow] } } as never} assignOptions={null} />);
    await user.click(screen.getByRole("button", { name: "เพิกถอน ผู้ดูแลระบบสูงสุด · ทั้งองค์กร" }));
    await user.type(await screen.findByLabelText("เหตุผล"), "เปลี่ยนคน");
    await user.click(screen.getByRole("button", { name: "เพิกถอน" }));
    await waitFor(() => expect(screen.getByText("เพิกถอนบทบาทของ สมชาย ไม่ได้")).toBeTruthy());
    expect(actions.revokeRoleAction).toHaveBeenCalledWith({ userRoleId: "ur1", reason: "เปลี่ยนคน" });
  });
});
