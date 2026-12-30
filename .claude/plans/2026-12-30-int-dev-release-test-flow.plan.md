# int-dev: เจ้าของตรวจโค้ดและลองบนเครื่องก่อนเขียน test, e2e ตอน release และระบบ version

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2026-12-30 · ผู้ขอยืนยัน: หม่อน · Task: Item 382

ตรงกับแถว M "อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process": กติกาชุดเดียวใน plugin เดียว ออกใน PR เดียว ไม่มี migration, auth หรือหน้าจอใหม่ ทบทวนหลัง clarify แล้วคงเดิม effort ของ session: high

## Intent

คำสั่งของหม่อน (คำต่อคำ, 2026-12-30):

- "ฉันอยากปรับกระบวนการเทส ไม่ให้ถี่ต่อ story และแรับกระบวนส่งโค้ให้ฉันตรวจบนเครื่องก่อน แบบสร้าง docker compose ไม่สร้าง container จำนวนมาก และรัน e2e เมื่อต้องการ release ใหม่ สร้างระบบ version ด้วย ใน dev process และ int-dev"
- "รีวิวการทำงานโค้ด ให้มีการเขียนคำอธิบายแต่ละ method ที่เรียกใช้ input return อะไร และปรับให้ฉันรีวิวโค้ด แล้วค่อยสร้าง เทส"
- แก้หลังเห็น plan แรก: "เรื่อง Method ไม่ได้จำเป็นฉันอยากอธิบายให้เห็นว่า เมื่อมีการเขียน หรือปรับปรุงอะไรเพิ่มเติม ก็ให้มีการบอกแบบสั้นๆ ไว้ แล้วเดี่ยวฉันจะเป็นคนอ่านโค้ด และลองระบบบนเครื่องนั้นแหละ จะได้ไม่ต้องมีกระบวนการเยอะ"

ปัญหา: test รันทุก story, ซ้ำใน verify และซ้ำอีกตอน push (stack WordPress ตั้ง Test เป็น e2e จึงรัน e2e ทุกครั้ง) เจ้าของเห็นงานหลัง test เขียนไปแล้ว ทุก worktree ได้ container ชุดใหม่ และไม่มีขั้นออก release

ผลที่ต้องการ:

เขียนโค้ด → บอกสั้นๆ ว่าเปลี่ยนอะไร → เจ้าของอ่านโค้ดและลองบนเครื่อง → เขียนและรัน test เมื่อเจ้าของสั่ง → Gate 2 → PR ส่วน e2e รันเมื่อเจ้าของสั่ง release

ขอบเขต: `source/`, `plugins/int/`, README, `CLAUDE.md`, `CHANGELOG.md` ทุก stack ที่รองรับ
ไม่รวม: แก้โปรเจกต์จริง, dev-process นอก repo (มีรายการท้าย plan), deploy production, คำอธิบายราย method

ผลสำรวจเลขบรรทัดและผลการลอง docker compose: `.claude/plans/completed/2026-12-30-int-dev-release-test-flow-history.md` (อ่านก่อนลงมือ)

ตัวย่อ: `T/` = `plugins/int/templates/`, `K/` = `plugins/int/skills/`, `STD` = `source/10-claude-project-standard.md`, `int.md` และ `agents.md` = ไฟล์ใน `T/base/.claude/rules/` เลขบรรทัดอ้าง commit `93a5012`

## Clarify

หม่อนตอบผ่าน coordinator 2026-12-30

