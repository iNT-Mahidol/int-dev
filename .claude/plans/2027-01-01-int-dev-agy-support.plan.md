# int-dev: ใช้กับ Antigravity CLI (agy) ได้ครบ และแก้ปัญหาที่เจอตอนอัปเดต 0.37.0

สถานะ: draft · ขนาด: M · อนุมัติโดย: - · ผู้ขอยืนยัน: หม่อน · Task: Item 413

ตรงกับแถว M "อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process": แก้กฎ template สคริปต์ และคู่มือของ plugin เดียวใน PR เดียว ไม่มี migration, auth หรือหน้าจอ effort ของ session: high

## Intent

ปัญหา: คนที่เปิด repo ด้วย agy ได้กฎไม่ครบ ไม่รู้ว่าใช้คำสั่ง `/int:*` ได้ และข้อห้ามสำคัญเป็นแค่ข้อความ ส่วนการอัปเดต 0.37.0 ในหลาย repo เจอขั้นตอนที่ผิดหรือเตือนเกินจริง 4 เรื่อง

ผลที่ต้องการ (หม่อนยืนยันผ่านผู้ประสานงาน):

- R1 agy โหลดกฎของ int ได้ครบทุกไฟล์โดยไม่เกินเพดาน และ `/int:doctor` เตือนเมื่อไฟล์กฎเกินเพดาน
- R2 คำสั่ง `/int:*` ใช้ใน agy ได้ `GEMINI.md` ไม่บอกว่าไม่มีคำสั่งเหล่านี้ และมีวิธีติดตั้งกับอัปเดต plugin ใน agy
- R3 ข้อห้ามสำคัญถูกบล็อกจริงใน agy: อ่าน `.env` และ `secrets/`, force push, push เข้า main, `--no-verify`, `git reset --hard`, ลบ docker volume
- R4 ขั้นอัปเดต plugin ไม่พาไปอัปเดตผิด workspace
- R5 `/int:init` ไม่นับ hook ที่แค่พูดถึง `settings.json` ในคอมเมนต์เป็นการห้ามเขียนไฟล์นั้น
- R6 `/int:doctor` ข้อ 12 ใส่ข้อยกเว้นได้สำหรับ repo ที่ไม่ใช้โครง domains
- R7 การรวม `settings.json` ไม่เพิ่มการอนุญาตคำสั่ง e2e ใน repo ที่ไม่มี script นี้

ขอบเขต: skill `init` กับ `doctor`, `T/antigravity/`, `T/base/.claude/rules/int.md` เท่าที่ R6 ต้องใช้, `source/10-claude-project-standard.md`, README, `CLAUDE.md`, `OPEN-QUESTIONS.md`, `CHANGELOG.md`

ไม่รวม: ออก version, แก้ repo อื่น, แก้ตัว Claude Code หรือ agy, เปลี่ยนพฤติกรรมของ Claude Code, เพิ่ม context ที่ Claude Code โหลดทุก session

repo นี้เป็นต้นทางของมาตรฐาน จึงไม่มี `AGENTS.md` และ `.claude/rules/` ของตัวเอง ใช้กฎจาก `plugins/int/templates/base/.claude/rules/` เหมือน plan ก่อนหน้า

ตัวย่อ: `T/` = `plugins/int/templates/`, `K/` = `plugins/int/skills/`

### ผลยืนยันก่อนเขียน plan (2027-01-01, agy 1.6.5, Claude Code 2.1.357, ทดลองในโฟลเดอร์ชั่วคราว)

- R1 จริง: ไฟล์กฎถูกตัดที่ 24,000 bytes แบ่งเป็นสองไฟล์แล้วหัวข้อ "ห้าม" โหลดครบ กฎ always_on รวมราว 58 KB ยังโหลดเต็ม ราว 66 KB มีไฟล์เหลือแค่ path
- R2 จริง: agy ไม่แทนค่า `${CLAUDE_PLUGIN_ROOT}` และ `$ARGUMENTS` แต่เห็น path ของ SKILL.md กับข้อความหลังคำสั่ง เมื่อ `GEMINI.md` บอกวิธีแปลค่า `/int:doctor` รันจบได้ และ `/int:analyze` รันสคริปต์กับส่งงานให้ subagent `research` ได้ (หยุดก่อนได้ผลตรวจเพราะหมดเวลาที่ตั้งไว้) `agy plugin install https://github.com/iNT-Mahidol/int-dev` ติดตั้งได้ และรันซ้ำจาก URL ของโฟลเดอร์ plugin แล้วแทนที่ชุดเดิม การชี้ด้วย `plugins.json` ใช้ไม่ได้
- R3 ทำได้: `.agents/hooks.json` แบบ `PreToolUse` บล็อก `read_file` และ `run_command` ได้จริง แม้ใช้ `--dangerously-skip-permissions`, เปิดจากโฟลเดอร์ย่อย หรือเรียกผ่าน subagent hook ต้องดูเฉพาะ `toolCall.args` เพราะ payload มีข้อความของผู้ใช้ปนมาด้วย และ hook ที่พังจะปล่อยผ่าน (fail open) ตามคู่มือ
- R4 จริง สาเหตุอยู่ใน Claude Code: `claude plugin update --scope project` (และ `local`) เลือก entry แรกของ repo เดียวกันใน `installed_plugins.json` ไม่ใช่ entry ของโฟลเดอร์ที่รัน ถ้า repo นั้นไม่มี entry จะไปอัปเดต entry ของ repo อื่น คำแนะนำเดิมใน README ให้รันจาก path หลักใช้ไม่ได้ และ `install` ซ้ำไม่เปลี่ยนรุ่น วิธีที่ได้ผลคือ `uninstall` แล้ว `install` ในโฟลเดอร์นั้น
- R5 จริง: hook ที่มีแค่บรรทัดคอมเมนต์ `# wired from .claude/settings.json` ถูกนับเป็น "ถูกห้ามเขียน"
- R6 จริง: repo nextjs ที่ไม่ใช้ชุด check ได้ `MISSING` 9 บรรทัดและ `SCRIPT-MISSING` 7 บรรทัด และบรรทัด override ใน `AGENTS.md` ไม่มีผล
- R7 จริง: `package.json` ที่ไม่มี script e2e ได้ `Bash(pnpm test:e2e)` และ `Bash(pnpm test:e2e *)` เพิ่มหลังรวม

## Clarify

หม่อนตอบผ่านผู้ประสานงาน 2027-01-01

- Q: (R3) ตัวบล็อกใน agy ห้ามอะไรบ้าง → A: ใช้รายการ deny เดิมใน `.claude/settings.json` ของแต่ละ repo ไม่ทำรายการชุดที่สอง (หม่อน 2027-01-01)
- Q: (R3) คำสั่งค้นทั้งโฟลเดอร์ที่อ่านโดน `.env` เช่น `grep -r` → A: กันด้วย แล้วบอกให้ใช้ `git grep` แทน (หม่อน 2027-01-01)
- Q: (R6) repo ที่ไม่ใช้โครง domains ยกเว้น doctor ข้อ 12 แบบไหน → A: ยกเว้นทั้งชุดด้วยบรรทัดเดียวใน `AGENTS.md` พร้อมเหตุผล และ `/int:init` ไม่วางสคริปต์ชุดนี้ให้ (หม่อน 2027-01-01)
