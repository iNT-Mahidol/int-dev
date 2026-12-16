---
description: รีวิวตาม diff แก้ Important ให้ verifier ใน context ใหม่รันคำสั่งตรวจ แล้วหยุดขอ Gate 2 พร้อม findings และผลรันจริง เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:verify เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
---

# /int:verify

อาร์กิวเมนต์: $ARGUMENTS

คำสั่งตรวจ = Check, Test, Build จาก `AGENTS.md` และบรรทัด `- Gate 2:` ของ `AGENTS.md` ถ้ามีและไม่ใช่ `ไม่มี` (เช่น `pnpm ci:local`) ทุกตัวต้องผ่าน

## เลือก plan

อาร์กิวเมนต์เป็น path หรือ slug ให้ใช้ไฟล์นั้น ไม่ใส่ให้ใช้ `.claude/plans/*.plan.md` (ไม่รวม `completed/`) ที่สถานะไม่ใช่ `done` มีหลายไฟล์ให้เลือกแบบ A/B/C อยู่บน branch งานและไม่มีไฟล์ plan ที่ถูกเพิ่มหรือแก้ใน `git log <base>..HEAD -- .claude/plans` = งาน S (plan เก่าที่ค้างใน repo ไม่นับ)

## เงื่อนไขก่อนเริ่ม

- M/L: story ของ milestone ปัจจุบันติ๊กครบ (`- [!]` และ `ผลตรวจ: รอ test` ยังไม่ครบ) มี `## Converge` ของ milestone ที่เขียนว่า `ครบ` และ `G2-M<n>` ยังไม่ติ๊ก
- S: branch งานมี commit แล้ว
- นอกนั้นบอก command ที่ถูกตาม "รู้ขั้นจากไฟล์" ใน `.claude/rules/int.md` แล้วหยุด

## งาน S

รันคำสั่งตรวจทั้งหมดแล้วไปขั้น Gate 2 ไม่มี reviewer และ verifier

## งาน M/L

1. `/code-review` ใน context ใหม่ บน `git diff <base>...HEAD` ข้อตรวจตามหัวข้อ "ข้อตรวจตอน review" ใน `int.md`
2. reviewer เฉพาะทางเมื่อ diff เข้าเงื่อนไขใน `.claude/rules/agents.md`: `/security-review` (บอกให้ใช้ skill `int:owasp-top-10` หมวดที่ตรงกับ diff เป็นเกณฑ์), `db-reviewer`, `a11y-reviewer` (เรียกพร้อมกันได้เพราะอ่านอย่างเดียว)
3. แก้ Important ทั้งหมด (commit ทีละเรื่อง) reviewer ไม่เจอปัญหาไม่ต้องเรียกตัวที่สอง
4. ก่อนบอกว่าเสร็จ รันคำสั่งตรวจบน code ล่าสุดแล้วอ่านผลจริง ห้ามอ้างผลจากความจำ จากการรันก่อนแก้ หรือจากคำสรุปของ subagent
5. verifier: general-purpose ใน context ใหม่ (ใน Orca เป็น worker แยก) ด้วย brief verifier ใน `agents.md` หัวข้อ "Brief ตายตัว" งานหน้าจอเทียบ screenshot ผ่าน `int:screenshot-verdict`

## Gate 2

แสดง: ผลคำสั่งตรวจจริง (ยกผลรวมและสิ่งที่พัง), findings ของ reviewer และ verifier (Important ที่แก้แล้ว และ Nit ที่เหลือ), story `C<n>` ที่ converge เพิ่ม และสิ่งที่ทำต่างจาก plan ใน Orca ส่งผ่าน `orca orchestration send` ถึง coordinator

**หยุดรอเจ้าของ** ห้าม push ห้ามติ๊ก `G2-M<n>` เอง

## จบ

เจ้าของบอกว่าผ่าน → `/int:pr` เจ้าของขอแก้ → แก้แล้ว `/int:verify` ใหม่
