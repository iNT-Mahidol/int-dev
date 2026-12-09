# int-dev: skill Better Auth, Prisma และ RBAC สำหรับ stack nextjs

สถานะ: draft · ขนาด: L · อนุมัติโดย: - · ผู้ขอยืนยัน: หม่อน · Task: task_cddb8cfd01eb

สาม skill ครอบ auth, schema/migration และสิทธิ์ ตรงแถว L "auth" และ "ข้ามโดเมน" effort ของ session: high (บังคับตาม `agents.md` เพราะเป็น auth/security และ schema)

## Intent

ดู `.claude/prds/int-dev-nextjs-stack-skills.prd.md`

## Clarify

ถามผ่าน coordinator หม่อนตอบตามที่แนะนำทุกข้อ ข้อเท็จจริงที่ใช้ตั้งคำถามอยู่ใน "แหล่งอ้างอิงที่ตรวจแล้ว"

- Q1: vendor skill ทางการหรือเขียนเอง → A: เขียนเองทั้งสาม skill อ้างเอกสารทางการเวอร์ชันปัจจุบันเป็นลิงก์ (Better Auth skills ไม่มี license จึง vendor ไม่ได้, prisma/skills เป็น MIT แต่สอน migrate deploy/reset และบริการเสียเงิน ขัด `data.md`) (หม่อน 2026-12-09 ผ่าน coordinator)
- Q2: รูปแบบและการเรียก → A: สาม skill แยก `nextjs-better-auth`, `nextjs-prisma`, `nextjs-rbac` agent เรียกเองได้เมื่อทำเรื่องนั้นในโปรเจกต์ INT stack nextjs ยกเว้นกฎลงท้าย description "/int:<name> เท่านั้น" แบบ `owasp-top-10` (หม่อน 2026-12-09 ผ่าน coordinator)
- Q3: scaffold อยู่ในรูปไหน → A: RBAC มีไฟล์ตัวอย่างโค้ดจริงใน skill (schema, seed, can(), guard, test) ให้คัดแล้วปรับ Better Auth และ Prisma เป็นขั้นตอน + snippet สั้น (หม่อน 2026-12-09 ผ่าน coordinator)
- Q4: login แต่ละสภาพแวดล้อม → A: production ADFS ผ่าน plugin `genericOAuth` (OIDC), e2e/test ใช้ mock OIDC server ผ่าน code path เดียวกัน, local dev login = magic link ที่พิมพ์ลิงก์ลง log เปิดเมื่อ `DEV_AUTH_ENABLED` และอีเมลอยู่ใน `DEV_AUTH_ALLOW_EMAILS` ปิดเสมอเมื่อ `NODE_ENV=production`, magic link ส่งอีเมลจริงเฉพาะเมื่อ plan ของโปรเจกต์ระบุ ไม่แก้ `nextjs.md` (หม่อน 2026-12-09 ผ่าน coordinator)
- Q5: test กับ DB จริง → A: script ของโปรเจกต์ (`pnpm test:db`) apply migration ได้เฉพาะ DB ทดสอบใน docker ที่ชื่อลงท้าย `_test` script หยุดถ้าไม่ใช่, agent ยังห้ามรัน `migrate deploy` ตรงๆ, ห้ามแตะ port 5433/5442 และ production, เพิ่มข้อยกเว้นนี้ในกฎ source (หม่อน 2026-12-09 ผ่าน coordinator)

## แหล่งอ้างอิงที่ตรวจแล้ว

ตรวจกับต้นทางจริง 2026-12-09 skill อ้างเฉพาะข้อที่ตรวจแล้ว ข้อที่ยังไม่ยืนยันจะตรวจกับ package จริงใน scratch ตอน build

