# int-dev 0.12.0: แก้ปัญหาที่ songnoi, INT-Gateway และ INT-Flow เจอตอนใช้ int 0.11.0 (รอบ 3)

สถานะ: approved · ขนาด: L · อนุมัติโดย: หม่อน 2026-12-07 · ผู้ขอยืนยัน: หม่อน · Task: task_42f3e8ae01c3 (backlog `ammie-2/memory/int-dev-backlog.md` 10 บรรทัด, INT-Gateway `int-dev-adoption.plan.md` หัวข้อ 8 ข้อที่ยังเปิด, songnoi `round2/int-dev-issues.md` ข้อ 15–16)

แตะ doctor, analyze, init, deny list, กฎ base และกฎ stack nextjs, source/ และ README พร้อมกัน และมีเรื่องที่เปลี่ยนมาตรฐาน (lefthook ไม่บังคับ, กฎ nextjs, เทสต์ฟอร์ม) จึงเป็น L แบ่ง 2 milestone effort ของ session: high

## Intent

ปัญหา: โปรเจกต์ที่รับ int 0.11.0 ยังเจอ 14 ข้อ (ตารางด้านล่าง) บางข้อทำให้ doctor เตือนผิดหรือเงียบ บางข้อกฎโหลดเกินจำเป็น บางข้อไม่มีทางออกให้โปรเจกต์ที่เลือกต่างจากมาตรฐาน

ผลที่ต้องการ: doctor ไม่เงียบในจุดที่ควรเตือนและไม่เตือนในจุดที่โปรเจกต์ตัดสินแล้ว, analyze ใช้ int.md รุ่นที่ถูกตอนรับ int, deny list กัน flag รวม, กฎ nextjs ไม่โหลดทุก session และมีแนวทางแบ่ง milestone ตอนรับ int ครั้งแรก

ขอบเขต: `plugins/int/` (skills, templates), `source/` ที่เกี่ยว, `README.md`, version + CHANGELOG ไม่รวม: แก้ repo songnoi, INT-Gateway หรือ INT-Flow, guard ของโปรเจกต์

### ตารางปัญหา

| # | ปัญหา | ที่มา | ตัดสิน |
| --- | --- | --- | --- |
| P1 | init เคยลบ `hooks` ของโปรเจกต์ doctor ไม่รู้ว่ามีไฟล์ hook ที่ไม่ได้ต่อ | IG2 | เอง: R1 |
| P2 | `nextjs.md` ไม่มี `paths:` (Prisma, Better Auth, Clean Architecture, `pnpm check:all` โหลดทุก session) | IG3 | **ถาม Q2** |
| P3 | `components.md` บังคับตำแหน่ง `shared/ui`/`domains` กับทุก `.tsx` | IG3 | เอง: R2 บรรทัด "ใช้เฉพาะเมื่อมี `src/domains/`" แบบเดียวกับ Q2 รอบ 2 |
| P4 | หัวข้อ "ทดสอบ" ของ `react-hook-form.md` ทับนโยบายเทสต์ของโปรเจกต์ | IG6 | **ถาม Q3** |
| P5 | "schema ที่ generate" พูดแค่ Prisma/Supabase; `GRANT` ของ `reporting` ใน `data-design.md` ไม่ชี้ไปที่ role ของ Supabase | IG7 | เอง: R3 |
| P6 | doctor ข้ามการเทียบ addon เงียบ ๆ เมื่อหัว `stack:` ไม่มี `+supabase` แต่มีไฟล์ addon | IG9 | เอง: R4 |
| P7 | `claude plugin update` อัปเดตทีละ scope | IG11 | ไม่ทำ: README บรรทัด 110 (0.11.0) บอกแล้ว เป็นพฤติกรรมของ Claude Code |
| P8 | ไม่มี override ให้ข้อ lefthook (doctor 5) และข้อ 1 ยังบังคับ `lefthook.yml` | IG13, IG14 | **ถาม Q1** |
| P9 | session ที่เปิดอยู่ใช้ skill รุ่นเก่าจน restart | IG15 | เอง: R5 |
| P10 | รับ int ครั้งแรก = L แต่ไม่มีแนวทางแบ่ง milestone | IG16 | เอง: R6 |
| P11 | deny ไม่กัน flag รวม เช่น `git push -fu` | backlog | เอง: R7 |
| P12 | doctor นับ blockquote `> X:` ที่มีอยู่แล้วใน template เป็นรูปแบบ override เก่า | backlog | เอง: R8 นับเฉพาะบรรทัดที่เพิ่มจาก template |
| P13 | analyze อ่าน `.claude/rules/int.md` ของ repo ซึ่งตอนรับ int ยังเป็นรุ่นเก่า | IG17 | เอง: R9 |
| P14 | guard ของโปรเจกต์ที่ต่อกลับ กันขั้นสร้าง `.env.e2e` ที่ `ci:local` ต้องใช้ | IG (Gate 2 ข้อ 4) | เอง: ไม่แก้ guard (เป็นของโปรเจกต์ INT-Gateway ทำใน M2 ของตัวเอง) ใส่ข้อเตือนใน R6 |
| P15 | deny ไม่กัน `--force-with-lease`, `+ref`, `reset --hard` เปล่า | sn15, sn16 | แก้แล้วใน 0.11.0 (R15 รอบ 2) ไม่ทำ |

