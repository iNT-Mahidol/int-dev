# int-dev 0.10.0: แก้ปัญหาที่ INT-Flow เจอตอนอัปเกรดเป็น 0.9.0 ผ่าน Orca worker

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2026-12-07 · ผู้ขอยืนยัน: หม่อน · Task: task_091b9ac2774c (รายงาน `int-0.9.0-report.md` ส่วน "Findings for int-dev")

แก้หลายไฟล์ในโดเมนเดียว (plugin int) มีสคริปต์ใหม่หนึ่งตัวและต้องตัดสินเรื่อง process 5 ข้อ จึงไม่ใช่ S ไม่ข้ามโดเมนจึงไม่ใช่ L effort ของ session: medium

## Intent

INT-Flow อัปเกรดเป็น int-dev 0.9.0 ผ่าน Orca worker แล้วเจอปัญหา 10 ข้อ ข้อหนักสุดคือ worker เรียก `/int:build`, `/int:verify`, `/int:flow` ผ่าน Skill tool ไม่ได้เพราะ `disable-model-invocation: true` จึงเดินตาม SDLC เองไม่ได้ ที่เหลือคือขั้นที่ใช้ใน worker ยาก (init ถามทีละไฟล์, doctor ราว 25 turn), doctor แนะนำให้ทับไฟล์จนลบ override ของโปรเจกต์ และช่องว่างเล็กๆ ใน intent, ตารางขนาด, กฎ RHF และ verify

ผลที่ต้องการ: worker ใน Orca เดินครบ intent → pr ได้เอง (ยังหยุดที่ Gate 1 และ Gate 2), doctor จบในไม่กี่ turn และไม่แนะนำสิ่งที่ลบ override, init มีโหมดที่ไม่ต้องถามทีละไฟล์

ขอบเขต: skill ใน `plugins/int/skills/`, `templates/base` (int.md, agents.md), `source/21-rules-nextjs/react-hook-form.md` และไฟล์ที่คัดไป, `CLAUDE.md` ของ repo, version + CHANGELOG ไม่รวม: แก้ไฟล์ใน INT-Flow, ตัดสิน D1–D3 ของ INT-Flow

## Clarify

- Q: 10 ข้อมาจากไหน → A: รายงาน INT-Flow 0.9.0 ส่วน "Findings for int-dev" ทั้ง 10 ข้อ (coordinator 2026-12-07)
- เรื่อง design ที่ต้องตัดสินอยู่ใน Gate 1 questions

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate: ไม่มีโค้ดก่อน Gate 1 | ✅ หยุดที่ Gate 1 ก่อนแก้ |
| ขนาดงาน | ✅ M review ครั้งเดียวตอนจบ |
| Plan: story มี R# และวิธีทดสอบแยก | ✅ |
| คนเขียนทีละคน | ✅ worker เดียว ไม่แตก subagent เขียน |
| ห้าม push ก่อน Gate 2, ห้าม merge | ✅ |
| repo `CLAUDE.md`: ไม่เพิ่ม hook หรือ command | ✅ `doctor.sh` เป็นสคริปต์ใน skill ไม่ใช่ command |
| repo `CLAUDE.md`: "Every skill sets `disable-model-invocation: true`" | ❌ ข้อ 1 ต้องเปลี่ยนกฎนี้ แก้บรรทัดใน `CLAUDE.md` ใน S1 ตามคำตอบ Gate 1 |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ✅ สคริปต์ bash ตัวเดียว ไม่มี dependency นอกจาก `jq`, `diff`, `grep` ที่ doctor ใช้อยู่แล้ว |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่มีตาราง |
| ทดสอบแบบ integration ก่อน | ✅ ทดสอบ `doctor.sh` บน repo ทดลองที่คัดจาก template |

### Complexity Tracking

ไม่มี

## ผลกระทบต่อ data model

