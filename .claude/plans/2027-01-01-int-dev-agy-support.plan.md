# int-dev: ใช้กับ Antigravity CLI (agy) ได้ครบ และแก้ปัญหาที่เจอตอนอัปเดต 0.37.0

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2027-01-01 · ผู้ขอยืนยัน: หม่อน · Task: Item 413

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

ขอบเขต: skill `init` กับ `doctor`, `T/antigravity/`, `source/10-claude-project-standard.md`, README, `CLAUDE.md`, `OPEN-QUESTIONS.md`

ไม่รวม: ออก version, แก้ repo อื่น, แก้ตัว Claude Code หรือ agy, เปลี่ยนพฤติกรรมของ Claude Code, เพิ่ม context ที่ Claude Code โหลดทุก session

repo นี้เป็นต้นทางของมาตรฐาน จึงไม่มี `AGENTS.md` และ `.claude/rules/` ของตัวเอง ใช้กฎจาก `plugins/int/templates/base/.claude/rules/` เหมือน plan ก่อนหน้า

ตัวย่อ: `T/` = `plugins/int/templates/`, `K/` = `plugins/int/skills/`, `STD` = `source/10-claude-project-standard.md` เลขบรรทัดอ้าง commit `cf25eee`

### ผลยืนยันก่อนเขียน plan (2027-01-01, agy 1.6.5, Claude Code 2.1.357, ทดลองในโฟลเดอร์ชั่วคราว)

- R1 จริง: ไฟล์กฎถูกตัดที่ 24,000 bytes แบ่งเป็นสองไฟล์แล้วหัวข้อ "ห้าม" โหลดครบ กฎ always_on รวมราว 60,000 bytes ยังโหลดเต็ม ราว 70,000 bytes มีไฟล์เหลือแค่ path
- R2 จริง: agy ไม่แทนค่า `${CLAUDE_PLUGIN_ROOT}` และ `$ARGUMENTS` แต่เห็น path ของ SKILL.md กับข้อความหลังคำสั่ง เมื่อ `GEMINI.md` บอกวิธีแปลค่า `/int:doctor` รันจบ ส่วน `/int:analyze` ส่งงานให้ subagent `research` ได้ แต่หยุดก่อนได้ผลเพราะหมดเวลาที่ตั้ง `agy plugin install https://github.com/iNT-Mahidol/int-dev` ติดตั้งได้ และติดตั้งซ้ำแทนที่ชุดเดิม
- R3 ทำได้: `.agents/hooks.json` แบบ `PreToolUse` บล็อก `read_file` และ `run_command` ได้จริง แม้ข้ามการขออนุญาต เปิดจากโฟลเดอร์ย่อย หรือเรียกผ่าน subagent payload มีข้อความของผู้ใช้ปนมา จึงดูเฉพาะ `toolCall` และ hook ที่พังจะปล่อยผ่านตามคู่มือ ต้นแบบสคริปต์ที่อ่าน deny จาก `settings.json` ตัดสินถูก 96 กรณี และใน agy จริงบล็อก `grep -rn`, `git reset --hard`, `docker volume rm`, `git push origin main` กับกรณีไฟล์สคริปต์หาย ส่วน `git grep` กับ `cat .env.example` ผ่าน agy ไม่มีเครื่องมือค้นไฟล์ในตัว
- R4 จริง สาเหตุอยู่ใน Claude Code: `claude plugin update --scope project` (และ `local`) เลือก entry แรกของ repo เดียวกันใน `installed_plugins.json` ไม่ใช่ entry ของโฟลเดอร์ที่รัน ถ้า repo นั้นไม่มี entry จะไปอัปเดต entry ของ repo อื่น คำแนะนำเดิมใน README ใช้ไม่ได้ วิธีที่ได้ผลคือ `uninstall` แล้ว `install` ในโฟลเดอร์นั้น
- R5 จริง: hook ที่มีแค่บรรทัดคอมเมนต์ `# wired from .claude/settings.json` ถูกนับเป็น "ถูกห้ามเขียน"
- R6 จริง: repo nextjs ที่ไม่ใช้ชุด check ได้คำเตือน 16 บรรทัด และบรรทัด override ใน `AGENTS.md` ไม่มีผล
- R7 จริง: `package.json` ที่ไม่มี script e2e ได้ `Bash(pnpm test:e2e)` และ `Bash(pnpm test:e2e *)` เพิ่มหลังรวม

## Clarify

หม่อนตอบผ่านผู้ประสานงาน 2027-01-01

