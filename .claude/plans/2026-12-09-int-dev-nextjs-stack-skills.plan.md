# int-dev: skill Better Auth, Prisma และ RBAC สำหรับ stack nextjs

สถานะ: approved · ขนาด: L · อนุมัติโดย: หม่อน 2026-12-09 · ผู้ขอยืนยัน: หม่อน · Task: task_cddb8cfd01eb

สาม skill ครอบ auth, schema/migration และสิทธิ์ ตรงแถว L "auth" และ "ข้ามโดเมน" effort ของ session: high (บังคับตาม `agents.md` เพราะเป็น auth/security และ schema)

## Intent

ดู `.claude/prds/int-dev-nextjs-stack-skills.prd.md`

## Clarify

ถามผ่าน coordinator หม่อนตอบตามที่แนะนำทุกข้อ ข้อเท็จจริงที่ใช้ตั้งคำถามอยู่ใน "แหล่งอ้างอิงที่ตรวจแล้ว" ของ PRD

- Q1: vendor skill ทางการหรือเขียนเอง → A: เขียนเองทั้งสาม skill อ้างเอกสารทางการเวอร์ชันปัจจุบันเป็นลิงก์ (Better Auth skills ไม่มี license จึง vendor ไม่ได้, prisma/skills เป็น MIT แต่สอน migrate deploy/reset และบริการเสียเงิน ขัด `data.md`) (หม่อน 2026-12-09 ผ่าน coordinator)
- Q2: รูปแบบและการเรียก → A: สาม skill แยก `nextjs-better-auth`, `nextjs-prisma`, `nextjs-rbac` agent เรียกเองได้เมื่อทำเรื่องนั้นในโปรเจกต์ INT stack nextjs ยกเว้นกฎลงท้าย description "/int:<name> เท่านั้น" แบบ `owasp-top-10` (หม่อน 2026-12-09 ผ่าน coordinator)
- Q3: scaffold อยู่ในรูปไหน → A: RBAC มีไฟล์ตัวอย่างโค้ดจริงใน skill (schema, seed, can(), guard, test) ให้คัดแล้วปรับ Better Auth และ Prisma เป็นขั้นตอน + snippet สั้น (หม่อน 2026-12-09 ผ่าน coordinator)
- Q4: login แต่ละสภาพแวดล้อม → A: production ADFS ผ่าน plugin `genericOAuth` (OIDC), e2e/test ใช้ mock OIDC server ผ่าน code path เดียวกัน, local dev login = magic link ที่พิมพ์ลิงก์ลง log เปิดเมื่อ `DEV_AUTH_ENABLED` และอีเมลอยู่ใน `DEV_AUTH_ALLOW_EMAILS` ปิดเสมอเมื่อ `NODE_ENV=production`, magic link ส่งอีเมลจริงเฉพาะเมื่อ plan ของโปรเจกต์ระบุ ไม่แก้ `nextjs.md` (หม่อน 2026-12-09 ผ่าน coordinator)
- Q5: test กับ DB จริง → A: script ของโปรเจกต์ (`pnpm test:db`) apply migration ได้เฉพาะ DB ทดสอบใน docker ที่ชื่อลงท้าย `_test` script หยุดถ้าไม่ใช่, agent ยังห้ามรัน `migrate deploy` ตรงๆ, ห้ามแตะ DB อื่นที่รันอยู่ในเครื่องและ production, เพิ่มข้อยกเว้นนี้ในกฎ source (หม่อน 2026-12-09 ผ่าน coordinator)

## แหล่งอ้างอิงที่ตรวจแล้ว

