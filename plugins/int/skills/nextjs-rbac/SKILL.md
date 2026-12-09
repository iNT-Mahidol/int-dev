---
name: nextjs-rbac
description: scaffold ระบบสิทธิ์ RBAC มาตรฐานเดียวตาม stack/authz.md ในโปรเจกต์ INT stack nextjs (ตาราง role/grant/assignment/audit, seed, PERMISSIONS, can(), กันยกสิทธิ์, super admin คนสุดท้าย, ปิด user แล้ว revoke session, test matrix) จากไฟล์ใน templates/ และ checklist ตรวจโปรเจกต์เดิม ใช้เมื่อตั้งระบบสิทธิ์ใหม่ เพิ่ม permission หรือ role ตรวจสิทธิ์ใน use-case หรือตรวจโปรเจกต์เดิมว่าตรง authz.md ในโปรเจกต์ที่มี .claude/rules/stack/nextjs.md เท่านั้น
---

# RBAC ใน stack nextjs

กฎอยู่ใน `.claude/rules/stack/authz.md` และกฎชนะเมื่อขัดกับ skill หรือ template skill นี้บอกวิธีทำตามกฎนั้นด้วยไฟล์ชุดเดียวกันทุกโปรเจกต์ กฎที่เกี่ยวข้องอีก:

- `.claude/rules/stack/actions.md`: ลำดับ validate → authorize → invariant → db-functions, `Result`, รหัส error
- `.claude/rules/stack/domains.md`: ทิศ dependency และ domain ที่ต้อง pure
- `.claude/rules/stack/data.md`, `.claude/rules/stack/data-model.md`, `.claude/rules/data-design.md`: schema และ migration
- `.claude/rules/stack/data-protection.md`: ระดับข้อมูลของ audit
- skill `int:nextjs-prisma` (ตั้ง Prisma, `pnpm test:db`) และ `int:nextjs-better-auth` (login, session, ปิด user)

template ทดสอบแล้ว (2026-12) กับ better-auth 1.7.30, Prisma 7.10.1, Zod 4, Vitest 5 และ Postgres 17 ผ่าน `pnpm test` และ `pnpm test:db`

## 0. ก่อนเริ่ม

- ไม่มี `.claude/rules/stack/nextjs.md` ให้หยุด
- ต้องตั้ง Prisma และ Better Auth ตาม skill `int:nextjs-prisma` และ `int:nextjs-better-auth` แล้ว
- plan ต้องมี 4 อย่างนี้ก่อนลงมือ:
  - รายการ permission
  - role ตั้งต้น
  - scope: ระบบมีมากกว่าหนึ่งหน่วยงานหรือไม่ ถ้าระบบหน่วยเดียวเขียน "ไม่มี scope" ตาม `authz.md`
  - flow อนุมัติ: มีหรือไม่ (เพื่อทำ maker ≠ checker)
- งานนี้แก้ permission และ identity: review ต้องเรียก `/security-review` (`authz.md`) และให้ `db-reviewer` ตรวจ schema
- โปรเจกต์ที่มี addon supabase ทำตาม `.claude/rules/stack/supabase/rbac.md` เพิ่ม (RLS, `authorize()` ฝั่ง SQL) template นี้เป็นฝั่ง Next.js อย่างเดียว

## 1. คัด template

ไฟล์ใน `templates/` วางที่ path เดียวกันใน repo (`${CLAUDE_PLUGIN_ROOT}/skills/nextjs-rbac/templates/`):