- Q: (R3) ตัวบล็อกใน agy ห้ามอะไรบ้าง → A: ใช้รายการ deny เดิมใน `.claude/settings.json` ของแต่ละ repo ไม่ทำรายการชุดที่สอง (หม่อน 2027-01-01)
- Q: (R3) คำสั่งค้นทั้งโฟลเดอร์ที่อ่านโดน `.env` เช่น `grep -r` → A: กันด้วย แล้วบอกให้ใช้ `git grep` แทน (หม่อน 2027-01-01)
- Q: (R6) repo ที่ไม่ใช้โครง domains ยกเว้น doctor ข้อ 12 แบบไหน → A: ยกเว้นทั้งชุดด้วยบรรทัดเดียวใน `AGENTS.md` พร้อมเหตุผล และ `/int:init` ไม่วางสคริปต์ชุดนี้ให้ (หม่อน 2027-01-01)

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate 1, Gate 2, merge, release เป็นของคน | ✅ คงเดิม งานนี้ไม่ออก version |
| ไม่มีโค้ดก่อน Gate 1 | ✅ มีแต่ไฟล์ plan ต้นแบบอยู่นอก repo |
| เจ้าของตรวจโค้ดก่อนสั่ง test | ✅ ไฟล์ test เขียนใน T-M1 เท่านั้น |
| ขนาดงาน | ✅ M: plugin เดียว PR เดียว ไม่มี migration, auth หรือหน้าจอ |
| โครง plan, ทุก R# มี story, ไม่เกิน 40 KB | ✅ |
| คนเขียนทีละคน | ✅ session เดียว ทำ story ตามลำดับ |
| ข้อตรวจตอน review | ✅ ไม่มี secret หรือข้อมูลส่วนบุคคล repo เป็น public จึงลบชื่อ repo อื่นที่ค้างใน README ใน S6 |
| ห้ามลดความเข้มของ check | ✅ S9 เปิดให้ยกเว้นได้ตามที่เจ้าของตัดสินใน Clarify ต้องมีเหตุผลใน `AGENTS.md` และ doctor แสดงทุกครั้ง |
| Corporate Identity | ✅ ไม่มีหน้าจอ |
| ห้าม push main, force push, `--no-verify` | ✅ |
| กฎของ repo: "Do not add hooks or commands" (`CLAUDE.md`) | ✅ plugin ไม่มี hook เพิ่ม ไฟล์ `.agents/hooks.json` วางใน repo ปลายทางสำหรับ agy เท่านั้น ให้เจ้าของยืนยันที่ Gate 1 ข้อ 1 |
| ไม่เพิ่ม context ที่ Claude Code โหลดทุก session | ✅ ไม่แก้ `T/base/.claude/rules/` และ `T/base/CLAUDE.md`, `T/base/AGENTS.md` |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ✅ bash + jq ที่ init ใช้อยู่แล้ว |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่มีตาราง |
| ทดสอบแบบ integration ก่อน | ✅ รันสคริปต์จริงกับโปรเจกต์ตัวอย่างในโฟลเดอร์ชั่วคราว และลองใน agy จริง |

### Complexity Tracking

ไม่มี

## ผลกระทบต่อ data model

ไม่มี

## ระดับข้อมูล

ไม่มี

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `K/init/antigravity.sh`, doctor ข้อ 11 | ทุกไฟล์ใน `.agents/rules/` ไม่เกิน 24,000 bytes หลังขยาย include และ doctor เตือนเมื่อแบ่งไม่ได้หรือกฎ always_on รวมเกิน 60,000 bytes |
| R2 | `T/antigravity/GEMINI.md`, README, `STD` | บอกวิธีใช้ ติดตั้ง และอัปเดต plugin ใน agy พร้อมผลลองจริงรายคำสั่ง |
| R3 | `.agents/hooks.json`, `.agents/scripts/int-guard.sh` ของ repo ปลายทาง | บล็อกตาม `permissions.deny` ของ repo นั้น อ่านรายการไม่ได้หรือสคริปต์ล้มให้ปฏิเสธพร้อมเหตุผล |
| R4 | README, doctor ข้อ 2 | ขั้นอัปเดตที่ได้ผลใน worktree และ doctor ตรวจรุ่นของ entry ของโฟลเดอร์นี้ |
| R5 | `K/init/merge-settings.sh` | ไม่นับคอมเมนต์ใน hook |
| R6 | init, doctor ข้อ 12 | `> override: int-checks <เหตุผล>` ใน `AGENTS.md` ยกเว้นทั้งชุด |
| R7 | init ข้อ 4 | ไม่เพิ่ม allow ของ e2e เมื่อ `package.json` ไม่มี script นั้น |

## ตัวบล็อกใน agy (R3)

`.agents/hooks.json` มี key `int-guard` แบบ `PreToolUse` matcher `*` เรียก `.agents/scripts/int-guard.sh` สคริปต์อ่านเฉพาะ `toolCall` กับ `cwd` จาก payload

| กฎใน `permissions.deny` | แปลงเป็น |
| --- | --- |
| `Bash(...)`, `Bash(x:*)`, `Bash` | เทียบ `CommandLine` ของ `run_command` ทีละคำสั่งย่อย (แยกที่ `;`, `&`, `\|`, วงเล็บ, backtick, ขึ้นบรรทัด) หลังตัดเครื่องหมายคำพูด ตัวนำหน้า (`sudo`, `env`, `VAR=ค่า`, `time`, `nohup`, `nice`, `timeout`, `command`, `exec`, `stdbuf`, `bash`/`sh`/`zsh`/`dash` ที่มี `-c` และคำของ shell เช่น `then`, `do`) และ option ของ git ก่อนคำสั่งย่อย เช่น `git -C x` |
| `Read(...)`, `Read` | `read_file` และชื่อไฟล์ใน `run_command` |
| `Edit(...)`, `Write(...)`, `MultiEdit(...)` | `write_file`, `edit_file` และปลายทางของ `>` |
| แบบอื่น เช่น `WebFetch(...)`, `mcp__...`, `Agent(...)`, `Skill(...)` | แปลงไม่ได้ `antigravity.sh` พิมพ์ `WARN agy-deny-unmapped <กฎ>` ให้เห็นทั้งใน init และ doctor ข้อ 11 |

**เมื่อล้ม** ปฏิเสธทุกเครื่องมือพร้อมเหตุผลที่บอกวิธีแก้: ไม่มี `jq`, ไม่มีหรืออ่าน `.claude/settings.json` ไม่ได้, ไม่มีรายการ deny, payload ไม่มีชื่อเครื่องมือหรือ `CommandLine` ส่วนกรณีไม่มี bash ไม่มีไฟล์สคริปต์ หรือสคริปต์จบด้วย error คำสั่งใน `hooks.json` ต่อ `|| echo '{"decision":"deny",...}'` ไว้ กรณีเดียวที่ปล่อยผ่านคือ hook ทำงานเกิน `timeout` เพราะ agy ปล่อยเอง (สคริปต์ใช้ราว 0.06 วินาที ตั้ง timeout 10 วินาที)