IG = INT-Gateway หัวข้อ 8 ข้อที่, sn = songnoi ข้อที่

## Clarify

- คำถามทั้งหมดรวมไว้ใน Gate 1 questions ตามที่ coordinator สั่ง (หยุดครั้งเดียวที่ Gate 1) Requirements ของ M2 เขียนตามคำตอบที่แนะนำ จะแก้ตามคำตอบจริงก่อน build

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate: ไม่มีโค้ดก่อน Gate 1 | ✅ หยุดที่ Gate 1 |
| ขนาดงาน: L แบ่ง milestone, review ต่อ milestone | ✅ 2 milestone |
| Plan: ทุก R# มี story และวิธีทดสอบแยก | ✅ |
| คนเขียนทีละคน | ✅ worker เดียว |
| ห้าม push ก่อน Gate 2, force push, `--no-verify`, merge | ✅ |
| repo `CLAUDE.md`: แก้ source ก่อนแล้วคัด | ✅ R2, R3, R10–R12 ทำที่ `source/` ก่อน และ `source/10` ตามทุกข้อที่เปลี่ยนมาตรฐาน |
| repo `CLAUDE.md`: ไม่เพิ่ม hook หรือ command | ✅ |
| repo `CLAUDE.md`: version อยู่ที่ plugin.json + CHANGELOG | ✅ S-bump |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ✅ |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่มีตาราง |
| ทดสอบแบบ integration ก่อน | ✅ รัน `doctor.sh` กับ repo ตัวอย่างชั่วคราวใน scratchpad |

### Complexity Tracking

ไม่มี

## ผลกระทบต่อ data model

