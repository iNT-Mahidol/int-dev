"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { cn } from "@/components/lib/utils";

type Menu = { users: boolean; roles: boolean; audit: boolean };

const ITEMS = [
  { key: "users", label: "ผู้ใช้งาน", href: "/admin/users" },
  { key: "roles", label: "บทบาทและสิทธิ์", href: "/admin/roles" },
  { key: "audit", label: "ประวัติการเปลี่ยนสิทธิ์", href: "/admin/audit" },
] as const;

// เมนูย่อยของตั้งค่าระบบ แสดงเฉพาะหน้าที่เปิดได้ (หน้าเองตรวจสิทธิ์ซ้ำทุกครั้ง)
export function AdminNav({ menu }: { menu: Menu }) {
  const pathname = usePathname();
  return (
    <nav aria-label="เมนูตั้งค่าระบบ" className="flex flex-wrap gap-1 border-b border-border">
      {ITEMS.filter((i) => menu[i.key]).map((i) => {
        const active = pathname.startsWith(i.href);
        return (
          <Link
            key={i.key}
            href={i.href}
            aria-current={active ? "page" : undefined}
            className={cn(
              "-mb-px border-b-2 px-3 py-2 text-sm font-medium outline-hidden focus-visible:outline-2 focus-visible:outline-ring",
              active ? "border-primary text-foreground" : "border-transparent text-muted-foreground hover:text-foreground",
            )}
          >
            {i.label}
          </Link>
        );
      })}
    </nav>
  );
}
