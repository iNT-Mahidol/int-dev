# int-dev: skill ทีละขั้นสำหรับ Better Auth, Prisma และ RBAC ใน stack nextjs (PRD)

สถานะ: draft · plan: `.claude/plans/2026-12-09-int-dev-nextjs-stack-skills.plan.md`

## ปัญหา

กฎของ stack nextjs (`stack/nextjs.md`, `authz.md`, `data.md`, `data-model.md`, `data-protection.md`, `storage.md` และ `data-design.md`) บอกว่าต้องได้อะไร แต่ไม่บอกวิธีทำทีละขั้น แต่ละโปรเจกต์จึงตั้ง Better Auth, จัด Prisma และเขียน RBAC ต่างกัน (ชื่อไฟล์, ตาราง, helper, test) ทำให้ย้ายคนข้ามโปรเจกต์และ review ยาก

## ผู้ใช้

- agent และนักพัฒนาในโปรเจกต์ INT ที่ใช้ stack nextjs: ต้องตั้งค่า scaffold และตรวจสามเรื่องนี้ให้เหมือนกันทุกโปรเจกต์
- ผู้ดูแลมาตรฐาน (หม่อน): ต้องการ checklist ตรวจโปรเจกต์เดิม

## User stories

- US1: ในฐานะ agent ฉันต้องการขั้นตั้ง Better Auth กับ App Router + Prisma adapter (session/cookie, ban/revoke ตอนปิด user, OIDC เช่น ADFS หรือ mock OIDC, magic link, test) และ checklist ตรวจโปรเจกต์เดิม เพื่อทำเหมือนกันทุกโปรเจกต์
- US2: ในฐานะ agent ฉันต้องการขั้นใช้ Prisma (schema หลายไฟล์, naming ตาม data-design.md, migration dev, seed, query ใน `db-functions/` และ `composition/queries/` ตาม `data.md` (use-case เรียกผ่าน db-functions), transaction, test กับ DB จริง) และ checklist ตรวจโปรเจกต์เดิม โดยไม่ deploy migration เอง
- US3: ในฐานะ agent ฉันต้องการ scaffold RBAC ชุดมาตรฐานตาม `authz.md` (ตาราง, seed, can(), escalation guard, super admin คนสุดท้าย, revoke session, audit, test) และ checklist ตรวจโปรเจกต์เดิม
- US4: ในฐานะผู้ดูแลมาตรฐาน ฉันต้องการรู้ว่ามี skill ทางการหรือชุมชนที่ฟรีและ license เปิดให้ vendor หรือไม่ เพื่อเลือก vendor หรือเขียนเอง

## Acceptance criteria

- AC1 (US1–US3): มี skill ใน `plugins/int/skills/` ครบสามเรื่อง แต่ละ skill อ้างไฟล์กฎแทนการคัดกฎ (grep ไม่พบประโยคที่ขัดกับกฎ, reviewer อ่านเทียบ)
- AC2 (US1): skill Better Auth ครอบทุกหัวข้อใน US1 (รวม checklist) และ API/ชื่อ option ตรงกับเอกสาร Better Auth เวอร์ชันปัจจุบัน (ตรวจกับเอกสารทางการ)
- AC3 (US2): skill Prisma ครอบทุกหัวข้อใน US2 (รวม checklist), ไม่มีขั้นที่ให้ agent รัน `migrate deploy`/`migrate reset`/`db push` ตรง ยกเว้น script `pnpm test:db` ที่ apply migration เฉพาะ DB `_test` (Clarify Q5) และคำสั่งตรงกับเอกสาร Prisma เวอร์ชันที่กฎใช้ (Prisma 7)
- AC4 (US3): skill RBAC มี scaffold (ตาราง + seed + helper + test) ที่ตรงทุกข้อของ `authz.md` และ checklist ตรวจโปรเจกต์เดิม
- AC5 (US4): PRD (ลิงก์จาก plan) มีผลวิจัย skill ทางการ/ชุมชน (ชื่อ, license, ฟรีหรือไม่) และข้อสรุป vendor หรือเขียนเอง ถ้า vendor มี `ATTRIBUTION.md` แบบ `owasp-top-10`
- AC6: `claude plugin validate --strict` ผ่านทั้งสองตัว, diff ใน CLAUDE.md ว่าง, README มีหัวข้อสาม skill, version ถัดจาก 0.18.0 + CHANGELOG
- AC7: ไม่มี file:line, branch หรือ commit ของ repo อื่นนอก int-dev (repo public)