- Q: ตรวจโค้ดและเปิดระบบดูตอนไหน → A: ครั้งเดียวเมื่อโค้ดเสร็จครบ (งานใหญ่ครั้งเดียวต่อช่วง) อ่านโค้ดและลองระบบรอบเดียวกัน แล้วค่อยเขียน test (หม่อน 2026-12-30)
- Q: คำอธิบาย method อยู่ที่ไหน → A: เดิมเลือก comment กับตารางสรุป แล้ว**ยกเลิก**ในรอบ Gate 1 แรก เหลือข้อความสั้นตอนส่งให้ตรวจ (หม่อน 2026-12-30)
- Q: compose มีอะไรบ้าง → A: ทั้งระบบ ชุดเดียวต่อโปรเจกต์ build ใหม่เมื่อสลับงาน (หม่อน 2026-12-30)
- Q: release หนึ่งครั้งคืออะไร → A: เมื่อหม่อนสั่ง รวมหลาย PR ที่ merge แล้วเป็นหนึ่ง version รัน test เต็มชุดและ e2e ตอนนั้น (หม่อน 2026-12-30)
- Q: hook ตอน push ยังรัน test ไหม → A: เหลือตรวจรูปแบบโค้ด, build และกัน push เข้า main ส่วน test ใช้ผลรอบที่หม่อนสั่ง หม่อนรับทราบแล้วว่า WordPress ส่วนที่มีแต่ e2e จะไม่มี test อัตโนมัติก่อน push (หม่อน 2026-12-30)

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate 1, Gate 2, merge และ production เป็นของคน | ✅ คงเดิม `/int:release` ไม่ merge และไม่ deploy |
| ขนาดงาน, โครง plan, ไม่มีป้ายค้าง, ไม่เกิน 40 KB | ✅ M ตามแถว process, หัวข้อครบตาม TEMPLATE, ประมาณ 33 KB |
| 5 ขั้น: test ที่ fail ก่อนโค้ด | ❌ ตั้งใจเปลี่ยนตาม R7 ที่หม่อนสั่ง งานนี้ใช้ลำดับใหม่กับตัวเองด้วย |
| คนเขียนทีละคน | ✅ story ทำตามลำดับใน session เดียว |
| ข้อตรวจตอน review, `/security-review` | ✅ อยู่ใน `/int:verify` ที่เดิม ไม่ลดระดับ |
| coverage 80% | ✅ "ไม่ได้วัด": Markdown, JSON และ shell script ไม่มีเครื่องมือวัด |
| Corporate Identity | ✅ ไม่เกี่ยว |
| ห้ามลดความเข้มของ check | ❌ เอา test ออกจาก hook ตอน push หม่อนตัดสินใน clarify ชดเชยด้วยเงื่อนไขใน `/int:pr` (R1) |
| ห้าม push main, force push, `--no-verify`, แตะ `.env` | ✅ deny เดิมอยู่ครบ |
| `CLAUDE.md`: Do not add hooks or commands | ❌ เพิ่ม `/int:release` ตัวเดียว (ดู Complexity Tracking) |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ❌ `/int:release` (ดูตาราง) |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่มีตาราง |
| ทดสอบแบบ integration ก่อน | ✅ `deny.test.sh` ใช้ไฟล์ settings จริง |

### Complexity Tracking

| ข้อที่ไม่ผ่าน | เหตุผล | ทางที่ง่ายกว่าและเหตุที่ไม่เลือก |
| --- | --- | --- |
| `/int:release` | release เริ่มจาก main หลังหลาย PR merge แล้ว และเป็นที่เดียวที่รัน e2e | ใส่ใน `/int:pr`: ใช้ไม่ได้ เพราะ `/int:pr` ทำงานบน branch ของงานเดียวและเริ่มจาก Gate 2 ของ plan นั้น |

## ผลกระทบต่อ data model

ไม่มี

## ระดับข้อมูล

