# int-dev: หนึ่งขั้น SDLC ต่อหนึ่ง slash command (/int:intent … /int:pr)

สถานะ: approved · ขนาด: L · อนุมัติโดย: หม่อน 2026-12-07 · ผู้ขอยืนยัน: หม่อน · Task: Orca task_a1f5f87fd351, task_ee87d96c6359, task_1f1c6097b361

ขนาด L (เดิม M): ยังเป็นโดเมนเดียวคือข้อความมาตรฐาน แต่เปลี่ยนกระบวนการของทุก INT repo และมี skill ใหม่ 8–9 ตัว, plan template ที่ init ต้องวาง และต้องแก้ `int.md`, `agents.md`, `source/10` และ doctor แบ่ง 3 milestone review ทุก milestone effort ของ session: high (งาน plan/process ตาม `agents.md`)

ฐาน: main หลัง PR #5 (0.8.0) merge แล้ว branch นี้ rebase บน main แล้ว

## Intent

หม่อนใช้ 10 ขั้นเดิมกับทุก repo แต่กฎกระจายอยู่ใน `int.md`, `agents.md`, `AGENTS.md` และ `source/10` agent ต้องจำเองว่างานอยู่ขั้นไหน จึงข้ามขั้น ลืมหยุดรอ Gate หรือเลือก skill ผิด (เช่น `finishing-a-development-branch` มีตัวเลือก merge เอง)

ผลที่ต้องการ: **หนึ่งขั้นเป็นหนึ่ง slash command** (`/int:intent`, `/int:clarify`, `/int:plan`, `/int:analyze`, `/int:build`, `/int:converge`, `/int:verify`, `/int:pr`) แต่ละตัวประกอบจาก skill ที่มีอยู่แล้ว ตรวจเงื่อนไขก่อนเริ่มจากไฟล์ใน repo และหยุดที่ Gate ของตัวเอง `/int:flow` เป็นแค่ตัวบอกว่างานอยู่ขั้นไหนและควรเรียก command ไหนต่อ (หรือตัดทิ้ง ตาม Q1) รับ 5 แนวคิดจาก songnoi (`songnoi/.claude/skills/{clarify,analyze,converge,impl-plan}`, `docs/constitution.md`) แบบเบาตามขนาดงาน ใช้ `int.md` เป็น constitution ไม่สร้างไฟล์ constitution ใหม่

ไม่รับจาก songnoi: subagent ที่เขียนโค้ดหรือเขียน artifact แทน session หลัก (requirements-analyst, solution-architect ฯลฯ), การเขียนขนานกัน และ 4 ไฟล์ต่องาน (intent/spec/plan/tasks) เพราะขัดกับ `agents.md` ("งานที่แก้ไฟล์ต่อเนื่องให้ session หลักทำ", "subagent ที่แก้ไฟล์ได้ทำงานทีละตัว") และ `int.md` ("1 change = 1 ไฟล์")

## Clarify

หม่อนตอบผ่าน coordinator (task_ee87d96c6359, 7 Dec 2026):
- รับ 5 แนวคิด (constitution check, analyze, converge, โครง plan ตายตัว + template จริง, clarify ≤ 5 ข้อ) ขนาดแต่ละขั้นเบาตาม S/M/L งาน S ข้าม analyze และ converge
- หนึ่งขั้นหนึ่ง slash command ที่ประกอบจาก skill ที่มีอยู่ ถ้าต้องเป็น skill ที่ตั้ง `disable-model-invocation` (แบบ songnoi) ก็ได้ ให้ระบุในข้อตัดสิน
- เพิ่มจาก github/spec-kit ตามที่หม่อนอนุมัติ (ผ่าน coordinator, 7 Dec 2026, ระหว่าง M2): ป้าย `[NEEDS CLARIFICATION: …]` ใน PRD และ plan แทนการเดา (`/int:clarify` ตั้งคำถามจากป้าย, `/int:analyze` เจอป้ายค้าง = HIGH ยังขอ Gate 1 ไม่ได้) และ Complexity Tracking ใน template รวมกับ Constitution check ไม่เป็นขั้นใหม่ (R11, R12, story S4b)

คำถามที่ยังเปิดอยู่ท้ายไฟล์ (Q1–Q9)

## Constitution check (`int.md`)

