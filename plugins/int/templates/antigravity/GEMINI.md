# Antigravity only
## กฎ
- `.agents/rules/` และ `.agents/agents/` สร้างจาก `.claude/` ด้วย `/int:init tool=both` ห้ามแก้ตรง แก้ที่ `.claude/` แล้วรัน `/int:init` ใหม่
- ไม่มีคำสั่ง `/int:*` ให้ทำ 5 ขั้นใน `.claude/rules/int.md` เอง หยุดรอ Product Owner ที่ Gate 1 และ Gate 2 ทุกครั้ง
- plan คือ `.claude/plans/<name>.plan.md` ตาม `TEMPLATE.md` ใช้แทน implementation plan ของ Antigravity
## Subagents
- เรียกเฉพาะ subagent ใน `.agents/agents/` เมื่อมีเหตุตาม `.claude/rules/agents.md` ที่เขียนว่า agent Plan ใช้ subagent ในตัวแบบอ่านอย่างเดียว
- กำหนดรูปแบบผลลัพธ์: ไม่เกิน 10 ข้อ มี file:line ห้ามแปะโค้ดหรือ log
## ความปลอดภัย
- ทำตาม deny ใน `.claude/settings.json` ทุกข้อ เพราะ Antigravity ไม่อ่านไฟล์นั้น: ห้ามแตะ `.env` และ `secrets/`, ห้าม `--no-verify`, ห้าม push เข้า main หรือ force push, ห้าม `git reset --hard`, ห้ามลบ volume ของ docker (`docker compose down -v`, `docker volume rm`/`remove`/`prune`, `docker system prune --volumes`)
- คำสั่งถูกปฏิเสธให้เขียน BLOCKED: <เหตุผล> แล้วหยุด ห้ามลองซ้ำ
## Session
- งาน L: เปิด conversation ใหม่ก่อนลงมือทุก milestone (หลัง Gate 1 และหลัง Gate 2 ของ milestone ก่อน) แล้วเริ่มจาก plan ในไฟล์
- เริ่มจาก story แรกใน plan ที่ยังไม่ติ๊ก (ข้าม `- [!]`) story ครบแต่ `T-M<n>` ไม่ติ๊กคือรอเจ้าของตรวจ ห้ามเขียน test ก่อนเจ้าของสั่ง