ไม่มี

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `int.md`, `K/build`, `K/verify`, `K/pr`, `T/base/lefthook.yml` | ไม่รัน test ต่อ story: story ติ๊กได้หลัง commit และมี `ผลตรวจ:` ของ Check กับ Build · test ชุดเต็มรันครั้งเดียวใน `/int:verify` หลังแก้ข้อที่รีวิวเจอ (รันเพิ่มเฉพาะเมื่อ test ล้มแล้วต้องแก้โค้ด) · hook ตอน push เหลือ no-main, Check, Build · `/int:pr` ไม่ push ถ้าโค้ดเปลี่ยนหลังรอบ test นั้น |
| R2 | `K/build`, `int.md`, `T/base/AGENTS.md` | จบรอบโค้ด `/int:build` เปิดระบบด้วยคำสั่งในบรรทัด `- Local:` แล้วหยุดรอเจ้าของอ่านโค้ดและลอง งานที่ไม่มีระบบให้เปิดส่งแค่ข้อความ (ข้อสมมติ Gate 1 ข้อ 2) |
| R3 | `int.md`, `T/base/.claude/settings.json`, `source/21-rules-nextjs/`, `K/nextjs-prisma`, `K/nextjs-better-auth` | compose ทั้งระบบชุดเดียวต่อโปรเจกต์ ชื่อชุดตายตัว สลับงานใช้ container เดิม ปิดแล้วข้อมูลอยู่ คำสั่งลบข้อมูลถูก deny สำหรับ agent |
| R4 | `T/stacks/*/stack.json`, `source/21-rules-nextjs/testing.md`, `source/23-rules-wordpress/testing.md`, `agents.md`, `T/base/AGENTS.md` | e2e แยกเป็นบรรทัด `- E2E:` รันเฉพาะใน `/int:release` บรรทัด Check, Test, Gate 2 ห้ามมี e2e |
| R5 | `K/release` (ใหม่), `int.md` | version `MAJOR.MINOR.PATCH` (ข้อสมมติ Gate 1 ข้อ 1), `CHANGELOG.md`, tag `v<เลข>` และขั้นออก release |
| R6 | `K/build`, `K/pr` | ข้อความสั้นตอนส่งให้ตรวจ 3 บรรทัด: `เปลี่ยน:` เพิ่มหรือแก้อะไร, `ไฟล์:` อยู่ไหน, `ลองที่:` ลิงก์หรือหน้าจอ ใช้ข้อความเดียวกันใน PR และแจ้งแบบเดียวกันเมื่อแก้เพิ่มภายหลัง |
| R7 | `int.md`, `K/build`, STD, `source/21-rules-nextjs/testing.md`, `source/23-rules-wordpress/testing.md` | เขียนไฟล์ test หลังเจ้าของตรวจโค้ดแล้วและสั่ง test เท่านั้น test ไม่ผ่านยังต้องแก้โค้ด ไม่แก้ test |

## Milestone M1: ลำดับใหม่, compose และ release

`*.test.sh` และ `*.test.mjs` รันเฉพาะหลังหม่อนสั่ง (`T-M1`)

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
- [ ] **T-M1** หม่อนตรวจแล้ว เขียน test (ไม่เปิดระบบ: repo นี้เป็นเอกสารและ script) เพิ่มกรณีใน `deny.test.sh`: ลบ volume ถูกกัน ส่วน `down`, `stop`, `up` และ `git push origin v1.4.2` ไม่ถูกกัน
  - ตรวจโดย: หม่อน 2026-12-30
  - ผลตรวจ: `bash plugins/int/skills/init/deny.test.sh` → ผ่าน 58 ล้ม 0 (562492c)
- [ ] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (รัน `deny.test.sh`, `doctor.test.sh`, `merge-settings.test.sh`, `antigravity.test.sh`, `int-checks.test.mjs` และ `diff` ทุกคู่ใน `CLAUDE.md`)

## Risks

- **รู้และรับแล้ว:** งาน JS และ flow ของ WordPress มีแต่ e2e จึงไม่มี test อัตโนมัติก่อน push และ e2e ที่เขียนใหม่รันครั้งแรกตอน release → ข้อความที่ส่งให้ตรวจบอกว่าส่วนนั้นยังไม่มี test และห้ามรายงานว่าผ่าน
- รีวิวใน `/int:verify` อาจทำให้แก้โค้ดหลังหม่อนตรวจแล้ว → แจ้งสั้นๆ ที่ Gate 2 ว่าแก้อะไร test รันหลังแก้เสมอ
- e2e ล้มตอน release หลังรวมหลาย PR หาต้นเหตุยากขึ้น → แสดงรายการ PR ตั้งแต่ version ก่อน
- test ที่เขียนหลังโค้ดอาจจับบั๊กไม่ได้ → เขียนจาก "ทดสอบแยก:" ของ story ไม่ใช่จากโค้ด และ verifier ตรวจเทียบ Requirements
- คน push เองโดยไม่ผ่าน `/int:pr` จะไม่มีอะไรบังคับ test → hook ยังมี Check และ Build
- สลับไปงานที่ฐานข้อมูลต่างกัน ระบบอาจเปิดไม่ได้ → หยุดถาม หม่อนสั่งล้างข้อมูลทดลองเอง
- deny จับแค่ข้อความคำสั่ง กันการลบ volume ได้ไม่ทุกรูปแบบ → มีกฎใน `int.md` อีกชั้น