ไม่มี

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `doctor.sh` ข้อ 4, `doctor/SKILL.md` ข้อ 4 | ไฟล์ใน `.claude/hooks/` ที่ไม่มี `command` ใดใน `hooks` ของ `.claude/settings.json` หรือ `settings.local.json` อ้างถึง → ⚠️ `HOOK-UNWIRED <ไฟล์>` (ไฟล์ `lib*`, `*.test.*` ไม่นับ) |
| R2 | `source/21-rules-nextjs/components.md` และไฟล์ที่คัด | บรรทัดบนหัวข้อ "ตำแหน่ง": ใช้เฉพาะเมื่อโปรเจกต์มี `src/domains/` ไม่มีให้ข้ามหัวข้อนี้ |
| R3 | `source/20-rules-base/data-design.md` และไฟล์ที่คัด | ตัวอย่าง generator ทั่วไปกว่า (`prisma db pull`, `supabase gen types`, `drizzle-kit pull`, `kysely-codegen` หรือเครื่องมือของโปรเจกต์); บรรทัด `GRANT … reporting` ชี้ไป `stack/supabase/supabase-auth.md` สำหรับ role `anon`/`authenticated` |
| R4 | `doctor.sh` ข้อ 6, `doctor/SKILL.md` ข้อ 6 | โฟลเดอร์ `.claude/rules/stack/<x>/` ที่ `<x>` เป็น layer ใน `templates/stacks/` แต่ไม่อยู่ในหัว `stack:` → ⚠️ `ADDON-NOT-IN-HEADER <x>` วิธีแก้: เพิ่ม `+<x>` ในหัว |
| R5 | `doctor.sh` ข้อ 2, `doctor/SKILL.md` ข้อ 2, `README.md` | ถ้ามีโฟลเดอร์ version ใหม่กว่า `$PLUGIN` ใน cache เดียวกัน → ⚠️ `NEWER-INSTALLED <v>` "session นี้ใช้ skill รุ่นเก่า ปิดแล้วเปิด session ใหม่"; README ขั้นอัปเดตบอกให้เปิด session ใหม่หลัง update |
| R6 | `README.md` หัวข้อใหม่ "รับ int ครั้งแรก" | แนวทาง milestone ของงาน L: M1 ไฟล์ base + settings + hook เดิมต่อกลับ (doctor 1–5), M2 กฎ stack + override + ตัด AGENTS.md (doctor 6, 8, 10), M3 เอกสารและหนี้ที่เจอ (ทำเป็น plan แยก) พร้อมข้อเตือน: เมื่อต่อ guard เดิมกลับ ให้รันคำสั่ง Check/Test/Build/Gate 2 ผ่าน guard ก่อนปิด M1 (P14), analyze ใช้ int.md ของ plugin (R9) |
| R7 | `templates/base/.claude/settings.json` | เพิ่ม `Bash(git push -fu*)`, `Bash(git push -uf*)`, `Bash(git push * -fu*)`, `Bash(git push * -uf*)` (shortcut: กันแค่คู่ `-u` กับ `-f` ที่ใช้บ่อย flag รวมแบบอื่นพึ่ง guard ของโปรเจกต์) |
| R8 | `doctor.sh` ข้อ 6 | `OLD-OVERRIDE` นับเฉพาะบรรทัด `> X:` ที่เพิ่มจาก template (บรรทัด `+` ใน diff) ไม่นับ blockquote ที่ template มีอยู่แล้ว |
| R9 | `analyze/SKILL.md`, `agents.md` brief analyze, `source/10` | ถ้า `int-dev:` ใน AGENTS.md ไม่ตรงกับ version ของ plugin ให้ส่ง path `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/int.md` ให้ agent อ่านแทน `.claude/rules/int.md` ของ repo |
| R10 | `doctor.sh` ข้อ 1, 5, `doctor/SKILL.md`, `agents.md` (บรรทัด S), `source/10` หัวข้อ lefthook (ตาม Q1) | โปรเจกต์ที่ไม่ใช้ lefthook ประกาศได้ doctor ข้อ 1 และ 5 ไม่เป็น ❌ |
| R11 | `source/21-rules-nextjs/nextjs.md` และไฟล์ที่คัด (ตาม Q2) | กฎ nextjs ไม่โหลดเนื้อหาเฉพาะ Prisma/Better Auth ทุก session |
| R12 | `source/21-rules-nextjs/react-hook-form.md` และไฟล์ที่คัด (ตาม Q3) | หัวข้อ "ทดสอบ" ไม่ทับนโยบายเทสต์ของโปรเจกต์ |

## Milestone M1: ข้อที่ตัดสินเองได้

- [x] **S1 doctor เตือน hook ที่ไม่ได้ต่อ** (S) (R1) ทดสอบแยก: repo ชั่วคราวมี `.claude/hooks/guard.mjs` และ settings ไม่มี `hooks` → ข้อ 4 พิมพ์ `HOOK-UNWIRED`; เพิ่ม hook ที่อ้างไฟล์แล้วไม่พิมพ์ Done: ทั้งสองกรณีถูก
- [x] **S2 components.md ใช้เมื่อมี `src/domains/`** (S) (R2) ทดสอบแยก: `diff -r source/21-rules-nextjs …/stack` ว่าง Done: diff ว่าง
- [x] **S3 data-design generator และ GRANT** (S) (R3) ทดสอบแยก: diff source/templates ว่าง Done: diff ว่าง
- [x] **S4 doctor เตือน addon ที่ไม่อยู่ในหัว** (S) (R4) ทดสอบแยก: repo ชั่วคราว `stack: nextjs` มี `.claude/rules/stack/supabase/` → `ADDON-NOT-IN-HEADER supabase`; `stack: nextjs+supabase` ไม่พิมพ์ Done: ทั้งสองกรณีถูก
- [x] **S5 doctor เตือน skill รุ่นเก่าใน session** (S) (R5) ทดสอบแยก: รัน `doctor.sh` ด้วย `PLUGIN` ชี้ cache ชั่วคราวที่มี `0.11.0/` และ `0.12.0/` → `NEWER-INSTALLED 0.12.0`; มีรุ่นเดียวไม่พิมพ์ Done: ทั้งสองกรณีถูก
- [x] **S6 README รับ int ครั้งแรก** (S) (R6) ทดสอบแยก: อ่าน diff ของ README มี 3 milestone, ข้อเตือน guard และ analyze Done: ครบ
- [x] **S7 deny flag รวม** (S) (R7) ทดสอบแยก: `jq -e .` ผ่าน; `doctor.sh` ข้อ 4 ใน repo ชั่วคราวที่ใช้ settings 0.11.0 รายงาน 4 รายการใหม่เป็น missing Done: ครบ
- [x] **S8 OLD-OVERRIDE เฉพาะบรรทัดที่เพิ่ม** (S) (R8) ทดสอบแยก: ไฟล์กฎที่ template มี `> หมายเหตุ: x` อยู่แล้ว → ไม่พิมพ์ `OLD-OVERRIDE`; เพิ่ม `> INT-Gateway: y` → พิมพ์ 1 บรรทัด Done: ทั้งสองกรณีถูก
- [x] **S9 analyze ใช้ int.md ของ plugin ตอน version ไม่ตรง** (S) (R9) ทดสอบแยก: `grep -n 'templates/base/.claude/rules/int.md'` เจอใน analyze และ source/10; brief ใน agents.md อ่าน `int.md` "ตาม path ที่ได้" (ต่างจากแผน: brief ตายตัวไม่ใส่ path ของ plugin เพราะ skill เป็นคนเลือก path) Done: brief ตรงกันทุกที่
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (ผ่าน หม่อน 2026-12-07)

