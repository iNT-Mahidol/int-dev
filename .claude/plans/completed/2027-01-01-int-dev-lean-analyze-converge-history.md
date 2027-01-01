# ประกอบ plan: int-dev ลดรอบตรวจของ analyze และรวม converge เข้า verify

## วัดผลกับงานจริง 1 งาน

ทำหลัง Gate 2 กับงานขนาด M งานถัดไปที่เจ้าของเลือก เปิด session ของงานนั้นด้วย `claude --plugin-dir <repo int-dev>/plugins/int` จึงไม่ต้องรอ release (เช็กก่อนเริ่มว่า `/int:analyze` ที่โหลดเป็นตัวใหม่)

นับจาก transcript ของ session นั้น คำสั่งนี้พิมพ์ลำดับคำสั่ง `/int:*` และ agent ที่เรียกใต้แต่ละคำสั่ง:

`jq -r 'select(.isSidechain|not)|.message.content[]?|select(.type=="tool_use")|if .name=="Skill" then .input.skill elif .name=="Agent" then "  agent "+(.input.subagent_type//"-")+" | "+(.input.description//"") else empty end' <transcript.jsonl>`

| วัด | ก่อน (transcript ในเครื่องนี้ที่แก้ภายใน 21 วัน นับ 2027-01-01) | ผ่านเมื่อ |
| --- | --- | --- |
| agent ต่อ `/int:analyze` | 344 ÷ 73 ≈ 4.7 | 1 (บวก 1 ต่อครั้งที่เจ้าของเปลี่ยน requirement หรือ data model) |
| agent ของ `/int:converge` | 145 ÷ 49 ≈ 3.0 | 0 |
| verifier ต่อ `/int:verify` | ไม่ได้แยกนับ | 1 ต่อรอบ |
| งานขาดหรือข้อผิดใน plan ที่เจ้าของเจอเอง | ไม่ได้วัด | 0 ข้อ |

ตัวเลขก่อนนับ agent ทุกตัวระหว่างคำสั่งนั้นกับ `/int:*` ถัดไป จึงรวมงานอื่นที่แทรกอยู่ด้วย ข้อสุดท้ายไม่ผ่านแม้ agent ลดลง ให้ถือว่าไม่ผ่านและเปิดงานแก้

## plan เก่าและ repo ที่ยังใช้กฎเก่า

| สภาพ | ใช้ต่ออย่างไร |
| --- | --- |
| `draft` ที่มี `Analyze: สะอาด` แล้ว | รอ Gate 1 ต่อได้ ไม่ตรวจใหม่ |
| `draft` ที่ยังไม่ analyze | สคริปต์บอกหัวข้อที่ขาด เติมตาม `TEMPLATE.md` แล้วไปต่อ |
| `approved` ที่ story หรือ `C<n>` ค้าง | `/int:build` เหมือนเดิม สคริปต์ไม่ตรวจย้อนหลัง |
| `T-M<n>` ติ๊กแล้ว ไม่มี `## Converge` | `/int:verify` ได้เลย |
| มี `## Converge` ที่เขียนว่า `ครบ` | `/int:verify` ได้เลย บรรทัด `ครบ` ไม่มีผลแล้ว ไม่ต้องลบ |
| story ที่ย้ายไป history (`- [x] **S1 …** → history`) | สคริปต์ข้ามการตรวจ R# และวิธีทดสอบของ story นั้น และ R# ที่หา story ไม่เจอเป็น `WARN` |
| repo ที่ plugin ใหม่ แต่ `int.md`/`agents.md` เก่า | `analyze` และ `verify` อ่าน brief จาก `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/agents.md` **เสมอ** ไม่เทียบเลข version เพราะเลขเท่ากันแต่เนื้อหาต่างกันได้ (เช่นตอนวัดผลก่อนออก version) แล้วส่งบรรทัด `> override:` ใน `agents.md` ของ repo ไปด้วย ส่วน `int.md` ที่ใช้เป็น constitution เลือกแบบเดิม (`K/analyze/SKILL.md:23`) `flow` ที่อ่าน `int.md` เก่าแล้วได้ขั้น converge ให้ตอบ `/int:verify` |
| repo ที่กฎใหม่ แต่เครื่องยังเป็น plugin เก่า | `/int:verify` เก่าส่งไป `/int:converge` เก่าซึ่งยังทำงานครบ ไม่ติดค้าง |

