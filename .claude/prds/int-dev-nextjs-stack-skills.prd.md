# int-dev: skill ทีละขั้นสำหรับ Better Auth, Prisma และ RBAC ใน stack nextjs (PRD)

สถานะ: draft · plan: `.claude/plans/2026-12-09-int-dev-nextjs-stack-skills.plan.md`

## ปัญหา

กฎของ stack nextjs (`stack/nextjs.md`, `authz.md`, `data.md`, `data-model.md`, `data-protection.md`, `storage.md` และ `data-design.md`) บอกว่าต้องได้อะไร แต่ไม่บอกวิธีทำทีละขั้น แต่ละโปรเจกต์จึงตั้ง Better Auth, จัด Prisma และเขียน RBAC ต่างกัน (ชื่อไฟล์, ตาราง, helper, test) ทำให้ย้ายคนข้ามโปรเจกต์และ review ยาก

## ผู้ใช้

- agent และนักพัฒนาในโปรเจกต์ INT ที่ใช้ stack nextjs: ต้องตั้งค่า scaffold และตรวจสามเรื่องนี้ให้เหมือนกันทุกโปรเจกต์
- ผู้ดูแลมาตรฐาน (หม่อน): ต้องการ checklist ตรวจโปรเจกต์เดิม

## User stories

- US1: ในฐานะ agent ฉันต้องการขั้นตั้ง Better Auth กับ App Router + Prisma adapter (session/cookie, ban/revoke ตอนปิด user, OIDC เช่น ADFS หรือ mock OIDC, magic link, test) เพื่อทำเหมือนกันทุกโปรเจกต์
- US2: ในฐานะ agent ฉันต้องการขั้นใช้ Prisma (schema หลายไฟล์, naming ตาม data-design.md, migration dev, seed, query ใน DAL/use-case, transaction, test กับ DB จริง) โดยไม่ deploy migration เอง
- US3: ในฐานะ agent ฉันต้องการ scaffold RBAC ชุดมาตรฐานตาม `authz.md` (ตาราง, seed, can(), escalation guard, super admin คนสุดท้าย, revoke session, audit, test) และ checklist ตรวจโปรเจกต์เดิม
- US4: ในฐานะผู้ดูแลมาตรฐาน ฉันต้องการรู้ว่ามี skill ทางการหรือชุมชนที่ฟรีและ license เปิดให้ vendor หรือไม่ เพื่อเลือก vendor หรือเขียนเอง

## Acceptance criteria

- AC1 (US1–US3): มี skill ใน `plugins/int/skills/` ครบสามเรื่อง แต่ละ skill อ้างไฟล์กฎแทนการคัดกฎ (grep ไม่พบประโยคที่ขัดกับกฎ, reviewer อ่านเทียบ)
- AC2 (US1): skill Better Auth ครอบทุกหัวข้อใน US1 และ API/ชื่อ option ตรงกับเอกสาร Better Auth เวอร์ชันปัจจุบัน (ตรวจกับเอกสารทางการ)
- AC3 (US2): skill Prisma ครอบทุกหัวข้อใน US2, ไม่มีขั้นที่ให้ agent รัน `migrate deploy`/`migrate reset`/`db push` และคำสั่งตรงกับเอกสาร Prisma เวอร์ชันที่กฎใช้ (Prisma 7)
- AC4 (US3): skill RBAC มี scaffold (ตาราง + seed + helper + test) ที่ตรงทุกข้อของ `authz.md` และ checklist ตรวจโปรเจกต์เดิม
- AC5 (US4): plan มีผลวิจัย skill ทางการ/ชุมชน (ชื่อ, license, ฟรีหรือไม่) และข้อสรุป vendor หรือเขียนเอง ถ้า vendor มี `ATTRIBUTION.md` แบบ `owasp-top-10`
- AC6: `claude plugin validate --strict` ผ่านทั้งสองตัว, diff ใน CLAUDE.md ว่าง, version ถัดจาก 0.18.0 + CHANGELOG
- AC7: ไม่มี file:line, branch หรือ commit ของ repo อื่นนอก int-dev (repo public)

## นอกขอบเขต

- แก้กฎใน `source/` เว้นแต่พบว่ากฎขัดกับเอกสารทางการ (แยกเป็น R# และถามก่อน)
- แก้โปรเจกต์อื่น
- stack อื่นนอก nextjs, hook, command ใหม่
- check อัตโนมัติ (เช่น `check:prisma-naming`)

## Design

- สาม skill: `plugins/int/skills/nextjs-better-auth/`, `nextjs-prisma/`, `nextjs-rbac/` agent เรียกเองได้ในโปรเจกต์ INT stack nextjs (Clarify Q2)
- เขียนเองทั้งหมด อ้างเอกสารทางการเป็นลิงก์ ไม่ vendor (Clarify Q1)
- RBAC มีไฟล์ตัวอย่างโค้ดใน `nextjs-rbac/templates/` อีกสอง skill เป็นขั้นตอน + snippet (Clarify Q3)
- login: ADFS ผ่าน `genericOAuth`, mock OIDC ใน e2e, dev login = magic link ลง log ภายใต้ `DEV_AUTH_*` (Clarify Q4)
- test DB: `pnpm test:db` apply migration เฉพาะ DB `_test` ใน docker (Clarify Q5)
- ส่งผ่าน plugin (skill ของ plugin โหลดทุกโปรเจกต์ที่ติดตั้ง int) ไม่คัดเข้าโปรเจกต์ด้วย `/int:init` description จำกัดว่าใช้เฉพาะโปรเจกต์ที่มี `.claude/rules/stack/nextjs.md`

### ไฟล์ของ `nextjs-rbac/templates/` (แบบ `src/domains/identity/`)

| ไฟล์ | หน้าที่ |
| --- | --- |
| `prisma/schema/identity.prisma` | model ของ Better Auth (map snake_case) + `status` + `role`, `role_permission`, `user_role`, `audit_log` |
| `prisma/rbac.sql` | CHECK และ COMMENT ON ที่วางท้าย migration ที่สร้างด้วย `--create-only` |
| `prisma/seed.ts` | upsert role ตั้งต้น, grant, super admin คนแรกจาก env แบบ idempotent |
| `src/domains/identity/domain/permissions.ts` | `PERMISSIONS`, `SUPER_ADMIN_ONLY`, `SUPER_ADMIN_ROLE`, type `Permission` |
| `src/domains/identity/domain/policies/can.ts` | `can(actor, permission, scope?)`, `isSuperAdmin(actor)` แบบ pure |
| `src/domains/identity/domain/policies/grant-guard.ts` | กันยกสิทธิ์, แก้ของตัวเอง, super admin คนสุดท้าย แบบ pure |
| `src/domains/identity/infrastructure/db-functions/*.ts` | `loadActor` (React `cache()` ต่อ request), `setUserStatus` (status + ลบ session + audit), `setRoleGrants`, `assignRole` (+ audit ใน transaction) |
| `src/domains/identity/application/use-cases/*.ts` | `deactivateUser`, `updateRoleGrants`, `assignRole` ตามลำดับ validate → authorize → invariant → db-functions |
| `src/domains/identity/**/*.test.ts`, `*.db.test.ts` | unit test ของ policy และ test matrix กับ DB จริง |
| `docs/permission-matrix.md` | ตาราง permission, คำอธิบาย, super-admin-only, role ตั้งต้น |

feature folder: `permissions.ts`/`can.ts`/`grant-guard.ts` → `src/lib/auth/`, use-case → `src/features/accounts/`
