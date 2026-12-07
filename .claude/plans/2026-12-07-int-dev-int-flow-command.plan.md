# int-dev: /int:flow พาไปตามขั้น SDLC ของ INT

สถานะ: draft · ขนาด: M · อนุมัติโดย: <PO> <วันที่> · ผู้ขอยืนยัน: หม่อน · Task: Orca task_a1f5f87fd351

ขนาด M: โดเมนเดียว (skill ใหม่ 1 ตัว + แก้ข้อความมาตรฐานเล็กน้อย) ไม่มีโค้ดแอป ไม่มีข้อมูล review ครั้งเดียวตอนจบ effort ของ session: medium

ฐานของ plan: อ่านจาก `feat/react-hook-form-rule` (0.8.0, ยังไม่ merge) ให้เริ่มลงมือหลัง PR นั้น merge แล้ว rebase branch นี้บน main

## Intent

หม่อนใช้ 10 ขั้นเดิมกับทุก repo แต่ตอนนี้กฎกระจายอยู่ใน `int.md`, `agents.md`, `AGENTS.md` และ `source/10` agent ต้องอ่านเองแล้วจำเองว่างานอยู่ขั้นไหน ทำให้ข้ามขั้น ลืมหยุดรอ Gate หรือเลือก skill ผิด (เช่น `finishing-a-development-branch` มีตัวเลือก merge เอง)

ผลที่ต้องการ: `/int:flow` อ่านสถานะจากไฟล์ใน repo บอกว่างานอยู่ขั้นไหน ทำขั้นนั้นด้วยเครื่องมือที่มาตรฐานกำหนดแล้ว **หยุดที่ Gate 1, Gate 2 และหลังเปิด PR** ไม่สร้างกฎใหม่ ใช้กฎเดิมใน `int.md`/`agents.md` เป็นแหล่งเดียว skill อ้างถึง ไม่คัดลอก

## กระบวนการนี้เขียนไว้ที่ไหนแล้ว (ตรวจจากไฟล์จริง)

| ขั้น | มีแล้วที่ | ขาด |
| --- | --- | --- |
| 1 รับงาน ประเมิน S/M/L | `int.md` "ขนาดงาน", `agents.md` "Effort ของ session หลัก" | ไม่มีจุดที่บังคับให้ประเมินก่อนเริ่ม |
| 2 เช็ก repo | `/int:init`, `/int:doctor` | doctor มี `disable-model-invocation: true` skill อื่นเรียกไม่ได้ (Q4) |
| 3 intent ใน `.claude/prds/` | `int.md` เครื่องมือตามเฟส, `source/10:81` | `int.md` บอกให้เขียน PRD เฉพาะงานกำกวมหรืองานใหญ่ ไม่ตรงกับ "ทุกงาน" (Q3) |
| 4 plan + header | `int.md` "Plan", doctor ข้อ 7, 9 | — |
| 5 Gate 1 | `int.md` "Gate", "รูปแบบการถาม" | ไม่ได้กำหนดว่าใครแก้ `draft` → `approved` (Q5) |
| 6 ลงมือ + ตรวจ | `AGENTS.md` Check/Test/Build, lefthook pre-push, `int.md` 5 ขั้น | ไม่มีคำสั่งรวมคำสั่งเดียว (stack.json แยก 3 คำสั่ง) |
| 7 verifier + Gate 2 | `agents.md` ตามขนาด, Verify ก่อน Gate 2 | **ไม่มี brief ตายตัวของ verifier** และ**ไม่มีที่บันทึกว่าผ่าน Gate 2** (plan ของ int-dev ใช้บรรทัด `- [ ] **G2-M1**` อยู่แล้ว แต่ไม่ได้อยู่ในมาตรฐาน) (Q2) |
| 8 PR คน merge | `int.md` Gate/ห้าม, deny ใน settings | `finishing-a-development-branch` เสนอ "merge locally" |
| 9 deploy คนทำ | `source/10` "Deploy: คนกดเอง", deny `pnpm deploy:prod` | — |
| 10 automation | `source/10:147` | อยู่นอกขอบเขต flow แค่บอกทาง |

## แบบของ command

**ชื่อ:** `/int:flow` (เป็น skill `plugins/int/skills/flow/SKILL.md` เหมือน init/doctor เพราะ CLAUDE.md ของ repo ห้ามเพิ่ม commands)