| กฎ | ผล |
| --- | --- |
| 5 ขั้น / Gate 1 ก่อนโค้ด | ✅ plan นี้ยังเป็น draft ไม่มีโค้ด |
| Gate 2 / Merge คนทำ | ✅ G2 ทุก milestone, หม่อน merge เอง, `/int:pr` ไม่ merge |
| ขนาดงาน + เหตุผลหนึ่งบรรทัด | ✅ L พร้อมเหตุผลด้านบน |
| Plan header `สถานะ:` | ✅ |
| รูปแบบการถาม A/B/C + ที่แนะนำ | ✅ Q1–Q9 |
| คนเขียนทีละคน / skill ที่ห้าม | ✅ analyze, converge, verifier อ่านอย่างเดียว ไม่เขียนขนาน ไม่มี command ไหนเรียก `using-git-worktrees`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review` |
| ห้าม push main / force push / `--no-verify` | ✅ `/int:pr` push เฉพาะ branch งานหลัง Gate 2 |
| ห้ามเรียก subagent นอก `agents.md` | ✅ แถว analyze และ converge เพิ่มใน `agents.md` (R3) ก่อน command ใช้ |

## ผลกระทบต่อ data model

ไม่มี (repo นี้มีแต่ Markdown/JSON)

## กระบวนการนี้เขียนไว้ที่ไหนแล้ว (ตรวจจากไฟล์จริง)

| ขั้น | มีแล้วที่ | ขาด |
| --- | --- | --- |
| 1 รับงาน S/M/L | `int.md` "ขนาดงาน", `agents.md` "Effort" | ไม่มีจุดบังคับให้ประเมินก่อนเริ่ม |
| 2 เช็ก repo | `/int:init`, `/int:doctor` | doctor มี `disable-model-invocation: true` skill อื่นเรียกไม่ได้ (Q4) |
| 3 intent | `int.md` เครื่องมือตามเฟส, `source/10:81` | PRD เฉพาะงานกำกวมหรือใหญ่ (Q3), **ไม่มี clarify ที่จำกัดจำนวนคำถาม** |
| 4 plan | `int.md` "Plan", doctor ข้อ 7, 9 | **ไม่มี template จริง, ไม่บังคับ constitution check, R# โยง story, วิธีทดสอบแยกของ story** (Data model บังคับเฉพาะงานที่แก้ตาราง) |
| 4.5 analyze | — | **ไม่มีการตรวจความสอดคล้อง prd/plan/story ก่อน Gate 1** |
| 5 Gate 1 | `int.md` "Gate", "รูปแบบการถาม" | ไม่ได้กำหนดว่าใครแก้ `draft` → `approved` (Q5) |
| 6 ลงมือ + ตรวจ | `AGENTS.md` Check/Test/Build, lefthook pre-push | — |
| 6.5 converge | — | **ไม่มีการเทียบ diff กับ story หลัง build** |
| 7 verifier + Gate 2 | `agents.md` | **verifier ไม่มี brief ตายตัว, ไม่มีที่บันทึกว่าผ่าน Gate 2** (plan ของ int-dev ใช้ `- [ ] **G2-M1**` อยู่แล้ว) (Q2) |
| 8 PR คน merge | `int.md` Gate/ห้าม, deny | `finishing-a-development-branch` เสนอ "merge locally" |
| 9 deploy คนทำ | `source/10` "Deploy: คนกดเอง" | — |
| 10 automation | `source/10:147` | นอกขอบเขต บอกทางเท่านั้น |

## แบบของ command

ทุกตัวเป็น skill ที่ `plugins/int/skills/<ชื่อ>/SKILL.md` ตั้ง `disable-model-invocation: true` (เรียกได้ด้วย `/int:<ชื่อ>` เท่านั้น model เรียกเองไม่ได้) อาร์กิวเมนต์ตัวเดียวไม่บังคับ: path หรือ slug ของ plan ไม่ใส่ใช้ plan ที่ยังไม่ `done` (หลายไฟล์ให้เลือก A/B/C) ยกเว้น `/int:intent` ที่รับข้อความงานใหม่ ทุกตัวตรวจ **เงื่อนไขก่อนเริ่ม** ถ้าไม่ผ่านให้บอกว่าควรเรียก command ไหนแทนแล้วหยุด ไม่ลงมือ

| command | ขั้น | เงื่อนไขก่อนเริ่ม (อ่านจากไฟล์) | skill / agent ที่ใช้ | ผลลัพธ์ | จบด้วย |
| --- | --- | --- | --- | --- | --- |
| `/int:intent <งาน>` | 1–3 | ยังไม่มี plan ของงานนี้ | เช็ก repo เบา (Q4), `superpowers:brainstorming` เมื่อต้องมี PRD (Q3) | ขนาด S/M/L + เหตุผล, effort ตาม `agents.md`, branch จาก main, `.claude/prds/<name>.prd.md` หรือร่าง plan ที่มีแค่บรรทัดหัว + `## Intent` | S → `/int:build`, M/L → `/int:clarify` |
| `/int:clarify` | 3 | M/L, plan ยังไม่มี Requirements | ไม่มี skill ใช้ "รูปแบบการถาม" ใน `int.md` (Orca: `orca orchestration ask`) | ถาม ≤ 5 ข้อ ผลกระทบมากก่อน A/B/C + ที่แนะนำ บันทึกใต้ `## Clarify` | **หยุด** รอคำตอบ → `/int:plan` |
| `/int:plan` | 4 | M/L, clarify ตอบครบหรือไม่มีคำถาม | `superpowers:writing-plans`, `.claude/plans/TEMPLATE.md`, agent Explore (L), agent Plan + ADR เมื่อมีการตัดสินใจเชิงโครงสร้าง, `a11y-reviewer` เมื่อมีหน้าจอใหม่ | plan ครบตาม template รวม constitution check | → `/int:analyze` |
| `/int:analyze` | 4.5 + Gate 1 | M/L, `สถานะ: draft` | agent Plan (อ่านอย่างเดียว) brief ตายตัวใน `agents.md` | ตาราง findings CRITICAL/HIGH/MEDIUM/LOW session หลักแก้ plan แล้วรันซ้ำจนไม่มี CRITICAL/HIGH | **หยุด** Gate 1: แสดง plan, findings ที่เหลือ, คำถาม Gate 1 (Q9) |
| `/int:build` | 6 | S หรือ `approved` มี story `- [ ]` | `superpowers:test-driven-development`, `superpowers:systematic-debugging`, general-purpose แก้ build เมื่อ build พัง | ทีละ story: test fail ก่อน → โค้ด → Check/Test/Build ใน `AGENTS.md` → commit → ติ๊ก test fail แก้โค้ด ไม่แก้ test | จบ milestone (หรือ S เสร็จ) → `/int:converge` (S → `/int:verify`) |
| `/int:converge` | 6.5 | M/L, story ของ milestone ติ๊กครบ | agent Plan (อ่านอย่างเดียว) brief converge ใน `agents.md` | เทียบ `git diff main...HEAD` กับ story/R# ขาด → session หลักต่อท้าย `## Converge <n>` เป็น `- [ ] **C<n> …** (R#) ทดสอบแยก: …` (Q8) ห้ามแก้บรรทัดเดิม | ขาด → `/int:build`, ครบ → `/int:verify` |
| `/int:verify` | 7 + Gate 2 | build เสร็จ (และ converge ครบสำหรับ M/L), `G2-M<n>` ยังไม่ติ๊ก | `/code-review`, `/security-review` / `db-reviewer` / `a11y-reviewer` ตาม diff, `superpowers:verification-before-completion`, verifier = general-purpose context ใหม่ (Orca: worker แยก) | แก้ Important แล้วแสดง findings + ผลรันจริง (S: แค่ Check/Test/Build ไม่มี reviewer) | **หยุด** Gate 2 |
| `/int:pr` | 8–10 | เจ้าของผ่าน Gate 2 (บอกในแชทหรือ `G2-M<n>` ติ๊กแล้ว) | `git push -u`, `gh pr create`, `gh pr view --json state` | ติ๊ก `G2-M<n>`, push branch งาน, PR พร้อมผลตรวจจริงใน body ถ้า PR merged แล้ว: `สถานะ: done` บอกว่า deploy เป็นหน้าที่เจ้าของ งานต่อไปเปิด task ใหม่ | **หยุด** เจ้าของ merge เอง (L: milestone ถัดไป → `/int:build`) |
| `/int:flow` (Q1) | — | — | อ่านอย่างเดียว | บอกขั้นปัจจุบันจากตาราง "รู้ขั้นจากไฟล์" และ command ที่ควรเรียกต่อ | ไม่ลงมือ |