## นอกขอบเขต

- แก้กฎใน `source/` ยกเว้น (1) ข้อยกเว้น `test:db` ใน `data.md`/`data-model.md` (Clarify Q5, R5) และ (2) กฎที่ขัดกับเอกสารหรือ package จริง ซึ่งแยก R# และถามใน Gate 1 (ประโยค revoke ใน `authz.md`, R6) และ (3) ประโยคเรื่องการเรียก skill ใน `source/10-claude-project-standard.md` และ `int.md` ให้ตรง Clarify Q2 (R9)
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
| `prisma/schema/identity.prisma` | model ของ Better Auth (map snake_case) + `status` + `role`, `role_permission`, `user_role`, `audit_log` ตาม "ผลกระทบต่อ data model" ใน plan |
| `prisma/rbac.sql` | COMMENT ON ที่วางท้าย migration ที่สร้างด้วย `--create-only` |
| `prisma/seed.ts` | upsert role ตั้งต้น, grant, super admin คนแรกจาก env แบบ idempotent |
| `src/domains/identity/domain/permissions.ts` | `PERMISSIONS`, `SUPER_ADMIN_ONLY`, `SUPER_ADMIN_ROLE`, type `Permission` |
| `src/domains/identity/domain/policies/can.ts` | `can(actor, permission, scope?)`, `isSuperAdmin(actor)` แบบ pure |
| `src/domains/identity/domain/policies/grant-guard.ts` | กันยกสิทธิ์, แก้ของตัวเอง, super admin คนสุดท้าย แบบ pure |
| `src/domains/identity/infrastructure/db-functions/*.ts` | `loadActor` (React `cache()` ต่อ request), `setUserStatus` (status + ลบ session + audit), `setRoleGrants`, `assignRole` (+ audit ใน transaction) |
| `src/domains/identity/application/use-cases/*.ts` | `deactivateUser`, `updateRoleGrants`, `assignRole` ตามลำดับ validate → authorize → invariant → db-functions |
| `src/domains/identity/**/*.test.ts`, `*.db.test.ts` | unit test ของ policy และ test matrix กับ DB จริง |
| `docs/permission-matrix.md` | ตาราง permission, คำอธิบาย, super-admin-only, role ตั้งต้น |

feature folder: `permissions.ts`/`can.ts`/`grant-guard.ts` → `src/lib/auth/`, use-case → `src/features/accounts/`

### Data model ของ template RBAC

คอลัมน์และชนิดอยู่ใน plan หัวข้อ "ผลกระทบต่อ data model" ส่วนนี้คือส่วนที่ `data-design.md` หัวข้อ "วิเคราะห์ก่อนเขียน migration" บังคับ

เหตุผลรายตาราง:
- `role`: ผู้ดูแลเพิ่ม role ได้โดยไม่ deploy (`authz.md`) จึงเป็น lookup ไม่ใช่ enum
- `role_permission`: role กับ permission เป็น M:N permission อยู่ในโค้ด จึงเก็บเป็นรหัส text ในตารางเชื่อม ไม่มีตาราง permission
- `user_role`: user กับ role เป็น M:N และแต่ละแถวมี scope เป็นคอลัมน์ของ user หรือ role ไม่ได้
- `audit_log`: `authz.md` บังคับ audit การเปลี่ยนสิทธิ์ใน transaction เดียวกัน ตารางที่มีอยู่ (ของ Better Auth) ไม่มีที่เก็บ
- `user.status`: คอลัมน์ของ `user` (ขึ้นกับ user id ตรง) ไม่ใช่ตารางใหม่

