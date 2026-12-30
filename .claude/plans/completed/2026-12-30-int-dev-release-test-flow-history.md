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

ที่คัดจาก `source/` ต้องแก้คู่กันตามคำสั่ง diff ใน `CLAUDE.md`: `12-plan-template.md`, `21-rules-nextjs/`, `23-rules-wordpress/`

ข้อเท็จจริงจากการลอง (2026-12-30, Docker Compose 5.8.1, โฟลเดอร์ชั่วคราวนอก repo ลบ container, volume และ image ของการลองหมดแล้ว):

- ไม่มี `name:` ใช้ชื่อโฟลเดอร์เป็นชื่อชุด, `COMPOSE_PROJECT_NAME` ชนะ `name:`
- สองโฟลเดอร์ `name:` เดียวกัน: `up -d --build --remove-orphans` จากโฟลเดอร์ที่สองใช้ container ชุดเดิม (จำนวนไม่เพิ่ม) แอปเปลี่ยนเป็นโค้ดของโฟลเดอร์ที่สอง และข้อมูลใน named volume ยังอยู่
- ไม่ใส่ `--remove-orphans`: บริการที่มีเฉพาะงานก่อนหน้าค้างอยู่
- `down` ไม่มี `-v` แล้ว `up` ใหม่ ข้อมูลยังอยู่ แต่ `down` ไม่ปิดบริการที่อยู่ใน profile ต้องใส่ `--profile test` ด้วย
- `up --wait` กับบริการ `migrate` ที่ทำงานครั้งเดียวจบ: สำเร็จคืน 0, migrate ล้มคืน 1

## Story ที่เสร็จแล้ว (ย้ายจาก plan)

