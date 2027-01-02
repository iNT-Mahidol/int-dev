---
description: รีวิวตาม diff แก้ Important ให้ verifier ใน context ใหม่รันคำสั่งตรวจ แล้วหยุดขอ Gate 2 พร้อม findings และผลรันจริง เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:verify เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
---

# /int:verify

อาร์กิวเมนต์: $ARGUMENTS

คำสั่งตรวจ = Check, Test, Build จาก `AGENTS.md` และบรรทัด `- Gate 2:` ของ `AGENTS.md` ถ้ามีและไม่ใช่ `ไม่มี` (เช่น `pnpm ci:local`) ทุกตัวต้องผ่าน ไม่รวมบรรทัด `- E2E:` (รันใน `/int:release`)

## เลือก plan

รัน `bash "${CLAUDE_PLUGIN_ROOT}/skills/flow/plan-step.sh" where <อาร์กิวเมนต์ ถ้ามี>` ได้ plan (อาร์กิวเมนต์คือ path หรือ slug), ขนาด, สถานะ และขั้นของงาน หลาย plan ให้เลือกแบบ A/B/C ขึ้น `งาน S` = ไม่มี plan (plan เก่าที่ค้างใน repo ไม่นับ) สคริปต์รันไม่ได้ให้หาเองใน `.claude/plans/` (ไม่รวม `completed/`, ไม่รวมที่ `done`) ตาม "รู้ขั้นจากไฟล์" ใน `.claude/rules/int-plan.md`

## เงื่อนไขก่อนเริ่ม

- M/L: story (รวม `C<n>` ถ้ามี) และ `T-M<n>` ของ milestone ปัจจุบันติ๊กครบ (`- [!]` ยังไม่ครบ) และ `G2-M<n>` ยังไม่ติ๊ก (plan เก่าทั้งแบบไม่มี `## Converge` และแบบมีบรรทัด `ครบ` เดิมเข้าขั้นนี้ได้ทันทีโดยไม่ต้องแก้ย้อนหลัง)
- `G2-M<n>` ติ๊กแล้วแต่โค้ดเปลี่ยนหลัง commit ใน `ผลตรวจ:` PR ยังไม่ merge และยังไม่เริ่ม milestone ถัดไป: กลับเป็น `- [ ]` ลบ `ผลตรวจ:` ใต้มัน แล้วทำต่อได้ (L แบบ PR ตอนจบ: milestone ก่อนหน้าคงติ๊กไว้ รอบเต็มของ milestone ล่าสุดครอบโค้ดทั้งหมด)
- S: branch งานมี commit แล้ว และมี commit ที่ subject ขึ้นต้น `test:` หรือเจ้าของตรวจแล้วและไม่มี test ให้เขียน (ไม่แน่ใจให้ถาม)
- นอกนั้นบอก command ตามผลของสคริปต์แล้วหยุด

## รอบเต็ม

รอบเต็ม = รันคำสั่งตรวจครบทุกตัวบนโค้ดที่ commit แล้ว (`git status` ไม่มีไฟล์ค้างนอก `.claude/plans/`) พร้อมจด commit (`git rev-parse --short HEAD`) ผลของ Gate 2 ต้องมาจากรอบเต็มที่ทุกคำสั่งผ่านบน commit เดียวกันเท่านั้น รันรอบเต็มด้วย `bash "${CLAUDE_PLUGIN_ROOT}/skills/flow/plan-step.sh" full` exit 1 = ล้มหรือถูกปฏิเสธ ห้ามรันคำสั่งเองแทนเพื่อเขียนผล · exit 3 = รันคำสั่งตรวจเองครบทุกตัว

- มีตัวล้ม: หา root cause แก้โค้ด (ห้ามแก้ test ให้ผ่าน) ระหว่างแก้รันเฉพาะตัวที่ล้มจนผ่าน
- การแก้แตะไฟล์นอก `.claude/plans/` (รวมไฟล์ test): commit แล้วรันรอบเต็มใหม่บน commit สุดท้าย ล้มอีกก็ทำซ้ำ ผลจากการรันเฉพาะตัวใช้แทนรอบเต็มไม่ได้
- แก้โค้ดหลังรอบเต็มด้วยเหตุใดก็ตาม (finding ของ verifier, feedback ที่ Gate 2): ผลเดิมใช้ไม่ได้ รันรอบเต็มใหม่

## งาน S

รันรอบเต็มหนึ่งรอบแล้วไปขั้น Gate 2 ไม่มี reviewer และ verifier

## งาน M/L

