"use client";
import { BanIcon, InfoIcon, PlusIcon } from "lucide-react";
import Link from "next/link";
import { PageHeader } from "@/components/int/page-header";
import { StatusBadge } from "@/components/int/status-badge";
import { formatThaiDateTime, maskEmail } from "@/components/lib/thai";
import { Alert, AlertDescription, AlertTitle } from "@/components/ui/alert";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader } from "@/components/ui/card";
import { Avatar, AvatarFallback, Breadcrumb } from "@/components/ui/misc";
import { SUPER_ADMIN_ROLE } from "@/domains/identity/domain/permissions";
import { AuditHistory } from "../audit/audit-history";
import type { AssignOptions, UserDetailData } from "@/domains/identity/application/use-cases/admin-queries";
import { useUserDialogs } from "./user-dialogs";


// ชื่อผู้ให้บริการเข้าสู่ระบบ ตามที่ตั้งใน Better Auth
const PROVIDER: Record<string, string> = { credential: "อีเมลและรหัสผ่าน" };
// magic link (dev login) ไม่สร้างแถว account
const providerLabel = (id: string) => PROVIDER[id] ?? `บัญชีมหาวิทยาลัย (${id})`;

function SectionTitle({ children, className }: { children: React.ReactNode; className?: string }) {
  return <h2 className={`text-xl font-semibold leading-7 ${className ?? ""}`}>{children}</h2>;
}

