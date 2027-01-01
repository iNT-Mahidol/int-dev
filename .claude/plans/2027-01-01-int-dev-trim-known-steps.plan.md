# int-dev: ตัดขั้นตอนที่ model ทำได้เองอยู่แล้ว 5 จุด

สถานะ: draft · ขนาด: M · อนุมัติโดย: - · ผู้ขอยืนยัน: Product Owner · Task: -

แก้ process และเครื่องมือของ plugin เดียว ออกใน PR เดียว ไม่มี migration, auth หรือหน้าจอ effort ของ session: high

## Intent

ปัญหา: skill ของ plugin สั่งละเอียดในเรื่องที่ model ทำได้เองหรือสคริปต์ทำได้แน่นอนกว่า ทำให้โหลด context มาก รันคำสั่งเดิมซ้ำ และติ๊ก plan ผิดได้เพราะพึ่งการอ่านคำสั่งยาว

ผลที่ต้องการ (Product Owner สั่งให้ทำครบ 5 จุด):

- R1 `/int:verify` รัน Check กับ Build ครั้งเดียวโดย verifier บนโค้ดล่าสุด แก้โค้ดหลังจากนั้นต้องรันใหม่เหมือนเดิม
- R2 plan เขียนเฉพาะกฎที่ขัด ขอยกเว้น หรือเกี่ยวจริง และไม่เขียน "ไม่มี" ทุกหัวข้อ ผู้อ่านยังแยก "ตรวจแล้วไม่มี" กับ "ลืมตรวจ" ได้ โดย `plan-check.sh`, `TEMPLATE.md` และ analyze ตรงกัน
- R3 `/int:build` ตัดคำสอน debug และคำแนะนำเขียนโค้ดทั่วไป คงกฎ BLOCKED, จำนวนรอบที่ต้องหยุด, หลักฐานผลตรวจ และกฎเฉพาะ INT
- R4 การติ๊ก story, บรรทัด `ผลตรวจ:` และการหาขั้นของงาน ใช้สคริปต์ที่ให้ผลตายตัว ผลมาจากการรันจริงเท่านั้น และสคริปต์ไม่ติ๊ก Gate
- R5 skill `shadcn`, `nextjs-prisma`, `nextjs-better-auth` เหลือส่วนเฉพาะของ INT กับจุดที่พลาดบ่อย มีตารางคง/ย่อ/ตัดพร้อมเหตุผลจากเอกสารทางการ

คงไว้ทุกที่: Gate 1, Gate 2, ผู้ตรวจอิสระใน context ใหม่ 1 รอบ, ผล test จริง, ข้อห้ามความปลอดภัย, test เมื่อเจ้าของสั่งเท่านั้น และใช้ได้ทั้ง Claude Code กับ Antigravity

ขอบเขต: skill `verify`, `plan`, `build`, `analyze`, `flow`, `clarify`, `pr`, `shadcn`, `nextjs-prisma`, `nextjs-better-auth`, `plan-check.sh`, `TEMPLATE.md` ของ plan, กฎที่พูดถึงรูปแบบ plan และเอกสารของมาตรฐานที่อ้างเรื่องเดียวกัน

ไม่รวม: ลดขนาด `int.md` (branch `pcbimon/slim-int-md`), การรองรับ Antigravity (branch `pcbimon/agy-support`), skill อื่น, ออก version, แก้ repo ปลายทาง

repo นี้เป็นต้นทางของมาตรฐาน จึงไม่มี `AGENTS.md` และ `.claude/rules/` ของตัวเอง ใช้กฎจาก `plugins/int/templates/base/.claude/rules/` เหมือน plan ก่อนหน้า

## Clarify

- Q: skill `shadcn` ให้คงไว้ ใช้ของต้นทาง หรือย่อเอง → A: รอ Product Owner เลือก (ข้อ 1 ใน "Gate 1 questions" plan เขียนสิ่งที่ต้องทำของทุกทางเลือกไว้ใน S5)
- Q: R3 ให้คง "จำนวนรอบที่ต้องหยุด" แต่ตรวจแล้ว skill และกฎยังไม่มีตัวเลขนี้ จะกำหนดเท่าไร → A: รอ Product Owner เลือก (ข้อ 2 ใน "Gate 1 questions" ทางเลือกต่างกันแค่ตัวเลขใน S3)

ขนาดยังเป็น M: ทุกคำตอบอยู่ใน plugin เดียวและ PR เดียว