ไม่มี

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | frontmatter ของ `plugins/int/skills/*/SKILL.md`, `CLAUDE.md` ของ repo, `int.md` "Slash command ตามขั้น" | worker ใน Orca เรียก skill ขั้นต่างๆ ผ่าน Skill tool ได้ ตามคำตอบ Gate 1 ข้อ 1 |
| R2 | `skills/intent` ข้อ 1 | เวอร์ชันไม่ตรงไม่บล็อกงานอัปเกรด ตามคำตอบ Gate 1 ข้อ 2 |
| R3 | `skills/init` | มีโหมดไม่ถามทีละไฟล์สำหรับ worker ตามคำตอบ Gate 1 ข้อ 3 |
| R4 | `skills/doctor` (+ `doctor.sh`) | doctor ครบในไม่เกิน 3 turn ของ Bash ตามคำตอบ Gate 1 ข้อ 4 |
| R5 | `int.md`, `skills/doctor` ข้อ 6, `skills/init` | บรรทัด override ของโปรเจกต์ไม่ถูกรายงานเป็น drift และ init ไม่ลบทิ้งเงียบ ตามคำตอบ Gate 1 ข้อ 5 |
| R6 | `skills/intent` ข้อ 3 | prefix branch: `feat/`, `fix/`, `chore/`, `docs/` |
| R7 | `int.md` ตาราง "ขนาดงาน" | ตัวอย่าง S: อัปเกรดมาตรฐาน int-dev ที่คัด template ตรงตัว, M: อัปเกรดที่ต้องตัดสิน dependency หรือ process |
| R8 | `source/21-rules-nextjs/react-hook-form.md` (+ คัดไป template) | โปรเจกต์ที่ยังไม่มี RHF ใช้กฎได้โดยไม่ต้องเพิ่ม dependency ตามคำตอบ Gate 1 ข้อ 8 |
| R9 | `skills/doctor` ข้อ 3 | ⚠️ เมื่อ `CLAUDE.md`, `AGENTS.md`, `.claude/rules`, `.claude/agents` อ้าง skill ที่ int.md ห้ามใช้ (`finishing-a-development-branch`, `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review`, `using-git-worktrees`) |
| R10 | `skills/verify`, `agents.md` brief verifier | อ่านคำสั่งตรวจก่อน Gate 2 ที่โปรเจกต์กำหนด ตามคำตอบ Gate 1 ข้อ 10 |
| R11 | `plugin.json`, `CHANGELOG.md`, `README.md` | version 0.10.0 (มีความสามารถใหม่: doctor.sh, โหมด init, เปลี่ยนการเรียก skill) |

## Milestone M1: worker เดินตาม SDLC ได้เอง

ทุก story รัน "Verify" ใน `CLAUDE.md` ของ repo (validate 2 ตัว + diff source/template) ต้องผ่านก่อน commit

- [x] **S1 เปิดให้ worker เรียก skill** (S) (R1) ทดสอบแยก: `grep -L 'disable-model-invocation' plugins/int/skills/*/SKILL.md` ตรงกับรายการที่ Gate 1 เลือก และ `claude plugin validate --strict plugins/int` ผ่าน Done: frontmatter, `CLAUDE.md` และ int.md ตรงคำตอบข้อ 1
- [x] **S2 intent: เวอร์ชัน, prefix branch, ตารางขนาด** (S) (R2, R6, R7) ทดสอบแยก: `grep -n 'chore/' plugins/int/skills/intent/SKILL.md` และ `grep -n 'อัปเกรดมาตรฐาน' plugins/int/templates/base/.claude/rules/int.md` เจอ Done: intent ไม่หยุดเมื่อเป็นงานอัปเกรด
- [x] **S3 init โหมดสำหรับ worker** (M) (R3) ทดสอบแยก: อ่านขั้น 6 ของ init ตามโหมดใหม่บน repo ทดลอง (git init + คัด template เวอร์ชันเดิม, แก้ไฟล์หนึ่งไฟล์) ไล่คำสั่งที่ skill กำหนดด้วยมือ Done: ไฟล์ที่ไม่ถูกแก้ถูกทับ ไฟล์ที่แก้ถูกข้ามและอยู่ในรายงาน ไม่มี AskUserQuestion
- [x] **S4 doctor.sh และ doctor ข้อ 3, 6** (M) (R4, R5, R9) ทดสอบแยก: สร้าง repo ทดลองใน scratchpad จาก `templates/base` + stack nextjs, ใส่บรรทัด override หนึ่งบรรทัดและคำว่า `finishing-a-development-branch` ใน CLAUDE.md แล้วรัน `bash plugins/int/skills/doctor/doctor.sh` ครั้งเดียว Done: ผลมีทุกหัวข้อ 1–10, override ไม่เป็น drift, ชื่อ skill ที่ห้ามถูกรายงาน, `shellcheck` ผ่าน (ถ้ามีในเครื่อง)
- [x] **S5 รูปแบบ override ใน int.md และ init** (S) (R5) ทดสอบแยก: `grep -n 'override' plugins/int/templates/base/.claude/rules/int.md plugins/int/skills/init/SKILL.md` เจอกติกาเดียวกับที่ doctor ใช้ Done: init เตือนเมื่อการทับจะลบบรรทัด override
- [x] **S6 กฎ RHF เมื่อโปรเจกต์ยังไม่มี dependency** (S) (R8) ทดสอบแยก: `diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack` ว่าง Done: กฎบอกว่าทำอย่างไรเมื่อไม่มี `react-hook-form` ใน `package.json`
- [x] **S7 verify อ่านคำสั่งก่อน Gate 2 ของโปรเจกต์** (S) (R10) ทดสอบแยก: `grep -n 'Gate 2' plugins/int/skills/verify/SKILL.md plugins/int/templates/base/.claude/rules/agents.md` Done: งาน S และ verifier รันคำสั่งที่โปรเจกต์กำหนดเพิ่มจาก Check/Test/Build
- [x] **S8 version 0.10.0** (S) (R11) ทดสอบแยก: `grep -n '"version"' plugins/int/.claude-plugin/plugin.json` เป็น 0.10.0 และ CHANGELOG มีหัว 0.10.0 Done: README ตรง
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (ผ่าน: หม่อน 2026-12-07)