**อาร์กิวเมนต์:** ตัวเดียว ไม่บังคับ
- ไม่มี: หา plan ที่ยังไม่ `done` ใน `.claude/plans/` (ไม่รวม `completed/`) มีหนึ่งไฟล์ใช้ไฟล์นั้น มีหลายไฟล์ให้เลือก A/B/C ไม่มีเลยถามว่างานคืออะไร
- path หรือ slug ของ plan ที่มีอยู่: ใช้ plan นั้น
- ข้อความอื่น: ถือเป็นงานใหม่ เริ่มขั้น 1

**รู้ขั้นจากไฟล์ (ลำดับตรวจ บนลงล่าง ข้อแรกที่ตรงคือขั้นปัจจุบัน):**

| สถานะที่อ่านได้ | ขั้น | flow ทำ | หยุด? |
| --- | --- | --- | --- |
| ไม่มี plan (งานใหม่) | 1–2 | ประเมินขนาด + เหตุผลหนึ่งบรรทัด ตั้ง effort ตาม `agents.md`, เช็ก repo เบา (Q4), แตก branch จาก main | S: ไปขั้น 6 เลย |
| M/L ยังไม่มี intent | 3 | `superpowers:brainstorming` → `.claude/prds/` หรือ `## Intent` ใน plan (Q3) | — |
| ยังไม่มี plan | 4 | `superpowers:writing-plans` บันทึกที่ `.claude/plans/` หัวไฟล์ตาม `int.md` | — |
| `สถานะ: draft` | 5 Gate 1 | แสดงคำถามทีละข้อ A/B/C ตาม "รูปแบบการถาม" | **หยุด** รอเจ้าของ |
| `approved` มี story `- [ ]` | 6 | ทำ story แรกที่ยังไม่ติ๊ก: `superpowers:test-driven-development` (+ `systematic-debugging` เมื่อพัง), รัน Check/Test/Build จาก `AGENTS.md`, commit, ติ๊ก | L: จบ milestone ไปขั้น 7 |
| story ของ milestone ติ๊กครบ บรรทัด `G2-M<n>` ยังไม่ติ๊ก | 7 | `/code-review` (+ `/security-review`, `db-reviewer`, `a11y-reviewer` ตาม diff), แก้ Important, `verification-before-completion`, แล้ว verifier ใน context ใหม่ด้วย brief ตายตัว แสดง findings + ผลรันจริง | **หยุด** Gate 2 |
| เจ้าของตอบผ่าน Gate 2 | 8 | ติ๊ก `G2-M<n>`, `git push -u` branch งาน, `gh pr create` ใส่ผลตรวจจริงใน body | **หยุด** เจ้าของ merge เอง |
| PR merged (`gh pr view --json state`) | 9–10 | แก้ `สถานะ: done`, บอกว่า deploy เป็นหน้าที่ของเจ้าของ งานต่อไปเปิดเป็น task ใหม่ | จบ |

S: ไม่มี plan ไม่มี review ทำขั้น 6 แล้ว Verify (Q6)

