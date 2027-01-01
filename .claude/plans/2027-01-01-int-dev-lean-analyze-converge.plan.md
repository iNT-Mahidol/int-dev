# int-dev: ลดรอบตรวจของ analyze, รวม converge เข้า verify และแก้กฎขนาดงานกับจำนวนคนเขียน

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2027-01-01 · ผู้ขอยืนยัน: หม่อน · Task: Item 402

ตรงกับแถว M "อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process": กติกาชุดเดียวใน plugin เดียว ออกใน PR เดียว ไม่มี migration, auth หรือหน้าจอ effort ของ session: high

## Intent

ปัญหา: ขั้นตรวจใช้ agent มากกว่าจำนวนครั้งที่เรียกหลายเท่า (ค่าประมาณ 14 วัน: `/int:analyze` 42 ครั้ง ใช้ราว 191 ครั้ง, `/int:converge` 22 ครั้ง ใช้ราว 74 ครั้ง) เพราะ analyze ส่งตรวจใหม่จนสะอาด และ converge อ่าน plan กับ diff ชุดเดียวกับ verifier

ผลที่ต้องการ (หม่อนยืนยันผ่านผู้ประสานงาน):

- R1 การตรวจรูปแบบของ plan ใน `/int:analyze` ใช้สคริปต์แทน agent
- R2 agent ใน `/int:analyze` ตรวจเฉพาะเนื้อหาที่สคริปต์ตัดสินไม่ได้ และเรียกรอบเดียว ไม่วนส่งตรวจใหม่จนสะอาด
- R3 งานของ `/int:converge` รวมเข้า verifier ใน `/int:verify` โดยยังจับงานที่ขาดก่อน Gate 2 ได้
- R4 คงไว้: Gate 1, Gate 2, เจ้าของตรวจโค้ดก่อนสั่ง test, การตรวจใน context ใหม่, การแนบผลรันจริง
- R5 (เพิ่ม 2027-01-01) กฎขนาดงานใน `int.md` ตรงกับ dev-process: ไม่แน่ใจให้ถาม ไม่เผื่อขนาดใหญ่ คงข้อ requirement กำกวมไม่ใช่ S (ข้อเสนอของผู้ประสานงาน ถามหม่อนที่ Gate 1)
- R6 (เพิ่ม 2027-01-01) จำนวนคนเขียนใน `int.md` เป็น worktree ละหนึ่งคน ตามที่หม่อนอนุญาตเมื่อ 2026-12-09 เงื่อนไข: ใช้ worktree ที่ Orca สร้าง, ห้ามสองงานแก้ไฟล์เดียวกัน, DB กับพอร์ตสำหรับพัฒนาแยกกัน, migration ลง DB กลางทีละครั้งผ่านผู้ประสานงาน, เปิดระบบให้เจ้าของลองทีละงานด้วย compose ชุดเดิม, subagent ที่แก้ไฟล์ได้ยังทำทีละตัว

ขอบเขต: skill `intent`, `analyze`, `converge`, `verify`, `build`, `flow`, `doctor`, `init`, rule `int.md` กับ `agents.md`, template ของ plan กับ `AGENTS.md`, ไฟล์ Antigravity, `source/`, README, `CLAUDE.md` เฉพาะส่วนที่เกี่ยวกับ analyze, converge, กฎขนาดงาน และกฎจำนวนคนเขียน (skill `nextjs-prisma` ข้อ 9 รวมด้วยเฉพาะเมื่อ Gate 1 ข้อ 2 ได้ A)

ไม่รวม: รวม intent/clarify/plan เป็นคำสั่งเดียว, ลด Constitution check, ย้ายวิธีแยกขั้นงานออกจาก `int.md`, ลด OWASP, ออก version ใหม่, แก้ repo อื่น

repo นี้เป็นต้นทางของมาตรฐาน จึงไม่มี `AGENTS.md` และ `.claude/rules/` ของตัวเอง ใช้กฎจาก `plugins/int/templates/base/.claude/rules/` เหมือน plan ก่อนหน้า

ตัวย่อ: `T/` = `plugins/int/templates/`, `K/` = `plugins/int/skills/`, `STD` = `source/10-claude-project-standard.md`, `int.md` และ `agents.md` = ไฟล์ใน `T/base/.claude/rules/` เลขบรรทัดอ้าง commit `5b975be`

