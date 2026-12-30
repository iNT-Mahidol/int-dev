---
description: รีวิวตาม diff แก้ Important ให้ verifier ใน context ใหม่รันคำสั่งตรวจ แล้วหยุดขอ Gate 2 พร้อม findings และผลรันจริง เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:verify เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
---

# /int:verify

อาร์กิวเมนต์: $ARGUMENTS

คำสั่งตรวจ = Check, Test, Build จาก `AGENTS.md` และบรรทัด `- Gate 2:` ของ `AGENTS.md` ถ้ามีและไม่ใช่ `ไม่มี` (เช่น `pnpm ci:local`) ทุกตัวต้องผ่าน ไม่รวมบรรทัด `- E2E:` (รันใน `/int:release`)

## เลือก plan

อาร์กิวเมนต์เป็น path หรือ slug ให้ใช้ไฟล์นั้น ไม่ใส่ให้ใช้ `.claude/plans/*.plan.md` (ไม่รวม `completed/`) ที่สถานะไม่ใช่ `done` มีหลายไฟล์ให้เลือกแบบ A/B/C อยู่บน branch งานและไม่มีไฟล์ plan ที่ถูกเพิ่มหรือแก้ใน `git log <base>..HEAD -- .claude/plans` = งาน S (plan เก่าที่ค้างใน repo ไม่นับ)

## เงื่อนไขก่อนเริ่ม

- M/L: story และ `T-M<n>` ของ milestone ปัจจุบันติ๊กครบ (`- [!]` ยังไม่ครบ) มี `## Converge` ของ milestone ที่เขียนว่า `ครบ` และ `G2-M<n>` ยังไม่ติ๊ก
- `G2-M<n>` ติ๊กแล้วแต่โค้ดเปลี่ยนหลัง commit ใน `ผลตรวจ:` PR ยังไม่ merge และยังไม่เริ่ม milestone ถัดไป: กลับเป็น `- [ ]` ลบ `ผลตรวจ:` ใต้มัน แล้วทำต่อได้ (L แบบ PR ตอนจบ: milestone ก่อนหน้าคงติ๊กไว้ รอบเต็มของ milestone ล่าสุดครอบโค้ดทั้งหมด)
- S: branch งานมี commit แล้ว และมี commit ที่ subject ขึ้นต้น `test:` หรือเจ้าของตรวจแล้วและไม่มี test ให้เขียน (ไม่แน่ใจให้ถาม)
- นอกนั้นบอก command ที่ถูกตาม "รู้ขั้นจากไฟล์" ใน `.claude/rules/int.md` แล้วหยุด

## รอบเต็ม

รอบเต็ม = รันคำสั่งตรวจครบทุกตัวบนโค้ดที่ commit แล้ว (`git status` ไม่มีไฟล์ค้างนอก `.claude/plans/`) พร้อมจด commit (`git rev-parse --short HEAD`) ผลของ Gate 2 ต้องมาจากรอบเต็มที่ทุกคำสั่งผ่านบน commit เดียวกันเท่านั้น

- มีตัวล้ม: หา root cause แก้โค้ด (ห้ามแก้ test ให้ผ่าน) ระหว่างแก้รันเฉพาะตัวที่ล้มจนผ่าน
- การแก้แตะไฟล์นอก `.claude/plans/` (รวมไฟล์ test): commit แล้วรันรอบเต็มใหม่บน commit สุดท้าย ล้มอีกก็ทำซ้ำ ผลจากการรันเฉพาะตัวใช้แทนรอบเต็มไม่ได้
- แก้โค้ดหลังรอบเต็มด้วยเหตุใดก็ตาม (finding ของ verifier, feedback ที่ Gate 2): ผลเดิมใช้ไม่ได้ รันรอบเต็มใหม่

## งาน S

รันรอบเต็มหนึ่งรอบแล้วไปขั้น Gate 2 ไม่มี reviewer และ verifier

## งาน M/L

1. `/code-review` ใน context ใหม่ บน `git diff <base>...HEAD` ข้อตรวจตามหัวข้อ "ข้อตรวจตอน review" ใน `int.md`
2. reviewer เฉพาะทางเมื่อ diff เข้าเงื่อนไขใน `.claude/rules/agents.md`: `/security-review` (บอกให้ใช้ skill `int:owasp-top-10` หมวดที่ตรงกับ diff เป็นเกณฑ์), `db-reviewer`, `a11y-reviewer` (เรียกพร้อมกันได้เพราะอ่านอย่างเดียว)
3. แก้ Important ทั้งหมด (commit ทีละเรื่อง) reviewer ไม่เจอปัญหาไม่ต้องเรียกตัวที่สอง
4. session หลักรันแค่ Check กับ Build บน code ล่าสุดแล้วอ่านผลจริง ไม่รัน Test ตรงนี้ ห้ามอ้างผลจากความจำหรือจากการรันก่อนแก้
5. verifier: general-purpose ใน context ใหม่ (ใน Orca เป็น worker แยก) ด้วย brief verifier ใน `agents.md` หัวข้อ "Brief ตายตัว" เรียกหลังแก้ Important ครบแล้ว เป็นผู้รันรอบเต็ม ต้องยกยอดจริงของทุกคำสั่งพร้อม commit (คำว่า "ผ่าน" เฉยๆ ไม่นับ) งานหน้าจอเทียบ screenshot ผ่าน `int:screenshot-verdict`
6. รอบเต็มผ่านแล้ว เขียน `ผลตรวจ: <คำสั่ง> → <ยอดรวม> (<commit>)` ใต้ `G2-M<n>` โดย**ไม่ติ๊ก** แล้ว commit (`docs(plan): <slug> verify M<n>`)

## Gate 2

แสดง: ผลคำสั่งตรวจจริง (ยกผลรวมและสิ่งที่พัง) พร้อม commit ของรอบเต็ม, สิ่งที่แก้หลังเจ้าของตรวจโค้ด (สั้นๆ ไฟล์ไหน เพราะอะไร ไม่มีก็บอกว่าไม่มี), findings ของ reviewer และ verifier (Important ที่แก้แล้ว และ Nit ที่เหลือ), story `C<n>` ที่ converge เพิ่ม และสิ่งที่ทำต่างจาก plan ใน Orca ส่งผ่าน `orca orchestration send` ถึง coordinator

**หยุดรอเจ้าของ** ห้าม push ห้ามติ๊ก `G2-M<n>` เอง

## จบ

เจ้าของบอกว่าผ่าน → `/int:pr` เจ้าของขอแก้ → แก้ แจ้งด้วยข้อความสามบรรทัด (`เปลี่ยน:`, `ไฟล์:`, `ลองที่:`) แล้ว `/int:verify` ใหม่
