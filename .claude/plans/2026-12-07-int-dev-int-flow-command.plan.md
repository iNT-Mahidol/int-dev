# int-dev: /int:flow พาไปตามขั้น SDLC ของ INT

สถานะ: draft · ขนาด: L · อนุมัติโดย: <PO> <วันที่> · ผู้ขอยืนยัน: หม่อน · Task: Orca task_a1f5f87fd351, task_ee87d96c6359

ขนาด L (เดิม M): ยังเป็นโดเมนเดียวคือข้อความมาตรฐาน แต่เปลี่ยนกระบวนการของทุก INT repo มีไฟล์ใหม่ที่ init ต้องวาง (plan template) และแก้ `int.md`, `agents.md`, `source/10`, doctor และ skill ใหม่ ไม่แน่ใจจึงเลือกขนาดที่ใหญ่กว่าตาม `int.md` แบ่ง 2 milestone review ทุก milestone effort ของ session: high (เป็นงาน plan/process ตาม `agents.md`)

ฐาน: main หลัง PR #5 (0.8.0) merge แล้ว branch นี้ rebase บน main แล้ว

## Intent

หม่อนใช้ 10 ขั้นเดิมกับทุก repo แต่กฎกระจายอยู่ใน `int.md`, `agents.md`, `AGENTS.md` และ `source/10` agent ต้องจำเองว่างานอยู่ขั้นไหน จึงข้ามขั้น ลืมหยุดรอ Gate หรือเลือก skill ผิด (เช่น `finishing-a-development-branch` มีตัวเลือก merge เอง)

ผลที่ต้องการ: `/int:flow` อ่านสถานะจากไฟล์ใน repo บอกว่างานอยู่ขั้นไหน ทำขั้นนั้นด้วยเครื่องมือที่มาตรฐานกำหนด แล้ว**หยุดที่ Gate 1, Gate 2 และหลังเปิด PR** และรับ 5 แนวคิดจากกระบวนการของ songnoi (`songnoi/.claude/skills/{clarify,analyze,converge,impl-plan}`, `docs/constitution.md`) ในแบบที่เบาตามขนาดงาน ใช้ `int.md` เป็น constitution ไม่สร้างไฟล์ constitution ใหม่

ไม่รับจาก songnoi: subagent ที่เขียนโค้ดหรือเขียน artifact แทน session หลัก (requirements-analyst, solution-architect ฯลฯ), การเขียนขนานกัน และ 4 ไฟล์ต่องาน (intent/spec/plan/tasks) เพราะขัดกับ `agents.md` ("งานที่แก้ไฟล์ต่อเนื่องให้ session หลักทำ", "subagent ที่แก้ไฟล์ได้ทำงานทีละตัว") และ `int.md` ("1 change = 1 ไฟล์")

## Clarify

ตอบแล้วโดยหม่อนผ่าน coordinator (task_ee87d96c6359, 7 Dec 2026): รับ 5 แนวคิด (constitution check, analyze, converge, โครง plan ตายตัว + template จริง, clarify ≤ 5 ข้อ) และขนาดของแต่ละขั้นเบาตาม S/M/L งาน S ข้าม analyze และ converge คำถามที่ยังเปิดอยู่ท้ายไฟล์ (Q1–Q9)

## Constitution check (`int.md`)