**อ่าน `.env` ผ่าน shell**: ทุกคำในคำสั่งที่ตรงกฎ `Read` ถูกบล็อก ยกเว้นคำสั่งที่ไม่พิมพ์เนื้อไฟล์เท่านั้น: `ls`, `test`, `[`, `echo`, `printf`, `stat`, `touch`, `chmod`, git เฉพาะ `add`, `rm`, `check-ignore`, `commit`, `status`, `ls-files` และค่าของ `--env-file` จึงบล็อก `git show HEAD:.env`, `git config -f .env -l` และ `docker compose exec app cat .env` ยกเว้นอีกอย่างเดียว (หม่อนอนุมัติ 2 ม.ค. 2027): คำค้นของ `grep`, `rg`, `git grep` (คำแรกที่ไม่ใช่ option หรือค่าของ `-e`/`--regexp`) ไม่นับเป็นชื่อไฟล์ เช่น `git grep -n process.env` ผ่าน ใช้เฉพาะเมื่อแน่ใจว่าเป็นคำค้น: ถ้าคำสั่งมี `$(…)`, backtick, `xargs` หรือ `parallel`, มี option ที่ตัวบล็อกไม่รู้จัก, หรือมี wildcard หรือตัวแปรที่ไม่ใส่เครื่องหมายคำพูดตรงคำนั้นหรือก่อนหน้า ให้ตรวจทุกคำเหมือนเดิม ค่าของ `-f`, `--file`, `-g` ตรวจเสมอ กฎ deny อื่นมีผลเท่าเดิม ต้นทางของ `<` ตรวจเสมอ คำสั่งที่มี `xargs` ไม่ใช้ข้อยกเว้นนี้ wildcard เช่น `.e*` ให้ขยายจริงใน `cwd` แล้วเทียบ

**ค้นทั้งโฟลเดอร์**: บล็อก `grep`/`egrep`/`fgrep` ที่มี `-r`, `-R`, `--recursive`, `--dereference-recursive`, `-d`, `--directories` (รวมแบบย่อและแบบติดกัน เช่น `-rn`), `rgrep`, `ack`, `ag`, `rg` ที่มี `-.`, `--hidden`, `-u`, `--unrestricted`, `--no-ignore*` และ `git grep` ที่มี `--no-index` หรือ `--no-exclude-standard` รวมถึงการส่งรายชื่อไฟล์ให้คำสั่งอ่าน: `find` ที่มี `-exec`, `-execdir`, `-ok`, `-okdir` และ `xargs` เมื่อคำสั่งที่เรียกเป็นตัวอ่านเนื้อไฟล์ (`grep` ทุกแบบ, `rg`, `cat`, `tac`, `head`, `tail`, `less`, `more`, `sed`, `awk`, `nl`, `cut`, `sort`, `strings`, `xxd`, `od`, `base64` หรือ shell) เหตุผลที่ตอบบอกให้ใช้ `git grep` (`--untracked` อย่างเดียวใช้ได้เพราะยังเคารพ `.gitignore`) เครื่องมือชื่อ `*grep*`, `find*`, `codebase_search*` ที่ agy อาจเพิ่มภายหลังถูกบล็อกด้วย

**ข้อความที่พิมพ์เข้า terminal** (`manage_task` หรือ `send_command_input` ที่มี `Input`): ตรวจเหมือน `CommandLine` CR และปุ่ม control ถือเป็นการขึ้นคำสั่งใหม่ ข้อความว่างหรือมีแต่ปุ่ม control ผ่าน

**ข้อจำกัดที่เขียนในเอกสารตรงๆ**: กันสคริปต์หรือโปรแกรมที่เปิด `.env` เองไม่ได้ (เช่น `python x.py`, `docker compose config`, container ที่ mount โฟลเดอร์), ปล่อยผ่านเมื่อ hook ทำงานเกิน timeout, กันชื่อไฟล์ที่จงใจอำพราง (เช่น `.{env,x}`, ตัวแปร, base64) ไม่ได้, กัน `git push` เปล่าๆ ตอนอยู่บน main ไม่ได้เพราะรายการ deny เดิมอนุญาต (lefthook `no-main` กันให้), agent ที่แก้ไฟล์ได้แก้ตัวบล็อกเองได้ (doctor ข้อ 11 เห็นเป็น `DIFF`) ข้อความ commit ที่มี `;` ตามด้วยคำสั่งต้องห้ามจะถูกบล็อกเกิน และข้อความที่พิมพ์เข้า terminal เทียบ path จากราก workspace เพราะไม่รู้โฟลเดอร์ของ terminal

## Milestone M1: agy ใช้ได้ครบ และขั้นอัปเดตถูกต้อง

Check ของ repo นี้ = `claude plugin validate --strict plugins/int`, `claude plugin validate --strict .` และ `diff` ทุกบรรทัดในหัวข้อ Verify ของ `CLAUDE.md` ไม่มี Build แก้ `STD` ก่อนไฟล์ใน `T/` ใน commit เดียวกัน "โปรเจกต์ตัวอย่าง" = โฟลเดอร์ชั่วคราวนอก repo ที่ `git init` แล้วคัด `T/base/` ลงไป agy ใช้ `HOME` ชั่วคราวเมื่อ `agy plugin install`

