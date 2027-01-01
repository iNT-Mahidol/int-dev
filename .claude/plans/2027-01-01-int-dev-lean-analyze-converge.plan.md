# int-dev: ลดรอบตรวจของ analyze, รวม converge เข้า verify และแก้กฎขนาดงานกับจำนวนคนเขียน

สถานะ: draft · ขนาด: M · อนุมัติโดย: (รอ) · ผู้ขอยืนยัน: หม่อน · Task: Item 402

ตรงกับแถว M "อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process": กติกาชุดเดียวใน plugin เดียว ออกใน PR เดียว ไม่มี migration, auth หรือหน้าจอ effort ของ session: high

## Intent

ปัญหา: ขั้นตรวจแผนและตรวจงานขาดใช้ agent มากกว่าจำนวนครั้งที่เรียกหลายเท่า (ค่าประมาณ 14 วัน นับจากคำใน prompt: `/int:analyze` 42 ครั้ง ใช้ agent ราว 191 ครั้ง, `/int:converge` 22 ครั้ง ใช้ agent ราว 74 ครั้ง) เพราะ `/int:analyze` สั่งให้ส่ง agent ตรวจใหม่จนไม่เหลือ CRITICAL/HIGH และหลายข้อที่ agent ตรวจเป็นเรื่องรูปแบบที่สคริปต์ตัดสินได้ ส่วน `/int:converge` เป็น agent อีกตัวที่อ่าน plan กับ diff ชุดเดียวกับ verifier

ผลที่ต้องการ (หม่อนยืนยันผ่านผู้ประสานงาน):

- R1 การตรวจรูปแบบของ plan ใน `/int:analyze` ใช้สคริปต์แทน agent
- R2 agent ใน `/int:analyze` ตรวจเฉพาะเนื้อหาที่สคริปต์ตัดสินไม่ได้ และเรียกรอบเดียว ไม่วนส่งตรวจใหม่จนสะอาด
- R3 งานของ `/int:converge` รวมเข้า verifier ใน `/int:verify` โดยยังจับงานที่ขาดก่อน Gate 2 ได้
- R4 คงไว้: Gate 1, Gate 2, เจ้าของตรวจโค้ดก่อนสั่ง test, การตรวจใน context ใหม่, การแนบผลรันจริง
- R5 (เพิ่ม 2027-01-01) กฎขนาดงานใน `int.md` ตรงกับ dev-process ของผู้ประสานงาน: ไม่แน่ใจให้ถาม ไม่เผื่อขนาดใหญ่ไว้ก่อน คงข้อ requirement กำกวมไม่ใช่ S ทิศทางนี้เป็นข้อเสนอของผู้ประสานงาน หม่อนยังไม่ได้ยืนยัน ถามที่ Gate 1
- R6 (เพิ่ม 2027-01-01) จำนวนคนเขียนใน `int.md` เป็น worktree ละหนึ่งคน ตามที่หม่อนอนุญาตเมื่อ 2026-12-09 เงื่อนไข: ใช้ worktree ที่ Orca สร้าง, ห้ามสองงานแก้ไฟล์เดียวกัน, DB กับพอร์ตสำหรับพัฒนาแยกกัน, migration ลง DB กลางทีละครั้งผ่านผู้ประสานงาน, เปิดระบบให้เจ้าของลองทีละงานด้วย compose ชุดเดิม, subagent ที่แก้ไฟล์ได้ยังทำทีละตัว

ขอบเขต: skill `analyze`, `converge`, `verify`, `build`, `flow`, `doctor`, `init`, rule `int.md` กับ `agents.md`, template ของ plan กับ `AGENTS.md`, ไฟล์ Antigravity, `source/`, README, `CLAUDE.md`, `CHANGELOG.md` เฉพาะส่วนที่เกี่ยวกับ analyze, converge, กฎขนาดงาน และกฎจำนวนคนเขียน

ไม่รวม: รวม intent/clarify/plan เป็นคำสั่งเดียว, ลด Constitution check, ย้ายวิธีแยกขั้นงานออกจาก `int.md`, ลด OWASP, ออก version ใหม่, แก้ repo อื่น

repo นี้เป็นต้นทางของมาตรฐาน จึงไม่มี `AGENTS.md` และ `.claude/rules/` ของตัวเอง ใช้กฎจาก `plugins/int/templates/base/.claude/rules/` เหมือน plan ก่อนหน้า