## Clarify

หม่อนตอบผ่านผู้ประสานงาน 2027-01-01

- Q: agent เจอ CRITICAL/HIGH แล้ว session หลักแก้ plan ใครยืนยันว่าแก้ถูก → A: สคริปต์ตรวจรูปแบบซ้ำ แล้วเจ้าของดูตารางสั้นๆ "เจออะไร แก้เป็นอะไร อยู่ตรงไหน" ที่ Gate 1 ไม่เรียก agent ซ้ำ (หม่อน 2027-01-01)
- Q: เจ้าของขอแก้ plan หลัง analyze แล้วตรวจใหม่แค่ไหน → A: รันสคริปต์ทุกครั้ง เรียก agent เฉพาะเมื่อ requirement หรือ data model เปลี่ยน (หม่อน 2027-01-01)
- Q: คำสั่ง `/int:converge` เดิม → A: เก็บชื่อไว้เป็นป้ายบอกทางไป `/int:verify` (หม่อน 2027-01-01)

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate 1, Gate 2, merge, release เป็นของคน | ✅ คงเดิม งานนี้ไม่ออก version |
| ไม่มีโค้ดก่อน Gate 1 | ✅ มีแต่ไฟล์ plan |
| ขอ Gate 1 ได้เมื่อไม่มี CRITICAL/HIGH | ✅ งานนี้เองใช้ `/int:analyze` แบบปัจจุบัน (0.36.0) |
| เจ้าของตรวจโค้ดก่อนสั่ง test | ✅ story ที่ verifier พบว่าขาดกลับไป `/int:build` ให้เจ้าของตรวจเหมือนเดิม |
| ผลของ Gate 2 มาจากรอบเต็มบน commit เดียว | ✅ ไม่แตะกฎนี้ |
| ขนาดงาน | ✅ M แม้เพิ่ม R5 กับ R6 เพราะยังเป็นกติกาชุดเดียวใน PR เดียว |
| โครง plan, ทุก R# มี story, ไม่เกิน 40 KB | ✅ |
| คนเขียนทีละคน | ✅ session เดียว ทำ story ตามลำดับ |
| ข้อตรวจตอน review | ✅ ไม่มี secret หรือข้อมูลส่วนบุคคล repo เป็น public จึงไม่ใส่ชื่อ repo อื่นในไฟล์ที่ส่งออก |
| Corporate Identity | ✅ ไม่มีหน้าจอ |
| ห้าม push, ห้าม `--no-verify` | ✅ |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ✅ สคริปต์ bash + awk ไฟล์เดียวแบบเดียวกับ `K/doctor/doctor.sh` ไม่มี dependency และไม่ต้องมี Node |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่มีตาราง |
| ทดสอบแบบ integration ก่อน | ✅ test รันสคริปต์จริงกับไฟล์ plan ตัวอย่าง |

### Complexity Tracking

ไม่มี

## ผลกระทบต่อ data model

ไม่มี

## ระดับข้อมูล

ไม่มี

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `K/analyze/plan-check.sh` (ใหม่), `K/analyze/SKILL.md`, `K/init/antigravity.sh` | สคริปต์ตรวจรูปแบบของ plan ตามตาราง "แบ่งงานสคริปต์กับ agent" ใช้ได้ทั้ง Claude Code และ Antigravity |
| R2 | `K/analyze/SKILL.md`, `agents.md` brief analyze | agent ตรวจเฉพาะเนื้อหา เรียกครั้งเดียวต่อ plan ไม่ส่งตรวจใหม่หลังแก้ เรียกอีกครั้งได้เฉพาะเมื่อเจ้าของขอแก้แล้ว requirement หรือ data model เปลี่ยน |
| R3 | `K/verify/SKILL.md`, `K/converge/SKILL.md`, `agents.md` brief verifier | verifier เทียบ diff กับทุก story และ R# ของ milestone ก่อนรันคำสั่งตรวจ story ที่ขาดถูกต่อท้าย plan ก่อน Gate 2 |
| R4 | ทุกไฟล์ที่แก้ | คง Gate 1, Gate 2, เจ้าของตรวจโค้ดก่อนสั่ง test, ตรวจใน context ใหม่ และการแนบผลรันจริง |
| R5 | `int.md:41,72`, `K/intent/SKILL.md:25`, `STD:37,440,445` | กฎเมื่อไม่แน่ใจขนาดงานเป็นไปตามคำตอบ Gate 1 ข้อ 1 คงข้อ requirement กำกวมไม่ใช่ S |
| R6 | `int.md:77-79,102-107`, `STD:231-236,448,557` | เขียนโค้ดได้ worktree ละหนึ่งคน พร้อมเงื่อนไขใน Intent ส่วน DB และพอร์ตเป็นไปตามคำตอบ Gate 1 ข้อ 2 และ 3 |