อยู่ใน PRD หัวข้อ "แหล่งอ้างอิงที่ตรวจแล้ว" (ย้ายเพื่อคุมขนาด plan)

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate: ไม่เขียนโค้ดหรือแก้กฎก่อน Gate 1 | ✅ หยุดที่ Gate 1 ยังไม่สร้างไฟล์ skill |
| Gate: Requirements เปลี่ยนหลัง Gate 1 ต้องขอใหม่ · ทำต่างจาก plan ให้แก้ plan ใน commit เดียวกัน | ✅ |
| Gate 2: `/int:pr` ติ๊ก G2 ก่อน push | ✅ รูปแบบ PR ให้ PO เลือกใน Gate 1 Q3 |
| Gate: ขอ Gate 1 เมื่อมี `Analyze: สะอาด` | ✅ ขอหลังแก้ CRITICAL/HIGH ของ analyze |
| Gate: merge เมื่อ PO พูดว่า "merge" เท่านั้น | ✅ worker ไม่ merge |
| Clarify ถามไม่เกิน 5 ข้อ | ✅ ถาม 5 ข้อ |
| Gate: Production คนอนุมัติและกดเอง (PO เป็นผู้พัฒนาต้องมีผู้อนุมัติอีกคน) | ✅ ไม่มี production ใน repo นี้ skill บอกว่า agent ไม่รัน `migrate deploy` เอง apply ได้เฉพาะผ่าน `pnpm test:db` กับ DB `_test` |
| Gate: PO ผ่าน Gate 2, คนเป็นผู้ merge, ไม่ deploy | ✅ G2-M1, G2-M2, PR ให้หม่อน merge, repo ไม่มี deploy |
| ขนาดงาน: ไม่แน่ใจเลือกใหญ่กว่า | ✅ L: auth + schema/migration + สิทธิ์ สาม skill และแก้กฎ effort high |
| ขนาดงาน L: แบ่ง milestone, review ครั้งเดียวต่อ milestone, 1 milestone = 1 session | ✅ M1 (Prisma + Better Auth), M2 (RBAC + release) review และ Gate 2 ต่อ milestone |
| Plan: ที่เก็บ `.claude/plans/` ที่เดียว 1 change = 1 ไฟล์ | ✅ |
| Plan: PRD เฉพาะงาน L หรือกำกวม | ✅ L มี PRD |
| Plan: เกิน 40 KB ย้าย story ที่เสร็จไป history | ✅ ตอนนี้ ~33 KB ถ้าเกินตอน converge ย้ายไป `completed/` |
| Plan: Converge ต่อท้ายใต้ `## Converge <n> (M<k>)` | ✅ รัน `/int:converge` ท้ายแต่ละ milestone ไม่แก้บรรทัดเดิม |
| Plan: หัวข้อครบตาม TEMPLATE, บรรทัดหัวและ marker ตรงตัว | ✅ |
| Plan: Constitution check ครบ ❌ มีเหตุผล | ✅ ข้อ ❌ ของ checklist มีแถวใน Complexity Tracking |
| Plan: Complexity Tracking ตอบ checklist 3 ข้อ | ✅ |
| Gate 1: PO ตอบแล้วแก้หัวเป็น `approved` + `อนุมัติโดย` และบันทึกคำตอบ | ✅ ทำหลังได้คำตอบผ่าน coordinator ถ้า Q1 = B ลบ R6 และ S4 ใน commit เดียวกัน |
| Plan: Clarify ก่อน plan, ไม่มีป้าย NEEDS CLARIFICATION | ✅ |
| Plan: ทุก R# มี story, story มีทดสอบแยก, ท้าย milestone มี G2 | ✅ |
| Plan: ไม่เกิน 40 KB, design ยาวอยู่ใน PRD | ✅ รายชื่อไฟล์ template อยู่ใน PRD |
| Plan: มีหัวข้อผลกระทบต่อ data model | ✅ schema ตัวอย่างของ skill RBAC |
| Plan: รูปแบบบรรทัด story และ G2 ท้ายทุก milestone | ✅ G2-M1, G2-M2 |
| Slash command ตามขั้น: Claude ไม่เรียก skill เองถ้าไม่ได้ถูกสั่ง | ✅ R9 จำกัดข้อนี้เป็น skill ขั้น SDLC ตาม Clarify Q2 skill ขั้น SDLC ยังเรียกเมื่อสั่งเท่านั้น |
| คนเขียนทีละคน | ✅ worker เดียว ไม่มี helper |
| คนเขียนทีละคน: subagent ที่แก้ไฟล์ทำงานทีละตัว | ✅ subagent ที่ใช้อ่านอย่างเดียว (analyze, converge, review, web-fetch) |
| คนเขียนทีละคน: ห้ามสร้าง git worktree เองนอก Orca | ✅ ทำใน Orca workspace ที่ได้มา scratch เป็นโฟลเดอร์ธรรมดา ไม่ใช่ worktree |
| ข้อตรวจตอน review: คอลัมน์อ่อนไหว/ความลับ, crypto, key → `/security-review` A04 | ✅ ไม่มีคอลัมน์ระดับนั้น เรียก `/security-review` เพิ่มเองใน M1 และ M2 เพราะเป็นงาน auth (ตาม `agents.md` และ `authz.md`) |
| ข้อตรวจตอน review: schema → db-reviewer | ✅ template schema ของ RBAC ให้ reviewer ตรวจตาม `data-design.md` และ `data-model.md` |
| ข้อตรวจตอน review: ตรง Requirements ไม่มีงานนอกขอบเขต ไม่มี secret/ข้อมูลส่วนบุคคลใน log | ✅ template log แค่ id และ permission |
| ข้อตรวจตอน review: ระดับข้อมูลตาม `data-protection.md` | ✅ มีหัวข้อระดับข้อมูล `audit_log` เก็บแค่ id และ key |
| ข้อตรวจตอน review: ทำตาม rule ใน `stack/` ที่ paths ตรง | ✅ template วางตาม `domains.md`, `actions.md`, `data.md`, `data-model.md`, `authz.md`, `testing.md` reviewer เทียบตามนั้น |
| ข้อตรวจตอน review: Important = ระบบพัง/ข้อมูลรั่ว/ผิดนโยบาย, ชื่อและสไตล์ = Nit | ✅ verify แยก Important กับ Nit |
| ข้อตรวจตอน review: test ครอบ 80% | ✅ วัด coverage ของ template RBAC ใน scratch project ของ S5 · SKILL.md เป็นข้อความ "ไม่ได้วัด" |
| Corporate Identity (ทุกข้อ) | ✅ ไม่มี UI ไม่มีหน้าจอหรือสี |
| ห้าม: secret, push main, force push, `--no-verify`, `.env` | ✅ template ใช้ชื่อ env ไม่มีค่า secret, ไม่แตะ `.env` ของ repo ใด |
| ห้าม: ลด lint, tsconfig, coverage threshold | ✅ template ใช้ TS strict และไม่ปิด check |
| ห้าม: อ้าง commit ที่ไม่ได้รันจริง | ✅ |
| ห้าม: คำสั่งถูก deny ให้เขียน BLOCKED แล้วหยุด | ✅ |
| repo public: ไม่มี file:line, branch, commit ของ repo อื่น | ✅ อ้างแค่เอกสาร public ของ Better Auth/Prisma |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ❌ layer ตาม `domains.md`/`actions.md` เดิม dependency ของแอปเฉพาะที่ stack มีแล้ว (better-auth, prisma, @prisma/adapter-pg, vitest, zod) แต่เพิ่มเครื่องมือ dev สองตัว ดู Complexity Tracking |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ 4 ตารางตามที่ `authz.md` บังคับ |
| ทดสอบแบบ integration ก่อน | ✅ template test ของ RBAC รันกับ Postgres จริง (`*.db.test.ts`) มี unit test เฉพาะ policy ที่ pure |

### Complexity Tracking

| ข้อที่ไม่ผ่าน | เหตุผล | ทางที่ง่ายกว่าและเหตุที่ไม่เลือก |
| --- | --- | --- |
| เพิ่ม image mock OIDC `ghcr.io/navikt/mock-oauth2-server` (MIT, ฟรี, ยังดูแลอยู่ release 8.0.1, มี discovery และ PKCE) ใน docker compose ของ e2e | ทดสอบ login ADFS ผ่าน code path เดียวกับ production ตาม Clarify Q4 | mock ที่ระดับ HTTP ใน test ไม่ผ่าน discovery/PKCE จริง จึงไม่จับ config ผิด |
| story S3, S5, S6 ทดสอบต่อจาก story ก่อนหน้า | S3 ใช้ขั้นตั้ง Prisma ของ S2, S5 คัด template ลง scratch ที่ตั้งตาม skill ของ M1, S6 อ่าน template จาก S5 การตั้ง scratch ซ้ำทุก story คือการเขียนขั้นเดียวกันสองที่ | เขียน setup script แยกต่อ story ซ้ำกับเนื้อ skill และไม่ทดสอบ skill ที่เขียนจริง |
| ใช้ CLI `auth` ของ Better Auth ผ่าน `pnpm dlx` ตอน generate schema (ไม่ติดตั้งถาวร) | docs ทางการให้ generate model ด้วย CLI นี้ | เขียน model เองทั้งหมด เสี่ยงขาดคอลัมน์ที่ plugin ต้องการ |
| `audit_log` ไม่มี `updated_at`/`updated_by_id` | เพิ่มแถวอย่างเดียวแบบตาราง `<เรื่อง>_event` ใน `data-design.md` | ใส่คอลัมน์ไว้แต่ไม่ใช้ ทำให้เข้าใจผิดว่าแก้ได้ |
| `audit_log.target_ref` ไม่มี FK | ชี้ได้หลายตาราง และต้องอยู่แม้แถวเป้าหมายถูกลบ | ตาราง audit ต่อเรื่องพร้อม FK เพิ่มตารางเกินจำเป็น |
| (คอลัมน์ ไม่ใช่จำนวนตาราง) FK ไป `role` ชื่อ `role_code` ไม่ใช่ `role_id` | PK ของ lookup เป็น `code` ตาม `data-design.md` ชื่อ `_id` จะสื่อผิดว่าเป็น id | ให้ `role` มี `id` + `code` unique ขัดข้อ lookup ใช้ code PK |

