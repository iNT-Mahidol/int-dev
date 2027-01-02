# Antigravity only
## กฎ
- `.agents/` สร้างจาก `.claude/` ด้วย `/int:init tool=both` ห้ามแก้ตรง แก้ที่ `.claude/` แล้วรัน `/int:init` ใหม่
- ใช้ `/int:*` จาก plugin `int` (หรือทำ 5 ขั้นใน `.claude/rules/int.md`) หยุดรอ PO ที่ Gate 1, Gate 2 ทุกครั้ง
- plan คือ `.claude/plans/<name>.plan.md` ตาม `TEMPLATE.md` ใช้แทน implementation plan ของ Antigravity
## แปลค่าคำสั่ง /int:*
- `${CLAUDE_PLUGIN_ROOT}` = โฟลเดอร์เหนือ `SKILL.md` สองชั้น
- `$ARGUMENTS` = ข้อความหลังคำสั่ง
- `Plan`/`Explore` = `research` · `general-purpose` = `self` · `AskUserQuestion` = `ask_question`
- `/code-review`, `/security-review` = เรียก `research` อ่าน diff ตาม "ข้อตรวจตอน review" ใน `int.md` (security ใช้ `int:owasp-top-10`)
## Subagents
- ใช้ subagent ใน `.agents/agents/` ตาม `.claude/rules/agents.md` ผลไม่เกิน 10 ข้อ มี `file:line` ห้ามแปะโค้ด/log
## ความปลอดภัย
- `.agents/hooks.json` (`int-guard`) บังคับ deny จาก `.claude/settings.json` และกันคำสั่งค้นทั้งโฟลเดอร์ (ใช้ `git grep`)
- ถูกปฏิเสธให้เขียน `BLOCKED: <เหตุผล>` แล้วหยุด ห้ามลองซ้ำ
## Session
- งาน L: เปิด conversation ใหม่ทุก milestone แล้วเริ่มจาก story แรกที่ไม่ติ๊ก (ข้าม `- [!]`) ห้ามเขียน test ก่อนเจ้าของสั่ง