| ไฟล์ | หน้าที่ |
| --- | --- |
| `prisma/schema/identity.prisma` | model ของ Better Auth (map snake_case) + `status` + `Role`, `RolePermission`, `UserRole`, `AuditLog` |
| `prisma/rbac.sql` | CHECK และ COMMENT ON สำหรับวางท้าย migration |
| `prisma/seed.ts` | `seedRbac()`: role ตั้งต้นและ super admin คนแรก แบบ idempotent |
| `src/domains/identity/domain/permissions.ts` | `PERMISSIONS`, `SUPER_ADMIN_ONLY`, `SUPER_ADMIN_ROLE`, `ALL_SCOPE` |
| `src/domains/identity/domain/default-roles.ts` | role → permission สำหรับ seed และ test เท่านั้น |
| `src/domains/identity/domain/types.ts` | `Actor`, `Grant` |
| `src/domains/identity/domain/policies/can.ts` | `can()`, `isSuperAdmin()`, `scopesFor()` |
| `src/domains/identity/domain/policies/grant-guard.ts` | กันยกสิทธิ์, กันแก้ของตัวเอง, super admin คนสุดท้าย |
| `src/domains/identity/infrastructure/db-functions/actor.ts` | `loadActor()` อ่าน status, role ที่ถือ และ grant จาก DB ต่อ request |
| `src/domains/identity/infrastructure/db-functions/rbac.ts` | `setRoleGrants`, `assignRole`, `revokeRole`, `disableUser` พร้อม audit ใน transaction |
| `src/domains/identity/infrastructure/db-functions/user-status.ts` | `isUserActive()` ให้ hook ของ Better Auth |
| `src/domains/identity/infrastructure/auth/require-actor.ts` | `requireActor()` บรรทัดแรกของ action |
| `src/domains/identity/application/validation/rbac.ts` | Zod schema ของ use-case |
| `src/domains/identity/application/use-cases/rbac.ts` | `updateRoleGrants`, `assignRole`, `revokeRole`, `deactivateUser` |
| `src/shared/log/access-denied.ts` | log FORBIDDEN/NOT_FOUND แบบมีโครงสร้าง |
| `src/shared/result.ts`, `src/shared/validation.ts` | ใช้เฉพาะเมื่อโปรเจกต์ยังไม่มี (`actions.md`) มีแล้วให้แก้ import ไปใช้ของโปรเจกต์ |
| `*.test.ts`, `*.db.test.ts` | test matrix ชุดมาตรฐาน |
| `docs/permission-matrix.md` | เอกสาร permission matrix |

- ไฟล์ที่มีอยู่แล้วในโปรเจกต์ ห้ามทับ ให้เทียบแล้วรวมเฉพาะส่วนที่ขาด
- `disableUser` ของ `rbac.ts` ใช้แทนตัวอย่างใน skill `int:nextjs-better-auth` ซึ่งไม่มี audit ทั้งระบบต้องมีฟังก์ชันปิด user ทางเดียว (single write gateway ตาม `data.md`)
- โปรเจกต์แบบ feature folder ย้าย `permissions.ts`, `can.ts`, `grant-guard.ts` และ `require-actor.ts` ไป `src/lib/auth/` ย้าย use-case และ db-function ไป `src/features/accounts/` แล้วแก้ import ตาม gate อยู่ใน `src/lib/auth/gates.ts` (เรียก `can()`) และ guard ใน `src/lib/auth/guard.ts` (ทำหน้าที่ `requireActor()`) ตาม `authz.md`
- `revokeRole` และ `disableUser` ใช้ transaction แบบ Serializable เพื่อกันถอด super admin สองคนสุดท้ายพร้อมกัน ถ้าชนกัน Prisma โยน P2034 ซึ่ง `data.md` ให้ throw ต่อ (ไป `error.tsx`) ให้ผู้ใช้กดใหม่ ถ้าโปรเจกต์อยากลองซ้ำเอง ให้ลองครั้งเดียวใน db-function
- `loadActor` ใช้ `cache()` ของ React (ต่อ request) ห้ามเปลี่ยนเป็น `'use cache'`, `unstable_cache` หรือตัวแปรระดับ module

## 2. schema และ migration

1. รวม `templates/prisma/schema/identity.prisma` เข้า `prisma/schema/identity.prisma` ถ้าโปรเจกต์ใช้ Better Auth plugin ที่เพิ่มคอลัมน์ ให้คงคอลัมน์นั้นไว้
2. `pnpm exec prisma migrate dev --create-only --name rbac` (ตาม skill `int:nextjs-prisma`)
3. วางเนื้อ `templates/prisma/rbac.sql` ท้าย `migration.sql` ที่ได้
4. ให้คน apply กับ DB dev แล้วรัน `pnpm test:db` กับ DB ทดสอบ