## วิธีทำงานใหม่

### แบ่งงานสคริปต์กับ agent

| สคริปต์ (`FAIL` ต้องแก้ก่อนเรียก agent, `WARN` แสดงที่ Gate 1) | agent Plan (ครั้งเดียว) |
| --- | --- |
| หัวข้อครบตาม `TEMPLATE.md` และบรรทัดหัวขึ้นต้น `สถานะ:` มีขนาด M หรือ L | ทุก AC# ของ PRD มี R# ที่ตรงความหมาย |
| ทุก R# ในตาราง Requirements มี story, ทุก story มี R# ที่มีจริง, รหัส R# และ story ไม่ซ้ำ | story ทำให้ R# ครบจริง ไม่ใช่แค่อ้างรหัส |
| ทุก story มี `ทดสอบแยก:` ที่มีข้อความตามหลัง | วิธีทดสอบพิสูจน์ R# นั้นได้ และรันได้โดยไม่รอ story อื่น |
| ไม่มีป้าย NEEDS CLARIFICATION ค้างใน plan และ PRD ที่ลิงก์ (ไม่นับข้อความอธิบายที่ข้างในเป็น `…` หรือ `<คำถาม>`) | มีเรื่องกำกวมที่ไม่ได้ติดป้าย |
| ❌ ทุกบรรทัดมีข้อความเหตุผล และจำนวน ❌ ในตาราง "ก่อนออกแบบ" ไม่เกินจำนวนแถวใน Complexity Tracking | เหตุผลฟังขึ้น และ Constitution check ไม่ตกกฎที่เกี่ยว |
| ทุก milestone มี `T-M<n>` แล้ว `G2-M<n>` งาน L หลาย milestone มี `จบแล้วลองได้:` (`ไม่มี` ต้องมีวงเล็บเหตุผล) | milestone ไม่แบ่งตามชั้น |
| ไม่มีบรรทัด `<!--` ของ template ค้าง, story ขนาด L เป็น `WARN` | ไม่มีงานนอก Intent ไม่ขัดกับ PRD หรือกฎใน `int.md` |

ผลพิมพ์บรรทัดละข้อ `FAIL <ไฟล์>:<บรรทัด> <ข้อที่ผิด>` ปิดท้ายด้วยยอดรวม exit 0 = ไม่มี FAIL, 1 = มี FAIL, 2 = อ่านไฟล์ไม่ได้ สคริปต์อ่านอย่างเดียว รายชื่อหัวข้ออยู่ในสคริปต์ที่เดียว (ไม่อ่าน `TEMPLATE.md` ของ repo ที่อาจเก่า) และ test เทียบกับ `T/base/.claude/plans/TEMPLATE.md` เพื่อไม่ให้หลุดจากกัน

### ลำดับของ `/int:analyze`

1. รันสคริปต์ มี `FAIL` ให้ session หลักแก้แล้วรันซ้ำจนผ่าน (ไม่ใช้ agent) ป้ายค้างหรือการแก้ที่เปลี่ยน scope หรือ requirement ต้องถามเจ้าของก่อน
2. เรียก agent Plan หนึ่งครั้งด้วย brief เฉพาะเนื้อหา
3. แก้ CRITICAL/HIGH ทุกข้อ แล้วรันสคริปต์ซ้ำจนไม่มี `FAIL` ไม่เรียก agent ใหม่
4. เขียนใต้ `## Gate 1 questions`: บรรทัด `Analyze: สะอาด <วันที่>` และตาราง `### สิ่งที่แก้หลัง analyze` หนึ่งแถวต่อข้อ CRITICAL/HIGH ที่ agent เจอ มีช่อง `เจออะไร | แก้เป็นอะไร | อยู่ตรงไหน` ไม่มีข้อให้แก้เขียน "ไม่มี" ข้อที่สคริปต์เจอไม่ต้องลงตาราง เพราะสคริปต์ยืนยันเองแล้ว
5. ขอ Gate 1 พร้อมตารางนี้ การอนุมัติของเจ้าของคือการยืนยันว่าแก้ถูก