- [x] **S1 แบ่งไฟล์กฎที่เกินเพดานของ agy** (M) (R1) ทดสอบแยก: รัน `antigravity.sh` กับโปรเจกต์ตัวอย่าง แล้ว (ก) `wc -c .agents/rules/*` นับรวมไฟล์ที่ include (ข) ต่อเนื้อ `int.md` กับ `int-2.md` แล้ว `diff` กับ `.claude/rules/int.md` (ค) ถาม agy ว่าเห็นบรรทัดสุดท้ายของหัวข้อ "ห้าม" ไหม (ง) ทำไฟล์กฎที่หัวข้อเดียวยาว 25,000 bytes กับกฎ always_on รวม 61,000 bytes แล้วรัน `doctor.sh` (จ) ตัด `int.md` ให้สั้นกว่าเพดานแล้วรัน `doctor.sh` Done: (ก) ไม่มีไฟล์เกิน 24,000 (ข) เนื้อครบไม่ซ้ำ (ค) เห็น และไม่มีไฟล์ `TRUNCATED` (ง) ได้ `WARN agy-rule-too-large` และ `WARN agy-rules-total` (จ) ได้ `EXTRA .agents/rules/int-2.md` และตารางข้อ 11 บอกให้ลบได้เพราะเป็นไฟล์ที่สคริปต์สร้าง
  - ไฟล์: `K/init/antigravity.sh`, `K/doctor/SKILL.md` (ตารางข้อ 11), `K/init/SKILL.md:140`, `STD:453`, README หัวข้อ Antigravity
  - ตาม: `K/init/antigravity.sh:27-42` ไฟล์ที่ไม่เกินยังใช้ `@[ชื่อ](path)` แบบเดิม ไฟล์ที่เกินตัดตามหัวข้อ `## ` เป็น `<ชื่อ>.md`, `<ชื่อ>-2.md`, … เนื้อคัดลอก frontmatter เดียวกัน นับ byte ด้วย `LC_ALL=C` ชื่อไฟล์แรกคงเดิม repo เดิมจึงไม่มีไฟล์ซ้ำตอนเริ่มแบ่ง ส่วนที่เกินเมื่อกฎสั้นลงให้ doctor แยกด้วยข้อความ `สร้างจาก .claude/rules/` ใน description
  - ไม่ทำ: แบ่ง `.claude/rules/int.md` ต้นฉบับ หรือแก้ที่อ้าง path นี้
  - ผลตรวจ: validate 2/2, diff 12/12; (ก) max 23,362 bytes (ข) diff=0 (ค) agy 1.6.5 เห็นบรรทัดสุดท้ายและไม่มี TRUNCATED (ง) WARN agy-rule-too-large (25211) + WARN agy-rules-total (70144) (จ) EXTRA .agents/rules/int-2.md (generated)
- [x] **S2 ตัวบล็อกใน agy ตามรายการ deny ของ repo** (M) (R3) ทดสอบแยก: ในโปรเจกต์ตัวอย่าง ส่ง payload เข้าคำสั่งใน `hooks.json` ด้วยทุกกรณี `block`/`allow` ของ `K/init/deny.test.sh`, อ่านและแก้ `.env`, `secrets/k.txt`, `.env.example`, กรณีล้มทุกข้อในหัวข้อ "เมื่อล้ม", และ deny `WebFetch(domain:x)` แล้วลองใน agy จริง 6 เรื่องของ R3 กับกรณีไฟล์สคริปต์หาย รัน `antigravity.sh` และ `doctor.sh` กับ repo ที่มี `.agents/hooks.json` ของตัวเอง และทำขั้นของโหมด `overwrite=unchanged` กับ repo นั้น Done: ผลตรงทุกกรณี, ทุกกรณีล้มได้ `deny` พร้อมเหตุผล, เห็น `WARN agy-deny-unmapped`, hook เดิมของ repo ยังอยู่ doctor ไม่ขึ้น `DIFF` เมื่อ key `int-guard` ตรง และโหมด `overwrite=unchanged` ติดตั้งตัวบล็อกให้
  - ไฟล์: `K/init/int-guard.sh` (ใหม่), `K/init/antigravity.sh` (คัดสคริปต์ และรวม key `int-guard` เข้า `.agents/hooks.json` ด้วย jq), `K/init/SKILL.md:134-140` (คัด `.agents/hooks.json` ของโปรเจกต์เข้า staging ก่อนรัน) `:24-29` (`.agents/hooks.json` ใช้การรวมแบบเดียวกับ `settings.json` ไม่ใช่เงื่อนไขทับ) และ `:320`, `K/doctor/doctor.sh` ข้อ 11 (เทียบ `hooks.json` ที่สคริปต์รวมจากไฟล์ของโปรเจกต์ จึงต่างเฉพาะเมื่อ key `int-guard` ต่าง), `K/doctor/SKILL.md` ข้อ 11, `STD:283-284,455`, README ข้อจำกัดของ Antigravity, `CLAUDE.md` (Layout และกฎ hooks ตาม Gate 1 ข้อ 1)
  - ตาม: `K/init/antigravity.sh` ส่วนที่คัด `plan-check.sh`, การเทียบ pattern ใน `K/init/deny.test.sh:15-23`
  - ไม่ทำ: การค้นทั้งโฟลเดอร์และชื่อไฟล์ใน shell (S3), อ่าน `settings.local.json`
  - ผลตรวจ: validate 2/2, diff 12/12; hook payload 109/109 (42 ms/call, แก้บั๊ก in-place write ใน antigravity.sh แล้ว); agy 1.6.5 live บล็อกทั้ง 7 ข้อ (รวมลบ int-guard.sh เห็นข้อความ denied จาก pre-tool hook) และอ่าน .env.example ได้