## ตัดสินใจเอง (technical, decided)

- ขั้นส่งให้ตรวจอยู่ท้าย `/int:build` ไม่มี `/int:review`
- test ชุดเต็มอยู่ใน `/int:verify` หลังรีวิว จึงรันครั้งเดียวบนโค้ดสุดท้าย เว้นแต่ล้มแล้วต้องแก้
- CHANGELOG ของโปรเจกต์เขียนตอน release จาก PR ที่ merge แล้ว ไม่บังคับทุก PR
- กฎ compose อยู่ใน `int.md` ไม่แยกไฟล์ และไม่เพิ่มข้อตรวจใน doctor
- build: `/int:release` ติด tag บน merge commit ของ PR release และเทียบกับ commit ที่ test ก่อน (แผนเดิมติดที่ `origin/<base>` ซึ่งอาจมี PR แทรกที่ยังไม่ได้ test ร่วมกัน)
- build: `int.md` ระบุว่าผล Gate 2 ต้องครบทุกคำสั่งบน commit เดียวกัน `/int:pr` ตรวจไฟล์ค้าง commit ด้วย และ `/int:flow` รู้จัก branch `release/*` (เพิ่ม `git tag --list` ใน allowed-tools)

## Gate 1 questions

Analyze: สะอาด 2026-12-30 (รอบหลังทำให้เบาลงพบ HIGH 1, MEDIUM 1, LOW 5 แก้ครบตามคำแนะนำ ไม่ได้ส่งตรวจซ้ำเพราะผู้ประสานงานสั่งให้ตรวจครั้งเดียว)

1. เลข version แบบ `1.4.2` ใช้ได้ไหม (เปลี่ยนใหญ่.เพิ่มความสามารถ.แก้บั๊ก) ผู้ช่วยเสนอเลข หม่อนยืนยันทุก release
   - A (แนะนำ): ใช้แบบนี้ ดูเลขแล้วรู้ว่าเปลี่ยนมากแค่ไหน และทุกโปรเจกต์มีเลขแบบนี้อยู่แล้ว
   - B: ใช้ปีและเดือน เช่น `2026.12.1` รู้ว่าออกเมื่อไร แต่ไม่รู้ว่าเปลี่ยนมากแค่ไหน
   - C: เลขเรียง 1, 2, 3 ง่ายสุด แต่ไม่บอกอะไรเพิ่ม
2. งานที่ไม่มีระบบให้เปิด เช่น เอกสาร ข้ามการเปิดบนเครื่องได้ไหม
   - A (แนะนำ): ข้ามได้ แต่หม่อนยังได้ข้อความสั้นและอ่านสิ่งที่แก้ก่อนส่ง
   - B: ข้ามทั้งหมด ไปรอที่ Gate 2 เร็วกว่า แต่หม่อนเห็นช้าลง
   - C: ไม่ข้าม ต้องเปิดระบบทุกงานแม้ไม่มีอะไรให้ดู
3. แต่ละโปรเจกต์ได้ชุด docker compose อย่างไร
   - A (แนะนำ): int-dev ให้กฎสั้นๆ แต่ละโปรเจกต์ปรับของเดิมเป็นงานเล็กหนึ่งงาน เพราะแต่ละระบบใช้บริการไม่เหมือนกัน
   - B: int-dev แจกไฟล์สำเร็จรูป เริ่มโปรเจกต์ใหม่เร็วกว่า แต่โปรเจกต์เดิมใช้ไม่ได้ตรงๆ และต้องดูแลหลายชุด
   - C: ให้ `/int:init` สร้างให้ตามที่พบ สะดวกสุด แต่ผลไม่แน่นอน

### คำตอบ Gate 1

- รอบแรก (หม่อน 2026-12-30): ยังไม่อนุมัติ ขอให้เบาลง ยกเลิกคำอธิบายราย method, ไม่เพิ่มรีวิวก่อนหม่อนตรวจ, ไม่เพิ่ม `/int:review`

