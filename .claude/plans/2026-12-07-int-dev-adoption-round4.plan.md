# int-dev 0.13.0: แก้ปัญหาที่ INT-Flow, songnoi และ INT-Gateway เจอตอนใช้ int 0.12.0 (รอบ 4)

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2026-12-07 · ผู้ขอยืนยัน: หม่อน · Task: task_639f68762059 (backlog `ammie-2/memory/int-dev-backlog.md` 8 บรรทัด)

แตะ init, doctor (script + test), กฎ nextjs (source + template), README และ source/10 แต่ทุกข้อเล็กและไม่ข้ามโดเมนของมาตรฐาน ไม่มี migration หรือ auth ของระบบจริง จึงเป็น M (milestone เดียว, 1 PR) effort ของ session: medium

## Intent

ปัญหา: หลัง 0.12.0 โปรเจกต์ที่รับ int ยังเจอ 7 ข้อ (ตารางด้านล่าง) init รันซ้ำแล้วคัด `lefthook.yml` กลับมาทั้งที่โปรเจกต์ override แล้ว, doctor เตือน `HOOK-UNWIRED` กับไฟล์ helper, โปรเจกต์ feature folder ไม่ได้กฎ Better Auth, และวิธีอัปเดต plugin ใน worktree ไม่ชัด

ผลที่ต้องการ: init เคารพ `> override: lefthook`, doctor ไม่เตือนไฟล์ helper ที่ hook ใช้, กฎ Better Auth ถึงโปรเจกต์ทุกแบบ, README บอกวิธีอัปเดต plugin ใน worktree และข้อจำกัดของ deny (plan รอบ 3 เป็น `done` ทำแล้วก่อน plan นี้ใน 03e91ce)

ขอบเขต: `plugins/int/` (skills init, doctor, templates nextjs), `source/` ที่เกี่ยว, `README.md`, version + CHANGELOG ไม่รวม: แก้ repo INT-Flow, songnoi, INT-Gateway, guard ของโปรเจกต์, แก้พฤติกรรมของ `claude plugin update` (เป็นของ Claude Code)

### ตารางปัญหา

