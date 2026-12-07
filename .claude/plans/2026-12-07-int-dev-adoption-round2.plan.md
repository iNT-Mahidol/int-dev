# int-dev 0.11.0: แก้ปัญหาที่ songnoi และ INT-Gateway เจอตอนนำ int 0.10.0 ไปใช้

สถานะ: approved · ขนาด: L · อนุมัติโดย: หม่อน 2026-12-07 · ผู้ขอยืนยัน: หม่อน · Task: task_de9a75db0fa1 (songnoi `int-dev-adoption/round2/int-dev-issues.md` 14 ข้อ, INT-Gateway `int-dev-adoption.md` หัวข้อ 8 12 ข้อ)

แตะ doctor, init, flow, verify, converge, analyze, intent, กฎ base, กฎ stack nextjs/supabase, source/ และ README พร้อมกัน และมีเรื่องที่เปลี่ยนมาตรฐาน (stack nextjs, รูปแบบ override) จึงเป็น L แบ่ง 2 milestone effort ของ session: high

## Intent

สองโปรเจกต์ที่นำ int ไปใช้ (songnoi: pnpm monorepo ที่มี spec workflow ของตัวเอง, INT-Gateway: Next.js + postgres.js แบบ feature folder) เจอปัญหาของ int-dev รวม 26 ข้อ รวมข้อซ้ำแล้วเหลือ 22 ข้อ (ตารางด้านล่าง) 3 ข้อแก้แล้วใน 0.10.0

ผลที่ต้องการ: monorepo ตรวจ stack และโหลดกฎได้, worker รับ int ครั้งแรกได้, เครื่องมือไม่เตือนผิด, ช่องว่างในเอกสาร (คำสั่งก่อน Gate 2, PRD, override) มีคำตอบ, และ plugin ที่เปิดระดับ user ไม่กวน repo อื่น

ขอบเขต: `plugins/int/` (skills, templates), `source/` ที่เกี่ยว, `README.md`, `CLAUDE.md` (รายการ diff), version + CHANGELOG ไม่รวม: แก้ repo songnoi หรือ INT-Gateway

### ตารางปัญหาที่รวมแล้ว