- vendor: `better-auth/skills` (create-auth, best-practices, emailAndPassword, organization, twoFactor, security) ไม่มีไฟล์ LICENSE และ GitHub ระบุ license = none · `prisma/skills` MIT (prisma-cli, prisma-client-api, prisma-orm-setup, prisma-database-setup, prisma-compute, upgrade guides) สอน `migrate deploy`/`migrate reset` แบบมี consent และบริการเสียเงิน (Prisma Postgres, Compute) → เขียนเอง (Clarify Q1)
- version: npm `better-auth` latest 1.7.30 (1.8 beta) · `prisma` dist-tag latest = 8.0.0-rc (Prisma docs release-status: ORM 8 ยังเป็น RC, `@prisma/client` 7.10.1, 7 ได้ support 18 เดือนหลัง 8.0 GA) · Better Auth Prisma adapter docs: "Prisma 8 not supported by the adapter yet" → skill เขียนสำหรับ Prisma 7 ตาม `data-model.md`
- Better Auth Next.js (`/docs/integrations/next`): `toNextJsHandler` จาก `better-auth/next-js` ใน `app/api/auth/[...all]/route.ts`, `nextCookies()` ต้องเป็น plugin ตัวสุดท้าย, `auth.api.getSession({ headers: await headers() })`, proxy ใช้ `getSessionCookie` จาก `better-auth/cookies` ตรวจแค่ว่ามี cookie
- Better Auth Prisma (`/docs/adapters/prisma`): `prismaAdapter(prisma, { provider: "postgresql" })`, CLI `npx auth@latest generate`, migration ทำด้วย Prisma เอง, custom output ของ client ใช้ได้ (path import ของ adapter ระหว่าง `better-auth/adapters/prisma` กับ `@better-auth/prisma-adapter` ตรวจกับ package ตอน build)
- Better Auth admin plugin (`/docs/plugins/admin` + source 1.7.30 `plugins/admin/routes.mjs`): `banUser` revoke session อัตโนมัติ แต่ทุก endpoint ผ่าน `adminMiddleware` ที่ต้องมี session ของผู้เรียก และ `hasPermission` ตรวจจาก `user.role` หรือ `adminUserIds` → use-case ของเราเรียก `banUser`/`revokeUserSessions` ได้ก็ต่อเมื่อ super admin มี `user.role = admin` ซึ่งขัด `authz.md` ("ห้ามใช้ `user.role`") ดู Gate 1 Q1
- Better Auth session (`/docs/concepts/session-management`, `/cookies`): `expiresIn` ค่าเริ่ม 7 วัน, `updateAge`, `cookieCache` (`maxAge`) ทำให้ session ที่ revoke แล้วยังใช้ได้จน cache หมด, `advanced.useSecureCookies`, `advanced.cookiePrefix`
- Better Auth generic OAuth (`/docs/plugins/generic-oauth`): `genericOAuth({ config: [{ providerId, clientId, clientSecret, discoveryUrl, scopes, pkce }] })` pkce ค่าเริ่ม true, callback `/api/auth/callback/:providerId` (ไม่ใช่ `/oauth2/callback/`), client `signIn.social({ provider })` (ตรวจกับ package ตอน build) docs แนะนำ plugin `sso` เฉพาะเมื่อแต่ละ org มี IdP ของตัวเองหรือใช้ SAML
- Better Auth magic link (`/docs/plugins/magic-link`): `magicLink({ sendMagicLink({ email, token, url }, ctx) })`, `expiresIn` ค่าเริ่ม 300 วินาที, `disableSignUp` ค่าเริ่ม false, client `magicLinkClient`, `signIn.magicLink({ email, callbackURL })`
- Better Auth test (`/docs/plugins/test-utils`): plugin `testUtils` จาก `better-auth/plugins` ใช้กับ instance เฉพาะ test, `(await auth.$context).test` มี `createUser`, `saveUser`, `login`, `getAuthHeaders({ userId })`, `getCookies`
- Prisma 7 config (`/docs/orm/v7/reference/prisma-config-reference`): `defineConfig`, `env` จาก `prisma/config`, ต้อง `import "dotenv/config"` เอง (7 ไม่โหลด `.env`), `migrations.path`, `migrations.seed`, `datasource.url`
- Prisma 7 multi-file (`/docs/orm/v7/prisma-schema/overview/location`): `schema` ชี้โฟลเดอร์ได้, `schema.prisma` ที่มี generator อยู่ชั้นบนสุดของโฟลเดอร์นั้น, migrations อยู่ระดับเดียวกับ `schema.prisma` (ตรวจกับ `migrations.path` ตอน build)
- Prisma 7 generator/adapter: `provider = "prisma-client"` + `output` บังคับ, `PrismaPg` จาก `@prisma/adapter-pg` ส่งเป็น `adapter`
- Prisma 7 migrate/seed (CLI reference): `migrate dev` ไม่รัน seed แล้ว, seed ผ่าน `prisma db seed` เท่านั้น, CLI กัน `migrate reset`/`db push --force-reset` เมื่อ agent รัน (ต้องมีข้อความยินยอมของคนใน `PRISMA_USER_CONSENT_FOR_DANGEROUS_AI_ACTION`) กฎเรายังห้าม agent รันเอง
- Prisma 7 transaction: `$transaction([...])` และ interactive `$transaction(async (tx) => …, { maxWait, timeout, isolationLevel })` ค่าเริ่ม maxWait 2000 ms, timeout 5000 ms, "Keep transactions short"
- Prisma 7 error: `Prisma.PrismaClientKnownRequestError` จาก client ที่ generate, P2002 unique, P2025 not found
- Prisma 7 integration testing (`/docs/orm/v7/prisma-client/testing/integration-testing`): Postgres ใน Docker Compose DB แยก, `.env.test`, `migrate deploy` ก่อนรัน test

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate: ไม่เขียนโค้ดหรือแก้กฎก่อน Gate 1 | ✅ หยุดที่ Gate 1 ยังไม่สร้างไฟล์ skill |
| Gate: Requirements เปลี่ยนหลัง Gate 1 ต้องขอใหม่ | ✅ |
| Gate: PO ผ่าน Gate 2, คนเป็นผู้ merge, ไม่ deploy | ✅ G2-M1, G2-M2, PR ให้หม่อน merge, repo ไม่มี deploy |
| ขนาดงาน: ไม่แน่ใจเลือกใหญ่กว่า | ✅ L: auth + schema/migration + สิทธิ์ สาม skill และแก้กฎ effort high |
| Plan: หัวข้อครบตาม TEMPLATE, บรรทัดหัวและ marker ตรงตัว | ✅ |
| Plan: Clarify ก่อน plan, ไม่มีป้าย NEEDS CLARIFICATION | ✅ |
| Plan: ทุก R# มี story, story มีทดสอบแยก, ท้าย milestone มี G2 | ✅ |
| Plan: ไม่เกิน 40 KB, design ยาวอยู่ใน PRD | ✅ รายชื่อไฟล์ template อยู่ใน PRD |
| คนเขียนทีละคน | ✅ worker เดียว ไม่มี helper |
| ข้อตรวจตอน review: auth/permission → `/security-review` | ✅ review ของ M1 และ M2 เรียก `/security-review` (Better Auth, RBAC) |
| ข้อตรวจตอน review: schema → db-reviewer | ✅ template schema ของ RBAC ให้ reviewer ตรวจตาม `data-design.md` และ `data-model.md` |
| Corporate Identity | ✅ ไม่มี UI |
| ห้าม: secret, push main, force push, `--no-verify`, `.env` | ✅ template ใช้ชื่อ env ไม่มีค่า secret, ไม่แตะ `.env` ของ repo ใด |
| repo public: ไม่มี file:line, branch, commit ของ repo อื่น | ✅ อ้างแค่เอกสาร public ของ Better Auth/Prisma |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ✅ ใช้ layer ตาม `domains.md`/`actions.md` เดิม dependency เฉพาะที่ stack มีแล้ว (better-auth, prisma, @prisma/adapter-pg, vitest, zod) |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ RBAC 4 ตาราง (`role`, `role_permission`, `user_role`, `audit_log`) + คอลัมน์ `user.status` ตามที่ `authz.md` บังคับ |
| ทดสอบแบบ integration ก่อน | ✅ template test ของ RBAC รันกับ Postgres จริง (`*.db.test.ts`) มี unit test เฉพาะ policy ที่ pure |