- [x] **S1 กติกากลาง** (M) (R1, R2, R4, R6, R7) ทดสอบแยก: `diff source/12-plan-template.md plugins/int/templates/base/.claude/plans/TEMPLATE.md`, `grep -nE 'test ที่ fail ก่อน|test ก่อนโค้ด|TDD' plugins/int/templates/base/.claude/rules/int.md source/10-claude-project-standard.md`, `grep -c 'T-M<n>' plugins/int/templates/base/.claude/rules/int.md` Done: diff ว่าง, grep ที่สองเหลือเฉพาะหัวข้อประวัติ, ตัวสุดท้ายมากกว่า 0
  - ไฟล์: `int.md:5-7,14,24-34,41,58`, `agents.md:18-19,27`, `STD:15-64,84-107,129-169,365,448,453-516,558`, `source/12-plan-template.md` + `TEMPLATE.md`, `T/base/CLAUDE.md:8`, `T/antigravity/GEMINI.md:14`
  - marker ใหม่ตัวเดียว ก่อน `G2-M<n>`: `- [ ] **T-M<n>** เจ้าของตรวจแล้ว เขียน test` ติ๊กเมื่อเขียน test เสร็จและไฟล์ที่เขียนผ่าน มีบรรทัด `ตรวจโดย: <ชื่อ> <วันที่>` และ `ผลตรวจ:` ไม่มี test ให้เขียนใส่ `ผลตรวจ: ไม่ได้วัด (<เหตุผล>)`
  - รู้ขั้นจากไฟล์: story ครบแต่ `T-M<n>` ไม่ติ๊ก → รอเจ้าของตรวจ สั่ง test แล้ว → build · `T-M<n>` ติ๊ก → converge แล้ว verify ตามเดิม · branch `release/*` → release (อยู่ก่อนข้อของงาน S) · งาน S: มี commit แต่ไม่มี commit ที่ขึ้นต้น `test:` → รอเจ้าของตรวจ สั่ง test แล้ว → build เขียน test และ commit เป็น `test: …`, มีแล้ว → verify งาน S ที่ไม่มี test ให้เขียน เจ้าของตรวจแล้วไป verify ได้เลย
  - plan เก่า: ไม่มี `T-M<n>` ให้ `/int:build` เติมก่อน `G2-M<n>` และ story ที่ค้าง `รอ test` นับว่าโค้ดเสร็จ
  - ตาม: `int.md:27,58`
  - ไม่ทำ: ไม่เปลี่ยน Gate, เกณฑ์ขนาดงาน, converge และ reviewer
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · diff source/12 กับ TEMPLATE ว่าง · grep `TDD|test ก่อนโค้ด` → 0 บรรทัด · grep -c `T-M<n>` → 3 (8f7cfa6)
- [x] **S2 skill ของแต่ละขั้น** (M) (R1, R2, R6, R7) ทดสอบแยก: `claude plugin validate --strict plugins/int`, `grep -n 'test ก่อน' plugins/int/skills/build/SKILL.md`, `grep -cE 'เปลี่ยน:|ลองที่:|T-M' plugins/int/skills/build/SKILL.md`, `grep -c 'git diff --name-only' plugins/int/skills/pr/SKILL.md` Done: validate ผ่าน, grep แรกว่าง, สองตัวหลังมากกว่า 0
  - ไฟล์: `K/build/SKILL.md:2,16-41`, `K/converge/SKILL.md:16`, `K/verify/SKILL.md:10-38`, `K/pr/SKILL.md:14-26`, `K/flow/SKILL.md:23-43`, `K/plan/SKILL.md:35`
  - build รอบโค้ด: ทีละ story เขียนโค้ด, Check, Build, commit, ติ๊ก ครบแล้วเปิดด้วย `- Local:` ส่งข้อความ 3 บรรทัด (R6) แล้ว**หยุด** เจ้าของขอแก้: แก้แล้วส่งข้อความใหม่ requirement ใหม่: กลับ Gate 1
  - build รอบ test: เริ่มเมื่อเจ้าของสั่ง เขียน test ตาม "ทดสอบแยก:" รันเฉพาะไฟล์ที่เขียน (ไม่รวม e2e) commit แล้วติ๊ก `T-M<n>` story `C<n>` จาก converge: ทำรอบโค้ด เปิด `T-M<n>` กลับเป็น `- [ ]` แล้วส่งให้ตรวจเฉพาะส่วนนั้น
  - verify: ลำดับ reviewer เดิมไม่เปลี่ยน ข้อ 4 ให้ session หลักรันแค่ Check กับ Build ส่วน verifier รัน Check, Test, Build และ `- Gate 2:` ครั้งเดียวหลังแก้ Important ครบ ล้มให้แก้แล้วรันเฉพาะตัวที่ล้มจนผ่าน ถ้าการแก้แตะไฟล์นอก `.claude/plans/` ปิดท้ายด้วยชุดเต็มอีกหนึ่งรอบบน commit สุดท้าย แล้วจึงเขียน `ผลตรวจ: <คำสั่ง> → <ยอด> (<commit>)` ใต้ `G2-M<n>` โดยไม่ติ๊ก ที่ Gate 2 บอกสั้นๆ ว่าแก้อะไรหลังเจ้าของตรวจ
  - verify งาน S: session หลักรัน Check, Test, Build, `- Gate 2:` ครั้งเดียวตามเดิม
  - pr: ก่อน push `git diff --name-only <commit ใน ผลตรวจ>..HEAD` ต้องมีแต่ `.claude/plans/` ไม่ผ่านกลับ `/int:verify` (งาน S ใช้ commit ที่ verify รายงาน ไม่ทราบ commit ให้กลับ `/int:verify`)
  - ตาม: `K/build/SKILL.md:18-41`, `K/verify/SKILL.md:26-38`
  - ไม่ทำ: ไม่เพิ่ม skill, agent หรือรีวิวก่อนเจ้าของตรวจ
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · grep `test ก่อน` ใน build → 0 · `เปลี่ยน:|ลองที่:|T-M` → 6 บรรทัด · `git diff --name-only` ใน pr → 2 (a09a658)
- [x] **S3 compose ชุดเดียว** (M) (R3) ทดสอบแยก: `diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack`, `jq -e . plugins/int/templates/base/.claude/settings.json`, นำตัวอย่าง compose ใน `K/nextjs-prisma` ไปรัน `docker compose config -q` นอก repo Done: diff ว่าง สองคำสั่งหลังคืน 0
  - ไฟล์: `int.md` (หัวข้อใหม่ "เปิดระบบบนเครื่อง"), `T/base/.claude/settings.json` + `STD:300-330`, `source/21-rules-nextjs/data.md:20`, `data-model.md:28` + template, `K/nextjs-prisma/SKILL.md:197-212,257,282`, `K/nextjs-better-auth/SKILL.md:243-256`
  - กฎใน `int.md` ไม่เกิน 8 บรรทัด: `name:` เป็นข้อความตายตัว ไม่ใช้ตัวแปร และไม่ตั้ง `COMPOSE_PROJECT_NAME` · คำสั่งเปิด `docker compose up -d --build --wait --remove-orphans` · ข้อมูลอยู่ใน named volume เป็นข้อมูลสมมติ · port ผูก `127.0.0.1` ไม่ใส่ secret จริง · บริการของ test อยู่ใน `profiles: [test]` ของไฟล์เดียวกัน · ปิดด้วย `docker compose --profile test down` หรือ `stop` (ไม่มี `-v`) · ล้างข้อมูล: agent พิมพ์คำสั่งให้ เจ้าของรันเอง · Supabase ใช้ชุด `docker/supabase/` ที่มีชื่อตายตัวอยู่แล้ว ห้ามแก้
  - deny: `docker compose down *-v*`, `docker compose * down *-v*`, `docker-compose` แบบเดียวกัน, `docker volume rm *`, `docker volume prune*`, `docker system prune *--volumes*`
  - Prisma: เพิ่มข้อยกเว้นให้บริการ `migrate` ใน compose รัน `migrate deploy` กับ `db` ของชุดเดียวกันได้ DB มี migration ที่ branch นี้ไม่มีให้หยุดถามเจ้าของ
  - ตาม: `K/nextjs-prisma/SKILL.md:199-212`
  - ไม่ทำ: ไม่แจก compose หรือ Dockerfile สำเร็จรูป ไม่เพิ่มไฟล์กฎใหม่
  - ผลตรวจ: diff 21-rules-nextjs → ว่าง · `jq -e .` settings.json → ผ่าน · `docker compose config -q` ของตัวอย่าง (นอก repo) → 0 (f051dec)