**กับ superpowers และ /code-review:** flow ไม่ทำงานแทน skill แค่เลือกและสั่ง skill ที่ตาราง "เครื่องมือตามเฟส" ใน `int.md` กำหนด แล้วบังคับที่เก็บไฟล์ของ INT ส่วน skill ที่ `int.md` ห้าม (`using-git-worktrees`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review`) flow ไม่เรียก

## ตัดสินใจเอง (technical, decided)

- เป็น skill ไม่ใช่ command และไม่มี hook ตาม CLAUDE.md ของ repo
- `disable-model-invocation: true` เหมือน init/doctor ให้เจ้าของเป็นคนเรียก กัน model เดินขั้นเองโดยไม่มีใครสั่ง
- ขั้น 8 ไม่ใช้ `finishing-a-development-branch` ใช้ `git push -u` + `gh pr create` ตรงๆ สองคำสั่ง เพราะ skill นั้นเสนอ merge locally และลบ worktree ซึ่งขัดกับ `int.md`
- ขั้น 6 ไม่ใช้ `executing-plans` (มันลบ workspace ตอนจบและมี review ของตัวเองซ้ำกับขั้น 7) flow วน story เองตาม `AGENTS.md` Workflow
- "คำสั่งตรวจรวมคำสั่งเดียว" = Check, Test, Build จาก `AGENTS.md` ชุดเดียวกับ lefthook pre-push ไม่เพิ่มคำสั่งใหม่ใน stack.json
- brief ตายตัวของ verifier เขียนไว้ใน `agents.md` (ไม่ใช่ใน skill) เพื่อให้ใช้ได้แม้ไม่เรียก flow: "อ่าน plan ส่วนของ story/milestone นี้ + `git diff main...HEAD` รัน Check, Test, Build ยกผลจริง ตรวจ Requirements ทีละข้อพร้อม file:line ห้ามแก้ไฟล์ ผลไม่เกิน 10 ข้อ"
- ใน Orca: Gate และคำถามส่งผ่าน `orca orchestration ask` แทนการถามในแชท verifier เป็น worker แยกตาม `agents.md` เดิม flow เขียนแค่บรรทัดเดียวชี้ไปที่กฎนี้
- doctor ไม่ต้องแก้: ข้อ 9 รับ `- [x] **G2-M1**` อยู่แล้ว (regex `[A-Za-z0-9-]+`)
- เวอร์ชัน 0.9.0 (minor: skill ใหม่)

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `plugins/int/skills/flow/SKILL.md` (ใหม่) | skill ตามแบบข้างบน ไม่เกิน ~120 บรรทัด อ้างกฎด้วยชื่อหัวข้อใน `int.md`/`agents.md` ไม่คัดลอก |
| R2 | `source/10` + `templates/base/.claude/rules/int.md` "Plan" | บรรทัด Gate 2 ต่อ milestone: `- [ ] **G2-M<n>** Gate 2: ...` ติ๊กเมื่อเจ้าของผ่าน Gate 2 (ถ้า Q2=A) และนิยาม intent ตาม Q3 |
| R3 | `source/10` + `templates/base/.claude/rules/agents.md` "Verify ก่อน Gate 2" | brief ตายตัวของ verifier |
| R4 | `templates/base/AGENTS.md` Workflow, `README.md` | หนึ่งบรรทัด: "เดินตามขั้นด้วย `/int:flow`" |
| R5 | `plugin.json`, `CHANGELOG.md` | 0.9.0 + entry |
| R6 | ตาม Q4 | ถ้า Q4=B: ลบ `disable-model-invocation` ของ doctor |

## Milestone M1

- [ ] **S1 source/** (S): R2, R3 ใน `source/10` Done: `grep -n "G2-M" source/10-claude-project-standard.md` เจอ
- [ ] **S2 templates** (S): R2, R3, R4 ใน `int.md`, `agents.md`, `AGENTS.md` Done: ข้อความตรงกับ `source/10`
- [ ] **S3 skill flow** (M): R1 (+ R6) Done: `claude plugin validate --strict plugins/int` ผ่าน, เดินมือบน repo ทดลองใน scratch ที่มี plan ครบ 6 สถานะ (ไม่มี, draft, approved+ค้าง, ครบไม่ผ่าน G2, ผ่าน G2, done) flow บอกขั้นถูกทุกกรณี
- [ ] **S4 housekeeping** (S): R5, README Done: validate ×2 ผ่าน, diff ใน CLAUDE.md ว่าง
- [ ] **G2-M1** Gate 2: `/code-review` ใน context ใหม่บน `git diff main...HEAD` แก้ Important แล้ว push และเปิด PR หม่อน merge เอง

## Risks

- flow ซ้ำกับกฎใน `int.md` แล้วสองที่เพี้ยนกัน → R1 บังคับอ้างชื่อหัวข้อ ไม่คัดลอกเนื้อ
- ตรวจ PR state ต้องมี `gh` login ไม่มีให้ถามเจ้าของว่า merge แล้วหรือยัง

## Gate 1 questions (สำหรับหม่อน ตอบทีละข้อ)

**Q1. flow เดินแค่ไหนต่อการเรียกหนึ่งครั้ง** แนะนำ A
- A: เดินต่อเนื่องจนถึง Gate หรือ PR ถัดไปแล้วหยุด (แนะนำ: เรียกครั้งเดียวได้งานเป็นก้อน แต่ยังหยุดทุกจุดที่ต้องให้หม่อนตัดสิน)
- B: ทำแค่ขั้นปัจจุบันขั้นเดียวแล้วหยุด (คุมได้ละเอียดแต่ต้องเรียกบ่อย)
- C: แค่บอกว่าอยู่ขั้นไหนและขั้นต่อไปคืออะไร ไม่ลงมือ

**Q2. บันทึกการผ่าน Gate 2 ไว้ที่ไหน** แนะนำ A
- A: บรรทัด `- [ ] **G2-M<n>**` ท้ายแต่ละ milestone ติ๊กเมื่อผ่าน (แนะนำ: plan ของ int-dev ใช้อยู่แล้ว doctor รับรูปแบบนี้อยู่แล้ว ไม่ต้องเพิ่มสถานะ)
- B: เพิ่มค่าสถานะใหม่ เช่น `review` (doctor ข้อ 7 ต้องรับค่าใหม่ และ L หลาย milestone บอกไม่ได้ว่าผ่านถึงไหน)
- C: เพิ่มช่อง `Gate 2: <ชื่อ> <วันที่>` ในบรรทัดหัว (บันทึกได้ทีละครั้ง ไม่พอสำหรับ L)

**Q3. intent ต้องเป็นไฟล์ใน `.claude/prds/` ทุกงานไหม** แนะนำ A
- A: ไฟล์ PRD เฉพาะงาน L หรือ requirement กำกวม งาน M เขียน `## Intent` ใน plan (แนะนำ: ตรงกับ `int.md` ตอนนี้ งาน M ไม่ต้องมีสองไฟล์)
- B: งาน M และ L ต้องมีไฟล์ PRD เสมอ (ต้องแก้ `int.md` และงาน M ช้าขึ้น)
- C: ทุกงานรวม S ต้องมี PRD

**Q4. ขั้น 2 เช็ก repo อย่างไร** (doctor เรียกจาก skill อื่นไม่ได้เพราะ `disable-model-invocation: true`) แนะนำ A
- A: flow เช็กเบาเอง (มี `AGENTS.md` และ `int-dev:` ตรงกับเวอร์ชัน plugin) ไม่ตรงให้บอกให้รัน `/int:init` หรือ `/int:doctor` แล้วหยุด (แนะนำ: doctor ยังเป็นของที่คนเรียกเอง flow ไม่ช้าลง)
- B: เอา `disable-model-invocation` ออกจาก doctor ให้ flow เรียก doctor เต็มทุกครั้ง (ครบแต่ช้าและกิน token ทุกงาน)
- C: ไม่เช็ก ให้หม่อนรัน doctor เองเป็นระยะ

**Q5. ใครแก้ `draft` → `approved` หลัง Gate 1** แนะนำ A
- A: หม่อนตอบในแชท (หรือผ่าน coordinator) แล้ว flow แก้บรรทัดหัวและใส่ `อนุมัติโดย: <ชื่อ> <วันที่>` พร้อมบันทึกคำตอบใน plan แล้ว commit (แนะนำ: เหมือนที่ทำกับ plan ของ int-dev อยู่แล้ว)
- B: หม่อนแก้บรรทัดหัวเอง flow ไม่แตะ (ชัดที่สุดว่าคนอนุมัติ แต่ต้องเปิดไฟล์เองทุกครั้ง)
- C: flow แก้ได้เฉพาะเมื่อหม่อนพิมพ์คำว่า "อนุมัติ" ตรงตัว คำอื่นถือว่ายังไม่ผ่าน

**Q6. งาน S ผ่าน flow อย่างไร** แนะนำ A
- A: ไม่มี plan ทำแล้วรัน Check/Test/Build แสดงผลจริง หยุดรอ Gate 2 ก่อน push (แนะนำ: ตรงกับ `int.md` และยังมีจุดให้หม่อนเห็นก่อนออกนอกเครื่อง)
- B: S ไม่ผ่าน flow flow บอกว่า "งาน S ทำตรงได้เลย" แล้วจบ
- C: S มี plan สั้นหนึ่งไฟล์ด้วย เพื่อให้ทุกงานติดตามได้จากไฟล์

### คำตอบ Gate 1

(รอหม่อน)