## ผลกระทบต่อ data model

ไม่มีต่อ repo นี้ (Markdown/JSON) skill `nextjs-rbac` ส่ง schema ตัวอย่างให้โปรเจกต์คัด ออกแบบตาม `data-design.md` และ `data-model.md`:

- `user` (ของ Better Auth, `@@map("user")`) เพิ่ม `status` enum `user_status` (`active`, `disabled`) ค่าเริ่ม `active` ผ่าน `user.additionalFields` (`input: false`) ไม่ใช้ `user.role`
- `role` (lookup ตาม `data-design.md` เพราะผู้ดูแลเพิ่มได้): `code` text PK (ไม่เปลี่ยน), `name_th`, `sort_order`, `is_active`, `created_at`, `updated_at`, `created_by_id`, `updated_by_id` · code `super_admin` สงวนในโค้ด (`SUPER_ADMIN_ROLE`)
- `role_permission` (grant): `id`, `role_code` FK → `role`, `permission` text, `created_at`, `updated_at`, `created_by_id`, `updated_by_id`, unique (`role_code`, `permission`) · ห้ามแถวของ `super_admin` และ permission ใน `SUPER_ADMIN_ONLY` กันใน `grant-guard.ts` (ไม่ใช้ CHECK เพราะ `authz.md` ห้ามรายชื่อ role ใน check constraint และห้ามเทียบชื่อ role ใน SQL) ยืนยันด้วย test matrix
- `unit` (lookup หน่วยงาน เพิ่มใน M3 Q3 A): `code` text PK (`^[a-z0-9][a-z0-9_-]*$`), `name_th`, `sort_order`, `is_active`, `created_at`, `updated_at`, `created_by_id`, `updated_by_id` · seed สร้างแถว `all` ("ทั้งองค์กร")
- `user_role` (assignment): `id`, `user_id` FK, `role_code` FK, `unit_code` FK → `unit` NOT NULL ไม่มี default (ค่า `all` = ทั้งองค์กร, ใน M2 เป็น `scope` text), `created_at`, `updated_at`, `created_by_id`, `updated_by_id`, unique (`user_id`, `role_code`, `unit_code`) · ระบบหน่วยเดียวลบคอลัมน์ scope ตาม `authz.md` (ดู Gate 1 Q2)
- `audit_log` (เพิ่มแถวอย่างเดียวแบบตาราง `_event` ของ `data-design.md` จึงไม่มี `updated_at`): `id`, `action`, `target_type`, `target_ref` (text ไม่เป็น FK เพราะชี้ได้หลายตารางและต้องอยู่แม้แถวเป้าหมายถูกลบ), `before` Json, `after` Json, `reason` text NOT NULL (1–500 ตัวอักษร, M3), `subject_user_id` text (user ที่ได้รับผล ใช้กรองประวัติแทนการค้นใน Json ตาม `data-design.md` ไม่เป็น FK เหตุผลเดียวกับ `target_ref`, M3), `created_at`, `created_by_id` FK user (Json ได้ตามข้อ payload ก่อน/หลังใน audit ของ `data-design.md`) · index (`target_type`, `target_ref`, `created_at`), (`subject_user_id`, `created_at`), (`created_by_id`, `created_at`), (`created_at`) · CHECK `target_type` ใน (`user`, `user_role`, `role`)
- ทุก model มี `///` comment และ COMMENT ON ใน SQL ตัวอย่าง
- ลบ user จริงได้เฉพาะ user ที่ไม่เคยเขียน audit (`user_role` CASCADE, `audit_log` RESTRICT) ที่เหลือปิดด้วย `status = disabled`
- ข้อที่เบี่ยงจาก `data-design.md` (บันทึกใน Complexity Tracking ให้ db-reviewer ตรวจ): `audit_log` ไม่มี `updated_*`, `target_ref` และ `subject_user_id` ไม่มี FK, FK ชื่อ `role_code` และ `unit_code` (lookup ที่ PK เป็น code ตาม `data-design.md` ข้อ lookup ไม่ใช่ `<table>_id`)
- cardinality, `ON DELETE`, 3NF และ ER อยู่ใน PRD หัวข้อ "Data model ของ template RBAC"

## ระดับข้อมูล

ไม่มีคอลัมน์ใหม่ใน repo นี้ ตัวอย่างใน skill:

| ตาราง.คอลัมน์ | ระดับ | วิธีป้องกัน |
| --- | --- | --- |
| `user.status`, `role.*`, `role_permission.*`, `unit.*`, `user_role.*`, `audit_log.subject_user_id` | ทั่วไป | ไม่มีเพิ่ม |
| `audit_log.reason` | ส่วนบุคคล | ข้อความอิสระที่อาจมีชื่อคน ห้ามลง log และ URL แสดงเฉพาะผู้มี `audit:read` |
| `user.email`, `user.name` บนหน้าจอผู้ใช้ | ส่วนบุคคล | use-case ปิดบังอีเมลก่อนส่งให้ client ค้นด้วยอีเมลผ่าน POST ไม่ขึ้น URL, response `no-store` |
| `audit_log.before`, `audit_log.after` | ทั่วไป | template เก็บแค่ id, code และ permission ไม่เก็บอีเมลหรือชื่อ |
| `session.token`, `account.access_token`, `refresh_token`, `id_token` (ตารางของ Better Auth) | ความลับ | ทำตามวิธีของ library ตาม `data-protection.md` ข้อตารางที่ auth library จัดการเอง ไม่เพิ่มคอลัมน์ secret ของเราในตารางนี้ (ผล db-review M2) |

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `plugins/int/skills/nextjs-prisma/SKILL.md` | ขั้นตั้ง Prisma 7 (prisma.config.ts, multi-file `prisma/schema/`, generator `prisma-client` + `@prisma/adapter-pg`, client singleton), naming ตาม `data-design.md`/`data-model.md`, migration (`migrate dev --create-only` แล้วแก้ SQL, ไม่ deploy/reset/push), seed idempotent ผ่าน `prisma db seed`, query ใน db-functions/composition queries, transaction, แปลง P2002/P2025, test กับ DB จริงผ่าน `pnpm test:db` (Clarify Q5) และ checklist ตรวจโปรเจกต์เดิม (US2, AC3) |
| R2 | `plugins/int/skills/nextjs-better-auth/SKILL.md` | ขั้นตั้ง Better Auth 1.7 กับ App Router + Prisma adapter (ไฟล์ config ตาม `authz.md`, route handler, `nextCookies`, getSession ใน DAL, proxy แค่ redirect), session/cookie (`useSecureCookies`, `cookieCache` ปิดหรือสั้น), ADFS ผ่าน `genericOAuth`, mock OIDC ใน e2e, dev login magic link ภายใต้ `DEV_AUTH_*` (Clarify Q4), ปิด user/revoke session ตามคำตอบ Gate 1 Q1, test ด้วย `testUtils`, checklist ตรวจโปรเจกต์เดิม (US1, AC2) |
| R3 | `plugins/int/skills/nextjs-rbac/` | `SKILL.md` ขั้น scaffold + checklist ตรวจโปรเจกต์เดิม และ `templates/` (schema, SQL เพิ่มใน migration, seed, `PERMISSIONS`, `can()`, guard กันยกสิทธิ์และ super admin คนสุดท้าย, load actor ต่อ request, use-case ตัวอย่าง ปิด user/แก้ grant/มอบ role พร้อม audit, test matrix ชุดมาตรฐาน, `docs/permission-matrix.md`) ตรงทุกข้อของ `authz.md` (US3, AC4) |
| R4 | ทั้งสาม skill | อ้างไฟล์กฎด้วยชื่อไฟล์ ไม่คัดกฎ ไม่ขัดกฎ, frontmatter `name` + `description` บอกว่าใช้เมื่อไรและเฉพาะโปรเจกต์ที่มี `.claude/rules/stack/nextjs.md`, ไม่มี `disable-model-invocation`, ลิงก์เอกสารทางการ (AC1, AC7) |
| R5 | `source/21-rules-nextjs/data.md`, `data-model.md` (+ templates) | ข้อยกเว้น: script `pnpm test:db` apply migration ได้เฉพาะ DB ทดสอบใน docker ที่ชื่อลงท้าย `_test` บน host `localhost`/`127.0.0.1`/service ใน compose และหยุดถ้าไม่ใช่, agent ยังห้ามรัน `migrate deploy` ตรง, ห้ามแตะ DB ของ production หรือ port ของ DB อื่นที่ไม่ใช่ของ test (Clarify Q5) |
| R6 | `source/21-rules-nextjs/authz.md` (+ template) | แก้ประโยค revoke session ให้ตรงกับพฤติกรรมของ Better Auth 1.7 ตามคำตอบ Gate 1 Q1 ทำเมื่อเลือก A หรือ C (กฎขัดกับ package จริง ตามข้อยกเว้นในนอกขอบเขตของ PRD) |
| R7 | `CLAUDE.md` (repo), `README.md`, `plugin.json`, `CHANGELOG.md` | กฎลงท้าย description ใน `CLAUDE.md` ยกเว้นสาม skill นี้ (Clarify Q2), README หัวข้อ skill ของ stack nextjs, version 0.19.0 + CHANGELOG (AC6) |
| R8 | วิจัย vendor | ผลวิจัยและข้อสรุปอยู่ในหัวข้อ "แหล่งอ้างอิงที่ตรวจแล้ว" ของ PRD และ CHANGELOG บอกว่าทำไมไม่ vendor (US4, AC5) |
| R9 | `source/10-claude-project-standard.md`, `plugins/int/templates/base/.claude/rules/int.md` หัวข้อ Slash command ตามขั้น | ประโยค "Claude ไม่เรียก skill เองถ้าไม่ได้ถูกสั่ง" จำกัดเป็น skill ขั้น SDLC และบอกว่า skill อ้างอิงของ plugin (`int:owasp-top-10`, `int:nextjs-*`) agent เรียกเองได้เมื่องานตรง description (Clarify Q2) |

## Milestone M1: Prisma และ Better Auth

- [x] **S1 กฎ test:db** (S) (R5) ทดสอบแยก: `diff source/21-rules-nextjs/data.md …/stack/data.md` และ `data-model.md` ว่าง, grep `_test`, `localhost` และบรรทัดห้าม `migrate deploy` พบในทั้งสองไฟล์ Done: ข้อยกเว้นตาม Q5 ไม่ขัดบรรทัด "ห้ามรัน migrate deploy"
- [x] **S2 skill nextjs-prisma** (M) (R1, R4) ทดสอบแยก: scratch project (pnpm, prisma 7.10.x, Postgres ใน docker ของ scratch เอง ไม่แตะ container ที่มีอยู่) ทำตาม SKILL.md ทีละขั้น: `prisma validate`, `migrate dev --create-only` ลง DB `_test`, `prisma db seed` สองครั้งได้ผลเท่าเดิม, script `test:db` หยุด (exit ≠ 0) เมื่อชื่อ DB ไม่ลงท้าย `_test` หรือ host ไม่ใช่ `localhost`/`127.0.0.1`/ชื่อ service ใน compose, transaction test ผ่าน, `claude plugin validate --strict plugins/int` และ verifier ไล่ประโยคใน SKILL.md เทียบ `data.md`, `data-model.md`, `data-design.md`, `testing.md` และตรวจ frontmatter Done: ทุกคำสั่งใน skill รันได้จริงกับ package เวอร์ชันที่ระบุ
- [x] **S3 skill nextjs-better-auth** (M) (R2, R4) ทดสอบแยก: (รอ S2 เพราะใช้ขั้นตั้งค่า Prisma ของ skill นั้น) scratch project ของ story นี้ better-auth 1.7.30 + Prisma adapter: CLI `auth` รุ่นที่เข้ากับ better-auth 1.7.30 (ตรวจตอน build ไม่ใช้ `@latest`) generate ได้ model ที่ map snake_case, test ด้วย `testUtils` สร้าง user → `getSession` ได้ → ปิด user ตามวิธีใน skill → `getSession` คืน null (Q1 = A: แถว `session` ของ user หายใน transaction เดียวกับ status · Q1 = B: user ที่ไม่อยู่ใน `adminUserIds` เรียก `/api/auth/admin/*` ได้ 403), login ผ่าน `genericOAuth` กับ mock OIDC container ของ scratch เอง จบที่ `/api/auth/callback/<providerId>` แล้ว `getSession` ได้, cookie มี prefix `__Secure-` เมื่อ `useSecureCookies`, dev magic link login ไม่ได้เมื่อ `NODE_ENV=production`, เมื่อไม่ตั้ง `DEV_AUTH_ENABLED` และเมื่ออีเมลไม่อยู่ใน `DEV_AUTH_ALLOW_EMAILS`, ตรวจ import path ทุกตัวใน skill กับ package, verifier ไล่ประโยคใน SKILL.md เทียบ `nextjs.md`, `authz.md`, `data-protection.md` และตรวจ frontmatter Done: snippet ทุกชิ้นใน skill compile (`tsc --noEmit`) และ test ผ่าน
- [x] **S4 ประโยค revoke ใน authz.md** (S) (R6) ทำเมื่อ Gate 1 Q1 = A หรือ C ทดสอบแยก: `diff source/21-rules-nextjs/authz.md …/stack/authz.md` ว่าง และ grep ประโยค revoke ตรงกับวิธีใน skill Better Auth Done: ไม่มีประโยคที่สั่งให้เรียก `banUser`/`revokeUserSessions` โดยไม่ตั้ง `user.role`
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (หม่อนผ่าน 2026-12-09 ผ่าน coordinator)