| กฎ | ผล |
| --- | --- |
| 5 ขั้น / Gate 1 ก่อนโค้ด | ✅ plan นี้ยังเป็น draft ไม่มีโค้ด |
| Gate 2 / Merge คนทำ | ✅ G2 ทุก milestone, หม่อน merge เอง |
| ขนาดงาน + เหตุผลหนึ่งบรรทัด | ✅ L พร้อมเหตุผลด้านบน |
| Plan header `สถานะ:` | ✅ |
| รูปแบบการถาม A/B/C + ที่แนะนำ | ✅ Q1–Q9 |
| คนเขียนทีละคน / ไม่ใช้ skill ที่ห้าม | ✅ analyze และ verifier อ่านอย่างเดียว ไม่มีการเขียนขนาน flow ไม่เรียก `using-git-worktrees`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review` |
| ห้าม push main / force push / `--no-verify` | ✅ flow push เฉพาะ branch งานหลัง Gate 2 |
| ห้ามเรียก subagent นอก `agents.md` | ✅ analyze เพิ่มเป็นแถวใน `agents.md` (R3) ก่อน skill ใช้ |

## ผลกระทบต่อ data model

ไม่มี (repo นี้มีแต่ Markdown/JSON)

## กระบวนการนี้เขียนไว้ที่ไหนแล้ว (ตรวจจากไฟล์จริง)

| ขั้น | มีแล้วที่ | ขาด |
| --- | --- | --- |
| 1 รับงาน S/M/L | `int.md` "ขนาดงาน", `agents.md` "Effort" | ไม่มีจุดบังคับให้ประเมินก่อนเริ่ม |
| 2 เช็ก repo | `/int:init`, `/int:doctor` | doctor มี `disable-model-invocation: true` skill อื่นเรียกไม่ได้ (Q4) |
| 3 intent | `int.md` เครื่องมือตามเฟส, `source/10:81` | PRD เฉพาะงานกำกวมหรือใหญ่ (Q3), **ไม่มีขั้น clarify ที่จำกัดจำนวนคำถาม** |
| 4 plan | `int.md` "Plan", doctor ข้อ 7, 9 | **ไม่มี template ไฟล์จริง, ไม่บังคับ constitution check, ไม่บังคับโยง R# กับ story, ไม่บังคับบอกวิธีทดสอบแยกของ story** (หัวข้อ Data model บังคับเฉพาะงานที่แก้ตาราง) |
| 4.5 analyze | — | **ไม่มีการตรวจความสอดคล้อง prd/plan/story ก่อน Gate 1** |
| 5 Gate 1 | `int.md` "Gate", "รูปแบบการถาม" | ไม่ได้กำหนดว่าใครแก้ `draft` → `approved` (Q5) |
| 6 ลงมือ + ตรวจ | `AGENTS.md` Check/Test/Build, lefthook pre-push | — |
| 6.5 converge | — | **ไม่มีการเทียบ diff กับ story หลัง build** |
| 7 verifier + Gate 2 | `agents.md` | **verifier ไม่มี brief ตายตัว, ไม่มีที่บันทึกว่าผ่าน Gate 2** (plan ของ int-dev ใช้ `- [ ] **G2-M1**` อยู่แล้ว) (Q2) |
| 8 PR คน merge | `int.md` Gate/ห้าม, deny | `finishing-a-development-branch` เสนอ "merge locally" |
| 9 deploy คนทำ | `source/10` "Deploy: คนกดเอง" | — |
| 10 automation | `source/10:147` | นอกขอบเขต flow บอกทางเท่านั้น |

## แบบของ command

**ชื่อ:** `/int:flow` เป็น skill `plugins/int/skills/flow/SKILL.md` เหมือน init/doctor (CLAUDE.md ของ repo ห้ามเพิ่ม commands)

**อาร์กิวเมนต์:** ตัวเดียว ไม่บังคับ
- ไม่มี: หา plan ที่ยังไม่ `done` ใน `.claude/plans/` (ไม่รวม `completed/`) หนึ่งไฟล์ใช้ไฟล์นั้น หลายไฟล์ให้เลือก A/B/C ไม่มีเลยถามว่างานคืออะไร
- path หรือ slug ของ plan: ใช้ plan นั้น
- ข้อความอื่น: งานใหม่ เริ่มขั้น 1

**ขั้นตามขนาด** (✔ ทำ, — ข้าม)

| ขั้น | S | M | L |
| --- | --- | --- | --- |
| clarify ≤ 5 ข้อ | — | ✔ เมื่อมีจุดกำกวม (0 ข้อได้) | ✔ |
| plan จาก template + constitution check | — (ไม่มี plan) | ✔ | ✔ แบ่ง milestone |
| analyze (อ่านอย่างเดียว) | — | ✔ ครั้งเดียวก่อน Gate 1 | ✔ ครั้งเดียวก่อน Gate 1 |
| converge (รวมใน verifier) | — | ✔ ตอนจบ | ✔ ทุก milestone |
| verifier + `/code-review` | — (Verify ด้วยคำสั่งตรวจ) | ✔ ตอนจบ | ✔ ทุก milestone |

**รู้ขั้นจากไฟล์ (ตรวจบนลงล่าง ข้อแรกที่ตรงคือขั้นปัจจุบัน):**

| สถานะที่อ่านได้ | ขั้น | flow ทำ | หยุด? |
| --- | --- | --- | --- |
| ไม่มี plan (งานใหม่) | 1–2 | ประเมินขนาด + เหตุผลหนึ่งบรรทัด, effort ตาม `agents.md`, เช็ก repo (Q4), แตก branch จาก main | S: ไปขั้น 6 |
| M/L ยังไม่มี plan | 3 clarify | อ่าน intent/prd + `int.md` แล้วถามไม่เกิน 5 ข้อ เรียงผลกระทบมากก่อน แต่ละข้อ A/B/C + ที่แนะนำ ตาม "รูปแบบการถาม" ใช้ `superpowers:brainstorming` เมื่อต้องมี PRD (Q3) | **หยุด** เมื่อมีคำถาม |
| คำตอบ clarify ครบ | 4 plan | `superpowers:writing-plans` บันทึกที่ `.claude/plans/` ตาม `TEMPLATE.md` เขียนคำตอบลงหัวข้อที่เกี่ยวและบันทึกใต้ `## Clarify` | — |
| `draft` ยังไม่ผ่าน analyze | 4.5 analyze | agent Plan (อ่านอย่างเดียว) ด้วย brief ตายตัว ได้ตาราง findings ระดับ CRITICAL/HIGH/MEDIUM/LOW session หลักแก้ plan แล้ว analyze ซ้ำจนไม่มี CRITICAL/HIGH | — |
| `draft` analyze สะอาด | 5 Gate 1 | แสดง plan, findings MEDIUM/LOW ที่เหลือ และคำถาม Gate 1 (Q9) | **หยุด** |
| `approved` มี story `- [ ]` | 6 build | story แรกที่ยังไม่ติ๊ก: `superpowers:test-driven-development` (+ `systematic-debugging`), Check/Test/Build จาก `AGENTS.md`, commit, ติ๊ก test fail ให้แก้โค้ด ไม่แก้ test | L: จบ milestone ไปขั้น 7 |
| story ของ milestone ครบ `G2-M<n>` ยังไม่ติ๊ก | 6.5–7 | `/code-review` (+ `/security-review`, `db-reviewer`, `a11y-reviewer` ตาม diff) แก้ Important, `verification-before-completion`, verifier ใน context ใหม่ (รวม converge) ถ้า verifier เสนอ story ที่ขาด session หลักต่อท้าย plan ใต้ `## Converge <n>` แล้วกลับขั้น 6 (Q8) ไม่ขาดแล้วแสดง findings + ผลรันจริง | **หยุด** Gate 2 |
| เจ้าของผ่าน Gate 2 | 8 | ติ๊ก `G2-M<n>`, `git push -u` branch งาน, `gh pr create` ใส่ผลตรวจจริงใน body | **หยุด** เจ้าของ merge |
| PR merged (`gh pr view --json state`) | 9–10 | `สถานะ: done`, บอกว่า deploy เป็นหน้าที่เจ้าของ งานต่อไปเปิดเป็น task ใหม่ | จบ |

