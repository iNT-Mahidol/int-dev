# Changelog

## 0.3.0

- `.claude/rules/int.md` เพิ่ม "รูปแบบการถาม" ที่ Gate 1 และ "คนเขียนทีละคน" (1 repo เขียนได้ทีละ session, subagent ที่แก้ไฟล์ทำทีละตัว, ห้าม git worktree)
- มาตรฐานหัวข้อ "ทำงานคู่ขนาน" เลิกแนะนำ `claude --worktree` เปลี่ยนเป็นแยกงานคู่ขนานคนละ repo

## 0.2.0

- เพิ่ม `.claude/rules/ecc-agents.md`: subagent ของ ECC และ effort ในแต่ละระยะ
- `/int:doctor` ตรวจว่ามี `.claude/rules/ecc-agents.md`

## 0.1.0

- เพิ่ม marketplace `int-dev` และ plugin `int`
- เพิ่ม `/int:init` สำหรับวางไฟล์มาตรฐาน INT ลงในโปรเจกต์
- เพิ่ม `/int:doctor` สำหรับตรวจว่าโปรเจกต์ยังตรงมาตรฐาน
- เพิ่ม template ของ base, docs, stack Next.js และ design profile ของ INT