## Risks

- เปิด model invocation แล้ว Claude เรียก skill เองโดยไม่ได้สั่ง (เช่น init ทับไฟล์) → ทุก skill มีเงื่อนไขก่อนเริ่มอยู่แล้ว, description ระบุ "เรียกเมื่อถูกสั่ง /int:<x> เท่านั้น", init ยังถามก่อนทับตามโหมดปกติ
- `doctor.sh` ถูก permission บล็อก → allowed-tools ระบุสคริปต์, SKILL เก็บทางเดิม (รันทีละคำสั่ง/อ่านไฟล์) เป็นทางสำรอง
- โหมด init ทับไฟล์ที่โปรเจกต์แก้ไว้ → ทับเฉพาะไฟล์ที่ `git diff` เทียบ commit ที่ init ครั้งก่อนว่างเท่านั้น และไม่ทับเมื่อ working tree ไม่สะอาด
- ตัดสินเรื่อง override ผิด ทำให้ INT-Flow ต้องย้าย override → ข้อ 5 ทางเลือก A ใช้รูปแบบที่ INT-Flow ใช้อยู่แล้ว

## ตัดสินใจเอง (technical, decided)

- ข้อ 6: เพิ่ม `chore/` และ `docs/` ไม่ต้องถาม
- ข้อ 7: เพิ่มตัวอย่างในแถว S และ M ไม่เพิ่มแถวใหม่
- ข้อ 9: ขยาย `grep` ใน doctor ข้อ 3 ที่หา `int:reviewer` อยู่แล้ว ตรวจเฉพาะ `CLAUDE.md`, `AGENTS.md`, `.claude/rules`, `.claude/agents` ไม่ตรวจ `docs/` เพราะเอกสารประวัติอ้างของเก่าได้
- `doctor.sh` อยู่ที่ `plugins/int/skills/doctor/doctor.sh` อ่านอย่างเดียว พิมพ์ข้อมูลดิบแยกหัวข้อตามข้อ 1–10 ให้ Claude ทำตารางเอง (ไม่ตัดสิน ✅/❌ ในสคริปต์ เพื่อไม่ให้มีกติกาสองที่)
- version 0.10.0 ไม่ใช่ 0.9.1 เพราะมีความสามารถใหม่ (doctor.sh, โหมด init) และเปลี่ยนวิธีเรียก skill
- งานนี้ไม่ต้องคัดไฟล์ไป INT-Flow ใน branch นี้

## Gate 1 questions