| # | ปัญหา | ตัดสิน |
| --- | --- | --- |
| P1 | init รันซ้ำคัด `lefthook.yml` (และ `prepare`) กลับมาแม้ `AGENTS.md` มี `> override: lefthook` | เอง: R1 |
| P2 | `authz.md` ใช้เฉพาะ `src/domains/` โปรเจกต์ feature folder ไม่ได้กฎ Better Auth (ห้าม NextAuth, ADFS, DEV_AUTH) | **ถาม Q1** |
| P3 | `HOOK-UNWIRED` เตือนไฟล์ helper ที่ hook import (INT-Flow 3, INT-Gateway 2 ไฟล์) | **ถาม Q2** |
| P4 | deny กันได้แค่ `-fu`/`-uf` flag รวมแบบอื่น (`-fq`, `-vf` …) ต้องพึ่ง guard ของโปรเจกต์ | เอง: R4 เขียนข้อจำกัดใน source/10 + README ไม่เพิ่ม pattern (glob แบบ `-*f*` จะกัน `git push -u origin feat/x` ผิด) |
| P5 | `claude plugin update --scope project` ใน worktree อัปเดต entry ของ worktree อื่น | เอง: R5 README บอกวิธีตรวจและทางเลี่ยง ไม่แก้ Claude Code |
| P6 | plan รอบ 3 ยังเป็น `approved` | เอง: ทำแล้วใน commit 03e91ce (PR #9 merged) |
| P7 | INT-Gateway guard.mjs กับ `.env.e2e` | ไม่ทำ: แก้ที่ repo นั้นแล้ว |

## Clarify

- คำถามทั้งหมดรวมไว้ใน Gate 1 questions ตามที่ coordinator สั่ง (หยุดครั้งเดียวที่ Gate 1) ไม่มีคำถามเรื่อง scope หรือ data model Requirements R2, R3 เขียนตามคำตอบที่แนะนำ (ถ้าเลือกทางอื่น แก้ plan แล้ว analyze ใหม่ก่อน build) จะแก้ตามคำตอบจริงก่อน build

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate: ไม่เขียนโค้ดก่อน Gate 1, PO ผ่าน Gate 2 และ merge เอง | ✅ หยุดที่ Gate 1, PR ให้หม่อน merge |
| ขนาดงาน: ไม่แน่ใจเลือกใหญ่กว่า | ✅ M เพราะแตะหลายไฟล์ แม้แต่ละข้อเล็ก |
| Plan: ทุก R# มี story, story มีทดสอบแยก, ท้าย milestone มี G2 | ✅ |
| Plan: marker ภาษาไทยคัดตรงตัว | ✅ |
| Plan: ขอ Gate 1 ได้เมื่อ analyze สะอาด | ✅ ขอหลัง `Analyze: สะอาด` |
| คนเขียนทีละคน | ✅ worker เดียว branch เดียว |
| ข้อตรวจตอน review | ✅ review ครั้งเดียวตอนจบ (M) |
| Corporate Identity | ✅ ไม่เกี่ยว (ไม่มี UI) |
| ห้าม: push main, force push, `--no-verify`, แตะ secret | ✅ |
| ห้าม: ลดหรือปิด lint/check | ✅ ไม่แตะ check (validate, diff, `doctor.test.sh`) |
| ห้าม: อ้าง commit โดยไม่ได้ดู `git log` จริง | ✅ อ้าง 03e91ce จาก `git log` |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ✅ ไม่มีไฟล์ใหม่ใน plugin (ตาม Q1=B, Q2=A) |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่มีตาราง |
| ทดสอบแบบ integration ก่อน | ✅ `doctor.test.sh` รัน `doctor.sh` บน repo ชั่วคราว |

### Complexity Tracking

ไม่มี

## ผลกระทบต่อ data model

ไม่มี

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `plugins/int/skills/init/SKILL.md` | `AGENTS.md` ของโปรเจกต์มีบรรทัด `> override: lefthook` → ลบ `$STAGE/lefthook.yml` ก่อนเทียบไฟล์ และไม่ตั้ง `scripts.prepare` ลงตารางเป็น "ข้าม (override: lefthook)" |
| R2 | `source/21-rules-nextjs/nextjs.md`, `authz.md` + template | (ตาม Q1=B) บรรทัด Better Auth ใน `nextjs.md` เขียนกฎ stack ตรงๆ (Better Auth ห้าม NextAuth, production ADFS OAuth, local `DEV_AUTH_ENABLED` + `DEV_AUTH_ALLOW_EMAILS`, Better Auth ใช้ยืนยันตัวตนเท่านั้น) `authz.md` คงส่วน `can()`/`permissions.ts` ที่ผูก `src/domains/` และไม่ซ้ำบรรทัด stack แก้ `nextjs.md:7` ที่บอกว่า auth อยู่ใน `authz.md` |
| R3 | `plugins/int/skills/doctor/doctor.sh`, `SKILL.md`, `doctor.test.sh` | (ตาม Q2=A) ไฟล์ใน `.claude/hooks/` ที่ชื่อ (ไม่มีนามสกุล) ถูกอ้างในไฟล์ hook ที่ต่อแล้ว ไม่พิมพ์ `HOOK-UNWIRED` นับระดับเดียว (helper ที่ helper อีกตัว import ยังถูกเตือน) SKILL.md บอกกติกานี้ |
| R4 | `source/10-claude-project-standard.md`, `README.md` | หนึ่งประโยค: deny จับ pattern ข้อความ กัน flag รวมได้ไม่ครบ (`-fu`/`-uf` เท่านั้น) ด่านจริงคือ guard hook ของโปรเจกต์และ branch protection |
| R5 | `README.md` (หัวข้ออัปเดต) | ใน worktree: ดู `projectPath` ใน `~/.claude/plugins/installed_plugins.json` ว่า entry ไหนถูกอัปเดต ถ้าผิดให้รัน update จาก path หลักของ repo หรือติดตั้ง `--scope local` ใน worktree นั้น แล้ว restart session |
| R6 | `plugin.json`, `CHANGELOG.md` | bump 0.13.0 พร้อม entry |

## Milestone M1: แก้ปัญหารอบ 4

- [x] **S1 init เคารพ override lefthook** (S) (R1) ทดสอบแยก: repo ชั่วคราวที่ `AGENTS.md` มี `> override: lefthook ใช้ husky` ทำตามขั้น stage ของ init ด้วยมือ → `$STAGE/lefthook.yml` ไม่อยู่และไม่มีบรรทัด `NEW lefthook.yml` ในผลเทียบ และขั้น `prepare` ลงตารางเป็น "ข้าม (override: lefthook)" โดยไม่แตะ `package.json`; ไม่มีบรรทัดนั้น → มี `NEW lefthook.yml` และตั้ง `prepare` ตามเดิม Done: ทั้งสองกรณีถูก
- [x] **S2 กฎ Better Auth ถึง feature folder** (S) (R2) ทดสอบแยก: `diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack` ว่าง, `grep -n NextAuth` เจอใน `nextjs.md` ไม่เจอใน `authz.md`, `grep -n 'can(' authz.md` ยังเจอ, `nextjs.md` ไม่อ้างว่า Better Auth อยู่ใน `authz.md` Done: ทั้งสาม grep ตามที่คาด
- [x] **S3 HOOK-UNWIRED ข้าม helper ที่ hook ใช้** (S) (R3) ทดสอบแยก: `bash plugins/int/skills/doctor/doctor.test.sh` มี case ใหม่: hook ที่ต่อแล้ว import `./util.mjs` → ไม่พิมพ์ `HOOK-UNWIRED .claude/hooks/util.mjs`; ไฟล์ที่ไม่มีใครอ้าง → ยังพิมพ์ Done: ไม่มี FAIL
- [x] **S4 เอกสาร deny และ worktree** (S) (R4, R5) ทดสอบแยก: อ่าน diff ของ README และ source/10 มีประโยคตาม R4 และขั้นตอนตาม R5 Done: ครบ
- [x] **S5 bump 0.13.0** (S) (R6) ทดสอบแยก: `claude plugin validate --strict` ทั้งสองที่ผ่าน, diff ทุกคู่ใน CLAUDE.md ว่าง, CHANGELOG มี 0.13.0 Done: version ตรง
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (ผ่าน หม่อน 2026-12-07)

## Risks

- R3 ข้ามไฟล์ที่ควรเตือน (ชื่อสั้นเช่น `a` ไปตรงกับข้อความอื่นใน hook) → match ชื่อไฟล์ไม่มีนามสกุลแบบ `grep -F` ในไฟล์ hook ที่ต่อแล้วเท่านั้น (ไม่ใช่ทั้ง repo) และ test มี case ไฟล์ที่ไม่มีใครอ้าง นับระดับเดียว helper ซ้อนสองชั้นยังถูกเตือน (ผู้ใช้ตัดสินเหมือนเดิม)
- R1 init ข้าม `lefthook.yml` ของโปรเจกต์ที่ลืมลบบรรทัด override หลังกลับมาใช้ lefthook → doctor ข้อ 5 แสดง ⏭️ พร้อมเหตุผลอยู่แล้ว เห็นได้
- R2 โปรเจกต์ที่ override บรรทัดใน `authz.md` ไว้ init จะเห็นเป็น DIFF → กติกาเดิมของ init ถามก่อนทับและแนะนำข้าม

## ตัดสินใจเอง (technical, decided)

- version 0.13.0 (เปลี่ยนเนื้อกฎ nextjs ไม่ใช่แค่แก้บั๊ก) ตามรอบก่อนที่ bump minor ทุกรอบ
- R1 อ่านบรรทัดด้วย `grep -m1 '^> override: lefthook' AGENTS.md` แบบเดียวกับ `doctor.sh` บรรทัด 16
- R4 ไม่เพิ่ม pattern deny ใหม่ เพราะ glob กว้างกันคำสั่งปกติ (`git push -u origin feat/x`) และรายการ combo ไม่มีวันครบ
- R5 เป็นเอกสาร เพราะ `installed_plugins.json` เป็นของ Claude Code ไม่ใช่ของ int
- P6 ทำแล้วบน branch นี้ (plan ไม่ใช่โค้ด)

## Gate 1 questions

**Q1. กฎ Better Auth สำหรับโปรเจกต์ feature folder (P2)**
ตอนนี้กฎ Better Auth อยู่ใน `authz.md` ซึ่งเขียนว่าใช้เฉพาะ `src/domains/` โปรเจกต์ feature folder (เช่น INT-Flow) จึงไม่ได้ข้อ "ห้าม NextAuth"
- A: เพิ่ม `paths:` ให้ `authz.md` จับ `**/auth.ts`, `**/lib/auth/**` และแยกหัวข้อในไฟล์เป็น "ทุกโปรเจกต์" กับ "เฉพาะ `src/domains/`" (ไฟล์ยาวขึ้น โหลดเมื่อแตะไฟล์ auth เท่านั้น)
- B: ย้าย 3 บรรทัดกฎ stack ของ Better Auth ไปไว้ใน `nextjs.md` (โหลดทุก session อยู่แล้ว เพิ่มไม่กี่บรรทัด) `authz.md` เหลือส่วน `can()` ของ `src/domains/`
- C: ไม่แก้ ให้โปรเจกต์ feature folder เขียนเองใน `.claude/rules/` ของตัวเอง
- แนะนำ **B**: แก้น้อยที่สุด ทุกโปรเจกต์ nextjs ได้กฎ stack เดียวกัน และ `nextjs.md` บอกว่า stack ห้ามเปลี่ยนโดยไม่มี ADR อยู่แล้ว

**Q2. วิธียกเว้นไฟล์ helper ใน `HOOK-UNWIRED` (P3)**
- A: doctor ข้ามเองอัตโนมัติ ถ้าชื่อไฟล์ถูกอ้างในไฟล์ hook ที่ต่อแล้ว (ไม่ต้องตั้งอะไร)
- B: โปรเจกต์เขียนบรรทัด `> override: hook-helper <ไฟล์>` ใน `AGENTS.md` doctor ข้ามไฟล์ที่ระบุ
- C: กำหนดว่า helper ต้องอยู่ใน `.claude/hooks/lib/` (doctor ไม่ดูโฟลเดอร์ย่อยอยู่แล้ว) โปรเจกต์ต้องย้ายไฟล์และแก้ import
- แนะนำ **A**: INT-Flow และ INT-Gateway ไม่ต้องแก้อะไร ไฟล์ helper ที่ไม่มีใครใช้ยังถูกเตือนเหมือนเดิม

Analyze: สะอาด 2026-12-07 (MEDIUM/LOW 6 ข้อแก้แล้ว: A1 test prepare, A2 แถว constitution, A3 plan รอบ 3, A4 `nextjs.md:7` + grep, A5 ระดับเดียว, A6 ชื่อ S5)

### คำตอบ Gate 1

- Q1: **B** ย้าย 3 บรรทัดกฎ Better Auth ไป `nextjs.md`, `authz.md` เหลือส่วน `can()` (หม่อน 2026-12-07 ผ่าน coordinator)
- Q2: **A** doctor ข้าม helper ที่ hook ที่ต่อแล้วอ้างถึง ระดับเดียว (หม่อน 2026-12-07 ผ่าน coordinator)

## Converge 1 (M1)

ครบ 2026-12-07