ความสัมพันธ์และ `ON DELETE` (FK `role_code` ทั้งสองเป็น `ON UPDATE RESTRICT` เพราะ role key ไม่เปลี่ยน ตาม `authz.md`):
- `role` 1:N `role_permission` (`role_code` ON DELETE RESTRICT: role ปิดได้ ไม่ลบ ตาม `authz.md`)
- `role` 1:N `user_role` (`role_code` ON DELETE RESTRICT)
- `user` 1:N `user_role` (`user_id` ON DELETE CASCADE: user ที่ไม่เคยเขียน audit ลบได้ assignment ไปด้วย)
- `user` 1:N `audit_log` (`created_by_id` ON DELETE RESTRICT: audit ต้องอยู่ ผลคือ user ที่เคยเปลี่ยนสิทธิ์ลบไม่ได้ ใช้การปิด (`status = disabled`) แทน ตาม `data-design.md` ข้อห้ามลบจริง)
- `user` → `role`/`role_permission`/`user_role` `created_by_id`, `updated_by_id` ON DELETE SET NULL (nullable เพราะ seed สร้างแถวแรกโดยไม่มีผู้สร้าง)
- unique: `role_permission` (`role_code`, `permission`), `user_role` (`user_id`, `role_code`, `scope`) · NOT NULL ทุกคอลัมน์ยกเว้น `created_by_id`/`updated_by_id` ของตารางที่ seed และ `audit_log.before`/`after` (ค่าเริ่มหรือการลบไม่มีอีกด้าน)

3NF: ทุกคอลัมน์ขึ้นกับ PK ของตารางตัวเอง `role.name_th`, `sort_order`, `is_active` ขึ้นกับ `code` · `role_permission.permission` และ `user_role.scope` ขึ้นกับ `id` (กับ unique คู่) ไม่มีค่าที่เก็บซ้ำ (ไม่เก็บชื่อ role ใน `user_role`) · `audit_log.before`/`after` เป็น payload หลักฐานตามข้อ JSON ของ `data-design.md`

```mermaid
erDiagram
  user ||--o{ user_role : has
  role ||--o{ user_role : assigned
  role ||--o{ role_permission : grants
  user ||--o{ audit_log : wrote
  user { text id PK; user_status status }
  role { text code PK; text name_th; int sort_order; bool is_active }
  role_permission { text id PK; text role_code FK; text permission }
  user_role { text id PK; text user_id FK; text role_code FK; text scope }
  audit_log { text id PK; text action; text target_type; text target_ref; json before; json after; timestamptz created_at; text created_by_id FK }
```

## แหล่งอ้างอิงที่ตรวจแล้ว

ตรวจกับต้นทางจริง 2026-12-09 skill อ้างเฉพาะข้อที่ตรวจแล้ว ข้อที่ยังไม่ยืนยันจะตรวจกับ package จริงใน scratch ตอน build