**ขั้นตามขนาด** (✔ ทำ, — ข้าม)

| command | S | M | L |
| --- | --- | --- | --- |
| `/int:intent` | ✔ (ไม่มี PRD, ไม่มี plan) | ✔ | ✔ |
| `/int:clarify` | — | ✔ เมื่อมีจุดกำกวม (0 ข้อได้) | ✔ |
| `/int:plan` | — | ✔ | ✔ แบ่ง milestone |
| `/int:analyze` | — | ✔ ครั้งเดียวก่อน Gate 1 | ✔ ครั้งเดียวก่อน Gate 1 |
| `/int:build` | ✔ | ✔ | ✔ |
| `/int:converge` | — | ✔ ตอนจบ | ✔ ทุก milestone |
| `/int:verify` | ✔ เฉพาะ Check/Test/Build | ✔ ตอนจบ | ✔ ทุก milestone |
| `/int:pr` | ✔ | ✔ | ✔ |

**รู้ขั้นจากไฟล์** (ใช้ร่วมกันใน `/int:flow` และเงื่อนไขก่อนเริ่มของแต่ละ command ตรวจบนลงล่าง ข้อแรกที่ตรงคือขั้นปัจจุบัน): ไม่มี plan → intent · มีแค่ Intent → clarify · มี Clarify ไม่มี Requirements → plan · `draft` → analyze · `approved` + story ค้าง → build · story ครบ ยังไม่มีผล converge → converge · converge ครบ `G2-M<n>` ไม่ติ๊ก → verify · `G2-M<n>` ติ๊ก PR ยังไม่ merge → pr · merged → done