## Milestone M1: ประวัติ story ที่เสร็จแล้ว

- [x] **S1 สคริปต์ตรวจรูปแบบ plan** (M) (R1) ทดสอบแยก: `bash plugins/int/skills/analyze/plan-check.test.sh` (เขียนในรอบ test) Done: plan ตัวอย่างที่ถูกได้ exit 0, ตัวอย่างที่ผิดทีละข้อตามตารางได้ `FAIL` ข้อนั้นและ exit 1, plan แบบมี history และ `C<n>` ไม่เกิด `FAIL` ผิดๆ, ผลเหมือนกันทั้ง mawk และ gawk
  - ไฟล์: `K/analyze/plan-check.sh` (ใหม่)
  - ตาม: หัวไฟล์และวิธีพิมพ์ผลของ `K/doctor/doctor.sh:1-20`, รูปแบบ test ของ `K/init/antigravity.test.sh`
  - ไม่ทำ: ตรวจความหมาย, แก้ไฟล์ plan, ตรวจขนาดไฟล์ (`/int:doctor` ข้อ 8 ทำแล้ว)
  - ผลตรวจ: validate 2/2, diff 12/12; mawk=gawk (นี้ 0/0, 12-30 0/7); test ยังไม่ได้รัน (รันใน T-M1: `plan-check.test.sh` 48/0)
- [x] **S2 `/int:analyze` ใช้สคริปต์และ agent ครั้งเดียว** (S) (R1, R2, R4) ทดสอบแยก: `grep -c 'plan-check.sh' plugins/int/skills/analyze/SKILL.md` ได้มากกว่า 0 และ `grep -rn 'ส่ง agent Plan ตรวจใหม่' plugins source` ไม่เจอ และ `grep -c 'templates/base/.claude/rules/agents.md' plugins/int/skills/analyze/SKILL.md` ได้มากกว่า 0 แล้วอ่าน skill เทียบหัวข้อ "ลำดับของ `/int:analyze`" Done: อ่าน brief จาก plugin เสมอพร้อมบรรทัด `> override:` ของ repo, brief analyze เหลือเฉพาะช่องขวาของตาราง และ skill มีตาราง "สิ่งที่แก้หลัง analyze" กับเงื่อนไขเรียก agent ซ้ำ
  - ไฟล์: `K/analyze/SKILL.md` (เพิ่ม `allowed-tools` ของสคริปต์), `agents.md:12,31`, `int.md:31,58`, `STD:96,119,125,486,509`
  - ตาม: `allowed-tools` ของ `K/doctor/SKILL.md:3-4`
  - ไม่ทำ: เปลี่ยนระดับ CRITICAL/HIGH/MEDIUM ของข้อที่ agent ยังตรวจ
  - ผลตรวจ: validate 2/2, diff 12/12; grep 4/0/1