### Complexity Tracking

ไม่มี

## ผลกระทบต่อ data model

ไม่มีต่อ repo นี้ (Markdown/JSON) skill `nextjs-rbac` ส่ง schema ตัวอย่างให้โปรเจกต์คัด ออกแบบตาม `data-design.md` และ `data-model.md`:

- `user` (ของ Better Auth, `@@map("user")`) เพิ่ม `status` enum `user_status` (`active`, `disabled`) ค่าเริ่ม `active` ผ่าน `user.additionalFields` (`input: false`) ไม่ใช้ `user.role`
- `role`: `key` text PK (lookup ตามข้อ "lookup table ใช้ code"), `label_th`, `is_active`, `created_at`, `updated_at`, `created_by_id`, `updated_by_id` · key `super_admin` สงวนในโค้ด
- `role_permission` (grant): `role_key` FK, `permission` text, `created_at`, `created_by_id`, PK (`role_key`, `permission`) · CHECK ห้าม `role_key = 'super_admin'` และห้าม permission ใน `SUPER_ADMIN_ONLY` (เขียนใน migration)
- `user_role` (assignment): `id`, `user_id` FK, `role_key` FK, `scope` text NOT NULL ไม่มี default (ค่า `all` = ทั้งองค์กร), `created_at`, `created_by_id`, unique (`user_id`, `role_key`, `scope`) · ระบบหน่วยเดียวลบคอลัมน์ scope ตาม `authz.md` (ดู Gate 1 Q2)
- `audit_log`: `id`, `actor_id` FK user, `action`, `entity_type`, `entity_id`, `before` Json, `after` Json, `created_at` (Json ได้ตามข้อ payload ก่อน/หลังใน audit ของ `data-design.md`) เพิ่มอย่างเดียว ห้าม update/delete
- ทุก model มี `///` comment และ COMMENT ON ใน SQL ตัวอย่าง