- vendor: `better-auth/skills` (create-auth, best-practices, emailAndPassword, organization, twoFactor, security) ไม่มีไฟล์ LICENSE และ GitHub ระบุ license = none · `prisma/skills` MIT (prisma-cli, prisma-client-api, prisma-orm-setup, prisma-database-setup, prisma-compute, upgrade guides) สอน `migrate deploy`/`migrate reset` แบบมี consent และบริการเสียเงิน (Prisma Postgres, Compute) → เขียนเอง (Clarify Q1)
- version: npm `better-auth` latest 1.7.30 (1.8 beta) · `prisma` dist-tag latest = 8.0.0-rc (Prisma docs release-status: ORM 8 ยังเป็น RC, `@prisma/client` 7.10.1, 7 ได้ support 18 เดือนหลัง 8.0 GA) · Better Auth Prisma adapter docs: "Prisma 8 not supported by the adapter yet" → skill เขียนสำหรับ Prisma 7 ตาม `data-model.md`
- Better Auth Next.js (`/docs/integrations/next`): `toNextJsHandler` จาก `better-auth/next-js` ใน `app/api/auth/[...all]/route.ts`, `nextCookies()` ต้องเป็น plugin ตัวสุดท้าย, `auth.api.getSession({ headers: await headers() })`, proxy ใช้ `getSessionCookie` จาก `better-auth/cookies` ตรวจแค่ว่ามี cookie
- Better Auth Prisma (`/docs/adapters/prisma`): `prismaAdapter(prisma, { provider: "postgresql" })`, CLI `npx auth@latest generate` (skill ระบุรุ่นที่ตรงกับ better-auth ในโปรเจกต์แทน `@latest`), migration ทำด้วย Prisma เอง, custom output ของ client ใช้ได้ (path import ของ adapter ระหว่าง `better-auth/adapters/prisma` กับ `@better-auth/prisma-adapter` ตรวจกับ package ตอน build)
- Better Auth admin plugin (`/docs/plugins/admin` + source ของ package better-auth 1.7.30 (admin plugin)): `banUser` revoke session อัตโนมัติ แต่ทุก endpoint ผ่าน `adminMiddleware` ที่ต้องมี session ของผู้เรียก และ `hasPermission` ตรวจจาก `user.role` หรือ `adminUserIds` → use-case ของเราเรียก `banUser`/`revokeUserSessions` ได้ก็ต่อเมื่อ super admin มี `user.role = admin` ซึ่งขัด `authz.md` ("ห้ามใช้ `user.role`") ดู Gate 1 Q1
- Better Auth session (`/docs/concepts/session-management`, `/cookies`): `expiresIn` ค่าเริ่ม 7 วัน, `updateAge`, `cookieCache` (`maxAge`) ทำให้ session ที่ revoke แล้วยังใช้ได้จน cache หมด, `advanced.useSecureCookies`, `advanced.cookiePrefix`
- Better Auth generic OAuth (`/docs/plugins/generic-oauth`): `genericOAuth({ config: [{ providerId, clientId, clientSecret, discoveryUrl, scopes, pkce }] })` pkce ค่าเริ่ม true, callback `/api/auth/callback/:providerId` (ไม่ใช่ `/oauth2/callback/`), client `signIn.social({ provider })` (ตรวจกับ package ตอน build) docs แนะนำ plugin `sso` เฉพาะเมื่อแต่ละ org มี IdP ของตัวเองหรือใช้ SAML
- Better Auth magic link (`/docs/plugins/magic-link`): `magicLink({ sendMagicLink({ email, token, url }, ctx) })`, `expiresIn` ค่าเริ่ม 300 วินาที, `disableSignUp` ค่าเริ่ม false, client `magicLinkClient`, `signIn.magicLink({ email, callbackURL })`
- Better Auth test (`/docs/plugins/test-utils`): plugin `testUtils` จาก `better-auth/plugins` ใช้กับ instance เฉพาะ test, `(await auth.$context).test` มี `createUser`, `saveUser`, `login`, `getAuthHeaders({ userId })`, `getCookies`
- Prisma 7 config (`/docs/orm/v7/reference/prisma-config-reference`): `defineConfig`, `env` จาก `prisma/config`, 7 ไม่โหลด `.env` เอง (docs ใช้ `import "dotenv/config"` skill ใช้ `process.loadEnvFile()` ของ Node 20.12+ แทนเพื่อไม่เพิ่ม dependency), `migrations.path`, `migrations.seed`, `datasource.url`
- Prisma 7 multi-file (`/docs/orm/v7/prisma-schema/overview/location`): `schema` ชี้โฟลเดอร์ได้, `schema.prisma` ที่มี generator อยู่ชั้นบนสุดของโฟลเดอร์นั้น, migrations อยู่ระดับเดียวกับ `schema.prisma` (ตรวจกับ `migrations.path` ตอน build)
- Prisma 7 generator/adapter: `provider = "prisma-client"` + `output` บังคับ, `PrismaPg` จาก `@prisma/adapter-pg` ส่งเป็น `adapter`
- Prisma 7 migrate/seed (CLI reference): `migrate dev` ไม่รัน seed แล้ว, seed ผ่าน `prisma db seed` เท่านั้น, CLI กัน `migrate reset`/`db push --force-reset` เมื่อ agent รัน (ต้องมีข้อความยินยอมของคนใน `PRISMA_USER_CONSENT_FOR_DANGEROUS_AI_ACTION`) กฎเรายังห้าม agent รันเอง
- Prisma 7 transaction: `$transaction([...])` และ interactive `$transaction(async (tx) => …, { maxWait, timeout, isolationLevel })` ค่าเริ่ม maxWait 2000 ms, timeout 5000 ms, "Keep transactions short"
- Prisma 7 error: `Prisma.PrismaClientKnownRequestError` จาก client ที่ generate, P2002 unique, P2025 not found
- Prisma 7 integration testing (`/docs/orm/v7/prisma-client/testing/integration-testing`): Postgres ใน Docker Compose DB แยก, `.env.test`, `migrate deploy` ก่อนรัน test