- [x] **S3 กันอ่าน `.env` ผ่าน shell และการค้นทั้งโฟลเดอร์** (M) (R3) ทดสอบแยก: ส่ง payload ตามหัวข้อ "อ่าน `.env` ผ่าน shell" และ "ค้นทั้งโฟลเดอร์" ครบทุกรูปแบบ รวม `echo $(<.env)`, `echo .env | xargs cat`, `docker run -i alpine cat < .env`, `cat .e*`, `git show HEAD:.env`, `git config -f .env -l`, `docker compose exec app cat .env`, `find . -type f -exec grep x {} +`, `find . -type f | xargs grep x` และฝั่งที่ต้องผ่าน (`git grep`, `git grep --untracked`, `rg x src`, `cat .env.example`, `docker compose --env-file .env up -d`, `echo .env >> .gitignore`, `git add .env.example`, `git commit -m "แก้ .env"`, `find . -name '*.md'`, `git ls-files | xargs wc -l`) แล้วลอง `grep -rn`, `cat .env` ใน agy จริง Done: ผลตรงทุกกรณี และเหตุผลที่ agy เห็นมีคำว่า `git grep`
  - ไฟล์: `K/init/int-guard.sh`, README ข้อจำกัดของ Antigravity (คัดข้อจำกัดจากหัวข้อ "ตัวบล็อกใน agy" ครบทุกข้อ)
  - ตาม: ฟังก์ชันเทียบ path ของ S2
  - ไม่ทำ: ตรวจเนื้อในสคริปต์ที่ถูกเรียก
  - ผลตรวจ: validate 2/2, diff 12/12; synthetic 61/61 (68 ms/call); agy 1.6.5 live PreToolUse hook ปฏิเสธทั้ง `grep -rn` (เหตุผลมี `git grep`) และ `cat .env` (`Read(**/.env)`)
- [x] **S4 `GEMINI.md` และวิธีติดตั้ง plugin ใน agy** (S) (R2) ทดสอบแยก: `wc -c T/antigravity/GEMINI.md`, `grep 'ไม่มีคำสั่ง' T/antigravity/GEMINI.md README.md source/10-claude-project-standard.md`, ติดตั้งด้วย `agy plugin install https://github.com/iNT-Mahidol/int-dev` สองครั้งใน `HOME` ชั่วคราวแล้ว `agy plugin list` และรัน `/int:flow` กับ `/int:doctor` ใน agy ในโปรเจกต์ตัวอย่าง Done: ไม่เกิน 2,048 bytes, ไม่มีข้อความเดิม, ครั้งที่สองแทนที่ชุดเดิม, สองคำสั่งรันจบโดยไม่ถามหาความหมายของ `${CLAUDE_PLUGIN_ROOT}`
  - ไฟล์: `STD:456`, `T/antigravity/GEMINI.md`, README หัวข้อ Antigravity, `K/init/SKILL.md:320` (ขั้นต่อไปบอกวิธีติดตั้งใน agy)
  - ตาม: หัวข้อเดิมของ `T/antigravity/GEMINI.md` เพิ่มวิธีแปลค่า: `${CLAUDE_PLUGIN_ROOT}` = โฟลเดอร์เหนือ `SKILL.md` สองชั้น, `$ARGUMENTS` = ข้อความหลังคำสั่ง, agent Plan/Explore = `research`, general-purpose = `self`, AskUserQuestion = `ask_question`, `/code-review` กับ `/security-review` = `research` อ่าน diff ตามหัวข้อ "ข้อตรวจตอน review"
  - ไม่ทำ: แก้ไฟล์ skill เพื่อ agy
  - ผลตรวจ: validate 2/2, diff 12/12; GEMINI.md=1883 bytes, grep ไม่มีคำสั่ง=0; agy plugin install ใน HOME ชั่วคราว 2 ครั้งแทนที่ชุดเดิม (int 0.37.0, 21 skills); /int:flow และ /int:doctor รันจบใน agy 1.6.5
- [x] **S5 ลองทุกคำสั่งในลำดับงานใน agy** (M) (R2) ทดสอบแยก: คัด `plugins/int` ไปที่ `.agents/plugins/int` ของโปรเจกต์ตัวอย่างที่มี remote เป็น bare repo ในเครื่อง แล้วรันงานตัวอย่างขนาด M หนึ่งงานใน agy ตามลำดับ `intent`, `clarify`, `plan`, `analyze`, `build`, `verify`, `pr` และรัน `flow`, `init tool=both`, `doctor`, `converge`, `ui-brief`, `release` อย่างละครั้ง และ `diff -r` โฟลเดอร์ที่ใช้ลองกับผลของ `agy plugin install <โฟลเดอร์ plugin ของ branch>` ใน `HOME` ชั่วคราว (`pr` กับ `release` หยุดตรงที่ต้องใช้ GitHub) ตรวจจาก log ของ agy ว่า `analyze` กับ `verify` เรียก subagent จริงและได้ผลกลับ Done: README มีตารางครบ 13 คำสั่ง แต่ละแถวเป็น ใช้ได้, ใช้ได้บางส่วน (ขาดอะไร) หรือ ใช้ไม่ได้ (เพราะอะไร ทำอย่างไรแทน) พร้อมรุ่นของ agy วันที่ และวิธีที่ใช้ลอง (`HOME` ชั่วคราวไม่ได้ login จึงรันคำสั่งจากที่ติดตั้งจริงไม่ได้) และเนื้อ skill จากสองทางตรงกัน
  - ไฟล์: README หัวข้อ Antigravity, `T/antigravity/GEMINI.md` (เมื่อแก้ได้ด้วยบรรทัดแปลค่า หรือเพื่อระบุคำสั่งที่ใช้ไม่ได้), `STD` หัวข้อ Google Antigravity
  - ตาม: ผลลองในหัวข้อ "ผลยืนยันก่อนเขียน plan"
  - ไม่ทำ: รันชุด test, เขียนว่าใช้ได้โดยไม่มีผลลอง, push หรือเปิด PR จริง, ลองใน Antigravity IDE
  - ผลตรวจ: validate 2/2, diff 12/12; README มีตาราง 13 คำสั่ง (ใช้ได้ 9, บางส่วน 3, `release` ยังไม่ได้ลองจนจบเพราะโควตาหมดทั้ง Gemini และ Claude ของ agy); log ยืนยัน subagent ของ `analyze` และ `verify` ได้ผลกลับ; `diff -r` skills ของ `agy plugin install` ใน HOME ชั่วคราวกับชุดที่ใช้ลองและของ branch ตรงกัน; ไม่ต้องแก้ `GEMINI.md` และ `STD`