- [x] **S4 คำสั่งของโปรเจกต์และ stack** (M) (R1, R2, R4, R7) ทดสอบแยก: `jq -r '[.test,.e2e]|@tsv' plugins/int/templates/stacks/*/stack.json`, `grep -n 'TEST_CMD' plugins/int/templates/base/lefthook.yml`, `diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack`, `diff -r source/23-rules-wordpress plugins/int/templates/stacks/wordpress/.claude/rules/stack` Done: `.test` ไม่มี e2e, grep ว่าง, diff ว่าง
  - ไฟล์: `T/base/AGENTS.md:5-13`, `STD:195-216,394-412`, `T/base/lefthook.yml:1-25`, `T/stacks/{nextjs,wp-theme,wp-plugin,event-landing}/stack.json`, `source/21-rules-nextjs/testing.md:10,20`, `source/23-rules-wordpress/testing.md:9-21` + template, `K/init/SKILL.md:21-28,85-89,176-181,303-316`
  - `AGENTS.md`: เพิ่ม `- E2E: {{E2E_CMD}}` (เฉพาะตอน release) และ `- Local: {{LOCAL_CMD}}` แก้หัวข้อ Verifying และ Workflow ให้ตรงลำดับใหม่
  - `stack.json`: เพิ่ม `e2e` และ `allow` ของมัน: nextjs `pnpm test:e2e`, wp-theme กับ wp-plugin `pnpm e2e:quiet` และ `test` เป็น `composer test`, event-landing `ไม่มี`
  - init: ถาม E2E และ Local ในรอบเดียวกับคำสั่งเดิม ค่าเริ่มของ Local คือคำสั่งใน S3 โหมด `overwrite=unchanged` ไม่ทับ `AGENTS.md` จึงพิมพ์สองบรรทัดที่ต้องเติมในสรุป โปรเจกต์ไม่มี compose หรือไม่มี script `composer test` ให้บอกในสรุป
  - ตาม: `K/init/SKILL.md:87,178` (วิธีถามและแทนค่า `GATE2_CMD`)
  - ไม่ทำ: ไม่แก้ `package.json` หรือ `composer.json` เรื่อง script test และ e2e
  - ผลตรวจ: `jq` `.test` ของ 4 stack ไม่มี e2e · grep `TEST_CMD` lefthook.yml → 0 · diff 21 และ 23 → ว่าง (9395e5d)
