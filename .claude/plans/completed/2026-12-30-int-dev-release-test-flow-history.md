# ผลสำรวจและผลการลอง: int-dev release-test-flow

แนบกับ `.claude/plans/2026-12-30-int-dev-release-test-flow.plan.md` แยกไว้เพราะ plan เกิน 40 KB

## จุดที่ต้องแก้ (สำรวจแล้ว)

เลขบรรทัดอ้าง commit `93a5012` ย่อ `T/` = `plugins/int/templates/`, `K/` = `plugins/int/skills/`, `STD` = `source/10-claude-project-standard.md`

| เรื่อง | ที่ | ตอนนี้ | ขัดกับ |
| --- | --- | --- | --- |
| test ก่อนโค้ด | `K/build/SKILL.md:2,30`, `T/base/.claude/rules/int.md:6,14`, `STD:22,51-60,94,142-145`, `source/21-rules-nextjs/testing.md:20`, `source/23-rules-wordpress/testing.md:9,14-21`, `README.md:78` | เขียน test ที่ fail ก่อน ("RED ก่อน GREEN") | R7 |
| รัน test ทุก story | `K/build/SKILL.md:31`, `STD:94`, `README.md:78`, `T/base/AGENTS.md:11` กับ `STD:407` (รันทั้งสามคำสั่งก่อนรายงานว่าเสร็จ) | Check, Test, Build ต้องผ่านทุก story | R1 |
| ติ๊ก story | `K/build/SKILL.md:25,33`, `int.md:27,58`, `source/12-plan-template.md:65`, `STD:129,144,365,448`, `T/base/CLAUDE.md:8`, `T/antigravity/GEMINI.md:14` | ติ๊กได้เมื่อมี `ผลตรวจ:` ที่รัน test แล้ว ไม่งั้นค้าง `รอ test` | R1, R7 |
| ขั้นถัดไปไม่เริ่มเมื่อ story ค้าง | `K/converge/SKILL.md:16`, `K/verify/SKILL.md:18`, `K/flow/SKILL.md:32,43`, `int.md:27`, `STD:105` | `รอ test` นับว่ายังไม่ครบ จึงไป converge หรือ verify ไม่ได้ | R1, R7 |
| test ใน verify | `K/verify/SKILL.md:10,24,31-32`, `T/base/.claude/rules/agents.md:33`, `STD:155,491` | session หลักรันหนึ่งรอบ แล้ว verifier รันซ้ำอีกรอบ | R1 |
| hook ตอน push | `T/base/lefthook.yml:16-25`, `STD:195-212`, `source/21-rules-nextjs/testing.md:10`, `K/nextjs-prisma/SKILL.md:257` | pre-push รัน Check, Test, Build | R1 และ R4 ใน stack WordPress |
| e2e นอก release | `T/stacks/wp-theme/stack.json:4,7`, `T/stacks/wp-plugin/stack.json:4,7` (คำสั่ง Test คือ `pnpm e2e:quiet`), `agents.md:19,27`, `STD:57,473,481,514`, บรรทัด `- Gate 2:` ที่โปรเจกต์ใส่ e2e ไว้ | e2e ทุก story, ทุก push หรือทุก milestone | R4 |
| test ที่มีแต่ e2e | `source/23-rules-wordpress/testing.md:19-20` | งาน JS และ flow ของ WordPress มีแค่ Playwright เมื่อย้าย e2e ไป release งานเหล่านี้จะไม่มี test อัตโนมัติก่อน push | R4 (ความเสี่ยง) |
| Gate 2 และ PR | `int.md:25-26,31`, `K/verify/SKILL.md:34-38`, `K/pr/SKILL.md:16,24`, `STD:48,156`, `README.md:61,80` | เจ้าของอ่าน findings กับผลรัน ไม่มีขั้นอ่านโค้ดหรือเปิดระบบ | R2, R7 |
| docker compose | ไม่มีในมาตรฐาน init และ doctor ตัวอย่างที่มีคือ `K/nextjs-prisma/SKILL.md:199-212,282` (`compose.test.yaml` ไม่มี `name:`) และ `K/nextjs-better-auth/SKILL.md:243-256` | ทุก worktree ได้ container ชุดใหม่ | R3 |
| release และ version | `int.md:33`, `STD:164-169`, `K/pr/SKILL.md:32-33` พูดแค่ว่า agent เตรียม release ได้ | ไม่มีเลข version, CHANGELOG, tag หรือลำดับขั้น | R5 |
| คำอธิบาย method | ไม่มีกฎใน `int.md` หัวข้อ "ข้อตรวจตอน review" (`int.md:78-83`) และ `STD:414-428` | ไม่บังคับ | R6 |

ที่คัดจาก `source/` ต้องแก้คู่กันตามคำสั่ง diff ใน `CLAUDE.md`: `12-plan-template.md`, `21-rules-nextjs/`, `23-rules-wordpress/`

ข้อเท็จจริงจากการลอง (2026-12-30, Docker Compose 5.8.1, โฟลเดอร์ชั่วคราวนอก repo ลบ container, volume และ image ของการลองหมดแล้ว):

- ไม่มี `name:` ใช้ชื่อโฟลเดอร์เป็นชื่อชุด, `COMPOSE_PROJECT_NAME` ชนะ `name:`
- สองโฟลเดอร์ `name:` เดียวกัน: `up -d --build --remove-orphans` จากโฟลเดอร์ที่สองใช้ container ชุดเดิม (จำนวนไม่เพิ่ม) แอปเปลี่ยนเป็นโค้ดของโฟลเดอร์ที่สอง และข้อมูลใน named volume ยังอยู่
- ไม่ใส่ `--remove-orphans`: บริการที่มีเฉพาะงานก่อนหน้าค้างอยู่
- `down` ไม่มี `-v` แล้ว `up` ใหม่ ข้อมูลยังอยู่ แต่ `down` ไม่ปิดบริการที่อยู่ใน profile ต้องใส่ `--profile test` ด้วย
- `up --wait` กับบริการ `migrate` ที่ทำงานครั้งเดียวจบ: สำเร็จคืน 0, migrate ล้มคืน 1