เจ้าของขอแก้ plan หลังจากนั้น: ลบบรรทัด `Analyze: สะอาด` แก้ แล้วรันสคริปต์ทุกครั้ง เรียก agent อีกหนึ่งครั้งเฉพาะเมื่อ Intent, AC# ของ PRD, ตาราง Requirements หรือ "ผลกระทบต่อ data model" กับ "ระดับข้อมูล" เปลี่ยน (ดูจาก `git diff` ของ plan และ PRD) ผ่านแล้วเขียนบรรทัดใหม่ เพิ่มแถวในตาราง และแสดง Gate 1 ใหม่ plan ที่ `approved` แล้วต้องมี R# ใหม่เข้ากรณีนี้ด้วย โดยกลับเป็น `draft` ก่อน ส่วนคำติที่เป็นหน้าตา mockup อย่างเดียวทำเหมือนเดิม

### ลำดับของ `/int:verify` (M/L)

1. `/code-review`, reviewer เฉพาะทาง, แก้ Important, Check กับ Build เหมือนเดิม
2. verifier ใน context ใหม่ตอบตาราง story และ R# ของ milestone ว่า `มี` หรือ `ขาด` พร้อม `file:line` ก่อน ตารางนี้ไม่อยู่ในเพดาน 10 ข้อของ `agents.md:30,38` ต้องมีครบทุก story และ R# มีข้อ `ขาด` ให้ส่งผลกลับทันทีโดยไม่รันคำสั่งตรวจ ครบแล้วจึงรันรอบเต็ม
3. มีข้อขาด: session หลักไม่แก้ในขั้นนี้ ต่อท้าย `## Converge <n> (M<k>)` ด้วย story `C<n>` รูปแบบเดิม บรรทัด `review ถึง: <commit>` และบรรทัด `findings:` (Important ที่แก้แล้วพร้อมไฟล์ และ Nit ที่เหลือ) แล้ว commit และหยุด ไป **`/int:build`** → เจ้าของตรวจเฉพาะส่วนนั้นและสั่ง test → `/int:verify` ใหม่
4. รอบใหม่: reviewer อ่านเฉพาะ `git diff <commit ใน review ถึง:>..HEAD` แต่ verifier เทียบทั้ง milestone และรันรอบเต็มใหม่ กฎ "review ครั้งเดียว" ใน `int.md:46-47` และ `STD:34-35` เติมว่า "มี `C<n>` เพิ่มหลัง review ให้ review เฉพาะส่วนที่เพิ่ม" Gate 2 แสดง findings ของทุกรอบรวมกัน
5. ข้อที่ขาดต้องมี R# ใหม่: ไม่ต่อท้าย หยุดขอ Gate 1 ใหม่ (เหมือนเดิม)

### plan เก่าและ repo ที่ยังใช้กฎเก่า

- plan เก่าทุกสภาพไปต่อได้โดยไม่ต้องแก้ย้อนหลัง: `T-M<n>` ติ๊กแล้วไป `/int:verify` ได้เลยไม่ว่ามี `## Converge` หรือ `ครบ` หรือไม่, `C<n>` ค้างไป `/int:build`, `draft` ที่ `Analyze: สะอาด` แล้วรอ Gate 1 ต่อ
- `analyze` และ `verify` อ่าน brief จาก `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/agents.md` **เสมอ** ไม่เทียบเลข version แล้วส่งบรรทัด `> override:` ใน `agents.md` ของ repo ไปด้วย
- `flow` ที่อ่าน `int.md` เก่าแล้วได้ขั้น converge ให้ตอบ `/int:verify`