- [x] **S5 release และเอกสาร 0.35.0** (M) (R4, R5) ทดสอบแยก: `claude plugin validate --strict plugins/int`, `claude plugin validate --strict .`, `grep -nE 'gh pr merge|deploy' plugins/int/skills/release/SKILL.md`, `jq -r .version plugins/int/.claude-plugin/plugin.json` Done: validate ผ่าน, ทุกบรรทัดที่ grep เจอเป็นข้อห้ามหรือเป็นหน้าที่ของเจ้าของ, ได้ `0.35.0`
  - ไฟล์: `K/release/SKILL.md` (ใหม่), `int.md` (Gate: Production, แถว Deploy ในตารางเฟส `:16`, ลำดับ command), `STD:72-100` (ตารางเฟสและตาราง command), `STD:164-175` กับประวัติ, `README.md:57-90,106`, `CLAUDE.md` (รายชื่อ skill), `CHANGELOG.md`, `plugin.json`
  - release: เจ้าของสั่ง → ดู PR ที่ merge หลัง tag `v*` ล่าสุด (ไม่มี tag ใช้เลขใน manifest) → เสนอเลข → branch `release/v<เลข>` แก้ manifest (`package.json`, WordPress เพิ่ม `Version:` และ `Stable tag` ถ้ามี) กับ `CHANGELOG.md` → รัน Check, Build, Test, Gate 2, E2E → **หยุด**ให้เจ้าของยืนยันเลขและผล → push และเปิด PR → เจ้าของ merge → ติด tag
  - ติด tag: `git fetch`, `git tag -a v<เลข> origin/<base>`, `git push origin v<เลข>` ขณะยืนบน branch release (อยู่บน main hook `no-main` จะกัน) ดู `.github/workflows` ก่อน ถ้า tag ทำให้ deploy ให้เจ้าของกดเอง
  - test หรือ e2e ไม่ผ่าน: หยุดรายงาน แก้เป็นงานแยกแล้วเริ่ม release ใหม่
  - CHANGELOG "repo ที่ init ไว้แล้ว": รัน `/int:init`, เติม `- E2E:` กับ `- Local:`, ย้าย e2e ออกจาก Test, Gate 2 และ `ci:local`, เอา test ออกจาก pre-push, ใส่ `name:` ใน compose
  - ตาม: `K/pr/SKILL.md:14-33`, `CHANGELOG.md:1-30`
  - ไม่ทำ: ไม่ merge ไม่ deploy ไม่สร้าง GitHub Release ไม่เพิ่มข้อตรวจใน `/int:doctor` ไม่เปลี่ยนวิธีออก version ของ int-dev
  - ผลตรวจ: validate `plugins/int` และ `.` → passed · grep `gh pr merge|deploy` ใน release เหลือแต่ข้อห้ามหรือหน้าที่เจ้าของ · version `0.35.0` (8b34430)
- [x] **C1 แก้โค้ดหลังติ๊ก G2 ต้อง verify ใหม่ได้** (R1) ทดสอบแยก: ไล่เงื่อนไข pr, verify และ int.md จากสถานะ "G2 ติ๊กแล้ว มีโค้ดใหม่" ต้องกลับไปรันรอบเต็มได้ก่อน push
  - ผลตรวจ: `claude plugin validate --strict plugins/int` และ `.` → passed · diff 21-rules-nextjs → ว่าง · อ่าน/grep ข้อความตาม "ทดสอบแยก:" แล้ว (0a1d460)
- [x] **C2 ด่านติด tag ดูรายบรรทัดใน manifest** (R1, R5) ทดสอบแยก: อ่าน "ติด tag" การเปลี่ยนใน manifest นอกจากเลข version ต้องบังคับรันชุดเต็มใหม่
  - ผลตรวจ: `claude plugin validate --strict plugins/int` และ `.` → passed · diff 21-rules-nextjs → ว่าง · อ่าน/grep ข้อความตาม "ทดสอบแยก:" แล้ว (0a1d460)