## ระดับข้อมูล

ไม่มีคอลัมน์ใหม่ใน repo นี้ ตัวอย่างใน skill: `user.status`, `role.*`, `role_permission.*`, `user_role.*` ทั่วไป · `audit_log.before`/`after` อาจมีข้อมูลส่วนบุคคล (อีเมลของ user ที่ถูกมอบ role) → template เก็บแค่ id และ key ไม่เก็บอีเมลหรือชื่อ

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `plugins/int/skills/nextjs-prisma/SKILL.md` | ขั้นตั้ง Prisma 7 (prisma.config.ts, multi-file `prisma/schema/`, generator `prisma-client` + `@prisma/adapter-pg`, client singleton), naming ตาม `data-design.md`/`data-model.md`, migration (`migrate dev --create-only` แล้วแก้ SQL, ไม่ deploy/reset/push), seed idempotent ผ่าน `prisma db seed`, query ใน db-functions/composition queries, transaction, แปลง P2002/P2025, test กับ DB จริงผ่าน `pnpm test:db` (Clarify Q5) และ checklist ตรวจโปรเจกต์เดิม (US2, AC3) |
| R2 | `plugins/int/skills/nextjs-better-auth/SKILL.md` | ขั้นตั้ง Better Auth 1.7 กับ App Router + Prisma adapter (ไฟล์ config ตาม `authz.md`, route handler, `nextCookies`, getSession ใน DAL, proxy แค่ redirect), session/cookie (`useSecureCookies`, `cookieCache` ปิดหรือสั้น), ADFS ผ่าน `genericOAuth`, mock OIDC ใน e2e, dev login magic link ภายใต้ `DEV_AUTH_*` (Clarify Q4), ปิด user/revoke session ตามคำตอบ Gate 1 Q1, test ด้วย `testUtils`, checklist ตรวจโปรเจกต์เดิม (US1, AC2) |
| R3 | `plugins/int/skills/nextjs-rbac/` | `SKILL.md` ขั้น scaffold + checklist ตรวจโปรเจกต์เดิม และ `templates/` (schema, SQL เพิ่มใน migration, seed, `PERMISSIONS`, `can()`, guard กันยกสิทธิ์และ super admin คนสุดท้าย, load actor ต่อ request, use-case ตัวอย่าง ปิด user/แก้ grant/มอบ role พร้อม audit, test matrix ชุดมาตรฐาน, `docs/permission-matrix.md`) ตรงทุกข้อของ `authz.md` (US3, AC4) |
| R4 | ทั้งสาม skill | อ้างไฟล์กฎด้วยชื่อไฟล์ ไม่คัดกฎ ไม่ขัดกฎ, frontmatter `name` + `description` บอกว่าใช้เมื่อไรและเฉพาะโปรเจกต์ที่มี `.claude/rules/stack/nextjs.md`, ไม่มี `disable-model-invocation`, ลิงก์เอกสารทางการ (AC1, AC7) |
| R5 | `source/21-rules-nextjs/data.md`, `data-model.md` (+ templates) | ข้อยกเว้น: script `pnpm test:db` apply migration ได้เฉพาะ DB ทดสอบใน docker ที่ชื่อลงท้าย `_test` และหยุดถ้าไม่ใช่, agent ยังห้ามรัน `migrate deploy` ตรง, ห้ามแตะ DB ของ production หรือ port ของ DB อื่นที่ไม่ใช่ของ test (Clarify Q5) |
| R6 | `source/21-rules-nextjs/authz.md`, `nextjs.md`, `data-model.md` (+ templates) | บรรทัดชี้ skill (`int:nextjs-rbac`, `int:nextjs-better-auth`, `int:nextjs-prisma`) และแก้ประโยค revoke session ตามคำตอบ Gate 1 Q1 |
| R7 | `CLAUDE.md` (repo), `README.md`, `plugin.json`, `CHANGELOG.md` | กฎลงท้าย description ใน `CLAUDE.md` ยกเว้นสาม skill นี้ (Clarify Q2), README หัวข้อ skill ของ stack nextjs, version 0.19.0 + CHANGELOG (AC6) |
| R8 | วิจัย vendor | ผลวิจัยและข้อสรุปอยู่ในหัวข้อ "แหล่งอ้างอิงที่ตรวจแล้ว" ของ plan นี้ และ CHANGELOG บอกว่าทำไมไม่ vendor (US4, AC5) |