## Milestone M2: RBAC และ release

- [x] **S5 template RBAC** (L) (R3) ทดสอบแยก: (รอ M1) คัด `templates/` ลง scratch project ใหม่ที่ตั้งตาม skill nextjs-prisma และ nextjs-better-auth `migrate dev --create-only` + วาง SQL เพิ่ม, `pnpm test:db` ผ่าน test matrix ครบ: allowed/forbidden ต่อ permission, นอก scope ไม่เห็น, ให้ permission/scope เกินที่มีไม่ได้, แก้ role/grant/status ตัวเองไม่ได้, super admin คนสุดท้ายถอด/ปิดไม่ได้, grant ของ super_admin และ super-admin-only ถูก guard ปฏิเสธ, role ที่ปิดไม่ให้สิทธิ์, ปิด user แล้ว session หาย + request ถัดไปปฏิเสธ (วิธีตามคำตอบ Gate 1 Q1, ถ้า B มี test ว่า admin endpoint ใช้ได้เฉพาะ super admin), audit row อยู่ใน transaction เดียวกัน, seed idempotent Done: `tsc --noEmit` และ test ผ่าน, coverage ของไฟล์จาก `templates/` (`vitest run --coverage`) 80% ขึ้นไป
- [x] **S6 skill nextjs-rbac** (M) (R3, R4) ทดสอบแยก: (รอ S5) ตรวจ frontmatter และลิงก์เอกสารทางการ, verifier ไล่ทีละบรรทัดของ `authz.md` แล้วยก file:line ใน skill หรือ template ที่ทำข้อนั้น, checklist ตรวจโปรเจกต์เดิมครบทุกหัวข้อของ `authz.md`, `validate --strict` Done: ไม่มีประโยคที่ขัด `authz.md`
- [x] **S7 release** (S) (R4, R7, R8, R9) ทดสอบแยก: เทียบทั้งหัวข้อ "Slash command ตามขั้น" ของ `source/10-…` กับ `int.md` ของ template ว่าประโยคใหม่ตรงกันและไม่มีส่วนอื่นเปลี่ยน, `claude plugin validate --strict plugins/int` และ `.`, diff ทุกคู่ใน CLAUDE.md ว่าง, grep ชื่อสาม skill ใน `README.md`, version 0.19.0 ใน `plugin.json` เท่านั้น, CHANGELOG หัว 0.19.0 มี `better-auth/skills` และ `prisma/skills` พร้อมเหตุผลที่ไม่ vendor, grep สาม skill ไม่พบ hash 40 ตัวหรือ `<repo>:<line>` ของ repo อื่น Done: README และ CLAUDE.md บอกข้อยกเว้น description
- [x] **G2-M2** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (หม่อนผ่าน 2026-12-09 ผ่าน coordinator)

## Risks

- API ของ Better Auth/Prisma เปลี่ยนหลังเขียน → skill ระบุเวอร์ชันที่ตรวจ (better-auth 1.7.30, prisma 7.10.x) และขั้นแรกให้เทียบเวอร์ชันในโปรเจกต์ก่อนใช้ snippet
- skill เรียกเองได้ทุกโปรเจกต์ที่เปิด plugin int → description จำกัด stack nextjs, ขั้นแรกตรวจว่ามี `.claude/rules/stack/nextjs.md` ไม่มีให้หยุด
- skill คัดกฎจนขัดกันเมื่อกฎเปลี่ยน → skill อ้างชื่อไฟล์กฎ ไม่คัดเนื้อ, verify grep ประโยคเทียบ
- template RBAC กลายเป็นโค้ดที่ไม่ได้รัน → S5 รัน test จริงใน scratch ก่อนติ๊ก
- scratch DB ชนกับ DB หรือ mock OIDC ที่รันอยู่ในเครื่อง → scratch ใช้ container และ port ของตัวเอง ลบเมื่อจบ
- prisma dist-tag latest เป็น 8 RC → skill ระบุให้ติดตั้ง `prisma@7` ชัด

## ตัดสินใจเอง (technical, decided)

- ชื่อ skill `nextjs-better-auth`, `nextjs-prisma`, `nextjs-rbac` (เรียกเป็น `int:nextjs-*`)
- skill เขียนภาษาไทยแบบ skill อื่นใน repo, ลิงก์เอกสารทางการเป็น URL
- template RBAC วางตามแบบ `src/domains/identity/` (nextjs.md ใช้โครงเต็มทุกระบบ) และบอกที่วางสำหรับ feature folder (`src/lib/auth/`) ในตารางเดียว
- test DB: docker compose ของโปรเจกต์ DB ชื่อ `<app>_test` port ตั้งในโปรเจกต์ ตัวอย่างใช้ 55432
- ไฟล์ test DB ชื่อ `*.db.test.ts` (ตรงกับ supabase) รันด้วย `pnpm test:db` แยกจาก `pnpm test`
- `audit_log` ตารางเดียวแบบ generic (before/after Json) แทนตาราง audit ต่อเรื่อง
- `cookieCache` ในตัวอย่างปิดไว้ (ค่าเริ่ม) เพื่อให้ revoke มีผลทันที ถ้าเปิดต้องพึ่ง status ตาม `authz.md`
- (ต่างจาก plan, review M1) `data.md` เพิ่มข้อยกเว้นไฟล์ที่ import client ได้แต่ไม่ query (client, config ของ Better Auth, seed) เพราะ skill ต้องมีไฟล์เหล่านี้และกฎเดิมไม่ยอม และ `authz.md` เพิ่ม `disableCookieCache` + hook `session.create.before` จาก security review ทั้งสองอยู่ใต้ R5/R6
- ไม่ใช้ plugin `sso` (ADFS เป็น IdP เดียว docs แนะนำ sso เฉพาะหลาย IdP/SAML)

## Gate 1 questions

Q1 ปิด user แล้ว revoke session อย่างไร (ข้อเท็จจริง: endpoint ของ plugin `admin` ตรวจว่าผู้เรียกมี `user.role` เป็น admin หรืออยู่ใน `adminUserIds` super admin ของเรามาจาก `user_role` จึงเรียก `banUser`/`revokeUserSessions` ไม่ได้ถ้าไม่ตั้ง `user.role` ซึ่ง `authz.md` ห้าม)
- A (แนะนำ) ไม่เปิด plugin `admin` use-case ปิด user ตั้ง `status = disabled` และลบแถว `session` ของ user นั้นใน transaction เดียวกัน (db-function ของ identity) แก้ประโยคใน `authz.md` ให้เป็นวิธีนี้ เหตุผล: ไม่มีระบบสิทธิ์ที่สอง ทำงานกับ DB session ของ Better Auth ตรงๆ ผล: ถ้าโปรเจกต์ใช้ `secondaryStorage` (เช่น Redis) ต้องลบที่นั่นด้วย skill เขียนไว้
- B เปิด plugin `admin` และใส่ id ของ super admin ใน `adminUserIds` จาก env ตรงกับ `authz.md` ปัจจุบัน ไม่ต้องแก้กฎ (R6/S4 ไม่ทำ) ผล: รายชื่อ super admin อยู่สองที่ (env และ `user_role`) ต้อง deploy เมื่อเปลี่ยน
- C ไม่เปิด plugin `admin` ลบ session ผ่าน `(await auth.$context).internalAdapter.deleteSessions(userId)` ของ Better Auth (ครอบ `secondaryStorage` ให้ด้วย) ผล: เป็น API ภายในที่ไม่มีในเอกสาร อาจเปลี่ยนโดยไม่แจ้ง แก้ประโยคใน `authz.md` (R6) เหมือน A