## ตัดสินใจเอง (technical, decided)

- **slash command = skill ที่ตั้ง `disable-model-invocation: true`** (แบบ songnoi และแบบ init/doctor ที่มีอยู่) ไม่ใช่ไฟล์ใน `commands/` เพราะ CLAUDE.md ของ repo ห้ามเพิ่ม commands และ hook ผลคือ model เรียกต่อกันเองไม่ได้ เจ้าของเรียกทีละขั้น (ตรงกับที่ต้องการให้คนคุม Gate) แต่ทำให้ `/int:flow` แบบ orchestrator ที่เรียก command อื่นเองเป็นไปไม่ได้ ถ้าไม่เปิด model invocation (Q1)
- แต่ละ command อ้างกฎด้วยชื่อหัวข้อใน `int.md`/`agents.md` ไม่คัดลอกเนื้อ ตาราง "เครื่องมือตามเฟส" ใน `int.md` ชี้ไปที่ command แทนชื่อ skill ตรงๆ (R2)
- `/int:pr` ใช้ `git push -u` + `gh pr create` ตรงๆ ไม่ใช้ `finishing-a-development-branch` (มีตัวเลือก merge locally และลบ worktree) `/int:build` ไม่ใช้ `executing-plans` (ลบ workspace และมี review ซ้ำกับ `/int:verify`)
- คำสั่งตรวจรวม = Check, Test, Build ใน `AGENTS.md` ชุดเดียวกับ lefthook pre-push ไม่เพิ่มคำสั่งใน stack.json
- **analyze**: agent Plan ในตัว (ไม่มี Edit/Write จึงอ่านอย่างเดียวโดยเครื่องมือ) brief: "อ่าน prd (ถ้ามี), plan และ `int.md` ตรวจ: ทุก R# มี story, ทุก story โยง R# และมีวิธีทดสอบแยก, constitution check ครบและ ❌ มีเหตุผล, มีหัวข้อผลกระทบต่อ data model, ไม่มีงานนอก Intent ผลเป็นตาราง ID/ระดับ/ตำแหน่ง/สรุป/วิธีแก้ ไม่เกิน 10 ข้อ ห้ามแก้ไฟล์" CRITICAL = ขัดกฎ `int.md` หรือ R# ไม่มี story, HIGH = story ไม่มีวิธีทดสอบหรือขัดกับ prd/Intent, MEDIUM/LOW แสดงที่ Gate 1 ไม่บล็อก
- **converge**: agent Plan อ่านอย่างเดียว brief: "เทียบ `git diff main...HEAD` กับ story และ R# ใน plan เสนอ story ที่ขาด ไม่เกิน 10 ข้อ ห้ามแก้ไฟล์" session หลักเป็นคนต่อท้าย plan เท่านั้น verifier ใน `/int:verify` ยังตรวจเทียบ prd/plan ตามเดิม converge แยกออกมาเพื่อให้รู้ว่าขาดงานก่อนเรียก reviewer
- **verifier** brief ตายตัวใน `agents.md`: "อ่าน plan ส่วนของ milestone นี้ + `git diff main...HEAD` รัน Check, Test, Build ยกผลจริง ตรวจ Requirements ทีละข้อพร้อม file:line ห้ามแก้ไฟล์ ผลไม่เกิน 10 ข้อ"
- **constitution** = `int.md` ไม่สร้างไฟล์ใหม่ ส่วนที่นับตาม Q7 plan ใส่เฉพาะกฎที่เกี่ยว หนึ่งบรรทัดต่อกฎ ✅/❌ + เหตุผล ❌ ต้องแก้หรือมีเหตุผล
- **plan template**: แหล่งจริง `source/12-plan-template.md` คัดไป `plugins/int/templates/base/.claude/plans/TEMPLATE.md` (ไม่ลงท้าย `.plan.md` doctor ข้อ 7, 9 จึงไม่สแกน) init คัดให้เองด้วย `cp -R templates/base/.` เพิ่ม diff ใน Verify ของ CLAUDE.md และไฟล์บังคับ doctor ข้อ 1 หัวข้อ: บรรทัดหัว, เหตุผลขนาด, Intent (หรือลิงก์ prd), Clarify, Constitution check, ผลกระทบต่อ data model ("ไม่มี" ถ้าไม่มี), Requirements (R1…), Milestone + story `- [ ] **S1 <ชื่อ>** (R1, R2) ทดสอบแยก: <คำสั่งหรือ test> Done: <...>`, `G2-M<n>`, Risks, ตัดสินใจเอง, คำตอบ Gate 1
- doctor ข้อ 9 รับ `**G2-M1**` และ `**C1**` อยู่แล้ว (regex `[A-Za-z0-9-]+`) ไม่ต้องแก้ ข้อ 1 เพิ่มแค่ `TEMPLATE.md`
- ใน Orca: คำถาม clarify/Gate ส่งผ่าน `orca orchestration ask` verifier เป็น worker แยกตาม `agents.md`
- เวอร์ชัน 0.9.0 (minor: skill ใหม่ + template ใหม่)
- เพิ่มจาก review M1 (G2-M1, 7 Dec 2026): งาน M มีไฟล์ plan เสมอ (เดิม "ในแชทได้" ขัดกับ `/int:plan` และการอ่านขั้นจากไฟล์), งาน S อ่านขั้นจาก branch (ไม่มี plan: ยังไม่มี commit → build, มี commit → verify), `/int:analyze` เขียนบรรทัด `Analyze: สะอาด <วันที่>` ใต้ `## Gate 1 questions` เพื่อแยก "รอ Gate 1" ออกจาก "ยังไม่ analyze", clarify ที่ไม่มีคำถามเขียน "ไม่มี", `/int:pr` ติ๊ก `G2-M<n>` หลัง PO บอกว่าผ่าน, งาน L ผ่าน Gate 2 ทุก milestone PO เลือก PR ทุก milestone หรือ PR เดียวตอนจบ เป็น `done` เมื่อ PR ที่มี milestone สุดท้าย merge
- เพิ่มจาก review M2 และทดสอบจริง: `/int:intent` ร่าง PRD โดยไม่ถามคน (คำถามไป `/int:clarify`), `/int:clarify` รันซ้ำได้เมื่อมีป้าย NEEDS CLARIFICATION ค้าง, `/int:plan` ไม่ใช้ header และขั้นส่งต่อของ `writing-plans`, ลบบรรทัด `Analyze: สะอาด` เมื่อ plan ถูกแก้หลังสะอาด, งาน S commit เฉพาะ M/L
- เพิ่มจาก review M3: `/int:build` ทำ story `C<n>` ของ milestone ปัจจุบันก่อนข้าม milestone, `/int:pr` ถามและบันทึก `PR ของ L: ทุก milestone | ตอนจบ` และแตก branch ใหม่หลัง PR ของ milestone merge, งาน S = branch ที่ไม่มีไฟล์ plan ใน `git log main..HEAD` (plan เก่าไม่นับ), `/int:flow` จำกัด allowed-tools เป็นคำสั่งอ่าน
- นอก Requirements เดิม: แก้คำอธิบาย layout ใน CLAUDE.md ของ repo และ description ใน marketplace.json ให้ตรงกับ skill ใหม่ (ไม่แตะ version)
- `G2-M1`, `G2-M2` ยังไม่ติ๊ก: review ด้วย context ใหม่ครบทุก milestone แล้ว แต่ coordinator สั่งให้ขอ Gate 2 ครั้งเดียวตอนจบ จะติ๊กเมื่อหม่อนผ่าน Gate 2

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `plugins/int/skills/{intent,clarify,plan,analyze}/SKILL.md` (ใหม่) | 4 command ตามตาราง แต่ละตัว ≤ ~60 บรรทัด มีเงื่อนไขก่อนเริ่ม, skill ที่ใช้, จุดหยุด, command ถัดไป |
| R2 | `source/10` + `int.md` "Plan", "เครื่องมือตามเฟส" | plan ใช้ `TEMPLATE.md`, หัวข้อบังคับ (constitution check, ผลกระทบต่อ data model, R# โยง story, ทดสอบแยก), บรรทัด `G2-M<n>` (Q2), intent ตาม Q3, ส่วนกฎที่นับเป็น constitution (Q7), ตารางเฟสชี้ไปที่ command |
| R3 | `source/10` + `agents.md` | แถว Analyze และ Converge (M/L, agent Plan, brief ตายตัว, CRITICAL/HIGH บล็อก Gate 1), brief verifier ตายตัว, ตารางตามขนาด |
| R4 | `source/10` + `int.md` "รูปแบบการถาม" | clarify ≤ 5 ข้อก่อนเขียน plan (M/L), แบ่งหน้าที่กับคำถาม Gate 1 (Q9), story จาก converge (Q8), ใครแก้ `approved` (Q5) |
| R5 | `source/12-plan-template.md` → `templates/base/.claude/plans/TEMPLATE.md`, CLAUDE.md Verify, doctor ข้อ 1 | template จริง + diff check + ไฟล์บังคับ |
| R6 | `plugins/int/skills/{build,converge,verify,pr}/SKILL.md` (ใหม่) | 4 command ตามตาราง ≤ ~60 บรรทัดต่อตัว |
| R7 | `plugins/int/skills/flow/SKILL.md` (ตาม Q1) | ตัวบอกขั้นแบบอ่านอย่างเดียว หรือไม่ทำ |
| R8 | `templates/base/AGENTS.md` Workflow, `README.md`, plugin.json `description` | ลำดับ command หนึ่งบรรทัด |
| R9 | `plugin.json`, `CHANGELOG.md` | 0.9.0 + entry |
| R10 | ตาม Q4 | ถ้า Q4=B: ลบ `disable-model-invocation` ของ doctor |
| R11 | `source/10`, `int.md`, `agents.md` (brief analyze), skill intent/clarify/plan/analyze | ป้าย `[NEEDS CLARIFICATION: <คำถาม>]` ใน PRD และ plan เมื่อไม่แน่ใจ แทนการเดา clarify ใช้ป้ายเป็นตัวตั้งคำถามแล้วลบป้ายเมื่อได้คำตอบ analyze เจอป้ายค้าง = HIGH |
| R12 | `source/12-plan-template.md` (+ TEMPLATE.md), `source/10`, `int.md`, `agents.md` (brief analyze) | checklist ก่อนออกแบบในหัวข้อ Constitution check (ไม่เพิ่ม abstraction/layer/dependency ที่ไม่จำเป็น, ไม่เพิ่มตารางเกินจำเป็นตาม `data-design.md`, ทดสอบแบบ integration ก่อน) ข้อที่ไม่ผ่านเขียนเหตุผลในตาราง Complexity Tracking ใต้ Constitution check |

## Milestone M1: มาตรฐานและ template

- [x] **S1 source/** (M) (R2, R3, R4, R5) ทดสอบแยก: `grep -n "G2-M\|/int:analyze\|ไม่เกิน 5" source/10-claude-project-standard.md` เจอทั้งสาม, `source/12-plan-template.md` มีครบทุกหัวข้อในรายการ Done: ข้อความผ่าน Q2, Q3, Q5, Q7, Q8, Q9
- [x] **S2 templates** (S) (R2, R3, R4, R5) ทดสอบแยก: diff ใน CLAUDE.md ว่างรวมบรรทัดใหม่ของ template, `int.md`/`agents.md` ตรงกับ `source/10` Done: doctor ข้อ 1 มี `.claude/plans/TEMPLATE.md`
- [x] **G2-M1** Gate 2: `/code-review` ใน context ใหม่บน `git diff main...HEAD` + verifier แก้ Important หม่อนผ่านแล้วไป M2 (ยังไม่ push)

## Milestone M2: command ก่อน Gate 1

- [x] **S3 intent + clarify** (M) (R1, R10) ทดสอบแยก: validate `--strict` ผ่าน, ใน repo ทดลองใน scratch งาน S ได้ขนาด S และชี้ไป `/int:build`, งาน M ได้ร่าง plan ที่มีแค่หัว + Intent และ clarify ถามไม่เกิน 5 ข้อ Done: เงื่อนไขก่อนเริ่มตรงตาราง
- [x] **S4 plan + analyze** (M) (R1) ทดสอบแยก: plan ที่ได้มีทุกหัวข้อของ `TEMPLATE.md`, plan ทดลองที่ R# ไม่มี story ถูก analyze ให้ CRITICAL และไม่ขอ Gate 1 Done: analyze หยุดที่ Gate 1 เมื่อสะอาด
- [x] **S4b Spec Kit: NEEDS CLARIFICATION + Complexity Tracking** (S) (R11, R12) ทดสอบแยก: `grep -n "NEEDS CLARIFICATION"` เจอใน `source/10`, `int.md`, `agents.md`, skill clarify/plan/analyze และ `grep -n "Complexity Tracking"` เจอใน `source/12-plan-template.md` และ TEMPLATE.md, diff ใน CLAUDE.md ว่าง Done: brief analyze ระบุป้ายค้าง = HIGH
- [x] **G2-M2** Gate 2: `/code-review` + verifier แก้ Important หม่อนผ่านแล้วไป M3 (ยังไม่ push)

## Milestone M3: command หลัง Gate 1 + flow

- [x] **S5 build + converge** (M) (R6) ทดสอบแยก: build ปฏิเสธ plan `draft`, build ทำ story แรกที่ค้างแล้วติ๊กหลัง commit, converge บน diff ที่ขาด R ได้ story `C1` ต่อท้ายและบรรทัดเดิมไม่เปลี่ยน (`git diff` ของ plan มีแต่บรรทัดเพิ่ม) Done: งาน S ข้าม converge
- [x] **S6 verify + pr** (M) (R6) ทดสอบแยก: verify หยุดที่ Gate 2 ไม่ push, pr ปฏิเสธเมื่อยังไม่ผ่าน Gate 2, pr ไม่มีคำสั่ง merge (`grep -n merge` เจอเฉพาะข้อความห้าม) Done: PR body มีผลตรวจจริง
- [x] **S7 flow + housekeeping** (S) (R7, R8, R9) ทดสอบแยก: flow บอกขั้นถูกทั้ง 9 สถานะใน "รู้ขั้นจากไฟล์" บน plan ทดลอง, validate ×2 ผ่าน, diff ทุกบรรทัดใน CLAUDE.md ว่าง Done: CHANGELOG 0.9.0
- [x] **G2-M3** Gate 2: `/code-review` + verifier (และ converge ของ plan นี้) แก้ Important แล้ว push และเปิด PR หม่อน merge เอง

## Risks

- command หลายตัวซ้ำกฎกับ `int.md` แล้วเพี้ยนกัน → อ้างชื่อหัวข้อ ไม่คัดลอกเนื้อ ตาราง "รู้ขั้นจากไฟล์" อยู่ใน `int.md` ที่เดียว command อ้างถึง
- 8–9 command ทำให้งาน M ช้าและจำยาก → ตารางขนาดข้ามขั้น, analyze ครั้งเดียว, ทุก command จบด้วยชื่อ command ถัดไป (และ `/int:flow` ถ้า Q1=A)
- repo เก่าที่ plan ไม่มีหัวข้อใหม่ → analyze ใช้กับ plan ใหม่เท่านั้น doctor ไม่ตรวจหัวข้อของ plan เก่า
- ตรวจ PR state ต้องมี `gh` login ไม่มีให้ถามเจ้าของ

## Gate 1 questions (สำหรับหม่อน ตอบทีละข้อ)

**Q1. `/int:flow` ยังต้องมีไหม** แนะนำ A
- A: เหลือเป็นตัวบอกขั้นแบบอ่านอย่างเดียว บอกขั้นปัจจุบันและ command ที่ควรเรียกต่อ (แนะนำ: กลับมาทำงานต่อข้าม session ได้โดยไม่ต้องจำ ไฟล์สั้น ไม่ลงมือเอง)
- B: ตัดทิ้ง แต่ละ command บอก command ถัดไปเองตอนจบ (ไฟล์น้อยลงหนึ่งตัว แต่เปิด session ใหม่แล้วต้องเดาว่าอยู่ขั้นไหน)
- C: เป็น orchestrator ที่เรียก command อื่นต่อจนถึง Gate (ต้องเอา `disable-model-invocation` ออกจากทุก command ทำให้ model เรียกขั้นเองได้)

**Q2. บันทึกการผ่าน Gate 2 ไว้ที่ไหน** แนะนำ A
- A: บรรทัด `- [ ] **G2-M<n>**` ท้ายแต่ละ milestone ติ๊กเมื่อผ่าน (แนะนำ: plan ของ int-dev ใช้อยู่แล้ว doctor รับอยู่แล้ว)
- B: ค่าสถานะใหม่ เช่น `review` (doctor ต้องรับค่าใหม่ L หลาย milestone บอกไม่ได้ว่าผ่านถึงไหน)
- C: ช่อง `Gate 2: <ชื่อ> <วันที่>` ในบรรทัดหัว (บันทึกได้ครั้งเดียว ไม่พอสำหรับ L)

**Q3. intent ต้องเป็นไฟล์ใน `.claude/prds/` ทุกงานไหม** แนะนำ A
- A: ไฟล์ PRD เฉพาะงาน L หรือ requirement กำกวม งาน M เขียน `## Intent` ใน plan (แนะนำ: ตรงกับ `int.md` และกฎ 1 change = 1 ไฟล์)
- B: งาน M และ L มีไฟล์ PRD เสมอ (analyze ตรวจได้ครบกว่า แต่ M ช้าขึ้น)
- C: ทุกงานรวม S มี PRD

**Q4. `/int:intent` เช็ก repo อย่างไร** (doctor เรียกจาก skill อื่นไม่ได้) แนะนำ A
- A: เช็กเบาเอง (มี `AGENTS.md` และ `int-dev:` ตรงกับเวอร์ชัน plugin) ไม่ตรงให้บอกให้รัน `/int:init` หรือ `/int:doctor` แล้วหยุด (แนะนำ: เร็ว doctor ยังเป็นของที่คนเรียก)
- B: เอา `disable-model-invocation` ออกจาก doctor ให้เรียกเต็มทุกงาน (ครบแต่ช้าและกิน token ทุกงาน)
- C: ไม่เช็ก หม่อนรัน doctor เองเป็นระยะ

**Q5. ใครแก้ `draft` → `approved` หลัง Gate 1** แนะนำ A
- A: หม่อนตอบในแชทหรือผ่าน coordinator แล้ว `/int:analyze` แก้บรรทัดหัว ใส่ `อนุมัติโดย: <ชื่อ> <วันที่>` บันทึกคำตอบใน plan แล้ว commit (แนะนำ: ทำแบบนี้กับ plan ของ int-dev อยู่แล้ว)
- B: หม่อนแก้บรรทัดหัวเอง command ไม่แตะ
- C: แก้ได้เฉพาะเมื่อหม่อนพิมพ์ "อนุมัติ" ตรงตัว

**Q6. งาน S เดินอย่างไร** แนะนำ A
- A: `/int:intent` → `/int:build` → `/int:verify` (แค่ Check/Test/Build) → หยุดรอ Gate 2 → `/int:pr` ไม่มี plan, clarify, analyze, converge (แนะนำ: ตรงกับ `int.md` และยังมีจุดให้หม่อนเห็นก่อนออกนอกเครื่อง)
- B: S ไม่ใช้ command ทำตรงได้เลย
- C: S มี plan สั้นหนึ่งไฟล์ เพื่อให้ติดตามได้จากไฟล์

**Q7. กฎข้อไหนใน `int.md` นับเป็น MUST ของ constitution check** แนะนำ A
- A: ทุกบรรทัดในหัวข้อ Gate, ขนาดงาน, Plan, คนเขียนทีละคน, ข้อตรวจตอน review, Corporate Identity และ ห้าม ไม่แก้ `int.md` เพิ่ม (แนะนำ: ไม่ต้องติดป้ายทั้งไฟล์ plan ยกเฉพาะข้อที่เกี่ยว)
- B: ติดป้าย `MUST`/`SHOULD` ทุกบรรทัดใน `int.md` (ชัดที่สุด แต่ไฟล์ยาวขึ้นและทุก repo ต้อง init ใหม่)
- C: เฉพาะหัวข้อ ห้าม และ Gate (สั้นที่สุด แต่พลาดเรื่อง data model, CI, review)

**Q8. story ที่ `/int:converge` ต่อท้าย plan ต้องขออนุมัติไหม** แนะนำ A
- A: story ที่โยงกับ R# เดิมทำต่อได้เลย แสดงรายการที่ Gate 2 ถ้าต้องมี R# ใหม่ให้หยุดและขอ Gate 1 ใหม่ (แนะนำ: ตรงกับกฎ "requirements เปลี่ยนหลัง Gate 1 ขอ Gate 1 ใหม่")
- B: ทุก story ที่ต่อท้ายต้องให้หม่อนตกลงก่อนลงมือ (คุมเข้ม แต่เพิ่มจุดหยุด)
- C: converge แค่รายงาน ไม่เขียน plan หม่อนตัดสินที่ Gate 2

**Q9. `/int:clarify` กับคำถาม Gate 1 แบ่งกันอย่างไร** แนะนำ A
- A: clarify (≤ 5 ข้อ) ถาม scope, requirement, data model ก่อนเขียน plan Gate 1 ถามเฉพาะ design ที่เกิดตอนเขียน plan (ไม่มีก็อนุมัติอย่างเดียว) (แนะนำ: คำถามส่วนใหญ่ตอบก่อนเขียน plan จึงไม่ต้องเขียนใหม่)
- B: ถามทุกอย่างที่ clarify Gate 1 อนุมัติหรือไม่อย่างเดียว (หม่อนตอบรอบเดียว แต่คำถาม design ที่เพิ่งเห็นไม่มีที่ถาม)
- C: clarify เฉพาะงาน L งาน M ถามทั้งหมดที่ Gate 1 เหมือนเดิม

### คำตอบ Gate 1 (หม่อน ผ่าน coordinator, 7 Dec 2026, task_1f1c6097b361)

Q1–Q9 = A ทุกข้อ (ตามที่แนะนำ)

### คำตอบ Gate 2 (หม่อน ผ่าน coordinator, 2026-12-07, task_402bdeb7db26)

ผ่าน Gate 2 ทั้ง G2-M1, G2-M2, G2-M3 เปิด PR เดียวเข้า main หม่อน merge เอง