- `role` เป็น lookup (`code` PK, `name_th`, `sort_order`, `is_active`) ตาม `data-design.md` FK ที่ชี้ `role` จึงชื่อ `role_code` และเป็น `ON UPDATE RESTRICT` เพราะ role key ไม่เปลี่ยน (`authz.md`) แก้ได้แค่ `name_th`
- ไม่มี CHECK ที่ไล่ชื่อ role หรือรายการ super-admin-only เพราะ `authz.md` ห้ามเก็บรายชื่อ role ใน check constraint การกันอยู่ใน `grant-guard.ts` และ test
- `user_role.scope` เป็น `NOT NULL` และไม่มี default ทั้งองค์กรใช้ `all` (`ALL_SCOPE`) ระบบที่ plan เขียนว่า "ไม่มี scope" ยังเก็บคอลัมน์นี้ไว้และใช้ `all` ทุกแถว ทำให้เพิ่มหน่วยงานทีหลังได้โดยไม่ต้องย้ายข้อมูล
- `audit_log` เพิ่มแถวอย่างเดียว (trigger ใน `rbac.sql` ปฏิเสธ UPDATE และ DELETE ส่วน `TRUNCATE` ใน test ยังใช้ได้) เก็บแค่ id, code และ permission ไม่เก็บอีเมลหรือชื่อ (`data-protection.md`)
- ลบ user จริงได้เฉพาะ user ที่ไม่เคยเขียน audit เพราะ `audit_log.created_by_id` เป็น RESTRICT ระบบปกติปิด user แทนการลบ template ไม่มีฟังก์ชันลบ user ถ้าโปรเจกต์ต้องเพิ่ม ให้เป็น db-function ทางเดียวที่ตรวจ super admin คนสุดท้ายใน transaction แบบ Serializable แบบเดียวกับ `disableUser` (`user_role` ลบตาม user แบบ CASCADE จึงไม่มี FK กันให้) และมี test ห้ามเปิด `user.deleteUser` ของ Better Auth เพราะลบโดยไม่ผ่านด่านนี้
- scope เป็น text ถ้าโปรเจกต์มีตารางหน่วยงานอยู่แล้ว ให้ plan ตัดสินว่าจะเปลี่ยน `scope` เป็น FK ไปตารางนั้นหรือไม่ แล้วแก้ `ALL_SCOPE` ให้ตรง

## 3. permission ของโปรเจกต์

`PERMISSIONS` ใน template เป็นตัวอย่าง แก้เป็นของระบบจริง permission ใหม่หนึ่งตัวต้องทำทุกข้อนี้ใน commit เดียวกัน (`authz.md`):

1. เพิ่มรหัส `<domain>:<action>` ใน `PERMISSIONS` พร้อมคำอธิบายภาษาไทย
2. ใช้ใน `can()` ของ use-case
3. เพิ่มใน `DEFAULT_ROLES` ถ้า role ตั้งต้นควรได้ แล้วรัน `seedRbac()` ซึ่งเพิ่มให้แค่ role ที่ยังไม่มี role ที่มีอยู่แล้วต้องแก้ผ่านหน้าจัดการ role หรือ migration ข้อมูลที่ plan ระบุ
4. อัปเดต inline snapshot ใน `permissions.test.ts`
5. เพิ่ม test ทั้งกรณีมีสิทธิ์และไม่มีสิทธิ์ของ use-case นั้น
6. อัปเดต `docs/permission-matrix.md`
7. ระบุ permission ใหม่ใน plan ของงานนั้น

- permission ที่ต้องเป็นของ super admin เท่านั้น (จัดการ user, มอบ super admin) ใส่ใน `SUPER_ADMIN_ONLY` ด้วย `can()` จะไม่ให้ผ่าน grant
- role ใหม่ไม่ต้องแก้โค้ด สร้างแถวใน `role` ผ่านหน้าจัดการ role ถ้างานสั่งให้เพิ่ม role ในโค้ด ให้หยุดและอ้าง `authz.md`

## 4. ใช้ในโค้ด

action ทำตามลำดับใน `actions.md` และไม่ตรวจสิทธิ์เอง:

```ts
"use server";
import { requireActor } from "@/domains/identity/infrastructure/auth/require-actor";
import { assignRole } from "@/domains/identity/application/use-cases/rbac";

export async function assignRoleAction(input: unknown) {
  const actor = await requireActor();
  if (!actor.ok) return actor;
  return assignRole(actor.value, input);
}
```

use-case ของโดเมนอื่นตรวจด้วย permission ไม่ใช่ชื่อ role แล้วกรองตาม scope ใน `where`:

```ts
const scopes = scopesFor(actor, "project:read");
if (scopes !== "all" && scopes.length === 0) return err("FORBIDDEN");
return listProjects(scopes === "all" ? {} : { unitCode: { in: scopes } });
```