Q2 role assignment ของ user (เกิดตอนออกแบบ schema ตัวอย่างใน plan: `authz.md` ยอมให้ scope อยู่ที่ grant หรือ assignment ส่วน supabase ใช้ role เดียวต่อ account)
- A (แนะนำ) ตาราง `user_role` หลายแถวต่อ user แต่ละแถวมี scope (เช่น role ผู้อนุมัติใน unit A, role ผู้ดูใน unit B) เหตุผล: `authz.md` ให้ scope อยู่ที่ grant หรือ assignment และระบบหลายหน่วยงานต้องให้คนเดียวมีบทบาทต่างกันต่อหน่วย ผล: `can()` รวมสิทธิ์จากทุกแถวและคืน scope ที่ได้
- B คอลัมน์ `role_key` คอลัมน์เดียวบน `user` แบบ supabase (`account.role_key`) และ scope บน grant ผล: คนหนึ่งมีได้ role เดียว ระบบหลายหน่วยต้องสร้าง role ต่อหน่วย
- C แบบ A แต่ไม่มี scope ใน template (เพิ่มเองเมื่อมีหลายหน่วย) ผล: ระบบหลายหน่วยลืมเพิ่ม scope ได้

Q3 รูปแบบ PR (งาน L)
- A (แนะนำ) PR เดียวหลัง G2-M2 เหตุผล: skill ที่ agent เรียกเองได้ (M1) ต้องมากับข้อยกเว้นใน `int.md`/`CLAUDE.md` (R7, R9 ใน M2) ถ้า merge M1 ก่อน main จะมี skill ที่ขัดกฎอยู่ชั่วคราว
- B PR ต่อ milestone และย้าย R7/R9 มาไว้ใน M1 ผล: merge ได้เร็วกว่า แต่ release ขึ้น version สองครั้ง
- C PR ต่อ milestone โดยไม่ย้าย ผล: main ขัดกฎระหว่าง M1 กับ M2

Analyze: สะอาด 2026-12-09 (เหลือ MEDIUM: story S3/S5/S6 ทดสอบต่อจาก story ก่อนหน้า มีเหตุผลใน Complexity Tracking)

### คำตอบ Gate 1

หม่อนอนุมัติตามที่แนะนำ 2026-12-09 ผ่าน coordinator: Q1 A (ไม่เปิด plugin admin, use-case ตั้ง `status = disabled` และลบ session ใน transaction เดียวกัน, แก้ `authz.md`), Q2 A (`user_role` หลายแถว scope NOT NULL), Q3 A (PR เดียวหลัง G2-M2) ขอ Gate 2 ทุก milestone ห้าม push ก่อนผ่าน G2-M2

## Converge 1 (M1)

ครบ 2026-12-09

## Converge 2 (M2)

- [x] **C1 กันแก้ grant ของ role ที่ตัวเองถือ** (R3) ทดสอบแยก: unit ของ `checkSetRoleGrants` และ db test ว่า user ที่ถือ role X ซึ่งมี `role:manage` แก้ grant ของ X ได้ FORBIDDEN, grant ไม่เปลี่ยน, ไม่มี audit (`authz.md` ห้ามแก้ grant ของตัวเอง)
- [x] **C2 test ว่า audit อยู่ใน transaction เดียวกับการเปลี่ยน** (R3) ทดสอบแยก: db test เรียก `setRoleGrants`, `assignRole`, `disableUser` ด้วย actorId ที่ไม่มีอยู่ (audit ชน FK) แล้ว grant, user_role, status และ session ต้องเหมือนเดิม
- [x] **C4 ตรวจ nextjs-better-auth หลังย้าย disableUser** (R2, R4) ทดสอบแยก: test ใน §9 ของ skill รันใน scratch กับ `disableUser(actorId, userId)` ของ template RBAC ผ่าน `pnpm test:db`, grep ไม่เหลือ `disableUser(user.id)`

ไม่เพิ่ม C3 (db test นอก scope ไม่เห็น): template มีแล้วที่ `revokeRole` แถวนอก scope ได้ `NOT_FOUND` ใน `rbac.db.test.ts` ส่วน query ที่กรองด้วย `scopesFor` ของโดเมนอื่นเป็นของแต่ละโปรเจกต์ (skill บอกให้มี test นอก scope ใน §7)
- C1 และ C2 อยู่ commit เดียวกันเพราะแก้ `rbac.db.test.ts` ไฟล์เดียวกัน C2 เจอว่า `revokeRole` และ `disableUser` โยน error แทนคืน `Result` เมื่อ DB ปฏิเสธ (การเปลี่ยนถอยกลับถูกต้อง) จึงต่อ `.catch(mapKnown)` แบบเดียวกับ write อื่น · test เดิมที่ให้แก้ grant ของ role ตัวเองได้ เปลี่ยนเป็นแก้ role ที่ไม่ได้ถือ เพราะขัด `authz.md`

## Converge 3 (M2)

- [x] **C5 test ถอน role สำเร็จพร้อม audit** (R3) ทดสอบแยก: db test `revokeRole` แบบ unit_manager ถอน viewer ของคนอื่นใน unit-a และ super admin ถอน super_admin ของอีกคนที่ยังเหลือ super admin ได้ `ok: true`, แถวหาย, audit `user_role.delete` หนึ่งแถว
- [x] **C6 test log ของ FORBIDDEN และ NOT_FOUND** (R3) ทดสอบแยก: spy `process.stderr.write` แล้ว FORBIDDEN (มอบนอก scope) และ NOT_FOUND (ถอนนอก scope) ได้ JSON หนึ่งบรรทัด มี `event`, `actorId`, `permission`, `resource`, `result`, `at` และไม่มีอีเมล
- C5 และ C6 อยู่ commit เดียวกันเพราะเพิ่ม test ใน `rbac.db.test.ts` ไฟล์เดียวกัน C6 ตรวจแล้วว่า fail เมื่อปิดการเรียก `logAccessDenied`

## Converge 4 (M2)

ผล converge 4 เสนอ C7 (use-case สร้าง/ปิด role พร้อม guard ของ `super_admin`) และ C8 (ลบ super admin คนสุดท้ายไม่ได้) C7 รวมเข้า S8 ข้างล่างเพราะหน้าจอ `/admin/roles` ต้องใช้