- [x] **C3 release จด commit ที่ test และไม่รับโค้ดแก้บน branch release** (R1, R5) ทดสอบแยก: อ่าน skill ว่าโค้ดที่เปลี่ยนก่อน push ต้องรันใหม่ commit ที่ test อยู่ใน PR body ไม่รู้ commit ห้ามติด tag
  - ผลตรวจ: `claude plugin validate --strict plugins/int` และ `.` → passed · diff 21-rules-nextjs → ว่าง · อ่าน/grep ข้อความตาม "ทดสอบแยก:" แล้ว (0a1d460)
- [x] **C4 `test:db` อยู่ในรอบเต็ม** (R1, R5) ทดสอบแยก: `grep -n 'Gate 2' plugins/int/skills/nextjs-prisma/SKILL.md` เจอคำสั่งให้ใส่ `pnpm test:db`
  - ผลตรวจ: `claude plugin validate --strict plugins/int` และ `.` → passed · diff 21-rules-nextjs → ว่าง · อ่าน/grep ข้อความตาม "ทดสอบแยก:" แล้ว (0a1d460)
- [x] **C5 งาน S เข้ารอบโค้ดได้** (R2) ทดสอบแยก: ไล่ "เลือกรอบ" ด้วยงาน S ที่ยังไม่มี commit ต้องได้รอบโค้ด
  - ผลตรวจ: `claude plugin validate --strict plugins/int` และ `.` → passed · diff 21-rules-nextjs → ว่าง · อ่าน/grep ข้อความตาม "ทดสอบแยก:" แล้ว (0a1d460)
- [x] **C6 scaffold ของ RBAC ไม่วางไฟล์ test ก่อนเจ้าของตรวจ** (R7) ทดสอบแยก: อ่าน `int:nextjs-rbac` ไฟล์ test คัดในรอบ test
  - ผลตรวจ: `claude plugin validate --strict plugins/int` และ `.` → passed · diff 21-rules-nextjs → ว่าง · อ่าน/grep ข้อความตาม "ทดสอบแยก:" แล้ว (0a1d460)
- [x] **C7 มาตรฐานไม่เขียนให้รัน e2e ต่อ milestone** (R4) ทดสอบแยก: `grep -n 'e2e' source/10-claude-project-standard.md` ไม่เหลือข้อความให้รันต่อ milestone
  - ผลตรวจ: `claude plugin validate --strict plugins/int` และ `.` → passed · diff 21-rules-nextjs → ว่าง · อ่าน/grep ข้อความตาม "ทดสอบแยก:" แล้ว (0a1d460)
- [x] **C8 งาน L แบบ PR เดียวตอนจบไม่ย้อนไป milestone เก่า** (R1) ทดสอบแยก: ไล่จาก "G2-M1 ติ๊กแล้ว, ตอนจบ, มีโค้ด M2" ต้องไป Gate 2 ของ M2
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · ไล่ข้อความตาม "ทดสอบแยก:" แล้ว
- [x] **C9 release ที่ล้มหรือถูกปิดเริ่มใหม่ได้** (R5) ทดสอบแยก: ไล่ "ข้อ 4 ล้ม", "PR release ถูกปิด", "test บน merge commit ล้ม" ต้องออก release ที่มีโค้ดแก้ได้
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · ไล่ข้อความตาม "ทดสอบแยก:" แล้ว
- [x] **C10 release จำ base ของตัวเอง** (R5) ทดสอบแยก: ตั้ง release line อื่น ทุกขั้นรวม session ใหม่ใช้ค่าเดียวกัน
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · ไล่ข้อความตาม "ทดสอบแยก:" แล้ว
- [x] **C11 plan เก่าที่ story ครบเข้า build ได้** (R1, R7) ทดสอบแยก: plan approved, story ครบ, ไม่มี `T-M<n>` ต้องเติม marker ได้
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · ไล่ข้อความตาม "ทดสอบแยก:" แล้ว
- [x] **C12 กัน `docker volume remove` (ชื่อพ้องของ `rm`)** (R3) ทดสอบแยก: `deny.test.sh` กรณี `docker volume remove <ชื่อ>` ถูกกัน และ `docker volume ls` ยังใช้ได้
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · `jq -e .` settings.json → ผ่าน (00015bf)
