# Changelog

## 0.4.0

- เอา ECC และ ck ออกทั้งหมด template เปิดแค่ `int@int-dev` และปิด superpowers
- `source/10` เขียนใหม่: วงจร 5 ขั้น, ขนาด S/M/L, Gate 1/Gate 2, test ก่อนตามชนิดงาน, coverage 80%, กฎทำผิดสองครั้ง
- `.claude/rules/int.md` เขียนใหม่ เพิ่ม `.claude/rules/agents.md` แทน `ecc-agents.md`
- เพิ่ม agent `int:reviewer`, `int:security-reviewer`, `int:screenshot-verdict`
- `settings.json` เพิ่ม deny ของ Edit/Write `.env`, `secrets/`, `--no-verify`, push เข้า main, force push, `git reset --hard`
- เพิ่ม `.claude/plans/completed/`
- `/int:init` ไม่คัด rules ของ ECC
- `/int:doctor` ตรวจของเหลือจาก ECC, ขนาด CLAUDE.md / AGENTS.md / plan และรูปแบบบรรทัด story เลิกตรวจ `design-quality.md`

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