- [x] **C8 ลบ user ผ่านทางเดียวที่กัน super admin คนสุดท้าย** (R3) ทดสอบแยก: template ไม่มีฟังก์ชันลบ user SKILL บอกว่าถ้าโปรเจกต์เพิ่ม ต้องเป็น db-function ที่ตรวจ super admin คนสุดท้ายใน transaction แบบ Serializable เดียวกับ `disableUser` และมี test, grep SKILL ว่ามีข้อนี้ทั้งใน §2 และ checklist

## เพิ่มหลัง Gate 1: หน้าจอ RBAC (หม่อนสั่งตรงผ่าน coordinator 2026-12-09)

หม่อนสั่งเพิ่มใน M2 หลัง Gate 1: skill nextjs-rbac มีแบบหน้าจอตั้งค่าสิทธิ์มาตรฐานเดียวทุกระบบ ตาม mockup ที่หม่อนดูแล้ว ใช้ component ของ INT System Standard (shadcn/ui + tokens) เป็นหน้า App Router ใน `templates/` ที่ต่อกับ use-case และ `can()` ของ template ส่วนที่ mockup ใช้ markup แทน component (PageHeader, Tooltip, Select) ใช้ component จริง รวมใน verify และ G2-M2

- R10: template หน้าจอ 6 แบบ: รายชื่อผู้ใช้ `/admin/users`, รายละเอียดผู้ใช้ `/admin/users/[userId]`, FormDialog มอบบทบาท (scope บังคับ, เหตุผล, role ที่เกินสิทธิ์ผู้มอบ disabled), บทบาทและสิทธิ์ `/admin/roles` (matrix, role super admin ล็อกเพราะกำหนดในโค้ด), ประวัติการเปลี่ยนสิทธิ์ `/admin/audit`, ConfirmDialog ที่ถอด super admin คนสุดท้ายไม่ได้ ทุกหน้าตรวจสิทธิ์ใน use-case ไม่ใช่แค่ UI

- [x] **S8 use-case และ db-function ที่หน้าจอต้องใช้** (R3, R10) ทดสอบแยก: db test ของ list user, list role พร้อม grant, อ่าน audit แบบกรอง, สร้าง role, แก้ชื่อ role, ปิด/เปิด role (`super_admin` ปิดหรือแก้ไม่ได้ได้ INVARIANT, role ที่มีคนถือปิดได้ ลบไม่ได้), เหตุผลของการมอบ/ถอนลง audit ทุกตัวมีกรณีมีสิทธิ์และไม่มีสิทธิ์ (FORBIDDEN พร้อม log) และ audit ใน transaction เดียวกัน
- [x] **S9 หน้าจอ App Router 6 แบบ** (R10) ทดสอบแยก: ใน scratch `pnpm typecheck`, `pnpm build` ผ่าน, test ของ server action ว่าเรียก `requireActor()` และ use-case, component test ของ FormDialog (scope บังคับ, role เกินสิทธิ์ disabled) และ ConfirmDialog (คนสุดท้ายกดยืนยันไม่ได้), screenshot ทุกหน้าเทียบ mockup ผ่าน `int:screenshot-verdict`, `a11y-reviewer` ตรวจ
  - ทำต่างจาก plan: 6 แบบ = 4 หน้า (`/admin/users`, `/admin/users/[userId]`, `/admin/roles`, `/admin/audit`) + dialog มอบบทบาท, ยืนยันพร้อมเหตุผล, ผู้ดูแลระบบสูงสุดคนสุดท้าย · ค้นชื่อหรืออีเมลผ่าน `POST /api/admin/users/search` (ห้าม PII ใน URL, action ใช้กับ mutation เท่านั้น) · component ของมาตรฐานวางที่ `components/{ui,int,lib}` ตาม DESIGN.md ไม่ใช่ `shared/ui` ของ components.md · ตาราง role × permission ใช้ `Table` ตรงๆ (เป็นฟอร์ม) ตารางรายการใช้ tanstack · เพิ่มเมนูต่อคอลัมน์บทบาท (เปลี่ยนชื่อ, ปิด/เปิด) ซึ่ง mockup ไม่มี · ข้อความที่ mockup ไม่มี (empty, error, dialog ปิด/เปิด/เพิกถอน, toast) เขียนเองแบบสั้น · screenshot ไม่ถึงกล่องคนสุดท้ายด้วยข้อมูลจริง (component test ครอบ)
  - ปัญหาของ INT System Standard ที่ต้องส่งกลับ: focus ring ไม่แสดงกับ Tailwind v4 (`outline-none`), type ไม่ผ่าน React 19 (form-dialog, dropdown-menu, select, tabs), ไม่มี RadioGroup, Alert, date picker, `ConfirmDialog` ปิดทันทีที่กดยืนยัน (ไม่มี pending และเหตุผลที่กรอกหายเมื่อ server ตอบ error)
- [x] **S10 SKILL และ release note ของหน้าจอ** (R4, R10) ทดสอบแยก: SKILL.md มีขั้นคัดหน้าจอและติดตั้ง component, CHANGELOG 0.19.0 มีหน้าจอ, `validate --strict` ผ่าน

### ตัดสินใจเรื่องหน้าจอ (worker ตัดสินเอง 2026-12-09 เพราะ coordinator หยุดโดยไม่ตอบ)

- Q1 A: ใช้ layout และ copy ของ mockup แต่พฤติกรรมตาม `authz.md` (role `super_admin` จากโค้ด, `user:manage` เป็นของ super admin เท่านั้น, ล็อกการแก้ role ของตัวเอง, เตือนก่อนให้ permission อ่อนไหว, คำค้นชื่อ/อีเมลไม่ลง URL)
- Q2 A: ข้อมูลเฉพาะที่ 6 หน้าต้องใช้ ไม่ทำ เพิ่ม user เอง, export audit, version กันแก้ชน, audit ของคำขอที่ถูกปฏิเสธ
- Q3 A: lookup table `unit` และ `user_role.scope` เป็น FK (มีแถว `all`)
- Q4 A: S8–S10 ย้ายเป็น milestone M3 มี Gate 2 ของตัวเอง ยังเป็น PR เดียวหลัง G2-M3 (Gate 1 Q3 ยังถือ: ไม่ push จนผ่าน Gate สุดท้าย) M2 ขอ G2-M2 ด้วย skill 3 ตัวตามเดิม

## M3 หน้าจอ RBAC (R10)