| # | ปัญหา | ที่มา | ตัดสิน |
| --- | --- | --- | --- |
| P1 | doctor/init อ่านแค่ `package.json` ที่ root, monorepo ได้ `none` | sn1 | เอง: R1 |
| P2 | `paths:` ของกฎสมมติแอปเดียวที่ root (`src/**`, `prisma/**`) ไม่โหลดใน `apps/web/` | sn2 | เอง: R2 |
| P3 | ไม่มีบรรทัด "คำสั่งก่อน Gate 2" ใน AGENTS.md template และ init | sn3 | เอง: R3 |
| P4 | doctor ข้อ 9 เตือนผิดกับบรรทัด `- [x] **<ไทย>**` | IG1 | เอง: R4 |
| P5 | converge/verifier diff กับ `main` ตายตัว (โปรเจกต์มีสอง release line) | IG8 | เอง: R5 |
| P6 | ไม่มี template ของ PRD, analyze ไม่ตรวจ user story / acceptance criteria | sn11 | เอง: R6 |
| P7 | marker เป็นคำไทยตายตัว (`สถานะ:`, `Analyze: สะอาด`, `ครบ`) | sn12 | เอง: R7 เขียนว่าต้องคัดตรงตัว ไม่เพิ่ม alias (มาตรฐานเดียว ทีมเป็นคนไทย) |
| P8 | ไม่บอกว่าโปรเจกต์เพิ่ม constitution ของตัวเองหรือ agent ที่ไม่ใช่ reviewer ได้ | sn6, sn13 | เอง: R7 บรรทัด override เพิ่มได้ ไม่ใช่แค่แทน |
| P9 | ขนาดของการรับ int ครั้งแรกในโปรเจกต์ที่มีกระบวนการเดิมกำกวม | sn8 | เอง: R7 = L |
| P10 | plan เกิน 40 KB ไม่บอกว่ารายละเอียด design ไปไหน | sn14 | เอง: R7 → PRD หรือ ADR |
| P11 | ไม่บอกเหตุที่เปิด superpowers ทั้ง plugin ทั้งที่ห้ามใช้ 6 skill | IG10 | เอง: R7 หนึ่งบรรทัด |
| P12 | pre-push รัน check+test+build ซ้ำ หรือต้องมี Docker | IG5 | เอง: R7 `lefthook.yml` เป็นของโปรเจกต์ แก้ได้ (doctor ไม่ diff) ใส่ comment ใน template ว่าตัดได้ ไม่เพิ่ม profile |
| P13 | `claude plugin update` อัปเดตแค่ scope เดียว, syntax `nextjs+supabase` ไม่มีคำอธิบาย | IG11, IG9 | เอง: R8 README |
| P14 | ชื่อ skill (intent, clarify, analyze, converge) ซ้ำกับของโปรเจกต์ และ model เรียกได้แล้ว กระทบ repo ที่ไม่ใช้ int เมื่อเปิด plugin ระดับ user | sn9 | **ถาม Q1** |
| P15 | กฎ nextjs สมมติ Prisma และ Clean Architecture (`src/domains/`, `application/validation/`) | IG3 | **ถาม Q2** |
| P16 | worker รัน init ครั้งแรกไม่ได้ (ถามทีละไฟล์) และไม่มีโหมดย้ายจากกระบวนการอื่น | sn4, sn10 | Q3 = B: ไม่แก้ int-dev (Ammie รัน init เอง) ตัดออก |
| P17 | flow/plan รู้จักแค่ `.claude/plans/` branch ที่มี plan ที่อื่นถูกบอกว่าเป็นงาน S | sn5 | **ถาม Q4** |
| P18 | รูปแบบ override `^> [^:]+:` หลวม blockquote ธรรมดาถูกนับเป็น override | sn7 | **ถาม Q5** |
| P19 | `data-design.md` ไม่มีทางสำหรับโปรเจกต์เดิม (schema เดิม, Supabase roles, ถังขยะ/กู้คืน) | IG7 | **ถาม Q6** |
| P20 | `react-hook-form.md` ให้เพิ่ม test dependency โดยไม่มี ADR และวาง test ข้างไฟล์ ขัดกับนโยบายบางโปรเจกต์ | IG6 | เอง: ไม่แก้ บรรทัด override รองรับแล้ว |
| P21 | init 0.2.0 ลบ hooks ของโปรเจกต์ doctor ไม่ตรวจ key ที่หาย | IG2 | เอง: ไม่แก้ `merge-settings.sh` (0.9.0) แก้ต้นเหตุแล้ว doctor ไม่รู้ว่าเดิมมี key อะไร |
| P22 | ไม่มี override (IG4), doctor เรียกจาก agent ไม่ได้ (IG12), doctor ~25 turn | IG4, IG12 | แก้แล้วใน 0.10.0 ไม่ทำ |

sn = songnoi ข้อที่, IG = INT-Gateway หัวข้อ 8 ข้อที่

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
| repo `CLAUDE.md`: แก้ source ก่อนแล้วคัด | ✅ R2, R6, M2 ทำที่ `source/` ก่อน |
| repo `CLAUDE.md`: ไม่เพิ่ม hook หรือ command | ✅ |
| repo `CLAUDE.md`: version อยู่ที่ plugin.json + CHANGELOG | ✅ S-bump |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ✅ (Q2 แบบ B เพิ่ม layer ถ้าเลือก) |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่มีตาราง |
| ทดสอบแบบ integration ก่อน | ✅ ทดสอบด้วย repo ตัวอย่างชั่วคราวใน scratchpad |

### Complexity Tracking

ไม่มี

## ผลกระทบต่อ data model