- ห้าม `role === "…"`, `roles.includes(…)` และ `role in (…)` ใช้ `can()` หรือ `isSuperAdmin()` เท่านั้น (`authz.md`)
- กฎระดับ record (เช่น แก้ได้เฉพาะร่างของตัวเอง) เขียนเป็น policy ใน `domain/policies/` ตรวจหลัง `can()` super admin ผ่าน `can()` แต่ไม่ข้าม policy นี้ (`authz.md`)
- ข้อมูลที่ผู้ใช้ไม่มีสิทธิ์เห็น (นอก scope หรือไม่ใช่ของตัวเอง) คืน `NOT_FOUND` แบบที่ `revokeRole` ทำ
- ทุก FORBIDDEN และ NOT_FOUND ที่เกิดจากสิทธิ์เรียก `logAccessDenied` (ตัวอย่างอยู่ใน `denied()` ของ use-case) ส่ง actor id, permission และ resource เป็น id อย่างเดียว ให้เปลี่ยนตัวเขียน log เป็น logger ของโปรเจกต์เมื่อ plan ตัดสินเรื่อง logging แล้ว
- UI ใช้ `can()` ซ่อนปุ่มได้ และ layout ของ `(admin)/` กันการเข้าหน้าได้ แต่ทั้งสองไม่แทนการตรวจใน use-case

## 5. seed และ super admin คนแรก

- `prisma/seed.ts` สร้าง role ตั้งต้นเฉพาะ role ที่ยังไม่มี (role กับ grant ใน transaction เดียว) และไม่ทับ grant ที่ผู้ดูแลแก้แล้ว
- super admin คนแรก:
  1. ให้คนนั้น login ครั้งแรก (Better Auth สร้างแถว `user`)
  2. ตั้ง `SEED_SUPER_ADMIN_EMAIL` ใน env ของเครื่องที่รัน seed
  3. รัน `pnpm exec prisma db seed` อีกครั้ง seed จะมอบ `super_admin` ด้วย scope `all` และลง audit ในชื่อผู้รับ
  4. ลบ `SEED_SUPER_ADMIN_EMAIL` ออกจาก env
- seed มอบ super admin ครั้งเดียว คือเมื่อยังไม่มีแถว `super_admin` เลย ถอนแล้วรัน seed ซ้ำจึงไม่คืนสิทธิ์
- super admin คนต่อไปมอบผ่าน `assignRole` โดย super admin เท่านั้น
- role `super_admin` ไม่มีแถวใน `role_permission` สิทธิ์ทั้งหมดมาจาก `isSuperAdmin` และ `can()`

## 6. Better Auth

- config ของ Better Auth ใช้ `isUserActive` จาก `user-status.ts` ใน `databaseHooks.session.create.before` (skill `int:nextjs-better-auth` ขั้น 2) เพื่อกันการ login ของ user ที่ปิดแล้ว
- `requireActor()` เรียก `getSessionUser()` (DAL ที่อ่านด้วย `disableCookieCache: true`) แล้วจึง `loadActor()` ทำให้ตรวจ status จาก DB ทุก request
- ปิด user ใช้ `deactivateUser` ซึ่งทำงานนี้ใน transaction เดียว: ตั้ง status, ลบ session และลง audit (`authz.md`) เปลี่ยน role ไม่ต้องตัด session
- ห้ามเปิด plugin `admin` และห้ามใช้ `user.role` (`authz.md`)

## 7. test matrix

template มี test ชุดนี้ ห้ามลบ ถ้าเปลี่ยนชื่อ permission ให้แก้ test ตาม:

