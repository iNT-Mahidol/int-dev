// @vitest-environment jsdom
import { cleanup, render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, describe, expect, it, vi } from "vitest";
import { RolesMatrix } from "./roles-matrix";

const actions = vi.hoisted(() => ({ updateRoleGrantsAction: vi.fn(), createRoleAction: vi.fn(), updateRoleAction: vi.fn() }));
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

// ผู้แก้ถือ admin และมีทุกสิทธิ์ทั้งองค์กรยกเว้น user:manage (super-admin-only)
const data = {
  roles: [
    { code: "super_admin", nameTh: "ผู้ดูแลระบบสูงสุด", isActive: true, permissions: [], activeUsers: 1 },
    { code: "admin", nameTh: "ผู้ดูแล", isActive: true, permissions: ["project:read"], activeUsers: 2 },
    { code: "viewer", nameTh: "ผู้ดู", isActive: true, permissions: ["project:read"], activeUsers: 3 },
  ],
  heldRoles: ["admin"],
  grants: ["project:read", "project:write", "user:read", "role:assign", "role:manage", "audit:read"],
};
const box = (name: string) => screen.getByRole("checkbox", { name });

describe("RolesMatrix", () => {
  it("ล็อกคอลัมน์ super admin, บทบาทที่ตัวเองถือ และแถว super-admin-only", () => {
    render(<RolesMatrix data={data as never} />);
    expect(box("ดูโครงการ ของ ผู้ดูแลระบบสูงสุด")).toHaveProperty("disabled", true);
    expect(box("ดูโครงการ ของ ผู้ดูแล")).toHaveProperty("disabled", true);
    expect(screen.getByText("บทบาทของคุณ · แก้ไม่ได้")).toBeTruthy();
    expect(box("ปิดและเปิดใช้บัญชี ของ ผู้ดู")).toHaveProperty("disabled", true);
    expect(screen.getByText("ให้ได้เฉพาะผู้ดูแลระบบสูงสุด")).toBeTruthy();
    expect(box("ดูโครงการ ของ ผู้ดู")).toHaveProperty("disabled", false);
  });

  it("เพิ่มสิทธิ์อ่อนไหว: เตือนก่อน แล้วส่ง acknowledgeSensitive หลังยืนยัน", async () => {
    actions.updateRoleGrantsAction.mockResolvedValue({ ok: true, value: { roleCodes: ["viewer"] } });
    const user = userEvent.setup();
    render(<RolesMatrix data={data as never} />);
    await user.click(box("มอบและเพิกถอนบทบาท ของ ผู้ดู"));
    expect(screen.getByText("มีการเปลี่ยนแปลงที่ยังไม่บันทึก 1 รายการ")).toBeTruthy();
    await user.type(screen.getByLabelText("เหตุผล"), "ให้ผู้ดูมอบบทบาทได้");
    await user.click(screen.getByRole("button", { name: "บันทึกการเปลี่ยนแปลง" }));
    expect(await screen.findByRole("alertdialog")).toBeTruthy();
    expect(actions.updateRoleGrantsAction).not.toHaveBeenCalled();
    await user.click(screen.getByRole("button", { name: "ให้สิทธิ์และบันทึก" }));
    await waitFor(() =>
      expect(actions.updateRoleGrantsAction).toHaveBeenCalledWith({
        changes: [{ roleCode: "viewer", permissions: ["project:read", "role:assign"] }],
        reason: "ให้ผู้ดูมอบบทบาทได้",
        acknowledgeSensitive: true,
      }),
    );
  });

  it("เพิ่มสิทธิ์ทั่วไป: บันทึกเลยไม่เตือน", async () => {
    actions.updateRoleGrantsAction.mockResolvedValue({ ok: true, value: { roleCodes: ["viewer"] } });
    const user = userEvent.setup();
    render(<RolesMatrix data={data as never} />);
    await user.click(box("สร้างและแก้โครงการ ของ ผู้ดู"));
    await user.type(screen.getByLabelText("เหตุผล"), "งานใหม่");
    await user.click(screen.getByRole("button", { name: "บันทึกการเปลี่ยนแปลง" }));
    await waitFor(() => expect(actions.updateRoleGrantsAction).toHaveBeenCalledWith(expect.objectContaining({ acknowledgeSensitive: false })));
    expect(screen.queryByRole("alertdialog")).toBeNull();
  });
});