1. `/code-review` ใน context ใหม่ รอบแรกตรวจ `git diff <base>...HEAD` รอบใหม่หลังเติม `C<n>` ตรวจเฉพาะ `git diff <commit ใน review ถึง:>..HEAD` ข้อตรวจตามหัวข้อ "ข้อตรวจตอน review" ใน `int.md`
2. reviewer เฉพาะทางเมื่อ diff จากข้อ 1 เข้าเงื่อนไขใน `.claude/rules/agents.md`: `/security-review` (บอกให้ใช้ skill `int:owasp-top-10` หมวดที่ตรงกับ diff เป็นเกณฑ์), `db-reviewer`, `a11y-reviewer` (เรียกพร้อมกันได้เพราะอ่านอย่างเดียว)
3. แก้ Important ทั้งหมด (commit ทีละเรื่อง) reviewer ไม่เจอปัญหาไม่ต้องเรียกตัวที่สอง
4. verifier: general-purpose ใน context ใหม่ (ใน Orca เป็น worker แยก) อ่าน brief verifier จาก `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/agents.md` หัวข้อ "Brief ตายตัว" **เสมอ** (ไม่เทียบเลข version) แล้วส่งบรรทัด `> override:` ที่เกี่ยวกับ verifier ใน `.claude/rules/agents.md` ของ repo ไปด้วย พร้อม path เต็มของ `plan-step.sh` (`${CLAUDE_PLUGIN_ROOT}/skills/flow/plan-step.sh`) เรียกหลังแก้ Important ครบแล้ว ให้เทียบ `git diff <base>...HEAD` ทั้ง milestone กับทุก story และ R# ของ milestone เป็นตาราง `มี` หรือ `ขาด` พร้อม `file:line` ก่อน (ตารางนี้ไม่อยู่ในเพดาน 10 ข้อ)
   - **มีข้อ `ขาด`**: verifier ส่งผลกลับทันทีโดยไม่รันคำสั่งตรวจ session หลักไม่แก้โค้ดในขั้นนี้ ข้อที่ต้องมี R# ใหม่ให้หยุดแล้วบอกเจ้าของว่าต้องแก้ plan และขอ Gate 1 ใหม่ (`/int:analyze`) นอกนั้นต่อท้าย plan (ห้ามแก้หรือลบบรรทัดเดิม) ด้วยหัวข้อ `## Converge <n> (M<k>)`, story `- [ ] **C<n> <ชื่อ>** (R#) ทดสอบแยก: …` (เลข `C` ต่อจากเดิม), บรรทัด `review ถึง: <short commit>` และบรรทัด `findings:` (Important ที่แก้แล้วพร้อมไฟล์ และ Nit ที่เหลือของรอบนี้) แล้ว commit (`docs(plan): <slug> converge <n>`) และ**หยุด** ไป `/int:build` → เจ้าของตรวจเฉพาะส่วนนั้นและสั่ง test → `/int:verify` ใหม่
   - **ครบทุก story และ R#**: verifier จึงรันรอบเต็ม ต้องยกยอดจริงของทุกคำสั่งพร้อม commit (คำว่า "ผ่าน" เฉยๆ ไม่นับ) งานหน้าจอเทียบ screenshot ผ่าน `int:screenshot-verdict` ต้องรันรอบเต็มซ้ำ (หัวข้อ "รอบเต็ม") ให้ verifier ตัวเดิมรันต่อ ต่อไม่ได้ให้เรียก verifier ใหม่เพื่อรันรอบเต็มอย่างเดียว session หลักห้ามรันรอบเต็มแทน ห้ามอ้างผลจากความจำหรือจากการรันก่อนแก้
5. รอบเต็มผ่านแล้ว รัน `bash "${CLAUDE_PLUGIN_ROOT}/skills/flow/plan-step.sh" record <plan> G2-M<n>` ซึ่งเขียน `ผลตรวจ: <คำสั่ง> → <ยอดรวม> (<commit>)` ใต้ `G2-M<n>` โดย**ไม่ติ๊ก** (exit 1: ห้ามเขียนเอง · exit 3: เขียนบรรทัดนี้เองจากผลของรอบเต็ม) แล้ว commit (`docs(plan): <slug> verify M<n>`)

## Gate 2

แสดง: ผลคำสั่งตรวจจริง (ยกผลรวมและสิ่งที่พัง) พร้อม commit ของรอบเต็ม, สิ่งที่แก้หลังเจ้าของตรวจโค้ด (สั้นๆ ไฟล์ไหน เพราะอะไร ไม่มีก็บอกว่าไม่มี), findings ของ reviewer และ verifier ทุกรอบรวมกัน (รวม `findings:` ใต้ `## Converge` ของรอบก่อนหน้า: Important ที่แก้แล้ว และ Nit ที่เหลือ), story `C<n>` ที่เพิ่ม และสิ่งที่ทำต่างจาก plan ใน Orca ส่งผ่าน `orca orchestration send` ถึง coordinator

**หยุดรอเจ้าของ** ห้าม push ห้ามติ๊ก `G2-M<n>` เอง

## จบ

เจ้าของบอกว่าผ่าน → `/int:pr` เจ้าของขอแก้ → แก้ แจ้งด้วยข้อความสามบรรทัด (`เปลี่ยน:`, `ไฟล์:`, `ลองที่:`) แล้ว `/int:verify` ใหม่