## Milestone M2: ข้อที่เจ้าของตัดสิน (ตามคำตอบ Gate 1)

- [x] **S10 lefthook ไม่บังคับ** (M) (R10) ทดสอบแยก: repo ชั่วคราวที่ AGENTS.md มีบรรทัด `> override: lefthook …` ไม่มี `lefthook.yml` → ข้อ 1 ไม่พิมพ์ `MISSING lefthook.yml`, ข้อ 5 พิมพ์ `lefthook=override`; ไม่มีบรรทัดนั้น → เหมือนเดิม Done: ตาม Q1
- [x] **S11 nextjs.md ไม่โหลดทุก session** (S) (R11) ทดสอบแยก: diff source/templates ว่าง, `grep -n Prisma` ใน `nextjs.md` ตาม Q2 Done: ตาม Q2
- [x] **S12 เทสต์ฟอร์มตามนโยบายโปรเจกต์** (S) (R12) ทดสอบแยก: diff source/templates ว่าง Done: ตาม Q3
- [x] **S-bump 0.12.0** (S) (R1–R12) ทดสอบแยก: `claude plugin validate --strict` ทั้งสองที่ผ่าน, diff ทุกคู่ใน CLAUDE.md ว่าง, CHANGELOG มี 0.12.0 Done: version ตรง
- [x] **G2-M2** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (ผ่าน หม่อน 2026-12-07)

## Risks

- R5 เทียบ version ด้วย `sort -V` ของชื่อโฟลเดอร์ใน cache ถ้า Claude Code เปลี่ยนโครง cache จะเตือนไม่ได้ (ไม่เตือนผิด) → ยอมรับ
- R7 flag รวมแบบอื่น (`-fv`, `-nf`) ยังผ่าน deny → ยอมรับ deny เป็นชั้นเสริม เขียนเป็น shortcut ในตาราง
- R1 นับไฟล์ helper เป็น hook ที่ไม่ได้ต่อ → ตัด `lib*` และ `*.test.*` ที่เหลือเป็น ⚠️ ไม่ใช่ ❌
- Q2 ถ้าใส่ `paths:` ให้ `nextjs.md` บรรทัด Commands (`pnpm check:all`) จะไม่โหลดในบาง session → Commands จริงอยู่ใน AGENTS.md อยู่แล้ว

## ตัดสินใจเอง (technical, decided)

- P1, P3, P5, P6, P9–P14 ตามคอลัมน์ "ตัดสิน" ในตาราง; P7, P15 แก้แล้ว ไม่ทำ
- ไม่สร้าง subagent ตอน analyze เพราะ worker ใน Orca ห้ามแตก subagent ถ้า task ไม่สั่ง ตรวจ analyze เองแบบอ่านอย่างเดียว
- bump เป็น 0.12.0 (minor) เพราะ doctor มีผลใหม่และกฎ stack เปลี่ยน
- PR: แนะนำ PR เดียวตอนจบ M2 เหมือนรอบ 2

## Gate 1 questions