ไม่มี

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `doctor.sh` ข้อ 10, `doctor/SKILL.md` ข้อ 10, `init/SKILL.md` ข้อ 2 | ตรวจ `package.json` ที่ root, `apps/*/` และ `packages/*/` ถ้าเจอ `next` ที่ใดคือ `nextjs` (supabase เหมือนกัน) |
| R2 | `paths:` ของ `source/20-rules-base/data-design.md`, `source/21-rules-nextjs/*`, `source/22-rules-supabase/*` และไฟล์ที่คัด | glob ขึ้นต้นด้วย `**/` (เช่น `**/src/**`, `**/prisma/**`) ใช้ได้ทั้งแอปที่ root และ `apps/<x>/` |
| R3 | `templates/base/AGENTS.md`, `init/SKILL.md`, `verify/SKILL.md`, `agents.md` | บรรทัด `- Gate 2: <คำสั่ง หรือ ไม่มี>` ใน Commands, init ถาม (ไม่บังคับ ค่าเริ่มต้น "ไม่มี"), verify และ verifier อ่านบรรทัดนี้ |
| R4 | `doctor.sh` ข้อ 9, `doctor/SKILL.md` ข้อ 9 | บรรทัด `- [x] **` ที่ตัวหนาไม่ได้ขึ้นต้นด้วยตัวอักษรอังกฤษหรือตัวเลขไม่ถูกนับเป็น story |
| R5 | `agents.md`, `converge/SKILL.md`, `verify/SKILL.md`, `flow/SKILL.md` | diff กับ base branch ของ PR (`git config branch.<branch>.base` ถ้ามี ไม่มีใช้ `main`) แทน `main` ตายตัว |
| R6 | `source/13-prd-template.md` → `templates/base/.claude/prds/TEMPLATE.md`, `intent/SKILL.md`, `analyze/SKILL.md`, `agents.md`, repo `CLAUDE.md` | PRD template: ปัญหา, ผู้ใช้, user stories, acceptance criteria, นอกขอบเขต; intent ใช้ template; analyze ตรวจว่าทุก acceptance criteria มี R# |
| R7 | `int.md`, `templates/base/lefthook.yml` | เพิ่มบรรทัด: marker คัดตรงตัวห้ามแปล (P7), override เพิ่มกฎได้เช่นไฟล์ constitution หรือ agent ของโปรเจกต์ (P8), รับ int ครั้งแรกในโปรเจกต์ที่มีกระบวนการเดิม = L (P9), รายละเอียด design ไป PRD หรือ ADR (P10), เหตุที่เปิด superpowers ทั้ง plugin (P11), comment ใน lefthook ว่าตัดงานที่ซ้ำได้ (P12) |
| R8 | `README.md` | วิธีอัปเดต plugin ทุก scope, ความหมายของ `stack: nextjs+supabase` |
| R9 | `int.md`, description ของ skill, `README.md` (ตาม Q1) | กันชื่อ skill ซ้ำ |
| R10 | กฎ stack nextjs (ตาม Q2) | กฎ Prisma และ Clean Architecture ไม่บังคับโปรเจกต์ที่ไม่ได้ใช้ |
| R11 | (ตัดออกตาม Q3 = B) | ไม่มี |
| R12 | `flow/SKILL.md`, `int.md` (ตาม Q4) | branch ที่มี plan นอก `.claude/plans/` ไม่ถูกบอกว่าเป็นงาน S |
| R13 | `int.md`, `doctor.sh`, `init/SKILL.md` (ตาม Q5) | รูปแบบ override ที่ไม่ชนกับ blockquote ธรรมดา |
| R14 | `source/20-rules-base/data-design.md` และไฟล์ที่คัด (ตาม Q6) | ทางสำหรับโปรเจกต์ที่มี schema เดิม |
| R15 | `templates/base/.claude/settings.json` (deny) | กัน `git push --force-with-lease`, push แบบ `+ref`, `--force`/`-f` ที่อยู่หลัง remote และ `git reset --hard` เปล่า (songnoi ข้อ 15–16 เพิ่มเข้า scope 2026-12-07) |