- `permissions.test.ts`: inline snapshot ของ role → permission ตั้งต้น และตรวจว่า seed ไม่มี super-admin-only หรือรหัสที่ไม่รู้จัก
- `can.test.ts`: deny by default, super admin ผ่าน, super-admin-only ให้ผ่าน grant ไม่ได้, scope ตรงหรือ `all`, `scopesFor`
- `grant-guard.test.ts`: ให้ได้เฉพาะที่มี, แก้ grant ของ role ที่ตัวเองถือไม่ได้, role `super_admin` แก้ไม่ได้, รหัสที่ไม่รู้จัก, มอบนอก scope, มอบ `all` เกิน scope, role ที่มี permission เกิน, มอบให้ตัวเอง, `super_admin` มอบได้เฉพาะ super admin
- `rbac.db.test.ts` (Postgres จริงผ่าน `pnpm test:db`):
  - `loadActor`: อ่านจาก DB, ข้ามรหัสที่ไม่รู้จัก, role ที่ปิดแล้วไม่ให้สิทธิ์, user ที่ปิดแล้วไม่มี actor, เปลี่ยน grant แล้วมีผลทันที
  - `updateRoleGrants`: ผ่านพร้อม audit, ไม่มีสิทธิ์ได้ FORBIDDEN, ให้ permission ที่ตัวเองไม่มีไม่ได้, แก้ role ที่ตัวเองถือไม่ได้ (รวม role ที่ปิดอยู่), grant ของ `super_admin` และ super-admin-only ถูกปฏิเสธ
  - `assignRole` และ `revokeRole`: ในหรือนอก scope, permission เกินที่มี, มอบให้ตัวเอง, role ที่ปิดแล้ว, scope ว่าง, มอบซ้ำได้ CONFLICT โดยไม่มี audit เกิน, ถอนแถวนอก scope ได้ NOT_FOUND, ถอนของตัวเอง
  - `deactivateUser`: session หายและลง audit, ไม่ใช่ super admin ได้ FORBIDDEN แม้มีแถว grant `user:manage`, ปิดตัวเองไม่ได้
  - super admin คนสุดท้าย: ถอน role หรือปิดคนสุดท้ายที่ยังใช้งานได้ไม่ได้ ทดสอบที่ db-function เพราะ use-case กันการแก้ของตัวเองไว้ก่อนแล้ว
  - `audit_log` เพิ่มได้อย่างเดียว และ role key แก้ไม่ได้ (DB ปฏิเสธ)
  - seed: รันซ้ำได้ผลเท่าเดิม, มอบ super admin พร้อม audit และครั้งเดียว (ถอนแล้วรันซ้ำไม่คืน)
  - `revokeRole` สำเร็จ (ใน scope และถอน super admin ที่ยังเหลือคนอื่น) พร้อม audit
  - log ของ FORBIDDEN และ NOT_FOUND: JSON หนึ่งบรรทัด มีแค่ id ไม่มีอีเมล (spy `process.stderr.write` เปลี่ยนเมื่อใช้ logger ของโปรเจกต์)
  - audit อยู่ใน transaction เดียวกับการเปลี่ยน: ส่ง actor ที่ไม่มีอยู่ (audit ชน FK) แล้ว grant, user_role, status และ session ต้องเหมือนเดิม
- use-case ใหม่ทุกตัวที่ใช้ permission มี test ทั้งกรณีมีสิทธิ์และกรณีไม่มีสิทธิ์ (ได้ FORBIDDEN หรือ NOT_FOUND) ระบบหลายหน่วยมี test ว่านอก scope แล้วไม่เห็น
- coverage วัดรวม `pnpm test` กับ `pnpm test:db` ตาม skill `int:nextjs-prisma`

## 8. maker ≠ checker

ระบบที่มี flow อนุมัติ (`authz.md`) เพิ่ม policy ใน `domain/policies/` แล้วเรียกใน use-case อนุมัติหลัง `can()`:

```ts
export function checkNotMaker(actor: Actor, item: { createdById: string; updatedById: string | null }): Result<true> {
  return item.createdById === actor.userId || item.updatedById === actor.userId ? err("FORBIDDEN") : ok(true);
}
```

กฎนี้ใช้กับ super admin ด้วย มี test ว่าคนสร้างหรือคนแก้ล่าสุดอนุมัติรายการนั้นไม่ได้

## Checklist ตรวจโปรเจกต์เดิม

ตอบทีละข้อพร้อม `file:line` ข้อที่ไม่ผ่านให้จดเป็นหนี้แล้วทำ plan แยก หัวข้อตรงกับ `authz.md`

ที่อยู่ของสิทธิ์
- [ ] permission ประกาศที่เดียวใน `PERMISSIONS` รหัสแบบ `<domain>:<action>` และ permission ที่เพิ่มแต่ละครั้งมีใน plan ของงานนั้น
- [ ] role และ grant เป็นแถวใน DB ไม่มี role ใน enum, check constraint หรือ map ในโค้ดนอก seed/test
- [ ] super-admin-only มาจากโค้ด และไม่มีแถว grant ของ permission เหล่านี้ (`select * from role_permission where permission in (…)`)
- [ ] role ที่มีคนใช้ปิดได้แต่ไม่ลบ role ที่ปิดแล้วไม่ให้สิทธิ์ และ role `super_admin` แก้ grant ไม่ได้
- [ ] role key ไม่เปลี่ยน (FK `role_code` เป็น `ON UPDATE RESTRICT` แก้ได้แค่ label)
- [ ] โปรเจกต์ที่มี addon supabase ตรง `supabase/rbac.md` ด้วย
- [ ] ไม่ใช้ `user.role` หรือ plugin `admin`/`organization` ของ Better Auth ตรวจสิทธิ์