Analyze: สะอาด 2026-12-07 (ตรวจเองแบบอ่านอย่างเดียว ทุก R# มี story, ทุก story มีวิธีทดสอบแยก, ไม่มีป้ายค้าง, ไม่มีงานนอก Intent; M2 ต้องตรวจซ้ำหลังได้คำตอบ)

เรียงจากสำคัญมากไปน้อย ตอบทีละข้อได้

**Q1 โปรเจกต์ที่ไม่ใช้ lefthook (P8, INT-Gateway) doctor ข้อ 1 และ 5 เป็น ❌ ตลอด**
- A: เขียนบรรทัด `> override: lefthook <เหตุผล>` ใน AGENTS.md (รูปแบบ override ที่มีอยู่แล้ว) doctor ข้อ 1 ไม่ขอ `lefthook.yml` ข้อ 5 แสดง ⏭️ พร้อมเหตุผล **(แนะนำ: ไม่มีกลไกใหม่ เหตุผลอยู่ในไฟล์ให้ทีมเห็น)**
- B: init ถามว่าใช้ lefthook ไหม ไม่ใช้ก็ไม่คัด `lefthook.yml` และเขียนบรรทัดแบบ A ให้เอง งานมากกว่า A
- C: ไม่แก้ lefthook เป็นมาตรฐาน โปรเจกต์ที่ไม่ใช้ยอมรับ ❌

**Q2 `nextjs.md` โหลดทุก session พร้อมเรื่อง Prisma, Better Auth (P2)**
- A: ย้ายบรรทัด Prisma ไป `data-model.md` และ Better Auth ไป `authz.md` (สองไฟล์นี้มี `paths:` และบรรทัด "ใช้เฉพาะเมื่อ…" อยู่แล้ว) `nextjs.md` เหลือ Next/React/TS/UI/pnpm, กฎโค้ด และ Commands โหลดทุก session ต่อ **(แนะนำ: stack ที่ห้ามเปลี่ยนยังเห็นตอนวางแผน เรื่องเฉพาะโหลดเมื่อแตะไฟล์)**
- B: ใส่ `paths:` ให้ `nextjs.md` ทั้งไฟล์ (`**/src/**`, `**/next.config.*`) โหลดเฉพาะตอนแตะโค้ด แต่ session วางแผนจะไม่เห็น stack
- C: ไม่แก้ ใช้ override

**Q3 หัวข้อ "ทดสอบ" ของ `react-hook-form.md` ทับนโยบายเทสต์ของโปรเจกต์ (P4)**
- A: เพิ่มบรรทัดบนหัวข้อ: "library และที่วางไฟล์เทสต์ใช้ตามนโยบายของโปรเจกต์ หัวข้อนี้กำหนดแค่ว่าต้องทดสอบกรณีไหน" และตัด "เพิ่ม dependency ได้โดยไม่ต้องมี ADR" **(แนะนำ: กรณีที่ต้องทดสอบยังเป็นมาตรฐาน ส่วนเครื่องมือเป็นของโปรเจกต์)**
- B: ย้ายหัวข้อ "ทดสอบ" ทั้งหมดไป `testing.md` ของ stack
- C: ไม่แก้ ใช้ override ต่อ (รอบ 2 ตัดสินแบบนี้)

### คำตอบ Gate 1

หม่อน 2026-12-07 (ส่งผ่าน coordinator):
- Q1: A บรรทัด `> override: lefthook <เหตุผล>` ใน AGENTS.md แล้ว doctor ข้าม
- Q2: A ย้าย Prisma ไป `data-model.md` และ Better Auth ไป `authz.md`
- Q3: A library และที่วางเทสต์ตามโปรเจกต์ หัวข้อกำหนดแค่กรณีที่ต้องทดสอบ ตัดข้อเพิ่ม dependency โดยไม่ต้องมี ADR
- PR ของ L: PR เดียวตอนจบ M2 (ไม่ push จนผ่าน Gate 2)

## Converge 1 (M1)

- [x] **C1 deny flag รวมใน source/10** (R7) ทดสอบแยก: รายการ deny ใน `source/10-claude-project-standard.md` มี `git push -fu*`, `-uf*`, `* -fu*`, `* -uf*` ครบ 4 และตรงกับ `templates/base/.claude/settings.json`

## Converge 2 (M1)

- [x] **C2 doctor.test.sh ผ่านตอนจบ M1** (R1, R4, R5, R8) ทดสอบแยก: `bash plugins/int/skills/doctor/doctor.test.sh` ไม่มี FAIL; case ของ R10 ย้ายไปเพิ่มใน S10

## Converge 3 (M1)

ครบ 2026-12-07 (agent Plan รอบ 2 พบแค่ C2 ซึ่งทำแล้วใน 73ce658)

## Converge 4 (M2)

- [x] **C3 doctor ข้อ 1 บอกว่า lefthook.yml ข้ามได้** (R10) ทดสอบแยก: `doctor/SKILL.md` ข้อ 1 อ้างบรรทัด `> override: lefthook`

## Converge 5 (M2)

ครบ 2026-12-07 (agent Plan พบแค่ C3 ซึ่งทำแล้ว)