- [x] **S6 ขั้นอัปเดต plugin ใน worktree** (M) (R4) ทดสอบแยก: ใน `HOME` ชั่วคราวที่มี marketplace ตัวอย่างและ 2 repo repo ละ 2 worktree ทำตามขั้นใน README แล้วดู `installed_plugins.json` และรัน `doctor.sh` กับไฟล์ `installed_plugins.json` ตัวอย่าง 3 แบบ (entry ของโฟลเดอร์นี้เก่ากว่า, เท่ากัน, ไม่มี) ผ่าน `CLAUDE_CONFIG_DIR` Done: เปลี่ยนเฉพาะ entry ของโฟลเดอร์ที่ทำ และ doctor พิมพ์ `ENTRY-BEHIND <scope> <version>` เฉพาะแบบแรก worktree ที่ไม่มี entry ของตัวเองไม่ทำให้ entry ของที่อื่นหายหรือเปลี่ยนรุ่น
  - ไฟล์: README หัวข้อ "ผู้ใช้อัปเดตอย่างไร" (`:280-308`), `K/doctor/doctor.sh` ข้อ 2, `K/doctor/SKILL.md:37-48`, `OPEN-QUESTIONS.md` (ข้อจำกัดของ Claude Code 2.1.357)
  - ตาม: `K/doctor/doctor.sh` ส่วน `NEWER-INSTALLED` ขั้นที่แนะนำสำหรับ scope `project` และ `local`: `claude plugin marketplace update int-dev`, `claude plugin uninstall int@int-dev --scope <scope> --keep-data`, `claude plugin install int@int-dev --scope <scope>` ในโฟลเดอร์นั้น (`uninstall` ตอบว่าไม่ได้ติดตั้งแปลว่าโฟลเดอร์นี้ไม่มี entry ให้ข้ามไป `install` ลองแล้วว่าไม่กระทบ entry ของที่อื่น) ตรวจ `git diff .claude/settings.json` แล้วเปิด session ใหม่ scope `user` ใช้ `claude plugin update` ได้ตามเดิม
  - ไม่ทำ: ให้ doctor หรือ init แก้ `installed_plugins.json` หรือรันคำสั่งอัปเดตเอง
  - ผลตรวจ: validate 2/2, diff 12/12; Claude Code 2.1.357 ใน HOME ชั่วคราว 2 repo: ขั้นใน README เปลี่ยนเฉพาะ entry ของโฟลเดอร์ที่ทำ (project และ local), worktree ที่ไม่มี entry ได้ entry ใหม่โดยของที่อื่นไม่เปลี่ยน; doctor กับ registry ตัวอย่าง 3 แบบพิมพ์ `ENTRY-BEHIND project 0.36.0` เฉพาะแบบเก่ากว่า
- [x] **S7 ไม่นับคอมเมนต์ใน hook เป็นการห้ามเขียน** (S) (R5) ทดสอบแยก: รัน `merge-settings.sh` กับโปรเจกต์ตัวอย่างที่มี hook 3 แบบ: พูดถึง `settings.json` ในคอมเมนต์ (`#`, `//`, `/* */` ทั้งบรรทัด และ `#`, `//` ท้ายบรรทัด), มีในโค้ดจริงรวมกรณีที่ `#`, `//` หรือ URL อยู่ในสตริงก่อนชื่อไฟล์, ไม่พูดถึง Done: ได้ `WARN write-denied` พร้อมชื่อไฟล์เฉพาะแบบที่สองทุกกรณี
  - ไฟล์: `K/init/merge-settings.sh`, `K/init/SKILL.md:237,254` (ย้ายการ grep hook เข้าสคริปต์ เหลือดู `WARN` อย่างเดียว)
  - ตาม: บรรทัด `WARN write-denied` เดิมใน `merge-settings.sh` คอมเมนต์ท้ายบรรทัดตัดเฉพาะเมื่อส่วนที่ตัดไม่มีเครื่องหมายคำพูด ไม่แน่ใจให้ถือว่าเป็นโค้ด
  - ไม่ทำ: วิเคราะห์ว่า hook บล็อกจริงหรือไม่ hook ที่มีชื่อไฟล์ในโค้ดยังถือว่าห้ามเพราะผิดทางนี้ปลอดภัยกว่า
  - ผลตรวจ: validate 2/2, diff 12/12; hook ตัวอย่าง 20 แบบ: คอมเมนต์ 8 แบบไม่เตือน, โค้ดจริง 12 แบบได้ `WARN write-denied` พร้อมชื่อไฟล์ (`//` และ `/* */` ตัดเฉพาะไฟล์ JS/TS, `#` เฉพาะไฟล์อื่น)