ตารางครบทุกสภาพ (อ่านก่อนทำ S1, S2 และ S3): `.claude/plans/completed/2027-01-01-int-dev-lean-analyze-converge-history.md`

คำสั่ง `/int:converge` เดิมเหลือเป็นป้ายบอกทาง: บอกว่าการตรวจงานที่ขาดย้ายไปอยู่ใน `/int:verify` แล้วหยุด ไม่อ่าน plan ไม่เรียก agent ไม่แก้ไฟล์ และไม่เรียก command ถัดไปเอง

### Antigravity

`K/init/antigravity.sh` คัด `plan-check.sh` ไปที่ `.agents/scripts/plan-check.sh` เมื่อ `tool=both` แล้วใช้ `bash .agents/scripts/plan-check.sh <plan>` คำสั่งนี้เขียนใน `agents.md` ซึ่ง Antigravity โหลดผ่าน `.agents/rules/` ไม่เขียนใน `GEMINI.md` เพราะไฟล์นั้นใช้ไป 2036 จาก 2048 ไบต์ `/int:doctor` ข้อ 11 เตือนเมื่อสคริปต์ใน repo ไม่ตรงกับ plugin repo ที่ใช้แค่ Claude Code ไม่มีไฟล์เพิ่ม

### วัดผลกับงานจริง 1 งาน

ทำหลัง Gate 2 กับงานขนาด M งานถัดไปที่เจ้าของเลือก เปิดด้วย `claude --plugin-dir <repo int-dev>/plugins/int` ไม่ต้องรอ release ผ่านเมื่อ agent ต่อ `/int:analyze` เหลือ 1 (เดิมราว 4.7), ของ `/int:converge` เหลือ 0 (เดิมราว 3.0) และเจ้าของไม่เจองานขาดหรือข้อผิดใน plan เอง รายละเอียดและคำสั่งนับ: `.claude/plans/completed/2027-01-01-int-dev-lean-analyze-converge-history.md`

## Milestone M1: analyze และ verify แบบใหม่ กับกฎสองข้อ

Check ของ repo นี้ = `claude plugin validate --strict plugins/int`, `claude plugin validate --strict .` และ `diff` ทุกบรรทัดในหัวข้อ Verify ของ `CLAUDE.md` ไม่มี Build แก้ `STD` ก่อนไฟล์ใน `T/` ใน commit เดียวกัน

- [x] **S1 สคริปต์ตรวจรูปแบบ plan** → history
- [x] **S2 `/int:analyze` ใช้สคริปต์และ agent ครั้งเดียว** → history
- [x] **S3 verifier ตรวจงานที่ขาด** → history
- [x] **S4 `/int:converge` เป็นป้ายบอกทาง** → history
- [x] **S5 สคริปต์ใน Antigravity** → history
- [x] **S6 กฎขนาดงานเมื่อไม่แน่ใจ** → history
- [x] **S7 คนเขียนหนึ่งคนต่อ worktree** → history
- [x] **S8 README และ CLAUDE.md** → history
- [x] **T-M1** เจ้าของตรวจแล้ว เขียน test
  - ตรวจโดย: หม่อน 2027-01-01
  - ผลตรวจ: `plan-check.test.sh` (48/0), `antigravity.test.sh` (22/0), `doctor.test.sh` (53/0) ผ่านครบ (cc7fe1a); ไล่รู้ขั้นจากไฟล์ 3 แบบได้ verify/verify/build
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง
  - ผลตรวจ: validate 2/2, diff 12/12, int-checks 13/0, plan-check 61/0, doctor 53/0, antigravity 22/0, deny 59/0, merge-settings 53/0 (6486f95)
  - Gate 2: ผ่าน (หม่อน 2027-01-01)
  - ผลจริง: ขนาด M→M · story 8 · commit 23 · clarify 1 รอบ

## Risks