S8, S9, S10 ข้างบนเป็นของ M3
- ตัดสินเองระหว่างรอ G2-M3 (coordinator ไม่ตอบ 2026-12-09): Q1 ฟอร์มมอบบทบาทยังไม่เพิ่ม `react-hook-form` เพราะ `react-hook-form.md` ให้ใช้ฟอร์มธรรมดาระหว่างรออนุมัติ dependency แต่ `FormDialog` ของมาตรฐานเป็นเจ้าของ `<form onSubmit(FormData)>` จึงใช้ `useActionState` ไม่ได้ ใช้ `FormData` + `useTransition` แทน (ค่าที่กรอกไม่หายเมื่อ server ตอบ error, `fieldErrors` ใต้ช่อง, focus ช่องแรกที่ผิด) ถ้า PO อนุมัติ RHF ให้เปลี่ยนเป็น `zodResolver(assignRoleSchema)` + `Controller` · Q2 ใช้ข้อความที่เขียนเองตามที่แนะนำ
- [ ] **G2-M3** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง

## Converge 5 (M2)

- [x] **C9 role key ไม่เปลี่ยน** (R3) ทดสอบแยก: FK `role_code` ตั้ง `onUpdate: Restrict` db test แก้ `role.code` ที่มี `user_role`/`role_permission` ใช้อยู่แล้ว DB ปฏิเสธ, checklist มีข้อ role key ไม่เปลี่ยน
- [x] **C10 ระบุ permission ใหม่ใน plan** (R3) ทดสอบแยก: grep §3 และ checklist ของ SKILL มีข้อระบุใน plan
- [x] **C11 โปรเจกต์ที่มี addon supabase** (R3, R4) ทดสอบแยก: grep §0 และ checklist อ้าง `supabase/rbac.md`
- C9 แก้ schema และ test ส่วนบรรทัดใน SKILL (§2 และ checklist) อยู่ commit เดียวกับ C10 C11

## Converge 6 (M2)

ครบ 2026-12-09
- หม่อนยืนยันคำตอบหน้าจอ Q1–Q4 ตามที่แนะนำ 2026-12-09 ผ่าน coordinator พร้อมผ่าน G2-M2
- S8 ทำต่างจาก plan: `user_role.scope` เปลี่ยนเป็น `unit_code` (FK ไป lookup `unit` ตาม data-design.md ชื่อ FK) domain ยังเรียก scope · `audit_log.reason` NOT NULL ทุกการเปลี่ยน · `PERMISSIONS` มี label, group, sensitive และเพิ่ม `user:read`, `audit:read` · `updateRoleGrants` รับหลาย role ใน transaction เดียว (หน้าบทบาทบันทึกทีเดียวด้วยเหตุผลเดียว) และต้อง `acknowledgeSensitive` เมื่อเพิ่มสิทธิ์อ่อนไหว · ผู้ดูระดับหน่วยงานเห็นผู้ใช้ในหน่วยงานตัวเองและผู้ที่ยังไม่มีบทบาท · ปิดบัญชีที่ปิดอยู่แล้วได้ CONFLICT (เดิม Nit audit ซ้ำ) · ข้อความ error เป็นภาษาไทยทั้งหมด (mockup C13)

## Converge 7 (M3)
- [x] **C12 route ค้นผู้ใช้คืน VALIDATION และมี test** (R10) ทดสอบแยก: test ของ `POST /api/admin/users/search` ไม่ได้ login ได้ 401, ไม่มี `user:read` ได้ 403, body เป็น array หรือ string ได้ 400 ไม่ใช่ 500
- [x] **C13 log ของ FORBIDDEN/NOT_FOUND ใน query ของหน้าจอ** (R3, R10) ทดสอบแยก: spy `process.stderr` แล้วเรียก `listUsers`, `getAssignOptions`, `getRolesMatrix`, `listAudit` โดยไม่มีสิทธิ์ และ `getUserDetail` นอก scope ได้ log `access_denied` ครั้งละบรรทัด ไม่มีอีเมล
- [x] **C14 component test ของตาราง role × permission** (R10) ทดสอบแยก: jsdom ว่าคอลัมน์ super admin disabled ทั้งหมด, role ที่ตัวเองถือล็อกพร้อมเหตุผล, แถว super-admin-only ล็อก, เพิ่ม permission อ่อนไหวแล้วบันทึกต้องผ่าน ConfirmDialog และ action ได้ `acknowledgeSensitive: true`

## Converge 8 (M3)
- [x] **C15 audit ของ createRole, updateRole, enableUser และ grant หลาย role อยู่ใน transaction เดียว** (R3, R10) ทดสอบแยก: ghost actor แล้ว role ใหม่ไม่เกิด, ชื่อและ `isActive` ไม่เปลี่ยน, status ยังเป็น `disabled`, ไม่มี role ใดถูกเปลี่ยน
- [x] **C16 log `access_denied` ของ mutation ที่หน้าจอใช้** (R3, R10) ทดสอบแยก: spy `process.stderr` กับ `createRole`, `updateRole` (ไม่มีสิทธิ์และ role ของตัวเอง), `updateRoleGrants`, `reactivateUser` ได้ log ครั้งละบรรทัด ไม่มีอีเมล
- [x] **C17 เปิด role กลับและลบ role ที่มีคนถือไม่ได้** (R10) ทดสอบแยก: `updateRole(isActive: true)` ผู้ถือได้สิทธิ์คืนพร้อม audit, `prisma.role.delete` ของ role ที่มี `user_role` ถูก DB ปฏิเสธ
- [x] **C18 กรองประวัติตามวันและผู้ทำ** (R10) ทดสอบแยก: `listAudit` ด้วย `from`/`to` คร่อมเที่ยงคืนเวลาไทย และ `actorId` ได้เฉพาะแถวที่ตรง
- [x] **C19 route ค้นผู้ใช้ได้ 400 เมื่อ body ไม่ใช่ object** (R10) ทดสอบแยก: `route.test.ts` ใช้ `listUsers` ที่ตอบ VALIDATION แล้ว POST `[]` และ `"x"` ได้ 400

## Converge 9 (M3)
- [x] **C20 เหตุผลของการถอนบทบาทลง audit** (R10) ทดสอบแยก: `revokeRole` สำเร็จด้วย reason ที่ไม่ซ้ำ แล้วแถว `user_role.delete` มี `reason` ตรง

## Converge 10 (M3)
- [x] **C21 กล่องผู้ดูแลระบบสูงสุดคนสุดท้ายตอนเพิกถอนบทบาท** (R10) ทดสอบแยก: `user-dialogs.test.tsx` กดเพิกถอนแถว `super_admin` เมื่อ `lastSuperAdmin` ได้ alertdialog ปุ่ม "รับทราบ" ปุ่มเดียว ไม่เรียก action และ INVARIANT `LAST_SUPER_ADMIN` จาก `revokeRoleAction` เปิดกล่องเดียวกัน
- [x] **C22 frontmatter และลิงก์เอกสารของหน้าจอใน nextjs-rbac** (R4) ทดสอบแยก: description บอกเรื่องหน้าจอ `/admin/*`, อ้างอิงมีลิงก์ทางการของ TanStack Table, Testing Library, shadcn CLI, `validate --strict` ผ่าน

## Converge 11 (M3)
ครบ 2026-12-09