## Milestone M1: ข้อที่ตัดสินเองได้

- [x] **S1 monorepo stack detection** (M) (R1) ทดสอบแยก: repo ชั่วคราวที่มี `next` ใน `apps/web/package.json` → `doctor.sh` ข้อ 10 พิมพ์ `next/supabase=true…` Done: ได้ `nextjs`
- [x] **S2 paths ขึ้นต้นด้วย `**/`** (S) (R2) ทดสอบแยก: `grep -rn -A6 '^paths:'` ไม่มี glob ที่ขึ้นต้น `src/` หรือ `prisma/` + diff source/templates ตาม CLAUDE.md Done: diff ว่าง
- [x] **S3 บรรทัด Gate 2 ใน AGENTS.md** (S) (R3) ทดสอบแยก: `grep -n 'Gate 2:'` เจอใน template, init, verify, agents.md Done: ทุกที่อ้างบรรทัดเดียวกัน
- [x] **S4 doctor ข้อ 9 กับภาษาไทย** (S) (R4) ทดสอบแยก: plan ชั่วคราวมี `- [x] **ต่างจากแผน: …**` และ `- [x] S1 ชื่อ` → ข้อ 9 พิมพ์แค่บรรทัดที่สอง Done: ไม่เตือนบรรทัดไทย
- [x] **S5 base branch แทน main** (S) (R5) ทดสอบแยก: `grep -rn 'main\.\.\.HEAD\|main\.\.HEAD' plugins/int/skills plugins/int/templates` เหลือแค่ค่า default ที่อธิบายแล้ว Done: ทุก brief ใช้ `<base>`
- [x] **S6 PRD template** (M) (R6) ทดสอบแยก: `diff source/13-prd-template.md plugins/int/templates/base/.claude/prds/TEMPLATE.md` ว่าง, intent และ analyze อ้างไฟล์นี้ Done: มีบรรทัด diff ใน CLAUDE.md
- [x] **S7 บรรทัดเอกสารใน int.md และ lefthook** (S) (R7) ทดสอบแยก: อ่าน diff ของ `int.md` มีครบ 5 เรื่อง, `lefthook.yml` ยังเป็น YAML ถูก (`lefthook validate` ถ้ามี ไม่มีใช้ `python3 -c yaml.safe_load` หลังแทนค่า) Done: ครบ
- [x] **S8 README** (S) (R8) ทดสอบแยก: คำสั่ง update ทุก scope ตรงกับ `claude plugin update --help` Done: ครบ
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (ผ่าน หม่อน 2026-12-07)

## Milestone M2: ข้อที่เจ้าของตัดสิน (เขียนตามคำตอบที่แนะนำ แก้ตามคำตอบจริง)

- [x] **S9 กันชื่อ skill ซ้ำ** (S) (R9) ทดสอบแยก: `grep` บรรทัดใหม่ใน `int.md` และ README Done: ตาม Q1
- [x] **S10 กฎ nextjs ไม่บังคับ Prisma/Clean Architecture** (M) (R10) ทดสอบแยก: diff source/templates ว่าง, init ใน repo ชั่วคราวที่ไม่มี `prisma/` Done: ตาม Q2
- [x] **S12 plan ที่อื่น** (S) (R12) ทดสอบแยก: อ่านขั้นของ flow กับ branch ตัวอย่างที่มี `docs/work/1/plan.md` Done: ตาม Q4
- [x] **S13 รูปแบบ override** (M) (R13) ทดสอบแยก: ไฟล์กฎชั่วคราวที่มี `> หมายเหตุ: x` → doctor ข้อ 6 รายงาน CHANGED, ที่มี marker ใหม่ → OVERRIDE Done: ตาม Q5
- [x] **S14 data-design สำหรับโปรเจกต์เดิม** (S) (R14) ทดสอบแยก: diff source/templates ว่าง Done: ตาม Q6
- [x] **S15 deny force push แบบอื่นและ reset --hard เปล่า** (S) (R15) ทดสอบแยก: `jq -e .` ผ่าน และ `doctor.sh` ข้อ 4 ใน repo ชั่วคราวที่ใช้ settings เดิมรายงาน key ใหม่เป็น missing Done: deny ครบ
- [x] **S-bump 0.11.0** (S) (R1–R15) ทดสอบแยก: `claude plugin validate --strict` ทั้งสองที่ผ่าน, CHANGELOG มี 0.11.0 Done: version ตรง
- [x] **G2-M2** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (ผ่าน หม่อน 2026-12-07)