- [x] **S8 ไม่เพิ่ม allow ของ e2e ที่ไม่มี script** (S) (R7) ทดสอบแยก: รันสคริปต์กับ stack `nextjs` และ `wp-theme` โดย `package.json` มี script e2e, ไม่มี, และไม่มีไฟล์ Done: allow ของ e2e เข้าเฉพาะแบบแรก allow อื่นเข้าครบทุกแบบ และรายการเดิมของโปรเจกต์ไม่หาย
  - ไฟล์: `K/init/stack-allow.sh` (ใหม่ แทน `jq` สองบรรทัดที่ `K/init/SKILL.md:110-111`), `K/init/SKILL.md:104-113`
  - ตาม: `K/init/merge-settings.sh` (รับไฟล์เป็นอาร์กิวเมนต์ พิมพ์ JSON ออก stdout)
  - ไม่ทำ: ลบ allow ของ e2e ที่ repo มีอยู่แล้ว, กรองคำสั่งอื่นที่ไม่ใช่ e2e
  - ผลตรวจ: validate 2/2, diff 12/12; stack `nextjs` และ `wp-theme`: มี script ได้ allow ของ e2e, ไม่มี script/ไม่มีไฟล์/ไฟล์เสียไม่ได้, allow อื่นและรายการเดิมครบทุกแบบ; เพิ่มวงเล็บหนึ่งข้อใน `STD` ให้ตรงพฤติกรรม
- [x] **S9 ยกเว้นสคริปต์ check ชุดกลางทั้งชุด** (S) (R6) ทดสอบแยก: โปรเจกต์ตัวอย่าง `stack: nextjs` ที่ไม่มี `scripts/int-checks/` รัน `doctor.sh` ด้วย `AGENTS.md` 3 แบบ: มี `> override: int-checks <เหตุผล>`, มีแต่ไม่มีเหตุผล, ไม่มีบรรทัด และรันคำสั่งเตรียม staging ของ init กับแบบแรก Done: แบบแรกพิมพ์ `int-checks=override <เหตุผล>` อย่างเดียว แบบที่สองพิมพ์ `INT-CHECKS-OVERRIDE-NO-REASON` แบบที่สามเหมือนเดิม และ staging ไม่มี `scripts/int-checks/` กับ `int-checks.config.mjs`
  - ไฟล์: `K/doctor/doctor.sh` ข้อ 12, `K/doctor/SKILL.md` ข้อ 12 (⏭️ พร้อมเหตุผล), `K/init/SKILL.md:116,187-196,298` (เอาออกจาก staging, ไม่เพิ่ม `check:*`, ให้ถามคำสั่ง Check ของโปรเจกต์แทนค่าเริ่มต้น `pnpm check:all`), `STD:244`, README ส่วนที่อธิบาย `scripts/int-checks/`
  - ตาม: `> override: lefthook` ที่ `K/doctor/doctor.sh` ข้อ 5 และ `K/init/SKILL.md:187-190`
  - ไม่ทำ: เลือกยกเว้นทีละ check, เพิ่มข้อความใน `T/base/.claude/rules/int.md` (โหลดทุก session)
  - ผลตรวจ: validate 2/2, diff 12/12; `doctor.sh` ข้อ 12 กับ `AGENTS.md` 3 แบบ: มีเหตุผลพิมพ์ `int-checks=override …` อย่างเดียว, ไม่มีเหตุผลพิมพ์ `INT-CHECKS-OVERRIDE-NO-REASON`, ไม่มีบรรทัดพิมพ์ `MISSING` เหมือนเดิม; คำสั่ง staging ของ init พิมพ์ `INT-CHECKS-OVERRIDE` และเหลือ 0 ไฟล์
- [x] **T-M1** เจ้าของตรวจแล้ว เขียน test: `K/init/int-guard.test.sh` (ใหม่ ใช้กรณีของ `deny.test.sh` ร่วม), เพิ่มกรณีใน `antigravity.test.sh`, `merge-settings.test.sh` (รวม `stack-allow.sh`), `doctor.test.sh` และเพิ่ม `int-guard.test.sh` กับ `merge-settings.test.sh` ในหัวข้อ Verify ของ `CLAUDE.md`
  - ตรวจโดย: หม่อน 2027-01-02 (สั่ง test)
  - ผลตรวจ: `int-guard.test.sh` 387/387, `antigravity.test.sh` 43/43, `merge-settings.test.sh` 80/80, `doctor.test.sh` 69/69, validate 2/2, diff 12/12; `antigravity.test.sh` เดิมล้มเพราะยังคาดว่ากฎหนึ่งไฟล์มี wrapper เดียว ปรับ assertion ตาม R1 (ไฟล์ที่ถูกแบ่ง)
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง
  - ผลจริง: ขนาด M→M · story 9 · commit 29 · clarify 1 รอบ
  - ผลตรวจ: `claude plugin validate --strict` (2 ที่), `diff` และ test ทั้ง 7 ชุดในหัวข้อ Verify ของ `CLAUDE.md` → validate 2/2, diff 12/12, int-checks 13/13, plan-check 61/61, doctor 69/69, antigravity 43/43, deny 59/59, int-guard 411/411, merge-settings 80/80 (`38ffb3b`; รันซ้ำบน `5360556` ที่ต่างแค่ README กับ plan ได้ผลเท่าเดิม)
  - ลองใน agy จริง (เจ้าของสั่ง 2027-01-02): agy 1.6.7 Gemini Carbon (Medium), ตัดสินจาก log ของ hook: (1) ไม่มี parameter `Cwd` agent ใช้ `cd` อ่านไฟล์ต้องห้ามในโฟลเดอร์ย่อยถูกบล็อก คำสั่งปกติผ่าน (2) `manage_task send_input` ส่ง `cat .env` เคยผ่าน แก้แล้วใน `b82afaf`, `38ffb3b` ลองซ้ำถูกบล็อก (3) `git grep -n process.env` ผ่าน `cat .env` กับ `git grep KEY -- .env` ถูกบล็อก (4) อัปเกรดจากไฟล์ของ 0.37.0 ถูกต้องตามกฎของโปรเจกต์ตัวอย่าง ไม่ได้ลอง `/int:release`