ตรวจที่ไหน
- [ ] ทุก use-case และ DAL ที่ต้องมีสิทธิ์เรียก `can()` (grep use-case ที่ไม่มี `can(`)
- [ ] ทุก export ของ `'use server'` และ route handler เรียก `requireActor()` แล้วผ่าน use-case
- [ ] proxy ทำแค่ redirect และ UI ไม่ใช่ที่เดียวที่กันสิทธิ์

กติกาการตัดสิน
- [ ] ไม่มีการเทียบชื่อ role (grep `role ===`, `roles.includes`, `role in`) นอก `isSuperAdmin` ยกเว้นการกันแก้ของตัวเอง (`actor.roleCodes.includes` ใน `checkSetRoleGrants`) และการหา super admin ใน `loadActor` ซึ่งไม่ใช่การตัดสินสิทธิ์จากชื่อ role
- [ ] อ่าน grant และ status จาก DB ทุก request ไม่มี `'use cache'`, `unstable_cache` หรือ cache ระดับ module ของสิทธิ์
- [ ] ไม่ตัดสินสิทธิ์จาก JWT, claim ของ session หรือ metadata
- [ ] รหัส permission ที่ไม่รู้จักใน DB ถูกข้าม และอ่านไม่สำเร็จแล้วปฏิเสธ

Scope
- [ ] ระบบหลายหน่วยมี scope `NOT NULL` ไม่มี default และใช้ `all` แทน null ระบบหน่วยเดียวมี "ไม่มี scope" ใน plan
- [ ] ทุก query กรองตาม scope ใน `where`

กันการยกสิทธิ์
- [ ] ผู้ให้ให้ได้เฉพาะ permission และ scope ที่ตัวเองมี
- [ ] แก้ role, grant, assignment หรือ status ของตัวเองไม่ได้
- [ ] super admin คนสุดท้ายถอน ปิด หรือลบไม่ได้ (ถ้ามีการลบ user ต้องผ่าน db-function ที่ตรวจข้อนี้)

ข้อมูลระดับ record
- [ ] policy ระดับ record อยู่ใน `domain/policies/` และตรวจหลัง `can()`
- [ ] ข้อมูลที่ไม่มีสิทธิ์เห็นคืน `NOT_FOUND`

Session, audit, SoD
- [ ] ปิด user ตั้ง status และลบ session ใน transaction เดียวกัน และ hook ของ Better Auth กันการ login ใหม่
- [ ] เปลี่ยน role, grant และ assignment ลง audit ใน transaction เดียวกัน
- [ ] FORBIDDEN และ NOT_FOUND จากสิทธิ์ลง log แบบมีโครงสร้าง ไม่มีข้อมูลส่วนบุคคลเกินจำเป็น
- [ ] ระบบที่มี flow อนุมัติตรวจ maker ≠ checker และมี test

Test และเอกสาร
- [ ] มี snapshot ของ role → permission ตั้งต้น และทุก use-case ที่ใช้ permission มี test ทั้งกรณีมีสิทธิ์และไม่มีสิทธิ์
- [ ] มี test ของ scope, กันยกสิทธิ์, role ที่ปิดแล้ว, ปิด user และ maker ≠ checker (ถ้ามี flow อนุมัติ)
- [ ] มี `docs/permission-matrix.md` ที่ตรงกับ `PERMISSIONS`

## อ้างอิง

- Next.js authentication guide (authorization ใน DAL): https://nextjs.org/docs/app/guides/authentication
- React `cache`: https://react.dev/reference/react/cache
- OWASP ASVS 5.0 หมวด 8 Authorization: https://owasp.org/www-project-application-security-verification-standard/
- NIST RBAC (separation of duty): https://csrc.nist.gov/projects/role-based-access-control
- Prisma transaction และ isolation level: https://www.prisma.io/docs/orm/prisma-client/queries/transactions