## Risks

- R2 `**/src/**` ทำให้กฎ nextjs โหลดใน `apps/<แอปที่ไม่ใช่ next>/src` ด้วย → ยอมรับ ดีกว่าไม่โหลดเลย เขียนใน README ว่าโปรเจกต์แบบนั้นใช้ override
- Q5 เปลี่ยนรูปแบบ override ทำให้บรรทัดแบบ 0.10.0 ในโปรเจกต์ที่ใช้อยู่ (INT-Gateway 8 ไฟล์) กลายเป็น CHANGED → doctor รายงานบรรทัดรูปแบบเก่าแยกพร้อมวิธีแก้ ไม่ปนกับ CHANGED
- R1 ตรวจ `apps/*` แล้วเจอหลาย stack (เช่น next + astro) → แสดงทุกค่าที่ตรง ตามกติกาเดิม "ตรงหลายข้อ"

## ตัดสินใจเอง (technical, decided)

- P1–P13, P20–P22 ตามคอลัมน์ "ตัดสิน" ในตาราง
- ไม่สร้าง subagent ตอน analyze เพราะ worker ใน Orca ห้ามแตก subagent ถ้า task ไม่สั่ง ตรวจ analyze เองแบบอ่านอย่างเดียว
- bump เป็น 0.11.0 (minor) เพราะเพิ่มบรรทัดใหม่ใน AGENTS.md และอาจเปลี่ยนรูปแบบ override
- PR: แนะนำ PR เดียวตอนจบ M2 (สอง milestone เล็ก)

## Gate 1 questions