- [x] **S3 verifier ตรวจงานที่ขาด** (M) (R3, R4) ทดสอบแยก: `grep -rnE '/int:converge|[+] converge [+]|- converge \(agent|^- Converge \(M|converge ครบ|เขียนว่า .ครบ.|^[|] Converge' plugins/int/skills/{verify,build,flow} plugins/int/templates/base source/10-claude-project-standard.md` เหลือเฉพาะบรรทัดใน `flow` ที่แปลขั้น converge ของกฎเก่าเป็น verify และ `STD:98,106` (S4 แก้) และ `grep -c 'templates/base/.claude/rules/agents.md' plugins/int/skills/verify/SKILL.md` ได้มากกว่า 0 แล้วไล่ "รู้ขั้นจากไฟล์" กับ plan ตัวอย่าง 3 แบบ (ไม่มี `## Converge`, มี `ครบ`, มี `C<n>` ค้าง) ได้ verify, verify, build Done: อ่าน brief จาก plugin เสมอพร้อมบรรทัด `> override:` ของ repo และตรงหัวข้อ "ลำดับของ `/int:verify`" และตาราง plan เก่า
  - ไฟล์: `K/verify/SKILL.md:18,35-46`, `K/build/SKILL.md:30,47,81`, `K/flow/SKILL.md:31-37`, `agents.md:15,18,26-27,30,32-33,38`, `int.md:14,26,28,46-47,60,63,66`, `T/base/AGENTS.md:15`, `STD:34-35,78,97,99,105,109,129,134,159,429,489,500-501,508,510,522`
  - ตาม: วิธีต่อท้าย plan ใน `K/converge/SKILL.md:22-30`
  - ไม่ทำ: แก้กฎรอบเต็ม, จำนวน reviewer, ขั้นของงาน S
  - ผลตรวจ: validate 2/2, diff 12/12; เหลือ flow:36, STD:98,106; agents=1; 3 แบบ OK (ไล่ซ้ำใน T-M1 ได้ verify/verify/build)
- [x] **S4 `/int:converge` เป็นป้ายบอกทาง** (S) (R3) ทดสอบแยก: `grep -c '/int:verify' plugins/int/skills/converge/SKILL.md` ได้มากกว่า 0, `grep -n 'agent Plan' plugins/int/skills/converge/SKILL.md` ไม่เจอ และเรียก `/int:converge` ใน session ที่เปิดด้วย `--plugin-dir` แล้วได้แค่ข้อความบอกทาง Done: ไม่เรียก agent ไม่แก้ไฟล์
  - ไฟล์: `K/converge/SKILL.md` (รวม `description` ที่ยังลงท้ายตามกฎของ `CLAUDE.md`), `STD:98,106`
  - ตาม: วิธีบอกคำสั่งที่ถูกแล้วหยุดใน `K/verify/SKILL.md:21`
  - ไม่ทำ: ลบหรือเปลี่ยนชื่อ marker `## Converge` เพราะ plan เก่าและ `/int:build` ใช้อยู่
  - ผลตรวจ: validate 2/2, diff 12/12; grep 4/0; --plugin-dir ให้ผู้ verify ลอง
- [x] **S5 สคริปต์ใน Antigravity** (S) (R1) ทดสอบแยก: `bash plugins/int/skills/init/antigravity.test.sh` และ `bash plugins/int/skills/doctor/doctor.test.sh` (เพิ่มกรณีในรอบ test) Done: `tool=both` ได้ `.agents/scripts/plan-check.sh` ตรงกับ plugin และ doctor ข้อ 11 แสดง `MISSING` หรือ `DIFF` เมื่อไฟล์หายหรือถูกแก้
  - ไฟล์: `K/init/antigravity.sh`, `K/doctor/doctor.sh` ข้อ 11 (วนโฟลเดอร์ `scripts` และไฟล์ที่ไม่ใช่ `.md`), `K/init/SKILL.md:81,140`, `K/doctor/SKILL.md` ข้อ 11, `agents.md` (คำสั่ง Antigravity), `STD:281-283,452,509`, `README.md:130-142`
  - ตาม: ส่วนคัด agent ใน `K/init/antigravity.sh:32-72`
  - ลำดับ: ทำหลัง S1 เพราะคัดไฟล์ของ S1
  - ไม่ทำ: แก้ `GEMINI.md`, วางสคริปต์ใน repo ที่ใช้แค่ Claude Code
  - ผลตรวจ: validate 2/2, diff 12/12; smoke OK; GEMINI=2036B; test ยังไม่ได้รัน (รันใน T-M1: `antigravity.test.sh` 22/0, `doctor.test.sh` 53/0)