export function UserDetail({ data, assignOptions }: { data: UserDetailData; assignOptions: AssignOptions | null }) {
  const { user, self } = data;
  const { open, dialogs } = useUserDialogs(assignOptions);
  const target = { id: user.id, name: user.name };
  const units = [...new Set(user.assignments.map((a) => a.unit.nameTh))].join(", ") || "ไม่มี";
  const lastLogin = user.lastLoginAt ? formatThaiDateTime(user.lastLoginAt) : "ยังไม่เคยเข้าใช้";
  const disable = () => open(data.lastSuperAdmin ? { kind: "last-admin", user: target, for: "disable" } : { kind: "disable", user: target });

  return (
    <div className="flex flex-col gap-6">
      <Breadcrumb items={[{ label: "ตั้งค่าระบบ" }, { label: "ผู้ใช้งาน", href: "/admin/users" }, { label: user.name }]} />
      <PageHeader
        title={user.name}
        badges={<StatusBadge status={user.status === "active" ? "active" : "inactive"} />}
        meta={`${maskEmail(user.email)} · ${units} · เข้าใช้ล่าสุด ${lastLogin}`}
        actions={data.canAssign && assignOptions && <Button onClick={() => open({ kind: "assign", user: target })}><PlusIcon aria-hidden />มอบบทบาท</Button>}
      />
      {self && (
        <Alert>
          <InfoIcon aria-hidden />
          <AlertTitle>นี่คือบัญชีของคุณ</AlertTitle>
          <AlertDescription>คุณเปลี่ยนบทบาทหรือปิดใช้บัญชีของตัวเองไม่ได้ ถ้าต้องการเปลี่ยน ให้ผู้ดูแลผู้ใช้คนอื่นดำเนินการ ทุกการเปลี่ยนแปลงจะถูกบันทึกในประวัติ</AlertDescription>
        </Alert>
      )}
      <div className="grid gap-6 lg:grid-cols-[1fr_20rem]">
        <div className="flex flex-col gap-6">
          <Card>
            <CardHeader>
              <SectionTitle>บทบาท</SectionTitle>
              <CardDescription>แต่ละบทบาทมีขอบเขตของตัวเอง สิทธิ์ของผู้ใช้คือผลรวมของทุกบทบาท</CardDescription>
            </CardHeader>
            <CardContent>
              {user.assignments.length === 0 ? (
                <p className="text-sm text-muted-foreground">ยังไม่มีบทบาท</p>
              ) : (
                <ul className="flex flex-col divide-y divide-border">
                  {user.assignments.map((a) => (
                    <li key={a.id} className="flex flex-wrap items-start justify-between gap-4 py-3">
                      <div className="flex flex-col gap-1 text-sm">
                        <span className="inline-flex flex-wrap items-center gap-2 font-medium">
                          {a.role.nameTh} <code className="font-mono text-xs text-muted-foreground">{a.roleCode}</code>
                          <Badge variant="outline">ขอบเขต: {a.unit.nameTh}</Badge>
                        </span>
                        <span className="text-muted-foreground">มอบโดย {a.createdBy?.name ?? "ระบบ"} · <span className="tabular-nums">{formatThaiDateTime(a.createdAt)}</span></span>
                        {a.reason && <span className="text-muted-foreground">เหตุผล: {a.reason}</span>}
                      </div>
                      {data.revocable.includes(a.id) && (
                        <Button
                          variant="destructive"
                          size="sm"
                          aria-label={`เพิกถอน ${a.role.nameTh} · ${a.unit.nameTh}`}
                          onClick={() =>
                            open(
                              a.roleCode === SUPER_ADMIN_ROLE && data.lastSuperAdmin
                                ? { kind: "last-admin", user: target, for: "revoke" }
                                : { kind: "revoke", user: target, assignment: { id: a.id, label: `${a.role.nameTh} · ${a.unit.nameTh}` } },
                            )
                          }
                        >
                          เพิกถอน
                        </Button>
                      )}
                    </li>
                  ))}
                </ul>
              )}
            </CardContent>
          </Card>
          {data.history && (
            <Card>
              <CardHeader>
                <SectionTitle>ประวัติการเปลี่ยนสิทธิ์ล่าสุด</SectionTitle>
                <CardDescription>ใครเปลี่ยน เมื่อไร ค่าเดิมเป็นค่าใหม่ และเหตุผล ใหม่สุดก่อน</CardDescription>
              </CardHeader>
              <CardContent className="flex flex-col gap-2">
                <AuditHistory rows={data.history.rows} lookup={data.history} />
                <Link href={`/admin/audit?target=${user.id}`} className="text-sm font-medium text-primary hover:underline">ดูประวัติทั้งหมด</Link>
              </CardContent>
            </Card>
          )}
        </div>
        <div className="flex flex-col gap-6">
          <Card>
            <CardHeader><SectionTitle>ข้อมูลบัญชี</SectionTitle></CardHeader>
            <CardContent className="flex flex-col gap-4">
              <div className="flex items-center gap-3">
                <Avatar><AvatarFallback>{user.name.slice(0, 2)}</AvatarFallback></Avatar>
                <div className="flex flex-col text-sm">
                  <span className="font-medium">{user.name}</span>
                  <span className="text-muted-foreground">{maskEmail(user.email)}</span>
                </div>
              </div>
              <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 text-sm">
                <dt className="text-muted-foreground">หน่วยงานสังกัด</dt><dd>{units}</dd>
                <dt className="text-muted-foreground">เข้าสู่ระบบด้วย</dt><dd>{user.providers.map(providerLabel).join(", ") || "ลิงก์ทางอีเมล"}</dd>
                <dt className="text-muted-foreground">สร้างบัญชีเมื่อ</dt><dd className="tabular-nums">{formatThaiDateTime(user.createdAt)}</dd>
                <dt className="text-muted-foreground">เข้าใช้ล่าสุด</dt><dd className="tabular-nums">{lastLogin}</dd>
                <dt className="text-muted-foreground">session ที่เปิดอยู่</dt><dd className="tabular-nums">{user.openSessions} อุปกรณ์</dd>
                <dt className="text-muted-foreground">รหัสผู้ใช้</dt><dd><code className="font-mono text-xs break-all">{user.id}</code></dd>
              </dl>
            </CardContent>
          </Card>
          {data.canSetStatus && user.status === "active" && (
            <Card>
              <CardHeader>
                <SectionTitle className="text-destructive">ปิดใช้บัญชี</SectionTitle>
                <CardDescription>ระบบเพิกถอน session ทุกอุปกรณ์ทันที ผู้ใช้จะถูกออกจากระบบและเข้าใช้ไม่ได้จนกว่าจะเปิดใช้อีกครั้ง บทบาทเดิมยังเก็บไว้ ลบบัญชีไม่ได้</CardDescription>
              </CardHeader>
              <CardContent><Button variant="destructive" onClick={disable}><BanIcon aria-hidden />ปิดใช้บัญชี</Button></CardContent>
            </Card>
          )}
          {data.canSetStatus && user.status === "disabled" && (
            <Card>
              <CardHeader>
                <SectionTitle>เปิดใช้บัญชี</SectionTitle>
                <CardDescription>ผู้ใช้เข้าระบบได้อีกครั้งด้วยบทบาทเดิม</CardDescription>
              </CardHeader>
              <CardContent><Button variant="outline" onClick={() => open({ kind: "enable", user: target })}>เปิดใช้บัญชี</Button></CardContent>
            </Card>
          )}
        </div>
      </div>
      {dialogs}
    </div>
  );
}