- แก้ CRITICAL/HIGH ผิดโดยไม่มี agent ตรวจซ้ำ → สคริปต์ตรวจรูปแบบซ้ำ และเจ้าของอ่านตาราง "สิ่งที่แก้หลัง analyze" ที่ Gate 1
- งานขาดถูกพบช้ากว่าเดิม เพราะ converge เดิมอยู่ก่อน review → verifier ตรวจงานขาดก่อนรันคำสั่ง และรอบใหม่ review เฉพาะส่วนที่เพิ่ม ต้นทุนที่เพิ่มคือ review อีกหนึ่งรอบเล็กเมื่อมีงานขาด
- สคริปต์เตือนผิดเพราะ plan เขียนต่างรูปแบบ → รันกับ plan เดิมใน `.claude/plans/` ตอนทำ S1 และแก้ข้อที่เตือนผิดก่อน commit
- awk ต่างรุ่นอ่านภาษาไทยต่างกัน → จับคำไทยแบบตรงตัว ไม่ใช้ช่วงตัวอักษร และ test ทั้ง mawk และ gawk
- หลาย worktree แก้ไฟล์เดียวกันโดยไม่รู้ → ผู้ประสานงานเทียบบรรทัด `ไฟล์:` ของ plan ที่ทำพร้อมกันก่อนให้เริ่ม งาน S เทียบจากคำสั่งงาน ซ้ำกันให้รอคิว

## ตัดสินใจเอง (technical, decided)

- สคริปต์เป็น bash + awk เพราะ `doctor.sh` และ `antigravity.sh` ใช้แบบนี้ และ repo WordPress อาจไม่มี Node
- Claude Code รันสคริปต์จาก plugin โดยตรง ไม่คัดลง repo จึงใช้กับ repo ที่ยังไม่ได้ `/int:init` ได้ทันที
- คง marker `## Converge <n> (M<k>)` และรหัส `C<n>` เลิกเขียนบรรทัด `ครบ`
- ข้อที่ขาดไม่แก้ใน `/int:verify` เพราะเป็นโค้ดใหม่ที่เจ้าของต้องตรวจก่อน test (R4)
- ไม่ออก version และไม่แก้ `CHANGELOG.md` ในงานนี้ ใส่ขั้นตอนอัปเดตของ repo ที่ใช้อยู่ใน body ของ PR ให้ `/int:release` ใช้
- นอก repo ที่ผู้ประสานงานต้องปรับเอง: dev-process ส่วนที่สั่ง `/int:converge` แยกขั้น

## Gate 1 questions

Analyze: สะอาด 2027-01-01

ข้อ 2 และ 3 เป็นเงื่อนไขของ R6 ที่ขัดกับหัวข้อ "เปิดระบบบนเครื่อง" ใน `int.md`

**ข้อ 1 (R5) ไม่แน่ใจขนาดงานแล้วทำอย่างไร** ตอนนี้ `int.md:41` ให้เลือกใหญ่กว่า และ `K/intent/SKILL.md:25` กับ `STD:37` เขียนว่าไม่ต้องถาม ส่วน `int.md:72` ไม่มีขนาดงานในรายการเรื่องที่ถามคนได้

- A (แนะนำ): ถามเจ้าของหนึ่งข้อก่อนเขียน plan และเพิ่ม "ขนาดงาน" ในเรื่องที่ถามได้ งานเล็กไม่เดินขั้นเกินจำเป็น แต่เจ้าของตอบเพิ่มเป็นบางงาน
- B: เลือกใหญ่กว่าเหมือนเดิม ไม่ต้องตอบเพิ่ม แต่งานเล็กบางงานใช้ agent และเวลาเกินจำเป็น และ dev-process ต้องแก้ให้ตรงแทน

**ข้อ 2 (R6) DB และพอร์ตที่แยกต่อ worktree อยู่ที่ไหน** เงื่อนไข "แยกกัน" ขัดกับ `int.md:102` ที่ให้ทุก worktree ใช้ container ชุดเดิม และ `int.md:108` ที่ชุด Supabase มีชื่อตายตัว