## Milestone M1: Prisma และ Better Auth

- [ ] **S1 กฎ test:db** (S) (R5) ทดสอบแยก: `diff source/21-rules-nextjs/data.md …/stack/data.md` และ `data-model.md` ว่าง, grep `_test` พบในทั้งสองไฟล์ Done: ข้อยกเว้นตาม Q5 ไม่ขัดบรรทัด "ห้ามรัน migrate deploy"
- [ ] **S2 skill nextjs-prisma** (M) (R1, R4) ทดสอบแยก: scratch project (pnpm, prisma 7.10.x, Postgres ใน docker port ที่ไม่ใช่ 5433/5442) ทำตาม SKILL.md ทีละขั้น: `prisma validate`, `migrate dev --create-only` ลง DB `_test`, `prisma db seed` สองครั้งได้ผลเท่าเดิม, script `test:db` หยุดเมื่อ URL ไม่ลงท้าย `_test` (exit ≠ 0), transaction test ผ่าน และ `claude plugin validate --strict plugins/int` Done: ทุกคำสั่งใน skill รันได้จริงกับ package เวอร์ชันที่ระบุ
- [ ] **S3 skill nextjs-better-auth** (M) (R2, R4) ทดสอบแยก: scratch project เดียวกัน better-auth 1.7.30 + Prisma adapter: `npx auth@latest generate` ได้ model ที่ map snake_case, test ด้วย `testUtils` สร้าง user → `getSession` ได้ → ปิด user ตามวิธีใน skill → `getSession` คืน null, dev magic link ปิดเมื่อ `NODE_ENV=production`, ตรวจ import path ทุกตัวใน skill กับ package Done: snippet ทุกชิ้นใน skill compile (`tsc --noEmit`) และ test ผ่าน
- [ ] **S4 ชี้ skill และ revoke ในกฎ** (S) (R6) ทดสอบแยก: diff source กับ templates ว่าง, grep `int:nextjs-` ใน `authz.md`, `nextjs.md`, `data-model.md` Done: ประโยค revoke ตรงกับวิธีใน skill Better Auth
- [ ] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง

## Milestone M2: RBAC และ release

- [ ] **S5 template RBAC** (L) (R3) ทดสอบแยก: คัด `templates/` ลง scratch project จาก M1 (หรือสร้างใหม่ตาม skill nextjs-prisma) `migrate dev --create-only` + วาง SQL เพิ่ม, `pnpm test:db` ผ่าน test matrix ครบ: allowed/forbidden ต่อ permission, นอก scope ไม่เห็น, ให้ permission/scope เกินที่มีไม่ได้, แก้ role/grant/status ตัวเองไม่ได้, super admin คนสุดท้ายถอด/ปิดไม่ได้, grant ของ super_admin และ super-admin-only ถูก CHECK ปฏิเสธ, role ที่ปิดไม่ให้สิทธิ์, ปิด user แล้ว session หาย + request ถัดไปปฏิเสธ, audit row อยู่ใน transaction เดียวกัน, seed idempotent Done: `tsc --noEmit` และ test ผ่าน
- [ ] **S6 skill nextjs-rbac** (M) (R3, R4) ทดสอบแยก: ทุกข้อของ `authz.md` มีขั้นหรือไฟล์ใน skill (ตารางเทียบใน commit message), checklist ตรวจโปรเจกต์เดิมครบทุกหัวข้อของ `authz.md`, `validate --strict` Done: ไม่มีประโยคที่ขัด `authz.md`
- [ ] **S7 release** (S) (R7, R8) ทดสอบแยก: `claude plugin validate --strict plugins/int` และ `.`, diff ทุกคู่ใน CLAUDE.md ว่าง, version 0.19.0 ใน `plugin.json` เท่านั้น, CHANGELOG มีหัว 0.19.0 Done: README และ CLAUDE.md บอกข้อยกเว้น description
- [ ] **G2-M2** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง

## Risks

- API ของ Better Auth/Prisma เปลี่ยนหลังเขียน → skill ระบุเวอร์ชันที่ตรวจ (better-auth 1.7.30, prisma 7.10.x) และขั้นแรกให้เทียบเวอร์ชันในโปรเจกต์ก่อนใช้ snippet
- skill เรียกเองได้ทุกโปรเจกต์ที่เปิด plugin int → description จำกัด stack nextjs, ขั้นแรกตรวจว่ามี `.claude/rules/stack/nextjs.md` ไม่มีให้หยุด
- skill คัดกฎจนขัดกันเมื่อกฎเปลี่ยน → skill อ้างชื่อไฟล์กฎ ไม่คัดเนื้อ, verify grep ประโยคเทียบ
- template RBAC กลายเป็นโค้ดที่ไม่ได้รัน → S5 รัน test จริงใน scratch ก่อนติ๊ก
- scratch DB ชนกับ DB ที่ใช้อยู่ (5442, 5433, mock-oidc 8200) → scratch ใช้ container และ port ของตัวเอง ลบเมื่อจบ
- prisma dist-tag latest เป็น 8 RC → skill ระบุให้ติดตั้ง `prisma@7` ชัด