- [x] **S6 กฎขนาดงานเมื่อไม่แน่ใจ** (S) (R5) ทดสอบแยก: `grep -rn 'เลือกขนาดที่ใหญ่กว่า' plugins source` ไม่เจอ (ถ้า Gate 1 ข้อ 1 ได้ A) และข้อ "requirement กำกวม" ใน `int.md:49` กับ `K/intent/SKILL.md:25` ยังอยู่ และ `int.md:41,72`, `K/intent/SKILL.md:25`, `STD:37,440,445` เขียนว่าไม่แน่ใจขนาดให้ถามเจ้าของ Done: ทุกที่พูดตรงกัน
  - ไฟล์: `int.md:41,72`, `K/intent/SKILL.md:25`, `STD:37,440,445`
  - ตาม: รูปแบบการถาม A/B/C ใน `int.md:69-74`
  - ไม่ทำ: ตารางขนาด S/M/L, กฎทบทวนขนาดหลัง clarify (`int.md:50`) Gate 1 ข้อ 1 ได้ B ให้ตัด R5 และ story นี้ออกจาก plan พร้อมกันก่อนเริ่ม build
  - รอ: Gate 1 ข้อ 1
  - ผลตรวจ: validate 2/2, diff 12/12; grep old=0, กำกวม=2
- [x] **S7 คนเขียนหนึ่งคนต่อ worktree** (S) (R6) ทดสอบแยก: `grep -rnE 'นับรวมทุก worktree|นับรวม Orca workspace' plugins source` ไม่เจอ และอ่าน `int.md` หัวข้อ "คนเขียนทีละคน" กับ "เปิดระบบบนเครื่อง" แล้วเงื่อนไขของ R6 ครบตามคำตอบ Gate 1 ข้อ 2 และ 3 และไม่ขัดกัน Done: ทุกที่พูดตรงกัน
  - ไฟล์: `int.md:77-79,102-107`, `STD:231-236,448,557`, ถ้า Gate 1 ข้อ 2 ได้ A เพิ่มวิธีสร้าง DB ต่อ worktree และคิวของ `db-test` ใน `K/nextjs-prisma/SKILL.md` ข้อ 9
  - ตาม: ข้อความเดิมของ `int.md:78-79` ซึ่งคงไว้
  - ไม่ทำ: เปลี่ยนชื่อหัวข้อ "คนเขียนทีละคน" (TEMPLATE, `K/plan/SKILL.md:31` และ `STD:120` อ้างชื่อนี้), แก้ชุด `docker/supabase/`, `.env.test`, ด่านกันของ `test:db` และ `stack/data.md`
  - รอ: Gate 1 ข้อ 2, 3
  - ผลตรวจ: validate 2/2, diff 12/12; grep worktree/Orca=0, หัวข้อเดิมอยู่
- [x] **S8 README และ CLAUDE.md** (S) (R1, R3) ทดสอบแยก: `grep -n 'converge' README.md CLAUDE.md` เหลือเฉพาะข้อความที่บอกว่าเป็นป้ายบอกทางไป `/int:verify` กับ `README.md:34` (เรื่องชื่อ skill ซ้ำ ยังถูก) และรายการ Verify มี `plan-check.test.sh` กับ `antigravity.test.sh` Done: ผังขั้นตอนใน README ไม่มีขั้น converge
  - ไฟล์: `README.md:60-61,68,79-82,245,255-271`, `CLAUDE.md:3` และหัวข้อ Verify
  - ตาม: ตารางคำสั่งเดิมใน `README.md:74-86`
  - ไม่ทำ: `CHANGELOG.md` และเลข version (ทำใน `/int:release`)
  - ผลตรวจ: validate 2/2, diff 12/12; grep converge/Verify OK