**ข้อ 1 (หลัก) worker ใน Orca เรียก `/int:build`, `/int:verify`, `/int:flow` ไม่ได้**
- A: เอา `disable-model-invocation` ออกจากทุก skill และเพิ่มใน description ว่า "เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:<x> เท่านั้น" worker เดินได้ครบตั้งแต่ init ถึง pr เงื่อนไขก่อนเริ่มของแต่ละ skill ยังกัน Gate อยู่ **(แนะนำ: งานอัปเกรดที่เจอปัญหาต้องใช้ init ด้วย และ pr ตรวจว่าเจ้าของผ่าน Gate 2 แล้วอยู่แล้ว)**
- B: เอาออกทุกตัวยกเว้น `init` และ `pr` (เขียนหลายไฟล์ / push และเปิด PR) worker ต้องขอ coordinator หรือคนรันสองตัวนี้
- C: คงไว้ทุกตัว เขียนใน int.md ว่า worker ให้อ่าน `SKILL.md` จาก plugin cache แล้วทำตามเอง ไม่เปลี่ยนพฤติกรรม แต่ worker ต้องหา path เองและข้ามการแทนค่า `$ARGUMENTS`

**ข้อ 2 intent บล็อกงานอัปเกรด**
- A: เวอร์ชันไม่ตรงให้เตือนและทำต่อ ใส่ในรายงานว่า "งานนี้ควรรวมการอัปเกรด หรือรัน `/int:doctor` ก่อน" **(แนะนำ: ง่ายสุด doctor ยังเป็นตัวตรวจหลัก)**
- B: ทำต่อเฉพาะเมื่องานพูดถึงการอัปเกรด int-dev นอกนั้นหยุดเหมือนเดิม (ต้องเดาจากข้อความงาน)
- C: คงไว้ เขียนใน int.md ว่างานอัปเกรดเริ่มที่ doctor → init แล้วข้าม intent

**ข้อ 3 init สำหรับ worker**
- A: อาร์กิวเมนต์ `overwrite=unchanged` ทับเฉพาะไฟล์ที่โปรเจกต์ไม่ได้แก้หลัง init ครั้งก่อน (เทียบด้วย `git diff <commit ล่าสุดที่เปลี่ยนบรรทัด int-dev: ใน AGENTS.md> -- <ไฟล์>` ว่าง) ไฟล์ที่เหลือข้ามและรายงานพร้อม diff ในข้อความเดียว ต้องการ working tree สะอาด **(แนะนำ: ไม่ต้องเก็บ template เวอร์ชันเก่าใน plugin)**
- B: เก็บ sha256 ของ template ทุกเวอร์ชันที่ออกไปใน plugin แล้วทับไฟล์ที่ hash ตรงเวอร์ชันก่อน แม่นกว่าแต่ต้องดูแล manifest ทุก release
- C: `mode=report` ไม่เขียนอะไร พิมพ์ diff ทุกไฟล์ในข้อความเดียวให้ coordinator ตอบครั้งเดียวว่าทับไฟล์ไหน (ยังเป็นสองรอบ)

**ข้อ 4 doctor ใช้ราว 25 turn**
- A: เพิ่ม `doctor.sh` อ่านอย่างเดียว รันครั้งเดียวได้ข้อมูลครบทุกข้อ ถ้าถูกบล็อกค่อยใช้ทางเดิม **(แนะนำ)**
- B: แค่ยกเลิกกติกา "ทีละคำสั่ง" ให้รวมคำสั่งอ่านอย่างเดียวด้วย `;` (อาจโดน permission prompt เพราะ allowed-tools จับคำสั่งเดี่ยว)
- C: ทั้ง A และ B

**ข้อ 5 doctor มอง override เป็น drift**
- A: กำหนดรูปแบบใน int.md: บรรทัด `> <ชื่อโปรเจกต์>: <ข้อความ>` ใต้กฎที่ทับ doctor เทียบด้วย `diff -I '^> [^:]+:'` แล้วรายงาน "override N บรรทัด ✅" init ถือว่าไฟล์ที่ต่างแค่บรรทัด override เป็น "เหมือน" และเตือนเมื่อการทับจะลบ override **(แนะนำ: INT-Flow ใช้รูปแบบนี้อยู่แล้ว)**
- B: override ทั้งหมดไปอยู่ไฟล์แยก `.claude/rules/project-overrides.md` ที่ init และ doctor ไม่แตะ ไฟล์ stack ไม่ต่างจาก template เลย แต่ INT-Flow ต้องย้าย และ override อยู่ห่างจากกฎที่ทับ
- C: doctor แค่เปลี่ยนคำแนะนำเป็น "ตรวจ diff ก่อนทับ" ไม่รู้จัก override