Analyze: สะอาด 2026-12-07 (ตรวจเองแบบอ่านอย่างเดียว ทุก R# มี story ไม่มีป้ายค้าง M2 ต้องตรวจซ้ำหลังได้คำตอบ)

เรียงจากสำคัญมากไปน้อย ตอบทีละข้อได้

**Q1 ชื่อ skill ซ้ำกับของโปรเจกต์ (P14) กระทบ repo ที่ไม่ได้ใช้ int ถ้าเปิด plugin ระดับ user**
- A: README บอกให้เปิด plugin ระดับ project เท่านั้น (ไม่ใช่ user) + บรรทัดใน `int.md` ว่า "ชื่อ skill ที่ไม่มี `int:` นำหน้าคือ skill ของโปรเจกต์" **(แนะนำ: repo ที่ไม่ใช้ int ไม่เห็น skill เลย description ที่บอก "เรียกเมื่อสั่ง /int:<name> เท่านั้น" กันเรียกผิดใน repo ที่ใช้อยู่แล้ว)**
- B: เปลี่ยนชื่อ skill ให้ไม่ชน (`/int:int-intent` หรือ `/int:spec-intent`) ทุกเอกสารและ Orca brief ต้องเปลี่ยนตาม คนพิมพ์ยาวขึ้น
- C: ใส่ `disable-model-invocation: true` กลับเฉพาะ 4 ตัวที่ชื่อชนบ่อย worker เรียก 4 ตัวนี้ไม่ได้อีก (ปัญหาเดิมของ 0.9.0 กลับมา)

**Q2 กฎ nextjs สมมติ Prisma และ Clean Architecture (P15)**
- A: เพิ่มบรรทัดบนสุดของ `data.md`, `data-model.md`, `domains.md`, `authz.md` ว่า "ใช้เมื่อโปรเจกต์ใช้ Prisma / `src/domains/` ถ้าไม่ใช้ ข้ามไฟล์นี้" โปรเจกต์ไม่ต้องเขียน override ทุกไฟล์ `paths:` ไม่ตรงก็ไม่โหลดอยู่แล้ว **(แนะนำ: แก้ 4 บรรทัด ไม่เปลี่ยนโครง stack Profile ของ INT ยังเป็นค่าเริ่มต้น)**
- B: แยก Prisma (`data.md`, `data-model.md`) เป็น layer `prisma` แบบ addon เหมือน supabase init ถามว่าใช้ Prisma ไหม แม่นกว่า แต่ต้องแยก `source/21-rules-nextjs` และเพิ่ม `addon=prisma` ใน init/doctor ถ้าเลือกข้อนี้แนะนำแยกเป็นอีกรอบ
- C: ไม่แก้ ใช้ override ต่อไป (INT-Gateway ต้องดูแล override 8 ไฟล์ต่อ)

**Q3 worker รับ int ครั้งแรกไม่ได้ และไม่มีทางย้ายจากกระบวนการอื่น (P16)**
- A: เพิ่ม `/int:init mode=report` ไม่เขียนไฟล์ในโปรเจกต์ เตรียมทุกไฟล์ใน staging แล้วส่ง diff ทุกไฟล์ + path ของ staging ในข้อความเดียวให้ coordinator ตอบครั้งเดียวว่าทับไฟล์ไหน และเพิ่มหัวข้อ "ย้ายจากกระบวนการอื่น" ใน `int.md` (โฟลเดอร์ spec เดิม, skill ชื่อซ้ำ, constitution, role agent ทำอย่างไร) **(แนะนำ: ใช้ staging ที่ init มีอยู่แล้ว เขียนเพิ่มน้อย)**
- B: เขียนแค่เอกสาร "รับครั้งแรก = คัดไฟล์เองตามรายการ + `merge-settings.sh`" ไม่แตะ init
- C: A + โหมด `migrate=speckit` ที่สแกน repo หา spec folder และ skill ชื่อซ้ำแล้วรายงาน งานเพิ่มมาก มีผู้ใช้รายเดียว

**Q4 plan ที่เก็บที่อื่น (P17)**
- A: ไม่รองรับที่อื่น รับ int แล้ว plan ใหม่อยู่ที่ `.claude/plans/` เสมอ แต่ flow ที่เจอ branch ไม่มี plan และมี commit แตะไฟล์ชื่อ `*plan*.md` ที่อื่น ให้รายงานว่า "อาจมี plan นอก `.claude/plans/` ย้ายมาหรือยืนยันว่าเป็นงาน S" แทนการบอกว่าเป็น S **(แนะนำ: มาตรฐานเดียว เครื่องมือทุกตัวอ่าน path เดียว)**
- B: เพิ่มบรรทัด `plans: <glob>` ใน AGENTS.md ให้ทุก skill (flow, plan, analyze, build, converge, verify, pr, doctor) อ่าน แก้ 8 skill และ doctor.sh
- C: ไม่แก้ เขียนใน `int.md` ว่าต้องใช้ `.claude/plans/` เท่านั้น

**Q5 รูปแบบ override หลวม (P18)**
- A: เปลี่ยนเป็น `> override: <ทำอะไรแทนและเพราะอะไร>` ตายตัว doctor/init จับแค่ `^> override:` บรรทัดแบบ 0.10.0 (`> <ชื่อโปรเจกต์>:`) doctor รายงานแยกว่า "รูปแบบเก่า แก้เป็น `> override:`" **(แนะนำ: ไม่ต้องรู้ชื่อโปรเจกต์ ไม่ชนกับ blockquote ทั่วไป)**
- B: ใช้ `> <ชื่อโปรเจกต์>:` ต่อ แต่จับเฉพาะชื่อที่ประกาศในบรรทัดใหม่ `project: <ชื่อ>` ของ AGENTS.md บรรทัดเดิมใช้ต่อได้ แต่ต้องเพิ่มหัว AGENTS.md อีกบรรทัด
- C: ไม่แก้ เขียนใน template ว่าห้ามใช้ blockquote แบบ `> คำ:` ในกฎ

**Q6 `data-design.md` สำหรับโปรเจกต์ที่มี schema เดิม (P19)**
- A: เพิ่มหัวข้อสั้น "โปรเจกต์เดิม": กฎใช้กับตารางที่เพิ่มหรือแก้ ตารางเดิมไม่ต้องแก้ย้อนหลัง, schema ที่ generate จาก DB ไม่ต้องตรงชื่อ, Supabase ใช้ role `anon`/`authenticated` แทน `GRANT` ของ schema `reporting`, ระบบถังขยะ/กู้คืนใช้ soft delete ได้ **(แนะนำ: ตอบทั้ง 4 เรื่องที่ INT-Gateway เจอในไม่กี่บรรทัด)**
- B: แค่บรรทัดเดียว "ตารางเดิมไม่ต้องแก้ย้อนหลัง" เรื่อง Supabase และถังขยะใช้ override
- C: ไม่แก้

### คำตอบ Gate 1

หม่อน 2026-12-07 (ส่งผ่าน coordinator):
- Q1: A README แนะนำให้เปิด plugin ระดับ project เท่านั้น
- Q2: A บรรทัด "ใช้เฉพาะเมื่อโปรเจกต์ใช้ Prisma หรือ `src/domains/`"
- Q3: B ไม่แก้ int-dev (Ammie รัน init เอง) ตัด R11/S11 ออก
- Q4: A ใช้ `.claude/plans/` อย่างเดียว `/int:flow` เตือนแทนการเดาว่าเป็นงาน S
- Q5: A รูปแบบ `> override: …` (doctor, เอกสาร, template) ไม่แก้ INT-Flow หรือ songnoi ใน PR นี้
- Q6: A หัวข้อสั้น: ตารางเดิมไม่ต้องรื้อ, schema ที่ generate ใช้ได้, soft delete ได้สำหรับถังขยะ
- เพิ่ม scope: R15 deny list (songnoi ข้อ 15–16)
- PR ของ L: PR เดียวตอนจบ M2 (ไม่ push จนผ่าน Gate 2)

## Converge 1 (M1)

- [x] **C1 standard ใน source/10 ตาม M1: base branch, Gate 2, PRD/AC** (R3, R5, R6) ทดสอบแยก: `grep -n 'main\.\.\.HEAD' source/10-claude-project-standard.md` ไม่เจอ, ตัวอย่าง AGENTS.md มี `- Gate 2:`, brief analyze/verifier ตรงกับ `agents.md`, อ้าง `.claude/prds/TEMPLATE.md`
- [x] **C2 standard ใน source/10 ตาม M1: monorepo, ขนาด L, marker, superpowers** (R1, R7) ทดสอบแยก: ตารางตรวจ stack พูดถึง `apps/*` `packages/*`, ตารางขนาด, marker, superpowers ตรงกับ `int.md`

## Converge 2 (M2)

- [x] **C3 standard ใน source/10 ตาม M2: override, plan ที่เดียว, deny, ชื่อ skill** (R9, R12, R13, R15) ทดสอบแยก: `grep -n 'ชื่อโปรเจกต์>:'` เหลือแค่ประโยครูปแบบเก่า, deny list ตรงกับ `settings.json`, มีบรรทัดชื่อ skill และ plan ที่เดียว

## Converge 3 (M1)

ครบ 2026-12-07

## Converge 4 (M2)

ครบ 2026-12-07