**กับ superpowers และ /code-review:** flow เลือกและสั่ง skill ตาม "เครื่องมือตามเฟส" ใน `int.md` ไม่ทำงานแทน skill และไม่เรียก skill ที่ `int.md` ห้าม

## ตัดสินใจเอง (technical, decided)

- skill ไม่ใช่ command ไม่มี hook, `disable-model-invocation: true` เหมือน init/doctor
- ขั้น 8 ใช้ `git push -u` + `gh pr create` ตรงๆ ไม่ใช้ `finishing-a-development-branch` (มีตัวเลือก merge locally และลบ worktree) ขั้น 6 ไม่ใช้ `executing-plans` (ลบ workspace และมี review ซ้ำกับขั้น 7)
- คำสั่งตรวจรวม = Check, Test, Build ใน `AGENTS.md` ชุดเดียวกับ lefthook pre-push ไม่เพิ่มคำสั่งใน stack.json
- **analyze** ใช้ agent Plan ในตัว (ไม่มี Edit/Write จึงอ่านอย่างเดียวโดยเครื่องมือ) brief ตายตัวใน `agents.md`: "อ่าน prd (ถ้ามี), plan และ `int.md` ตรวจ: ทุก R# มี story, ทุก story โยง R# และมีวิธีทดสอบแยก, constitution check ครบและ ❌ มีเหตุผล, หัวข้อ data model มีอยู่, ไม่มีงานนอก Intent ผลเป็นตาราง ID/ระดับ/ตำแหน่ง/สรุป/วิธีแก้ ไม่เกิน 10 ข้อ ห้ามแก้ไฟล์" ระดับ: CRITICAL = ขัดกฎ `int.md` หรือ R# ไม่มี story, HIGH = story ไม่มีวิธีทดสอบหรือขัดกับ prd/Intent, MEDIUM/LOW แสดงที่ Gate 1 ไม่บล็อก
- **converge** ไม่มี agent ใหม่ เป็นส่วนหนึ่งของ brief verifier ใน `agents.md`: "...และเทียบ `git diff main...HEAD` กับ story และ R# ใน plan เสนอ story ที่ขาดในรูป `- [ ] **C<n> <ชื่อ>** (R#) ทดสอบแยก: ...`" verifier อ่านอย่างเดียว session หลักเป็นคนต่อท้าย plan ห้ามแก้หรือลบบรรทัดเดิม
- **constitution** = `int.md` ไม่สร้างไฟล์ใหม่ ส่วนที่นับเป็นกฎตาม Q7 plan ใส่เฉพาะกฎที่เกี่ยวกับงาน หนึ่งบรรทัดต่อกฎ ✅/❌ + เหตุผล ❌ ต้องแก้หรือมีเหตุผลใน plan
- **plan template**: แหล่งจริงที่ `source/12-plan-template.md` คัดไป `plugins/int/templates/base/.claude/plans/TEMPLATE.md` (ไม่ลงท้าย `.plan.md` เพื่อไม่ให้ doctor ข้อ 7, 9 สแกน) init คัดให้เองเพราะ `cp -R templates/base/.` เพิ่มบรรทัด diff ใน Verify ของ CLAUDE.md และเพิ่มในรายการไฟล์บังคับ doctor ข้อ 1 หัวข้อ: บรรทัดหัว, เหตุผลขนาด, Intent (หรือลิงก์ prd), Clarify, Constitution check, ผลกระทบต่อ data model ("ไม่มี" ถ้าไม่มี), Requirements (R1…), Milestone + story `- [ ] **S1 <ชื่อ>** (R1, R2) ทดสอบแยก: <คำสั่งหรือ test> Done: <...>`, `G2-M<n>`, Risks, ตัดสินใจเอง, คำตอบ Gate 1
- งาน S ไม่มี plan จึงไม่มี constitution check, analyze, converge (ตามที่หม่อนสั่ง)
- ใน Orca: คำถาม clarify/Gate ส่งผ่าน `orca orchestration ask` verifier เป็น worker แยกตาม `agents.md` เดิม
- doctor ข้อ 9 รับ `- [x] **G2-M1**` และ `**C1**` อยู่แล้ว (regex `[A-Za-z0-9-]+`) ไม่ต้องแก้
- เวอร์ชัน 0.9.0 (minor: skill ใหม่ + template ใหม่)

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `plugins/int/skills/flow/SKILL.md` (ใหม่) | skill ตามแบบข้างบน ไม่เกิน ~150 บรรทัด อ้างกฎด้วยชื่อหัวข้อใน `int.md`/`agents.md` ไม่คัดลอกเนื้อ |
| R2 | `source/10` + `int.md` "Plan" | plan ใช้ `TEMPLATE.md`, หัวข้อบังคับ (constitution check, ผลกระทบต่อ data model, R# โยง story, ทดสอบแยก), บรรทัด `G2-M<n>` (Q2), intent ตาม Q3, ส่วนกฎที่นับเป็น constitution (Q7) |
| R3 | `source/10` + `agents.md` | แถว "Analyze ก่อน Gate 1" (M/L, agent Plan, brief ตายตัว, CRITICAL/HIGH บล็อก Gate 1), brief verifier ตายตัวรวม converge, ตารางตามขนาดเพิ่ม analyze |
| R4 | `source/10` + `int.md` "รูปแบบการถาม" | clarify ไม่เกิน 5 ข้อก่อนเขียน plan (M/L), แบ่งหน้าที่กับคำถาม Gate 1 ตาม Q9, story จาก converge ตาม Q8 |
| R5 | `source/12-plan-template.md` → `templates/base/.claude/plans/TEMPLATE.md`, CLAUDE.md Verify, doctor ข้อ 1 | template จริง + diff check + ไฟล์บังคับ |
| R6 | `templates/base/AGENTS.md` Workflow, `README.md` | หนึ่งบรรทัด: "เดินตามขั้นด้วย `/int:flow`" |
| R7 | `plugin.json`, `CHANGELOG.md` | 0.9.0 + entry |
| R8 | ตาม Q4 | ถ้า Q4=B: ลบ `disable-model-invocation` ของ doctor |

## Milestone M1: มาตรฐานและ template

- [ ] **S1 source/** (M) (R2, R3, R4, R5) ทดสอบแยก: `grep -n "G2-M\|Analyze ก่อน Gate 1\|ไม่เกิน 5" source/10-claude-project-standard.md` เจอทั้งสาม, `source/12-plan-template.md` มีครบทุกหัวข้อในรายการข้างบน Done: ข้อความผ่าน Q2, Q3, Q7, Q8, Q9
- [ ] **S2 templates** (S) (R2, R3, R4, R5, R6) ทดสอบแยก: diff ใน CLAUDE.md ว่างรวมบรรทัดใหม่ของ template, `int.md`/`agents.md` ตรงกับ `source/10` Done: doctor ข้อ 1 มี `.claude/plans/TEMPLATE.md`
- [ ] **G2-M1** Gate 2: `/code-review` ใน context ใหม่บน `git diff main...HEAD` + verifier แก้ Important หม่อนผ่านแล้วไป M2 (ยังไม่ push)

## Milestone M2: skill flow

- [ ] **S3 skill flow** (M) (R1, R8) ทดสอบแยก: `claude plugin validate --strict plugins/int` ผ่าน, เดินมือใน repo ทดลองใน scratch ที่มี plan ครบ 7 สถานะ (ไม่มี, draft ก่อน analyze, draft สะอาด, approved ค้าง, ครบไม่ผ่าน G2, ผ่าน G2, done) flow บอกขั้นถูกทุกกรณี และ plan ที่ R# ไม่มี story ถูก analyze บล็อก Done: ทุกแถวในตาราง "รู้ขั้นจากไฟล์" มีใน skill
- [ ] **S4 housekeeping** (S) (R6, R7) ทดสอบแยก: validate ×2 ผ่าน, diff ทุกบรรทัดใน CLAUDE.md ว่าง Done: CHANGELOG 0.9.0
- [ ] **G2-M2** Gate 2: `/code-review` ใน context ใหม่บน `git diff main...HEAD` + verifier (รวม converge) แก้ Important แล้ว push และเปิด PR หม่อน merge เอง

## Risks

- flow ซ้ำกับกฎใน `int.md` แล้วสองที่เพี้ยนกัน → R1 อ้างชื่อหัวข้อ ไม่คัดลอกเนื้อ
- ขั้นเพิ่ม (clarify, analyze, converge) ทำให้งาน M ช้า → ข้ามตามตารางขนาด, analyze ครั้งเดียว, converge อยู่ใน verifier เดิม ไม่เพิ่ม subagent ใหม่สำหรับ converge
- repo เก่าที่ plan ไม่มีหัวข้อใหม่ → analyze ใช้กับ plan ใหม่เท่านั้น doctor ไม่ตรวจหัวข้อของ plan เก่า
- ตรวจ PR state ต้องมี `gh` login ไม่มีให้ถามเจ้าของ

## Gate 1 questions (สำหรับหม่อน ตอบทีละข้อ)

**Q1. flow เดินแค่ไหนต่อการเรียกหนึ่งครั้ง** แนะนำ A
- A: เดินต่อเนื่องจนถึงจุดหยุดถัดไป (clarify, Gate 1, Gate 2, PR) แล้วหยุด (แนะนำ: เรียกครั้งเดียวได้งานเป็นก้อน แต่หยุดทุกจุดที่ต้องให้หม่อนตัดสิน)
- B: ทำแค่ขั้นปัจจุบันขั้นเดียวแล้วหยุด (คุมละเอียดแต่ต้องเรียกบ่อย)
- C: แค่บอกขั้นปัจจุบันและขั้นต่อไป ไม่ลงมือ

**Q2. บันทึกการผ่าน Gate 2 ไว้ที่ไหน** แนะนำ A
- A: บรรทัด `- [ ] **G2-M<n>**` ท้ายแต่ละ milestone ติ๊กเมื่อผ่าน (แนะนำ: plan ของ int-dev ใช้อยู่แล้ว doctor รับอยู่แล้ว)
- B: ค่าสถานะใหม่ เช่น `review` (doctor ต้องรับค่าใหม่ L หลาย milestone บอกไม่ได้ว่าผ่านถึงไหน)
- C: ช่อง `Gate 2: <ชื่อ> <วันที่>` ในบรรทัดหัว (บันทึกได้ครั้งเดียว ไม่พอสำหรับ L)

**Q3. intent ต้องเป็นไฟล์ใน `.claude/prds/` ทุกงานไหม** แนะนำ A
- A: ไฟล์ PRD เฉพาะงาน L หรือ requirement กำกวม งาน M เขียน `## Intent` ใน plan (แนะนำ: ตรงกับ `int.md` และกฎ 1 change = 1 ไฟล์)
- B: งาน M และ L มีไฟล์ PRD เสมอ (analyze ตรวจได้ครบกว่า แต่ M ช้าขึ้น)
- C: ทุกงานรวม S มี PRD

**Q4. ขั้น 2 เช็ก repo อย่างไร** (doctor เรียกจาก skill อื่นไม่ได้) แนะนำ A
- A: flow เช็กเบาเอง (มี `AGENTS.md` และ `int-dev:` ตรงกับเวอร์ชัน plugin) ไม่ตรงให้บอกให้รัน `/int:init` หรือ `/int:doctor` แล้วหยุด (แนะนำ: เร็ว doctor ยังเป็นของที่คนเรียก)
- B: เอา `disable-model-invocation` ออกจาก doctor ให้ flow เรียกเต็มทุกครั้ง (ครบแต่ช้าและกิน token ทุกงาน)
- C: ไม่เช็ก หม่อนรัน doctor เองเป็นระยะ

**Q5. ใครแก้ `draft` → `approved` หลัง Gate 1** แนะนำ A
- A: หม่อนตอบในแชทหรือผ่าน coordinator แล้ว flow แก้บรรทัดหัว ใส่ `อนุมัติโดย: <ชื่อ> <วันที่>` บันทึกคำตอบใน plan แล้ว commit (แนะนำ: ทำแบบนี้กับ plan ของ int-dev อยู่แล้ว)
- B: หม่อนแก้บรรทัดหัวเอง flow ไม่แตะ
- C: flow แก้ได้เฉพาะเมื่อหม่อนพิมพ์ "อนุมัติ" ตรงตัว

**Q6. งาน S ผ่าน flow อย่างไร** แนะนำ A
- A: ไม่มี plan ไม่มี clarify/analyze/converge ทำแล้วรัน Check/Test/Build แสดงผลจริง หยุดรอ Gate 2 ก่อน push (แนะนำ: ตรงกับ `int.md` และยังมีจุดให้หม่อนเห็นก่อนออกนอกเครื่อง)
- B: S ไม่ผ่าน flow flow บอกว่า "ทำตรงได้เลย" แล้วจบ
- C: S มี plan สั้นหนึ่งไฟล์ เพื่อให้ติดตามได้จากไฟล์

**Q7. กฎข้อไหนใน `int.md` นับเป็น MUST ของ constitution check** แนะนำ A
- A: ทุกบรรทัดในหัวข้อ Gate, ขนาดงาน, Plan, คนเขียนทีละคน, ข้อตรวจตอน review, Corporate Identity และ ห้าม นับเป็น MUST ไม่แก้ `int.md` เพิ่ม (แนะนำ: ไม่ต้องติดป้ายใหม่ทั้งไฟล์ plan ยกเฉพาะข้อที่เกี่ยว)
- B: ติดป้าย `MUST`/`SHOULD` ทุกบรรทัดใน `int.md` (ชัดที่สุด แต่ไฟล์ยาวขึ้นและทุก repo ต้อง init ใหม่)
- C: เฉพาะหัวข้อ ห้าม และ Gate (สั้นที่สุด แต่พลาดเรื่อง data model, CI, review)

**Q8. story ที่ converge ต่อท้าย plan ต้องขออนุมัติไหม** แนะนำ A
- A: story ที่โยงกับ R# เดิมทำต่อได้เลย แสดงรายการที่ Gate 2 ถ้าต้องมี R# ใหม่ให้หยุดและขอ Gate 1 ใหม่ (แนะนำ: ตรงกับกฎ "requirements เปลี่ยนหลัง Gate 1 ขอ Gate 1 ใหม่")
- B: ทุก story ที่ต่อท้ายต้องให้หม่อนตกลงก่อนลงมือ (คุมเข้ม แต่เพิ่มจุดหยุดอีกหนึ่ง)
- C: converge แค่รายงาน ไม่เขียน plan หม่อนตัดสินที่ Gate 2

**Q9. clarify กับคำถาม Gate 1 แบ่งกันอย่างไร** แนะนำ A
- A: clarify (≤ 5 ข้อ) ถามเรื่อง scope, requirement และ data model ก่อนเขียน plan Gate 1 ถามเฉพาะเรื่อง design ที่เกิดขึ้นตอนเขียน plan (ไม่มีก็อนุมัติอย่างเดียว) (แนะนำ: คำถามส่วนใหญ่ตอบก่อนเขียน plan จึงไม่ต้องเขียนใหม่)
- B: ถามทุกอย่างที่ clarify Gate 1 อนุมัติหรือไม่อนุมัติอย่างเดียว (หม่อนตอบรอบเดียว แต่คำถาม design ที่เพิ่งเห็นตอนเขียน plan ไม่มีที่ถาม)
- C: clarify เฉพาะงาน L งาน M ถามทั้งหมดที่ Gate 1 เหมือนเดิม

### คำตอบ Gate 1

(รอหม่อน)