**ข้อ 8 กฎ react-hook-form**
- A: เพิ่มข้อในหัวข้อ "เมื่อไรใช้ RHF": ถ้า `package.json` ยังไม่มี `react-hook-form` ฟอร์มที่เข้าเงื่อนไขต้องเสนอเพิ่ม dependency ที่ Gate 1 ก่อน ระหว่างนั้นใช้ฟอร์มธรรมดา ไฟล์กฎยังใช้ได้กับทุกโปรเจกต์ (กฎฟอร์มธรรมดา, error, a11y, ทดสอบ ใช้กับทุกฟอร์ม) **(แนะนำ: แก้บรรทัดเดียว)**
- B: แยก RHF เป็น addon `stack: nextjs+react-hook-form` ต้องแยกส่วนที่ใช้กับทุกฟอร์มกลับไปไว้ใน nextjs และแก้ไฟล์ที่อ้างถึง 4 ไฟล์
- C: doctor/init ตรวจ `package.json` ไม่มี RHF ก็ไม่คัดไฟล์นี้ (เสียกฎของฟอร์มธรรมดาไปด้วย)

**ข้อ 10 verify ไม่รันคำสั่งก่อน Gate 2 ของโปรเจกต์**
- A: verify และ brief verifier: "ถ้า `AGENTS.md` กำหนดคำสั่งตรวจก่อน Gate 2 (เช่น `pnpm ci:local`) ให้รันด้วย" ไม่เปลี่ยน template AGENTS.md **(แนะนำ: INT-Flow ไม่ต้องแก้อะไร)**
- B: เพิ่มบรรทัด `- ก่อน Gate 2: {{GATE2_CMD}}` ใน template AGENTS.md ให้ init ถาม และ verify อ่านบรรทัดนี้ (มีโครงสร้าง doctor ตรวจได้ แต่ทุกโปรเจกต์ต้องอัปเดต AGENTS.md)
- C: ทั้ง A และ B

Analyze: สะอาด 2026-12-07 (ตรวจเองตาม brief analyze: R1–R11 มี story ครบ, ทุก story มีทดสอบแยก, ❌ ใน constitution check มีเหตุผลและแก้ใน S1, ไม่มีป้าย NEEDS CLARIFICATION ค้าง เพราะ `/int:analyze` เรียกผ่าน Skill tool ไม่ได้ ซึ่งคือข้อ 1)

### คำตอบ Gate 1

- coordinator หยุดโดยไม่ตอบคำถาม Gate 1 (msg_9da52589bf4e) และระบบให้ worker ตัดสินเอง worker เลือกตามแนะนำทุกข้อ: 1A 2A 3A 4A 5A 8A 10A (2026-12-07) ไม่ push จนหม่อนผ่าน Gate 2 หม่อนเปลี่ยนข้อไหนได้ที่ Gate 2
- หม่อนตอบผ่าน coordinator (msg_48171e3383fe): ตามแนะนำทั้งหมด 1A 2A 3A 4A 5A 8A 10A อนุมัติ Gate 1 (2026-12-07) เพิ่มเงื่อนไข: รีวิวด้วย context ใหม่ครั้งเดียวตอนจบ และลองให้ worker เรียก `/int:build` และ `/int:flow` ผ่าน Skill tool จริง

## Converge 1 (M1)

เทียบ `git diff main...HEAD` กับ R1–R11: R1 S1 (frontmatter 11 skill, CLAUDE.md, int.md, README, source/10), R2/R6/R7 S2, R3 S3, R4/R5/R9 S4, R5 S5 (int.md, source/10, init), R8 S6, R10 S7 (verify, agents.md, source/10), R11 S8 ไม่มีงานนอก Intent
ทดสอบจริง: `claude -p --plugin-dir plugins/int` (haiku) บน repo ทดลอง เรียก Skill `int:flow` และ `int:build` ผ่านทั้งสองตัว flow ตอบว่างาน S มี commit แล้ว → `/int:verify`
ครบ 2026-12-07
