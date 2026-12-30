# int-dev: เจ้าของรีวิวโค้ดและตรวจบนเครื่องก่อนเขียน test, e2e ตอน release และระบบ version

สถานะ: draft · ขนาด: M · อนุมัติโดย: - · ผู้ขอยืนยัน: หม่อน · Task: Item 382 (task_697c944f943c)

ตรงกับแถว M "อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process": แก้เอกสารมาตรฐาน skill และแม่แบบใน plugin เดียว ไม่แตะระบบหรือข้อมูลจริง effort ของ session: high

## Intent

คำสั่งของหม่อน (คำต่อคำ, 2026-12-30):

- "ฉันอยากปรับกระบวนการเทส ไม่ให้ถี่ต่อ story และแรับกระบวนส่งโค้ให้ฉันตรวจบนเครื่องก่อน แบบสร้าง docker compose ไม่สร้าง container จำนวนมาก และรัน e2e เมื่อต้องการ release ใหม่ สร้างระบบ version ด้วย ใน dev process และ int-dev"
- "รีวิวการทำงานโค้ด ให้มีการเขียนคำอธิบายแต่ละ method ที่เรียกใช้ input return อะไร และปรับให้ฉันรีวิวโค้ด แล้วค่อยสร้าง เทส"

ปัญหา:

- `/int:build` รัน Check, Test, Build ทุก story, `/int:verify` รันอีกอย่างน้อยหนึ่งรอบ แล้ว hook ตอน push รันซ้ำอีกรอบ
- stack `wp-theme` และ `wp-plugin` ตั้ง `test` เป็น `pnpm e2e:quiet` จึงรัน e2e ทุก story และทุก push
- เจ้าของเห็นงานครั้งแรกเป็น findings กับผลรันที่ Gate 2 ไม่มีขั้นอ่านโค้ดหรือเปิดระบบเองก่อน push และตอนนั้น test เขียนไปแล้ว
- มาตรฐานไม่พูดถึง docker compose ของโปรเจกต์ compose ที่ไม่มี `name:` ใช้ชื่อโฟลเดอร์เป็นชื่อชุด ทุก worktree จึงได้ container และ volume ชุดใหม่
- ไม่มีขั้นออก release: ไม่มีกติกาเลข version, CHANGELOG หรือ tag

ผลที่ต้องการ (R# เต็มอยู่ในหัวข้อ Requirements หลัง clarify):

- R1 ไม่รัน test ทุก story
- R2 ก่อน push/PR เจ้าของเปิดระบบตรวจเองบนเครื่อง
- R3 docker compose ชุดเดียวต่อโปรเจกต์ ใช้ซ้ำได้ ปิดหรือล้างโดยไม่ลบข้อมูลโดยไม่ตั้งใจ
- R4 e2e เฉพาะตอนเตรียม release
- R5 ระบบ version ของโปรเจกต์ที่ใช้ int-dev: เลข version, บันทึกการเปลี่ยนแปลง, ขั้นออก release
- R6 method มีคำอธิบายว่าทำอะไร รับอะไร คืนอะไร
- R7 เขียนโค้ดเสร็จ → เจ้าของรีวิวโค้ด → จึงเขียนไฟล์ test

ขอบเขต: `source/`, `plugins/int/templates/`, `plugins/int/skills/`, README, CLAUDE.md, version และ CHANGELOG ของ plugin ทุก stack ที่รองรับ

ไม่รวม: แก้โปรเจกต์จริง (แต่ละ repo รับเองตอนรัน `/int:init`), dev-process นอก repo (มีรายการท้าย plan ให้ผู้ประสานงานแก้), deploy production

ค้างรอคำตอบ:

- [NEEDS CLARIFICATION: เจ้าของรีวิวโค้ดและเปิดระบบดูในรอบไหน รวมจุดเดียวหรือแยก]
- [NEEDS CLARIFICATION: คำอธิบาย method อยู่ที่ไหน และครอบ method ไหนบ้าง]
- [NEEDS CLARIFICATION: compose ที่ใช้ตรวจมีทั้งระบบหรือเฉพาะบริการประกอบ]
- [NEEDS CLARIFICATION: release หนึ่งครั้งคืออะไรเทียบกับ PR]
- [NEEDS CLARIFICATION: hook ตอน push ยังรัน test หรือไม่]
