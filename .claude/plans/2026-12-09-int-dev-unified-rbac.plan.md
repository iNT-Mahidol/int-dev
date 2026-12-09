# int-dev: มาตรฐาน RBAC เดียวสำหรับ stack nextjs และ supabase

สถานะ: approved · ขนาด: L · อนุมัติโดย: หม่อน 2026-12-09 · ผู้ขอยืนยัน: หม่อน · Task: task_78422ac6f7e0

เป็นกฎ auth/security ที่ข้ามสอง stack (nextjs, supabase) และต้องอ่าน RBAC ของ INT-Flow กับ INT-Gateway เพื่อวางแผนย้าย ตรงกับแถว L "auth" และ "ข้ามโดเมน" effort ของ session: high (บังคับตาม `agents.md` เพราะเป็น auth/security)

## Intent

ดู `.claude/prds/int-dev-unified-rbac.prd.md`

แถม: หัว plan `2026-12-09-int-dev-modern-web-guidance.plan.md` (PR #13 merged แล้ว) ยังเป็น `สถานะ: approved` ต้องแก้เป็น `done` ใน branch นี้

## Clarify

ถามผ่าน coordinator หม่อนตอบตามที่แนะนำทุกข้อ ข้อเท็จจริงที่ใช้ตั้งคำถามอยู่ในหัวข้อ "ผลกระทบต่อ repo ที่ใช้อยู่" และ "แหล่งอ้างอิงที่ตรวจแล้ว"

- Q1: ไฟล์กฎอยู่ไหน → A: ไฟล์กฎกลางไฟล์เดียวใน stack nextjs (ชื่อไฟล์ดู "ตัดสินใจเอง") (ครอบทั้ง `src/domains` และ feature folder) ส่วน supabase เหลือไฟล์เฉพาะ SQL/RLS ที่อ้าง `rbac.md` โปรเจกต์ nextjs ที่ไม่มี supabase ก็เก็บ role+grant ใน DB (หม่อน 2026-12-09 ผ่าน coordinator)
- Q2: ชั้น RLS กับ owner connection → A: คงสถาปัตยกรรมเดิม can()+scope ใน use-case/DAL เป็นด่านหลักของ app data, RLS `authorize()`+scope บังคับกับตารางที่เข้าผ่าน supabase-js (หม่อน 2026-12-09 ผ่าน coordinator)
- Q3: scope ของ grant → A: บังคับเมื่อระบบมีมากกว่าหนึ่งหน่วยงานที่เห็นข้อมูลต่างกัน (null = ทั้งองค์กร, ทุก query/policy กรอง) ระบบหน่วยเดียวเขียน "ไม่มี scope" ใน plan (หม่อน 2026-12-09 ผ่าน coordinator)
- Q4: ตัด session / audit / SoD → A: ปิด user = revoke ทุก session + ตรวจ status ทุก request, เปลี่ยน role ไม่ต้องตัด session เพราะอ่าน grant ทุก request · การเปลี่ยน role/grant/assignment ลง audit table, FORBIDDEN ลง log แบบมีโครงสร้าง · SoD บังคับเฉพาะระบบที่มี flow อนุมัติ (หม่อน 2026-12-09 ผ่าน coordinator)
- Q5: ส่ง skill owasp-top-10 → A: vendor เข้า `plugins/int/skills/owasp-top-10/` คัดตรงตัวจาก commit ที่ล็อก + LICENSE/attribution CC BY-SA 4.0, วิธีอัปเดตใน README, ยกเว้นกฎลงท้าย description `/int:<name>` ให้ skill นี้ (หม่อน 2026-12-09 ผ่าน coordinator)

## แหล่งอ้างอิงที่ตรวจแล้ว

ตรวจกับต้นทางจริง 2026-12-09 (agent อ่านหน้าเว็บ/ไฟล์ต้นทาง) กฎอ้างรหัสเหล่านี้เท่านั้น

- OWASP ASVS 5.0 V8 (`OWASP/ASVS` 5.0/en/0x17-V8-Authorization.md): 8.2.1 function-level ต้องมีสิทธิ์ชัดแจ้ง (L1), 8.2.2 data-specific/IDOR/BOLA (L1), 8.3.1 ตรวจที่ service layer ที่เชื่อถือได้, 8.3.2 ค่าที่ใช้ตัดสินสิทธิ์เปลี่ยนแล้วมีผลทันที (L3, token แบบ self-contained ใช้มาตรการชดเชยได้), 8.4.1 cross-tenant control (L2) V8 ไม่มีคำว่า "deny by default" ตรงตัว ใช้ 8.2.1/8.2.2 แทน
- OWASP Authorization Cheat Sheet: Enforce Least Privileges, Deny by Default, Validate the Permissions on Every Request, แนะนำ ABAC/ReBAC เหนือ RBAC (เราใช้ permission + scope + ownership policy) ไม่มีข้อสั่ง log FORBIDDEN ตรงๆ ข้อ log FORBIDDEN จึงเป็นมาตรฐานของ INT (Q4) ไม่อ้าง OWASP
- Next.js authentication guide: DAL รวมการตรวจสิทธิ์, "Treat Server Actions with the same security considerations as public-facing API endpoints", Proxy ทำแค่ optimistic check "should not be your only line of defense"
- CVE-2025-29927 (NVD, GHSA-f82v-jwr5-mffw): ข้ามการตรวจสิทธิ์ใน middleware ด้วย header `x-middleware-subrequest` แก้ใน 12.3.5/13.5.9/14.2.25/15.2.3
- Supabase RBAC custom claims: `authorize()` อ่าน role จาก JWT ผ่าน Custom Access Token Hook (หน้าไม่เตือนเรื่อง claim ค้าง เราจึงอ่าน grant จาก DB ตาม ASVS 8.3.2 แทน) · RLS docs: `to authenticated`, `(select auth.uid())`, index คอลัมน์ที่ policy กรอง, view ข้าม RLS เว้นแต่ `security_invoker = true`, service role ข้าม RLS, `raw_user_meta_data` ผู้ใช้แก้ได้ ห้ามใช้ตัดสินสิทธิ์ · Sign-out: `global` revoke refresh token ทุก session แต่ access token ใช้ได้จนหมดอายุ (5 นาที–1 ชม.)
- Better Auth organization "Dynamic Access Control": role อยู่ใน DB, statement ประกาศในโค้ดด้วย `createAccessControl`, "cannot add permissions that your current role … can't already access"
- ตรวจเพิ่มตอน verify M1: supabase-js `auth.admin.signOut(jwt, scope)` รับ JWT ของ user ไม่ใช่ id (source `GoTrueAdminApi.ts`), `ban_duration` กันทั้ง sign-in และ refresh (source ของ supabase/auth), Supabase database functions docs "Revoke it from `public` and from each role holding a direct grant, such as `anon`", Better Auth admin plugin `revokeUserSessions`/`banUser` และ session docs "revoked sessions may remain active … until the cookie cache expires"
- NIST RBAC FAQ (csrc.nist.gov): static SoD ผูกกับการมอบ role, dynamic SoD ผูกกับ role ที่ใช้ใน session

## ผลกระทบต่อ repo ที่ใช้อยู่

ข้อมูลอ้างอิงเท่านั้น สรุประดับตาราง (อ่านอย่างเดียว 2026-12-09) งานนี้แก้เฉพาะ int-dev ไม่แตะ repo เหล่านี้ และไม่สร้าง story หรือ follow-up task ให้ project ใด

| | INT-Flow (`src/domains` + Prisma + Better Auth) | INT-Gateway (feature folder + Supabase, มีกฎ RBAC ของตัวเองใน `.claude/rules/`) |
| --- | --- | --- |
| permission | ประกาศในโค้ด | ประกาศในโค้ด (`PERMISSIONS`) |
| role | **ในโค้ด** (รายการตายตัว + enum ของ DB) | แถวใน DB |
| grant | แถวใน DB (ขัดกับ `authz.md` เดิม) | แถวใน DB + constraint กัน super-admin-only |
| can()/authorize() อ่านจาก | DB ทุกครั้งที่เรียก ไม่มี cache ต่อ request | DB ต่อ request (React `cache()`) + SQL `authorize()` ไม่ใช้ JWT |
| scope | มีระดับคณะ query กรองตาม scope | ไม่มี (unit ใช้แสดงผลเท่านั้น) |
| ชั้นที่ตรวจ | use-case, page guard, ไม่มี RLS | gate ใน action, guard ในหน้า, gate ของ route, RLS เฉพาะตาราง account/role, app data ผ่าน owner connection |
| ตรวจด้วยชื่อ role | มีหลายจุดทั้งในโค้ดและ CHECK ใน SQL | เฉพาะ helper super admin (ตามกฎ) |
| กันยกสิทธิ์ | กันถอด role admin ของตัวเอง ไม่มี "ให้ได้เฉพาะที่มี" | super admin เท่านั้นที่ให้สิทธิ์ได้ |
| ปิด user / ตัด session | ไม่พบการ revoke session | ตรวจ status ทุก request ไม่พบการ revoke session |
| audit | log DENIED และการเปลี่ยนสิทธิ์ | trigger log การเปลี่ยน role/grant, FORBIDDEN log เฉพาะบางกรณี |
| SoD / ownership | ไม่มี / ไม่มี policy ระดับ record | ไม่มี / own-record เล็กน้อย |

จุดที่ไม่ตรงกฎใหม่เมื่ออัปเดต int-dev รุ่นนี้ (ข้อมูลอ้างอิงให้เจ้าของ repo ตัดสินเอง):

- **INT-Flow**: role เป็นแถว DB ให้ super admin สร้างได้ (ใหญ่ที่สุด), เลิกตรวจด้วยชื่อ role ในโค้ดและ SQL, cache สิทธิ์ต่อ request, กันยกสิทธิ์และแก้ grant ตัวเอง, ปิด user = revoke session, ตัดสินเรื่อง maker ≠ checker, เอกสาร permission matrix
- **INT-Gateway**: อัปเกรด int-dev และใช้ addon supabase แทนกฎ RBAC ของตัวเอง, ตัดสินว่า unit ต้องกรองข้อมูลไหม (ถ้าต้อง grant มี scope และทุก query/policy กรอง), log FORBIDDEN ทุกกรณี, ปิด user = signOut scope global, ตรวจว่าแก้ grant ตัวเองไม่ได้, ตัดสินเรื่อง maker ≠ checker, เอกสาร permission matrix

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate: ไม่เขียนโค้ดหรือแก้กฎก่อน Gate 1 | ✅ หยุดที่ Gate 1 |
| Gate: Requirements เปลี่ยนหลัง Gate 1 ต้องขอใหม่ | ✅ |
| Gate: PO ผ่าน Gate 2 ทุก milestone | ✅ G2-M1, G2-M2 |
| Gate: คนเป็นผู้ merge | ✅ PR ให้หม่อน merge |
| Gate: ไม่ deploy production | ✅ repo นี้ไม่มี deploy |
| Gate: Production ต้องมีผู้อนุมัติอีกคนถ้า PO เป็นผู้พัฒนา | ✅ ไม่เกี่ยว ไม่มี production |
| ขนาดงาน: ไม่แน่ใจเลือกใหญ่กว่า | ✅ L (กฎ auth ข้ามสอง stack + skill ภายนอก) |
| Plan: ที่เก็บและหัวข้อครบตาม TEMPLATE | ✅ |
| Plan: บรรทัดหัว `สถานะ:` ตรงตัว, marker คัดตรงตัว | ✅ |
| Plan: Constitution check และ Complexity Tracking | ✅ |
| Plan: Clarify ก่อนเขียน plan, ไม่มีป้าย NEEDS CLARIFICATION | ✅ |
| Plan: PRD สำหรับงาน L | ✅ `.claude/prds/int-dev-unified-rbac.prd.md` |
| Plan: มีผลกระทบต่อ data model | ✅ "ไม่มี" (repo นี้) ผลต่อ DB ของ repo ที่ใช้อยู่อยู่ในหัวข้อผลกระทบ |
| Plan: ทุก R# มี story, story มีทดสอบแยก, ท้าย milestone มี G2 | ✅ |
| Plan: ไม่เกิน 40 KB | ✅ |
| Plan: ขอ Gate 1 ได้เมื่อ analyze ไม่มี CRITICAL/HIGH | ✅ |
| คนเขียนทีละคน: subagent ที่แก้ไฟล์ได้ทำงานทีละตัว | ✅ subagent ใช้เฉพาะอ่าน/ตรวจ |
| คนเขียนทีละคน | ✅ worker เดียว branch เดียว |
| คนเขียนทีละคน: ห้ามสร้าง worktree เองนอก Orca | ✅ ใช้ worktree ที่ Orca สร้าง |
| Plan: ติ๊ก story หลัง commit, Converge ต่อท้ายเท่านั้น | ✅ |
| ข้อตรวจตอน review: L review ต่อ milestone | ✅ `/int:verify` ท้าย M1 และ M2, M1 แตะกฎ authz จึงเรียก `/security-review` ด้วย |
| ข้อตรวจ: ตรงกับ Requirements, ไม่มีงานนอกขอบเขต, ไม่มี secret ใน log | ✅ owasp-top-10 เพิ่มขอบเขตตามที่หม่อนสั่ง (PRD US6/AC9) |
| ข้อตรวจ: ทำตาม rule ใน `stack/` | ✅ ไม่เกี่ยว repo นี้ไม่ติดตั้ง stack ทำตาม `CLAUDE.md` (source ก่อน แล้วคัด template) |
| ข้อตรวจ: coverage | ✅ ไม่เกี่ยว: repo เป็น Markdown/JSON ไม่มีโค้ดใหม่ ตรวจด้วย grep/diff/validate |
| Corporate Identity | ✅ ไม่เกี่ยว (ไม่มี UI) |
| ห้าม: push main, force push, `--no-verify`, แตะ secret, deploy | ✅ |
| ห้าม: อ้าง commit หรือผลรันโดยไม่ได้ดูจริง | ✅ commit ของ hve-core จาก `gh api` |
| repo public: ไม่มีรายละเอียดภายในของ repo อื่น | ✅ หัวข้อผลกระทบเป็นระดับตาราง (Gate 1 = B) |
| ห้าม: ทำต่อเมื่อ BLOCKED | ✅ S5 หยุดถามถ้า validate ไม่รับ frontmatter ของต้นทาง |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ❌ เพิ่มเนื้อหาภายนอก (owasp-top-10) ตามที่หม่อนสั่ง ดู Complexity Tracking |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ กฎไม่บังคับตารางใหม่นอกจาก role/grant ที่ supabase มีอยู่แล้ว (scope เป็นคอลัมน์ ไม่ใช่ตาราง) |
| ทดสอบแบบ integration ก่อน | ✅ ไม่มีโค้ด ตรวจด้วย `claude plugin validate`, diff กับต้นทาง |

### Complexity Tracking

| ข้อที่ไม่ผ่าน | เหตุผล | ทางที่ง่ายกว่าและเหตุที่ไม่เลือก |
| --- | --- | --- |
| vendor `owasp-top-10` (12 ไฟล์ ~88 KB) | หม่อนสั่งให้ทุก repo ได้ skill นี้ | เปิด plugin hve-core: marketplace เป็นแบบ Copilot และพ่วง agent อื่นมาก; `npx skills add`: แต่ละ repo ได้คนละเวอร์ชัน (Q5) |

## ผลกระทบต่อ data model

ไม่มี (repo นี้เป็น Markdown/JSON) กฎใหม่กำหนดรูปของตาราง role/grant ในโปรเจกต์ที่ใช้: grant มีคอลัมน์ scope เมื่อมีหลายหน่วยงาน ผลต่อ INT-Flow และ INT-Gateway อยู่ในหัวข้อ "ผลกระทบต่อ repo ที่ใช้อยู่"

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `source/21-rules-nextjs/authz.md` → `plugins/int/templates/stacks/nextjs/.claude/rules/stack/authz.md` | เขียนใหม่เป็นมาตรฐาน RBAC เดียว ใช้ได้ทั้ง `src/domains` และ feature folder (`paths` ครอบทั้งสองแบบ ไม่มีบรรทัด "feature folder ข้ามไฟล์นี้"): (1) `PERMISSIONS` ในโค้ดที่เดียว, role + grant เป็นแถว DB, role ใหม่ไม่ต้องแก้โค้ด, map ในโค้ดเป็น seed/demo/test เท่านั้น (2) ตรวจ `can()` ใน use-case/DAL, server action และ route handler คือ public API, middleware/proxy และ UI ไม่นับ (อ้าง Next.js guide, CVE-2025-29927) (3) deny by default, ตรวจ permission ไม่ใช่ชื่อ role, super-admin-only มาจากโค้ด (4) อ่าน grant + status จาก DB ทุก request cache ต่อ request เท่านั้น ไม่เชื่อ role ใน JWT/session/`user_metadata` (ASVS 8.3.2) (5) scope เมื่อมีหลายหน่วยงาน: grant มี scope แบบ NOT NULL ทั้งองค์กรใช้ค่าที่ระบุชัด (แก้ตาม security review: null = ทั้งองค์กรเปิดกว้างเมื่อลืมใส่), ทุก query กรอง, ระบบหน่วยเดียวเขียน "ไม่มี scope" ใน plan (ASVS 8.4.1) (6) กันยกสิทธิ์: ให้ได้เฉพาะ permission ที่ผู้ให้มี, แก้ role/grant ตัวเองไม่ได้ (Better Auth DAC) (7) ownership/record-level policy หลัง `can()` ข้อมูลที่ไม่มีสิทธิ์เห็นคืน NOT_FOUND (ASVS 8.2.2) (8) ปิด user = ตั้ง status (ตรวจทุก request) + revoke session ตามที่ library ทำได้, เปลี่ยน role ไม่ต้องตัด session (9) การเปลี่ยน role/grant/assignment ลง audit table, FORBIDDEN ลง log แบบมีโครงสร้าง (10) maker ≠ checker ในระบบที่มี flow อนุมัติ (NIST SoD) + test matrix (allowed/forbidden ต่อ permission, snapshot ของ matrix), เอกสาร permission matrix, `/security-review` เมื่อแก้ authz · อ้างแหล่งได้เฉพาะรหัสและหัวข้อใน "แหล่งอ้างอิงที่ตรวจแล้ว" (ไม่อ้าง ASVS ว่าพูด "deny by default", ไม่อ้าง OWASP เรื่อง log FORBIDDEN) |
| R2 | `source/22-rules-supabase/rbac.md`, `supabase-auth.md`, `data-access.md` → templates supabase | `rbac.md` เหลือเฉพาะส่วน Supabase ที่อ้าง `authz.md`: `public.authorize('<permission>')` อ่าน grant + status + scope จากตาราง (ไม่ใช่ JWT claim), RLS บังคับกับตารางที่เข้าผ่าน supabase-js (account, role, grant, ตารางใหม่ใน `public`) และกรอง scope, checklist กับดัก RLS (view `security_invoker`, secret/service role key ข้าม RLS, ห้าม `user_metadata`, `to authenticated`, `(select auth.uid())`, index คอลัมน์ที่ policy กรอง, UPDATE มี USING + WITH CHECK ซึ่งเป็นกฎเดิมของ `supabase-auth.md` ไม่อ้างแหล่ง), ปิด user = status + ban ด้วย `updateUserById` เมื่อมี secret key (แก้ตาม review: `admin.signOut` รับ JWT ของ user ไม่ใช่ id), `*.db.test.ts` ของ `authorize()` และ RLS · อ้างแหล่งได้เฉพาะที่อยู่ใน "แหล่งอ้างอิงที่ตรวจแล้ว" · ลบบรรทัดที่ซ้ำกับ `authz.md` และไม่มีประโยคที่ขัดกัน · `supabase-auth.md` หัวข้อ Identity and permissions และ `data-access.md` อ้าง `authz.md` แทนการเขียนซ้ำ |
| R3 | `source/21-rules-nextjs/nextjs.md` (+ template), `OPEN-QUESTIONS.md` | `nextjs.md` บรรทัด Better Auth ชี้ `authz.md` สำหรับทุกโปรเจกต์ (ไม่จำกัด `src/domains/`) · ลบเฉพาะแถว #19 เรื่อง `22-rules-supabase/rbac.md` กับ `authz.md` ขัดกันออกจาก OPEN-QUESTIONS (แถว #19 เรื่อง `/code-review` คงไว้) |
| R4 | `.claude/plans/2026-12-09-int-dev-modern-web-guidance.plan.md` | บรรทัดหัวเป็น `สถานะ: done` (PR #13 merged) |
| R5 | `plugins/int/skills/owasp-top-10/`, `CLAUDE.md` | คัด `SKILL.md` + `references/` 11 ไฟล์ตรงตัวจาก `microsoft/hve-core` commit `1bf0c2bf858692f9122807f59b20b4f7d9d5b677` ไม่แก้เนื้อหา เพิ่ม `ATTRIBUTION.md` (ชื่องาน, ผู้สร้าง OWASP, ต้นทาง URL + commit, CC BY-SA 4.0 + ลิงก์ license, "คัดโดยไม่แก้ไข") · `CLAUDE.md` หัวข้อ Layout บอกว่า skill นี้ vendor และยกเว้นกฎ description ลงท้าย `/int:<name>` |
| R6 | `plugins/int/templates/base/.claude/rules/agents.md`, `int.md`, `plugins/int/skills/verify/SKILL.md`, `source/10-claude-project-standard.md` | แถว `/security-review` บอกให้ใช้ skill `int:owasp-top-10` เป็นเกณฑ์ (หมวดที่ตรงกับ diff) และเรียกเมื่อแก้ authz/permission ด้วย, verify ขั้น reviewer เฉพาะทางอ้างเหมือนกัน, source/10 แถวและบรรทัดที่ตรงกันให้ตรงกัน |
| R7 | `README.md`, `plugins/int/.claude-plugin/plugin.json`, `CHANGELOG.md` | README: มี owasp-top-10 (ที่มา, license), ขั้นอัปเดตใน "ออกเวอร์ชันใหม่" (คัดจาก commit ใหม่ แก้ commit ใน ATTRIBUTION ใน release เดียว) · bump 0.16.0 · CHANGELOG 0.16.0 บอกการเปลี่ยนกฎ RBAC และจุดที่โปรเจกต์เดิมมักไม่ตรงกฎใหม่ แบบทั่วไป ไม่ระบุชื่อ project |
| R8 | หัวข้อ "ผลกระทบต่อ repo ที่ใช้อยู่" ใน plan นี้ | ตาราง INT-Flow และ INT-Gateway (role อยู่ไหน, can()/authorize() อ่านจากไหน, scope) และจุดที่ไม่ตรงกฎใหม่ เป็นข้อมูลอ้างอิงระดับตารางเท่านั้น ไม่มี file:line, branch หรือ commit ของ repo เหล่านั้น (AC6, Gate 1) เขียนแล้วตอน plan |

## Milestone M1: มาตรฐาน RBAC เดียว

- [x] **S1 authz.md มาตรฐานกลาง** (M) (R1) ทดสอบแยก: `diff source/21-rules-nextjs/authz.md plugins/int/templates/stacks/nextjs/.claude/rules/stack/authz.md` ว่าง, `grep -n 'permissions.ts' source/21-rules-nextjs/authz.md` ไม่เจอบรรทัดที่ให้เก็บ role→permission ในโค้ด, `grep -c 'feature folder ข้าม' source/21-rules-nextjs/authz.md` = 0, grep เจอ `src/lib/auth` ใน `paths`, และ `for k in PERMISSIONS 'deny' 'NOT_FOUND' scope revoke audit FORBIDDEN maker proxy 'Server Action\|server action' cache matrix security-review; do grep -qi -- "$k" source/21-rules-nextjs/authz.md || echo MISSING $k; done` ไม่พิมพ์อะไร และ `grep -no '8\.[0-9]\.[0-9]' source/21-rules-nextjs/authz.md` เจอเฉพาะ 8.2.1, 8.2.2, 8.3.1, 8.3.2, 8.4.1 และ `grep -noi 'OWASP[^,.)]*\|CVE-[0-9-]*\|NIST[^,.)]*\|Better Auth[^,.)]*' source/21-rules-nextjs/authz.md source/22-rules-supabase/rbac.md` ทุกบรรทัดตรงกับแหล่งในหัวข้อ "แหล่งอ้างอิงที่ตรวจแล้ว" (verifier เทียบ) Done: ตามที่คาด
- [x] **S2 supabase เหลือส่วน SQL/RLS** (M) (R2) ทดสอบแยก: `diff -r source/22-rules-supabase plugins/int/templates/stacks/supabase/.claude/rules/stack/supabase` ว่าง, `grep -n 'authz.md' source/22-rules-supabase/{rbac,supabase-auth,data-access}.md` เจอทุกไฟล์, `for k in security_invoker user_metadata 'to authenticated' 'auth.uid()' 'index' 'ban_duration' 'WITH CHECK' 'service' 'db.test'; do grep -qi -- "$k" source/22-rules-supabase/rbac.md || echo MISSING $k; done` ไม่พิมพ์อะไร, `grep -n 'roles.includes\|Deny by default\|A new role needs no code' source/22-rules-supabase/rbac.md` ไม่เจอ (ย้ายไป `authz.md` แล้ว), `grep -no '8\.[0-9]\.[0-9]' source/22-rules-supabase/*.md` เจอเฉพาะรหัสในรายการที่ตรวจแล้ว Done: ตามที่คาด
- [x] **S3 nextjs.md และ OPEN-QUESTIONS** (S) (R3) ทดสอบแยก: `diff source/21-rules-nextjs/nextjs.md plugins/int/templates/stacks/nextjs/.claude/rules/stack/nextjs.md` ว่าง, `grep -n 'src/domains/.*authz' source/21-rules-nextjs/nextjs.md` ไม่เจอ, `grep -n '22-rules-supabase/rbac.md' OPEN-QUESTIONS.md` ไม่เจอ Done: ตามที่คาด
- [x] **S4 ปิด plan modern-web-guidance** (S) (R4) ทดสอบแยก: `sed -n 3p .claude/plans/2026-12-09-int-dev-modern-web-guidance.plan.md | grep -c '^สถานะ: done'` = 1 Done: 1
- [x] **S8 ตรวจหัวข้อผลกระทบ** (S) (R8) ทดสอบแยก: `grep -c 'INT-Flow\|INT-Gateway' .claude/plans/2026-12-09-int-dev-unified-rbac.plan.md` ≥ 4 และ `grep -n '^| role \|^| can()/authorize() อ่านจาก\|^| scope ' .claude/plans/2026-12-09-int-dev-unified-rbac.plan.md` เจอ 3 แถว และ `awk '/^## ผลกระทบต่อ repo/,/^## Constitution/' .claude/plans/2026-12-09-int-dev-unified-rbac.plan.md | grep -cE '\.(ts|tsx|sql):[0-9]|[0-9a-f]{7,}'` = 0 Done: ตามที่คาด
- [x] **G2-M1** Gate 2: `/int:verify` (รวม `/security-review`) แล้ว PO อ่าน findings และผลรันจริง (ผ่าน หม่อน 2026-12-09 ที่ f763dd1 รวมสองจุดที่ต่างจาก plan: scope NOT NULL, ปิด user ฝั่ง Supabase ด้วย status + ban)

## Milestone M2: skill owasp-top-10 และ release

- [x] **S5 vendor owasp-top-10** (M) (R5) ทดสอบแยก: ทุกไฟล์ใน `plugins/int/skills/owasp-top-10/` (ยกเว้น `ATTRIBUTION.md`) ตรงกับ `gh api repos/microsoft/hve-core/contents/.github/skills/security/owasp-top-10/<file>?ref=<commit>` (`C=1bf0c2bf858692f9122807f59b20b4f7d9d5b677; B=.github/skills/security/owasp-top-10; for f in SKILL.md $(cd plugins/int/skills/owasp-top-10 && ls references/*); do gh api "repos/microsoft/hve-core/contents/$B/$f?ref=$C" --jq .content | base64 -d | cmp -s - plugins/int/skills/owasp-top-10/$f || echo DIFF $f; done` ไม่พิมพ์อะไร และ `ls plugins/int/skills/owasp-top-10/references | wc -l` = 11), `claude plugin validate --strict plugins/int` ผ่าน (ไม่ผ่านเพราะ frontmatter ของต้นทาง ให้เขียน `BLOCKED:` แล้วหยุดถาม ห้ามแก้ไฟล์ต้นทาง), `grep -n 'CC BY-SA 4.0' plugins/int/skills/owasp-top-10/ATTRIBUTION.md` เจอ, `grep -n 'owasp-top-10' CLAUDE.md` เจอ Done: ตามที่คาด
- [x] **S6 review อ้าง owasp-top-10** (S) (R6) ทดสอบแยก: `grep -n 'owasp-top-10' plugins/int/templates/base/.claude/rules/agents.md plugins/int/templates/base/.claude/rules/int.md plugins/int/skills/verify/SKILL.md source/10-claude-project-standard.md` เจอทุกไฟล์ และ `agents.md` แถว `/security-review` มีคำว่า authz หรือ permission Done: ตามที่คาด
- [x] **S7 README, bump 0.16.0** (S) (R7) ทดสอบแยก: `claude plugin validate --strict plugins/int` และ `.` ผ่าน, diff ทุกคู่ใน CLAUDE.md ว่าง, `jq -r .version plugins/int/.claude-plugin/plugin.json` = 0.16.0, CHANGELOG มี 0.16.0 พร้อมรายการจุดที่โปรเจกต์เดิมต้องตรวจ และ `awk '/^## 0.16.0/,/^## 0.15.0/' CHANGELOG.md | grep -c 'INT-Flow\|INT-Gateway'` = 0, `grep -n 'owasp-top-10' README.md` เจอทั้งส่วนที่มาและขั้นอัปเดต Done: ผ่านทั้งหมด
- [x] **G2-M2** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง จากนั้น `/int:pr` (ผ่าน หม่อน 2026-12-09 ที่ 980eefd)

## Risks

- โปรเจกต์ที่แก้ `authz.md` เอง (override) แล้วรัน init ซ้ำ → init ถามก่อนทับอยู่แล้ว และ CHANGELOG บอกว่ากฎเปลี่ยนความหมาย
- repo ที่มีกฎ RBAC ของตัวเองใน `.claude/rules/` (เช่น INT-Gateway) จะมีกฎซ้ำ → CHANGELOG บอกให้ตรวจไฟล์กฎของตัวเองเมื่ออัปเดต
- กฎ "role ใน DB" ทำให้ repo ที่ role อยู่ในโค้ด (เช่น INT-Flow) ไม่ตรงมาตรฐานทันทีที่อัปเดต → CHANGELOG บอกจุดนี้ เจ้าของ repo ตัดสินเอง
- `validate --strict` ไม่รับ frontmatter `license`/`metadata`/`user-invocable` ของ skill ต้นทาง → S5 หยุดถาม (ทางเลือก: เก็บต้นทางไว้ใน references และเขียน SKILL.md ของเราเอง ซึ่งเป็นงานดัดแปลงตาม CC BY-SA)
- ต้นทาง hve-core เปลี่ยนเนื้อหา → ล็อก commit, อัปเดตด้วยมือตาม README
- CC BY-SA share-alike: ไฟล์ที่คัดต้องคง license เดิม → ไม่แก้เนื้อหา และ ATTRIBUTION ระบุ license ชัด (repo เป็น public จึงเผยแพร่ได้)

## ตัดสินใจเอง (technical, decided)

- คงชื่อไฟล์ `authz.md` (nextjs) และ `rbac.md` (supabase) เพราะ `/int:init` ไม่ลบไฟล์เก่า ถ้าเปลี่ยนชื่อ โปรเจกต์ที่รันซ้ำจะมีไฟล์เก่าที่ขัดกันค้างอยู่
- version 0.16.0 (กฎเปลี่ยนความหมาย + skill ใหม่) ตามแบบ bump minor ทุกรอบ
- skill ใน plugin ชื่อ `owasp-top-10` (เรียกเป็น `int:owasp-top-10`) ตามชื่อต้นทาง
- เอกสาร permission matrix: กฎกำหนดให้มีตารางเดียว (permission, คำอธิบาย, super-admin-only, role ตั้งต้น) ใน `docs/` ของโปรเจกต์ อัปเดตใน commit เดียวกับ permission ใหม่ ไม่กำหนดชื่อไฟล์
- กฎเขียนภาษาเดิมของแต่ละไฟล์ (nextjs ไทย, supabase อังกฤษ)

## Gate 1 questions

ไม่มีคำถาม design ใหม่ (Q1–Q5 หม่อนตอบแล้ว) ขออนุมัติ plan

Analyze: สะอาด 2026-12-09 (รอบ 2: HIGH 3 ข้อรอบ 1 แก้แล้ว, MEDIUM/LOW รอบ 2 แก้ 1–10 ยกเว้นข้อสังเกตเรื่อง repo public ซึ่งถามที่ Gate 1)

### คำตอบ Gate 1

- อนุมัติ และเลือก B: ตัด file:line, branch และ commit ของ INT-Flow/INT-Gateway ออก เหลือระดับตาราง เพราะ int-dev เป็น repo public (หม่อน 2026-12-09 ผ่าน coordinator)
- PR ของ L: ตอนจบ (M1 และ M2 รวม PR เดียว หม่อนสั่งเปิด PR หลัง Gate 2 M2 ผ่าน coordinator 2026-12-09)

## Converge 1 (M1)

ครบ 2026-12-09

## Converge 2 (M2)

ครบ 2026-12-09