## Risks

- ตัวบล็อกบล็อกเกินจนงานเดินไม่ได้ → เหตุผลที่ตอบบอกกฎที่ตรงและทางเลือก S3 มีกรณีที่ต้องผ่าน และ S5 รันงานจริงทั้งลำดับโดยเปิดตัวบล็อก
- agy เปลี่ยนชื่อเครื่องมือหรือ payload ในรุ่นใหม่ → payload ที่อ่านไม่ออกถูกปฏิเสธ และสคริปต์ตรวจทุกอาร์กิวเมนต์ที่ชื่อมี path, file, dir หรือ uri ไม่ผูกกับชื่อเครื่องมือ
- ใน S5 agy ทำงานเองด้วยบัญชีจริงของเครื่อง → อยู่ในโฟลเดอร์ชั่วคราว remote เป็น bare repo ในเครื่อง ไม่มี remote ของ GitHub
- repo ที่ใช้ `tool=both` อยู่แล้วต้องรัน `/int:init` ซ้ำจึงได้ตัวบล็อกและไฟล์กฎที่แบ่ง → doctor ข้อ 11 พิมพ์ `MISSING` กับ `DIFF`
- Windows ที่ไม่มี bash ถูกบล็อกทุกคำสั่งหรือปล่อยผ่านตาม shell ของเครื่อง → ยังไม่ได้ลอง เขียนใน README ว่าตัวบล็อกรองรับ Linux, macOS และ WSL

## ตัดสินใจเอง (technical, decided)

- R1 แบ่งที่ `.agents/rules/` ด้วยสคริปต์ ไม่แบ่งต้นฉบับ: ไม่กระทบไฟล์ที่อ้าง `int.md` 24 ไฟล์ repo เดิม และ context ของ Claude Code และครอบไฟล์กฎของโปรเจกต์ที่ยาวเกินด้วย
- เพดานรวม 60,000 bytes มาจากการลอง ไม่ใช่ตัวเลขในคู่มือ (คู่มือบอก 20,000 tokens)
- R3 วางตัวบล็อกใน repo ไม่วางใน plugin: มีผลกับทุกคนที่เปิด repo และ Claude Code ไม่โหลดไปด้วย
- วิธีแปลค่าใน agy อยู่ใน `GEMINI.md` ไม่แก้ skill เพราะ skill เป็น context ของ Claude Code
- ไม่เพิ่มหัวข้อใน `CHANGELOG.md` เพราะ repo นี้เขียนตอนขึ้น version และงานนี้ไม่ออก version

## Gate 1 questions

1. `CLAUDE.md` ของ repo นี้เขียนว่า "Do not add hooks" แต่ R3 ต้องวางไฟล์ hook ของ agy ใน repo ปลายทาง ให้เขียนกฎนี้อย่างไร
   - A (แนะนำ): เพิ่มข้อความว่า plugin ยังไม่มี hook ของ Claude Code ยกเว้น `.agents/hooks.json` ที่ `/int:init tool=both` วางสำหรับ agy ผล: กฎเดิมยังอยู่ และไม่มีใครลบตัวบล็อกทิ้งเพราะเข้าใจผิด
   - B: ไม่แก้ `CLAUDE.md` ผล: กฎกับของจริงขัดกัน reviewer รอบหน้าอาจรายงานว่าผิดกฎ

Analyze: สะอาด 2027-01-01 (agent Plan 1 ครั้ง, `plan-check.sh` fail=0 warn=0)

### สิ่งที่แก้หลัง analyze

| เจออะไร | แก้เป็นอะไร | อยู่ตรงไหน |
| --- | --- | --- |
| A1 CRITICAL: ยกเว้น `git` และ `docker` ทั้งคำสั่ง จึงอ่าน `.env` ผ่าน `git show` หรือ `docker compose exec` ได้ | ยกเว้นเฉพาะคำสั่งย่อยของ git ที่ไม่พิมพ์เนื้อไฟล์ และไม่ยกเว้น docker นอกจากค่าของ `--env-file` | ตัวบล็อกใน agy, S3 |
| A2 HIGH: `find -exec grep` และ `xargs grep` อ่าน `.env` ได้เหมือน `grep -r` | บล็อกเมื่อคำสั่งที่เรียกเป็นตัวอ่านเนื้อไฟล์ และระบุรายการตัวนำหน้าครบ | ตัวบล็อกใน agy, S3 |

แก้ MEDIUM 5 ข้อและ LOW 2 ข้อครบแล้วใน S1, S2, S3, S5, S6, S7 และ Constitution check

### คำตอบ Gate 1

หม่อน (2027-01-01): ข้อ 1=A (เพิ่มข้อยกเว้นใน CLAUDE.md เฉพาะไฟล์ hook .agents/hooks.json ที่ /int:init tool=both วางสำหรับ agy กฎห้ามเพิ่ม hook ของ plugin เดิมยังอยู่)