- รอบสอง (หม่อน 2026-12-30): อนุมัติ "อนุมัติ เริ่มได้เลย" ยืนยันทุกข้อใน plan: ข้อ 1 เลข version แบบ `1.4.2` · ข้อ 2 งานที่ไม่มีระบบให้เปิดข้ามการเปิดบนเครื่องได้ · ข้อ 3 int-dev ให้กฎ compose สั้นๆ แต่ละโปรเจกต์ปรับเอง · เพิ่ม `/int:release`

## dev-process นอก repo ที่ต้องปรับให้ตรงกัน (ผู้ประสานงานแก้)

ไม่พบไฟล์ dev-process ในเครื่องนี้ จึงเป็นหัวข้อ ไม่ได้อ้างบรรทัด

1. ลำดับ: build → หม่อนตรวจ → สั่ง test → build รอบ test → converge → verify → Gate 2 → pr ส่วน release เป็น Item แยก
2. "เขียนไฟล์ test ตามแผนได้แต่ยังไม่รัน" เปลี่ยนเป็น "ยังไม่เขียน test จนกว่าหม่อนตรวจโค้ดและสั่ง test"
3. รายงานจบ build ใช้ข้อความ 3 บรรทัด (`เปลี่ยน:`, `ไฟล์:`, `ลองที่:`) ส่งต่อให้หม่อนได้ทันที
4. "test รันเมื่อพี่สั่ง" คงไว้ คำสั่ง test ครั้งเดียวครอบรอบ test ถึง Gate 2 ของงานนั้น และคำสั่ง release ครอบ test เต็มชุดกับ e2e
5. "hook อาจรัน test จึงห้าม push" ใช้เฉพาะ repo ที่ hook ยังเป็นแบบเก่า
6. ส่งให้หม่อนเปิดระบบทีละงานต่อโปรเจกต์ worker ห้ามสร้าง compose ชุดใหม่หรือลบ volume
7. หลัง 0.35.0 ออก เปิด Item ต่อโปรเจกต์ให้รับกติกาใหม่ตาม CHANGELOG
8. `~/.claude/CLAUDE.md` ของหม่อน บรรทัด "Run the full e2e / slow suites once per milestone" ขัดกับ R4 หม่อนแก้เอง


## Converge 1 (M1)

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


## Converge 2 (M1)

- [x] **C8 งาน L แบบ PR เดียวตอนจบไม่ย้อนไป milestone เก่า** (R1) ทดสอบแยก: ไล่จาก "G2-M1 ติ๊กแล้ว, ตอนจบ, มีโค้ด M2" ต้องไป Gate 2 ของ M2
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · ไล่ข้อความตาม "ทดสอบแยก:" แล้ว
- [x] **C9 release ที่ล้มหรือถูกปิดเริ่มใหม่ได้** (R5) ทดสอบแยก: ไล่ "ข้อ 4 ล้ม", "PR release ถูกปิด", "test บน merge commit ล้ม" ต้องออก release ที่มีโค้ดแก้ได้
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · ไล่ข้อความตาม "ทดสอบแยก:" แล้ว
- [x] **C10 release จำ base ของตัวเอง** (R5) ทดสอบแยก: ตั้ง release line อื่น ทุกขั้นรวม session ใหม่ใช้ค่าเดียวกัน
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · ไล่ข้อความตาม "ทดสอบแยก:" แล้ว
- [x] **C11 plan เก่าที่ story ครบเข้า build ได้** (R1, R7) ทดสอบแยก: plan approved, story ครบ, ไม่มี `T-M<n>` ต้องเติม marker ได้
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · ไล่ข้อความตาม "ทดสอบแยก:" แล้ว


## Converge 3 (M1)

ครบ 2026-12-30


## Converge 4 (M1)

- [x] **C12 กัน `docker volume remove` (ชื่อพ้องของ `rm`)** (R3) ทดสอบแยก: `deny.test.sh` กรณี `docker volume remove <ชื่อ>` ถูกกัน และ `docker volume ls` ยังใช้ได้
  - ผลตรวจ: `claude plugin validate --strict plugins/int` → passed · `jq -e .` settings.json → ผ่าน (00015bf)