## ตัดสินใจเอง (technical, decided)

- ชื่อ skill `nextjs-better-auth`, `nextjs-prisma`, `nextjs-rbac` (เรียกเป็น `int:nextjs-*`)
- skill เขียนภาษาไทยแบบ skill อื่นใน repo, ลิงก์เอกสารทางการเป็น URL
- template RBAC วางตามแบบ `src/domains/identity/` (nextjs.md ใช้โครงเต็มทุกระบบ) และบอกที่วางสำหรับ feature folder (`src/lib/auth/`) ในตารางเดียว
- test DB: docker compose ของโปรเจกต์ DB ชื่อ `<app>_test` port ตั้งในโปรเจกต์ ตัวอย่างใช้ 55432 (ไม่ใช่ 5433/5442)
- ไฟล์ test DB ชื่อ `*.db.test.ts` (ตรงกับ supabase) รันด้วย `pnpm test:db` แยกจาก `pnpm test`
- `audit_log` ตารางเดียวแบบ generic (before/after Json) แทนตาราง audit ต่อเรื่อง
- `cookieCache` ในตัวอย่างปิดไว้ (ค่าเริ่ม) เพื่อให้ revoke มีผลทันที ถ้าเปิดต้องพึ่ง status ตาม `authz.md`
- ไม่ใช้ plugin `sso` (ADFS เป็น IdP เดียว docs แนะนำ sso เฉพาะหลาย IdP/SAML)

## Gate 1 questions

Q1 ปิด user แล้ว revoke session อย่างไร (ข้อเท็จจริง: endpoint ของ plugin `admin` ตรวจว่าผู้เรียกมี `user.role` เป็น admin หรืออยู่ใน `adminUserIds` super admin ของเรามาจาก `user_role` จึงเรียก `banUser`/`revokeUserSessions` ไม่ได้ถ้าไม่ตั้ง `user.role` ซึ่ง `authz.md` ห้าม)
- A (แนะนำ) ไม่เปิด plugin `admin` use-case ปิด user ตั้ง `status = disabled` และลบแถว `session` ของ user นั้นใน transaction เดียวกัน (db-function ของ identity) แก้ประโยคใน `authz.md` ให้เป็นวิธีนี้ เหตุผล: ไม่มีระบบสิทธิ์ที่สอง ทำงานกับ DB session ของ Better Auth ตรงๆ ผล: ถ้าโปรเจกต์ใช้ `secondaryStorage` (เช่น Redis) ต้องลบที่นั่นด้วย skill เขียนไว้
- B เปิด plugin `admin` และใส่ id ของ super admin ใน `adminUserIds` จาก env ผล: รายชื่อ super admin อยู่สองที่ (env และ `user_role`) ต้อง deploy เมื่อเปลี่ยน
- C เปิด plugin `admin` และ sync `user.role = admin` ให้ super admin ผล: ขัด `authz.md` ต้องแก้กฎ

Q2 role assignment ของ user
- A (แนะนำ) ตาราง `user_role` หลายแถวต่อ user แต่ละแถวมี scope (เช่น role ผู้อนุมัติใน unit A, role ผู้ดูใน unit B) เหตุผล: `authz.md` ให้ scope อยู่ที่ grant หรือ assignment และระบบหลายหน่วยงานต้องให้คนเดียวมีบทบาทต่างกันต่อหน่วย ผล: `can()` รวมสิทธิ์จากทุกแถวและคืน scope ที่ได้
- B คอลัมน์ `role_key` คอลัมน์เดียวบน `user` แบบ supabase (`account.role_key`) และ scope บน grant ผล: คนหนึ่งมีได้ role เดียว ระบบหลายหน่วยต้องสร้าง role ต่อหน่วย
- C แบบ A แต่ไม่มี scope ใน template (เพิ่มเองเมื่อมีหลายหน่วย) ผล: ระบบหลายหน่วยลืมเพิ่ม scope ได้

### คำตอบ Gate 1

(รอ PO)