- A (แนะนำ): container ชุดเดิม แยกเฉพาะ DB ที่ใช้ตอนเขียนโค้ด แต่ละ worktree สร้าง DB ชื่อ `<app>_<งาน>` ใน Postgres ตัวเดิม (`docker compose exec db createdb`) และใช้พอร์ต dev server ของตัวเอง เจ้าของตั้ง `DATABASE_URL` กับพอร์ตใน `.env` ครั้งหนึ่งต่อ worktree และเป็นคนรัน migration เหมือนเดิม ไม่ต้องแก้ compose, `.env.test` หรือด่านกันของ `pnpm test:db` ส่วน DB ทดสอบยังใช้ร่วมกัน จึงรัน test ที่แตะ DB ทีละ worktree และเริ่ม `db-test` ใหม่ก่อนรัน repo ที่แยก DB แบบนี้ไม่ได้ (Supabase, WordPress) งานที่แตะ DB รอคิว
- B: compose แยกชุดต่อ worktree แยกขาดทั้ง DB และ test แต่ container เพิ่มตามจำนวนงาน สวนกับที่หม่อนสั่งเมื่อ 2026-12-30 ต้องตัดเงื่อนไข "compose ชุดเดิม" ออกจาก R6 และ S7 แก้กฎชื่อ compose ที่ `int.md:102` กับ `STD:231` เพิ่ม
- C: ไม่แยก งานที่แตะ DB ทำทีละงาน งานที่ไม่แตะ DB ทำพร้อมกันได้ ง่ายที่สุด แต่ต้องตัดเงื่อนไข "แยกกัน" ออกจาก R6 และ S7 เหลือ 5 เงื่อนไข

**ข้อ 3 (R6) DB ของ compose ที่เปิดให้เจ้าของลอง นับเป็น "DB กลาง" ไหม** compose รัน migration ให้เองทุกครั้งที่เปิด (`K/nextjs-prisma/SKILL.md:210-213`) งานที่ยังไม่ merge จึงเปลี่ยนโครง DB ที่งานอื่นใช้ลองต่อได้

- A (แนะนำ): นับ งานที่มี migration ใหม่ต้องขอคิวจากผู้ประสานงานก่อนเปิดระบบ เปิดงานถัดไปแล้วเจอ migration ที่ branch นั้นไม่มีให้หยุดถามเหมือน `int.md:107` เจ้าของอาจต้องล้างข้อมูลทดลองเองระหว่างงาน
- B: ไม่นับ "DB กลาง" หมายถึง DB ที่ใช้ร่วมกันนอกเครื่องเท่านั้น เปิดระบบได้โดยไม่ขอคิว แต่เจอ DB ค้าง migration ของงานอื่นบ่อยขึ้น

### สิ่งที่แก้หลัง analyze

| เจออะไร | แก้เป็นอะไร | อยู่ตรงไหน |
| --- | --- | --- |
| HIGH: skill ใหม่อ่าน brief เก่าของ repo เมื่อเลข version เท่ากัน ช่วงวัดผลจึงไม่มีใครตรวจงานที่ขาด | `analyze` และ `verify` อ่าน brief จาก plugin เสมอ | ตาราง "plan เก่าและ repo ที่ยังใช้กฎเก่า" |
| HIGH: ทางเลือก A ของ Gate 1 ข้อ 2 ไม่ได้บอกวิธีแยก DB ที่ทำได้จริง | แยกเฉพาะ DB ตอนเขียนโค้ดใน Postgres ตัวเดิม DB ทดสอบใช้ร่วมกันและรันทีละ worktree | Gate 1 ข้อ 2, S7 |
| CRITICAL: review รอบเล็กหลังเติม `C<n>` ขัดกับกฎ "review ครั้งเดียว" ในตารางขนาดงาน | เติมข้อยกเว้นในตารางว่า review เฉพาะส่วนที่เพิ่ม | "ลำดับของ `/int:verify`" ข้อ 4, S3 |
| HIGH: S7 แก้ skill `nextjs-prisma` ที่ไม่อยู่ในขอบเขต | เพิ่มในขอบเขตแบบมีเงื่อนไขตามคำตอบ Gate 1 ข้อ 2 | Intent |

### คำตอบ Gate 1

หม่อน (2027-01-01): ข้อ 1=A (ไม่แน่ใจขนาดถามเจ้าของ 1 ข้อก่อนเขียน plan), ข้อ 2=A (container ชุดเดิม แยก DB ตอนเขียนโค้ดและพอร์ตต่อ worktree), ข้อ 3=A (DB ของ compose นับเป็น DB กลาง งานมี migration ใหม่ขอคิวผู้ประสานงานก่อนเปิด)
