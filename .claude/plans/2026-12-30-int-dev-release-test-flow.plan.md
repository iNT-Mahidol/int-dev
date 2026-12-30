# int-dev: เจ้าของรีวิวโค้ดและตรวจบนเครื่องก่อนเขียน test, e2e ตอน release และระบบ version

สถานะ: draft · ขนาด: M · อนุมัติโดย: - · ผู้ขอยืนยัน: หม่อน · Task: Item 382 (task_697c944f943c)

ตรงกับแถว M "อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process": แก้เอกสารมาตรฐาน skill และแม่แบบใน plugin เดียว ไม่แตะระบบหรือข้อมูลจริง ทบทวนหลัง clarify แล้วคงเป็น M: แตะหลายไฟล์แต่เป็นกติกาชุดเดียว ออกใน PR เดียว ไม่มี migration, auth หรือหน้าจอใหม่ effort ของ session: high

## Intent

คำสั่งของหม่อน (คำต่อคำ, 2026-12-30):

- "ฉันอยากปรับกระบวนการเทส ไม่ให้ถี่ต่อ story และแรับกระบวนส่งโค้ให้ฉันตรวจบนเครื่องก่อน แบบสร้าง docker compose ไม่สร้าง container จำนวนมาก และรัน e2e เมื่อต้องการ release ใหม่ สร้างระบบ version ด้วย ใน dev process และ int-dev"
- "รีวิวการทำงานโค้ด ให้มีการเขียนคำอธิบายแต่ละ method ที่เรียกใช้ input return อะไร และปรับให้ฉันรีวิวโค้ด แล้วค่อยสร้าง เทส"

ปัญหา:

- `/int:build` รัน Check, Test, Build ทุก story, `/int:verify` รันอีกอย่างน้อยหนึ่งรอบ แล้ว hook ตอน push รันซ้ำอีกรอบ
- stack `wp-theme` และ `wp-plugin` ตั้ง `test` เป็น `pnpm e2e:quiet` จึงรัน e2e ทุก story และทุก push
- เจ้าของเห็นงานครั้งแรกเป็น findings กับผลรันที่ Gate 2 ไม่มีขั้นอ่านโค้ดหรือเปิดระบบเองก่อน push และตอนนั้น test เขียนไปแล้ว
- มาตรฐานไม่พูดถึง docker compose ของโปรเจกต์ compose ที่ไม่มี `name:` ใช้ชื่อโฟลเดอร์เป็นชื่อชุด ทุก worktree จึงได้ container และ volume ชุดใหม่
- ไม่มีขั้นออก release: ไม่มีกติกาเลข version, CHANGELOG หรือ tag

ผลที่ต้องการ (R# เต็มอยู่ในหัวข้อ Requirements หลัง clarify):

- R1 ไม่รัน test ทุก story
- R2 ก่อน push/PR เจ้าของเปิดระบบตรวจเองบนเครื่อง
- R3 docker compose ชุดเดียวต่อโปรเจกต์ ใช้ซ้ำได้ ปิดหรือล้างโดยไม่ลบข้อมูลโดยไม่ตั้งใจ
- R4 e2e เฉพาะตอนเตรียม release
- R5 ระบบ version ของโปรเจกต์ที่ใช้ int-dev: เลข version, บันทึกการเปลี่ยนแปลง, ขั้นออก release
- R6 method มีคำอธิบายว่าทำอะไร รับอะไร คืนอะไร
- R7 เขียนโค้ดเสร็จ → เจ้าของรีวิวโค้ด → จึงเขียนไฟล์ test

ขอบเขต: `source/`, `plugins/int/templates/`, `plugins/int/skills/`, README, CLAUDE.md, version และ CHANGELOG ของ plugin ทุก stack ที่รองรับ

ไม่รวม: แก้โปรเจกต์จริง (แต่ละ repo รับเองตอนรัน `/int:init`), dev-process นอก repo (มีรายการท้าย plan ให้ผู้ประสานงานแก้), deploy production

### จุดที่ต้องแก้ (สำรวจแล้ว)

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

## Clarify

หม่อนตอบผ่าน coordinator 2026-12-30 เลือก A ทุกข้อ

- Q: รีวิวโค้ดและเปิดระบบดูตอนไหน → A: ครั้งเดียวเมื่อโค้ดเสร็จครบ (งานใหญ่ครั้งเดียวต่อช่วง) อ่านโค้ดและลองระบบในรอบเดียวกัน แล้วค่อยเขียน test (หม่อน 2026-12-30)
- Q: คำอธิบาย method อยู่ที่ไหน ครอบแค่ไหน → A: เป็น comment ในโค้ด เฉพาะ method ที่ไฟล์อื่นเรียกใช้ พร้อมตารางสรุปตอนส่งรีวิว (หม่อน 2026-12-30)
- Q: compose ที่ใช้ตรวจมีอะไรบ้าง → A: ทั้งระบบ (เว็บ ฐานข้อมูล บริการประกอบ) ชุดเดียวต่อโปรเจกต์ build ใหม่เมื่อสลับงาน (หม่อน 2026-12-30)
- Q: release หนึ่งครั้งคืออะไร → A: เมื่อหม่อนสั่ง รวมหลาย PR ที่ merge แล้วเป็นหนึ่ง version รัน test เต็มชุดและ e2e ตอนนั้น (หม่อน 2026-12-30)
- Q: hook ตอน push ยังรัน test ไหม → A: ตรวจรูปแบบโค้ดกับ build และยังกัน push เข้า main ส่วน test ใช้ผลรอบที่หม่อนสั่งก่อนส่งโค้ด หม่อนรับทราบก่อนตอบว่างาน WordPress ส่วนที่มีแต่ e2e จะไม่มี test อัตโนมัติก่อน push (หม่อน 2026-12-30)

## Constitution check

| กฎ (`T/base/.claude/rules/int.md`) | ผล |
| --- | --- |
| Gate 1: ไม่มีโค้ดก่อนอนุมัติ | ✅ แก้เฉพาะไฟล์ plan นี้ |
| Gate 2: หยุดก่อน push | ✅ `G2-M1` กติกาใหม่คง Gate 2 ไว้ และเพิ่มจุดรีวิวก่อนหน้า |
| Merge และ production เป็นของคน | ✅ `/int:release` ไม่ merge และไม่ deploy |
| ขนาดงาน | ✅ M มีเหตุผล ทบทวนหลัง clarify แล้ว |
| Plan: โครงครบ ทุก R# มี story ไม่มีป้ายค้าง | ✅ |
| 5 ขั้น: test ที่ fail ก่อนโค้ด | ❌ ตั้งใจเปลี่ยน: หม่อนสั่ง R7 (2026-12-30) งานนี้ใช้ลำดับใหม่กับตัวเองด้วย (`RV-M1` แล้วจึง `T-M1`) |
| คนเขียนทีละคน | ✅ story ทำตามลำดับใน session เดียว |
| ข้อตรวจตอน review: coverage 80% | ✅ เขียน "ไม่ได้วัด": Markdown, JSON และ shell script ไม่มีเครื่องมือวัด ใช้ test ของ script ใน `T-M1` แทน |
| Corporate Identity | ✅ ไม่เกี่ยว ไม่มีหน้าจอ |
| ห้ามลดความเข้มของ check | ❌ ตั้งใจเปลี่ยน: เอา test ออกจาก hook ตอน push หม่อนตัดสินใน clarify ข้อ 5 ชดเชยด้วยเงื่อนไขใน `/int:pr` ที่ต้องมีผล test ของโค้ดล่าสุด (R8) |
| ห้าม push main, force push, `--no-verify` | ✅ deny เดิมอยู่ครบ |

| กฎของ repo (`CLAUDE.md`) | ผล |
| --- | --- |
| Do not add hooks or commands | ❌ เพิ่ม skill ของขั้นใหม่ 2 ตัว (`/int:review`, `/int:release`) ขอยืนยันที่ Gate 1 ข้อ 3 ไม่เพิ่ม hook และ agent |
| แก้ `source/` ก่อนแล้วคัดไป `templates/` | ✅ ทุก story ที่แตะคู่กันมี `diff` ในวิธีทดสอบ |
| version ที่ `plugin.json` ที่เดียว และมี CHANGELOG | ✅ S9 |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ❌ เพิ่ม 2 skill (ดูตาราง) ไม่เพิ่ม dependency |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่มีตาราง |
| ทดสอบแบบ integration ก่อน | ✅ `doctor.test.sh` และ `deny.test.sh` รันของจริงบนไฟล์ชั่วคราว |

### Complexity Tracking

| ข้อที่ไม่ผ่าน | เหตุผล | ทางที่ง่ายกว่าและเหตุที่ไม่เลือก |
| --- | --- | --- |
| skill ใหม่ `/int:review` | จุดหยุดใหม่ที่เจ้าของต้องตอบก่อนเขียน test ต้องมี command ของตัวเองให้ coordinator สั่งและ `/int:flow` ชี้ได้ | ให้ `/int:verify` ทำสองโหมด: skill เดียวหยุดสองที่ ผู้เรียกไม่รู้ว่าอยู่โหมดไหน |
| skill ใหม่ `/int:release` | release รวมหลาย PR จึงไม่ผูกกับ plan ของงานใดงานหนึ่ง | ต่อท้าย `/int:pr`: `/int:pr` ทำงานต่อหนึ่ง branch งาน และจะพา e2e กลับมาทุก PR |

## ผลกระทบต่อ data model

ไม่มี (ชุดตรวจบนเครื่องใช้ฐานข้อมูลของโปรเจกต์เองใน volume แยก ไม่เพิ่มหรือแก้ตาราง)

## ระดับข้อมูล

ไม่มี (ไม่มีคอลัมน์ใหม่ กฎใหม่กำหนดว่าข้อมูลในชุดตรวจต้องเป็นข้อมูลสมมติ)

## ลำดับใหม่ของงาน

| ขั้น | command | ทำอะไร | หยุดรอเจ้าของ |
| --- | --- | --- | --- |
| 1 Plan | intent, clarify, plan, analyze | เหมือนเดิม | Gate 1 |
| 2 Build | `/int:build` (รอบโค้ด), `/int:converge` | เขียนโค้ดและคำอธิบาย method ทีละ story รัน Check กับ Build commit แล้วติ๊ก ไม่เขียนและไม่รัน test | - |
| 3 Review | `/int:review` | agent รีวิวและแก้ข้อ Important แล้วเปิดระบบ 1 ชุด ส่งตาราง method, ลิงก์ และสิ่งที่ควรลอง | **รีวิวโค้ดและลองระบบ** (`RV-M<n>`) |
| 4 Test | `/int:build` (รอบ test) | เขียน test ของทุก story แล้วรันรอบเดียวเมื่อเจ้าของสั่ง (`T-M<n>`) สั่งพร้อมกับตอบรีวิวได้ | คำสั่งรัน test |
| 5 Verify | `/int:verify` → `/int:pr` | verifier ตรวจ Requirements กับผล test แล้ว push และเปิด PR | Gate 2 |
| เมื่อสั่ง release | `/int:release` | รวม PR ที่ merge แล้ว เสนอเลข version เขียน CHANGELOG รัน test เต็มชุดและ e2e เปิด PR release | ยืนยันเลขและผล ก่อน push |

งาน L ทำขั้น 2-5 ทุก milestone งาน S ใช้ลำดับเดียวกันโดยไม่มี Gate 1, converge และ agent รีวิว

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `int.md`, `K/build`, `K/converge`, `K/verify`, `agents.md`, plan TEMPLATE, STD | ไม่รัน test ต่อ story: story ติ๊กได้หลัง commit และมี `ผลตรวจ:` ของ Check กับ Build test ทั้ง milestone (งาน M: ทั้งงาน) รันรอบเดียวที่ `T-M<n>` เมื่อเจ้าของสั่ง คำสั่งคือ `- Test:` และ `- Gate 2:` ใน `AGENTS.md` verifier ใช้ผลนั้น ไม่รันซ้ำถ้าโค้ดไม่เปลี่ยน |
| R2 | `K/review` (ใหม่), `int.md`, `K/flow`, `AGENTS.md` | ก่อน push มีจุดให้เจ้าของเปิดระบบเองที่ `/int:review` พร้อมลิงก์และสิ่งที่ควรลอง คำสั่งเปิดอยู่บรรทัด `- Local:` ใน `AGENTS.md` งานที่ไม่มีระบบให้เปิดเขียน `ไม่เปิดระบบ (<เหตุผล>)` แต่ยังรีวิวโค้ด (ข้อสมมติ รอยืนยันที่ Gate 1) |
| R3 | `source/20-rules-base/compose.md` (ใหม่) + template, `settings.json`, `source/21-rules-nextjs/{data,data-model}.md`, `K/nextjs-prisma`, `K/nextjs-better-auth`, `K/init`, `K/doctor` | compose ทั้งระบบชุดเดียวต่อโปรเจกต์ ชื่อชุดตายตัว สลับงานแล้วใช้ container เดิม ปิดแล้วข้อมูลอยู่ คำสั่งลบข้อมูลถูก deny สำหรับ agent |
| R4 | `T/stacks/*/stack.json`, `source/21-rules-nextjs/testing.md`, `source/23-rules-wordpress/testing.md`, `agents.md`, `AGENTS.md`, `K/verify`, STD | e2e แยกเป็นบรรทัด `- E2E:` ใน `AGENTS.md` รันเฉพาะใน `/int:release` บรรทัด Check, Test และ Gate 2 ห้ามมี e2e |
| R5 | `K/release` (ใหม่), `int.md`, `K/flow`, STD | version แบบ `MAJOR.MINOR.PATCH` (ข้อสมมติ รอยืนยันที่ Gate 1) เลขอยู่ใน manifest ของ stack, `CHANGELOG.md` และ tag `v<เลข>` มีขั้นออก release ตามหัวข้อ "ลำดับใหม่ของงาน" |
| R6 | `int.md` หัวข้อข้อตรวจตอน review, `K/build`, `K/review`, STD | method ที่ไฟล์อื่นเรียกใช้และถูกเพิ่มหรือแก้ มี comment เหนือ method: ทำอะไร, รับอะไร, คืนอะไร `/int:review` แสดงตาราง `ไฟล์:บรรทัด · method · ทำอะไร · รับ · คืน` จาก comment จริง ขาดนับเป็น Important |
| R7 | จุดทั้งหมดในแถว "test ก่อนโค้ด" ของตารางสำรวจ | เขียนไฟล์ test หลัง `RV-M<n>` ผ่านเท่านั้น test ไม่ผ่านยังต้องแก้โค้ด ไม่แก้ test โค้ดที่เปลี่ยนหลังรีวิวต้องแสดงที่ Gate 2 |
| R8 | `T/base/lefthook.yml`, STD, `K/pr`, `K/nextjs-prisma`, `source/21-rules-nextjs/testing.md` | hook ตอน push เหลือ no-main, Check, Build `/int:pr` ไม่ push ถ้า `T-M<n>` ไม่มีผลจริง หรือโค้ดเปลี่ยนหลัง commit ที่ test (clarify ข้อ 5) |
| R9 | `K/doctor`, `K/init`, README, `CLAUDE.md`, `CHANGELOG.md`, `plugin.json` | โปรเจกต์ที่ init ไว้แล้วรู้ว่าต้องย้ายอะไรเอง และ plan เก่าทำต่อได้ |

## Milestone M1: ลำดับใหม่ของงาน, compose, release

คำสั่งใน "ทดสอบแยก:" รันที่ราก repo ส่วน `*.test.sh` และ `*.test.mjs` รันใน `T-M1` เท่านั้น

- [ ] **S1 กติกากลาง** (M) (R1, R2, R5, R6, R7) ทดสอบแยก: `diff source/12-plan-template.md plugins/int/templates/base/.claude/plans/TEMPLATE.md` และ `grep -nE 'test ที่ fail ก่อน|test ก่อนโค้ด|TDD' plugins/int/templates/base/.claude/rules/int.md source/10-claude-project-standard.md` Done: diff ว่าง และ grep เหลือเฉพาะหัวข้อประวัติ
  - ไฟล์: `T/base/.claude/rules/int.md` (5 ขั้น, เครื่องมือตามเฟส, Slash command, รู้ขั้นจากไฟล์, Gate, บรรทัด story, ข้อตรวจตอน review), `STD:15-64,68-107,129-169,414-428,550-560`, `source/12-plan-template.md` + `TEMPLATE.md`, `T/base/CLAUDE.md:8`, `T/antigravity/GEMINI.md:14`
  - เนื้อหา: marker ใหม่ท้าย milestone เรียง `RV-M<n>` → `T-M<n>` → `G2-M<n>` · `RV` ติ๊กพร้อม `ผ่าน <ชื่อ> <วันที่> ที่ <commit>` · `T` มี `ผลตรวจ: <คำสั่ง> → <ยอด> (<commit>)`, `รอ test (<commit>)` หรือ `ไม่ได้วัด (<เหตุผล>)` · รู้ขั้นจากไฟล์: branch `release/*` → release, converge ครบและ `RV` ไม่ติ๊ก → review, `RV` ติ๊กและ `T` ไม่ติ๊ก → build รอบ test หรือรอเจ้าของสั่ง, `T` ติ๊ก → verify · งาน S ไม่มี plan ใช้ trailer `Owner-review: <ชื่อ> <วันที่>` ใน commit แรกหลังรีวิวผ่าน งาน S ที่ไม่มี test ให้เขียน การรีวิวคือ Gate 2 ในครั้งเดียว · plan เก่า: ไม่มี `RV`/`T` ให้ `/int:review` เติมก่อน `G2` และ story ที่ค้าง `รอ test` นับว่าโค้ดเสร็จ · บั๊ก: จดวิธีทำให้เกิดซ้ำก่อนแก้ แล้วให้ `/int:review` บอกวิธีลอง
  - ตาม: `int.md:22-34,58` รูปแบบ marker เดิม
  - ไม่ทำ: ไม่เปลี่ยน Gate 1, ขนาดงาน และ marker เดิม
- [ ] **S2 subagent** (S) (R1, R4, R7) ทดสอบแยก: `grep -nE 'e2e|E2E' plugins/int/templates/base/.claude/rules/agents.md source/10-claude-project-standard.md` Done: e2e เหลือเฉพาะแถว release และการติดตั้ง browser
  - ไฟล์: `T/base/.claude/rules/agents.md:10-34`, `STD:453-516`
  - เนื้อหา: แถว Review ย้ายไปก่อนจุดรีวิวของเจ้าของ, แถว E2E ใช้เฉพาะ `/int:release` (subagent กรอง log), ขนาด L ตัด e2e, brief converge บอกว่ายังไม่มี test เป็นเรื่องปกติ, brief verifier อ่านผลที่ `T-M<n>` และรัน Check กับ Build
  - ตาม: `agents.md:29-34`
  - ไม่ทำ: ไม่เพิ่ม agent ไม่เปลี่ยน model
- [ ] **S3 build, converge, flow** (M) (R1, R6, R7) ทดสอบแยก: `claude plugin validate --strict plugins/int` และ `grep -n 'เขียน test ก่อน' plugins/int/skills/build/SKILL.md` Done: validate ผ่าน grep ว่าง
  - ไฟล์: `K/build/SKILL.md`, `K/converge/SKILL.md:16,34`, `K/flow/SKILL.md:26-43`, `K/plan/SKILL.md:35`
  - เนื้อหา: build มีสองรอบ รอบโค้ด (คำอธิบาย method, Check, Build, commit, ติ๊ก) และรอบ test (เงื่อนไข `RV-M<n>` ติ๊ก เขียน test ตาม "ทดสอบแยก:" ทุก story, commit, หยุดถ้าเจ้าของยังไม่สั่งรัน, สั่งแล้วรันชุดเต็มหนึ่งรอบ, ไม่ผ่านแก้โค้ดแล้วรันเฉพาะตัวที่ล้ม ปิดท้ายด้วยชุดเต็ม) · converge จบไป `/int:review` · `/int:plan` เติม `RV` และ `T` ท้าย milestone
  - ตาม: `K/build/SKILL.md:18-41`
  - ไม่ทำ: ไม่ให้ build เปิด compose
- [ ] **S4 review ใหม่, verify, pr** (M) (R1, R2, R6, R7, R8) ทดสอบแยก: `claude plugin validate --strict plugins/int`, `grep -c 'เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:review เท่านั้น' plugins/int/skills/review/SKILL.md` Done: ผ่าน และได้ 1
  - ไฟล์: `K/review/SKILL.md` (ใหม่), `K/verify/SKILL.md`, `K/pr/SKILL.md:14-33`
  - เนื้อหา review: agent รีวิวตาม diff (ย้ายจาก `K/verify/SKILL.md:28-30`) → แก้ Important → Check, Build → เปิดด้วย `- Local:` จาก worktree นี้ → ตรวจว่าเปิดได้ → แสดงลิงก์, สิ่งที่ควรลองตาม Requirements, ตาราง method, findings ที่เหลือ และส่วนที่ยังไม่มี test อัตโนมัติจนกว่าจะ release → **หยุด** ผ่านแล้วติ๊ก `RV-M<n>` · ขอแก้: แก้ เปิดใหม่ แสดงใหม่ · requirement ใหม่: กลับ Gate 1 · งาน S ไม่มี agent รีวิว
  - เนื้อหา verify: ไม่รีวิวโค้ดซ้ำ verifier ตรวจ R# กับผลใน `T-M<n>` และแสดงไฟล์ที่เปลี่ยนหลัง commit ของ `RV` · pr: เงื่อนไข R8 ตรวจด้วย `git diff --name-only <commit ของ T>..HEAD` ต้องมีแต่ `.claude/plans/`
  - ตาม: `K/verify/SKILL.md:26-42`
  - ไม่ทำ: ไม่ push จาก review ไม่รัน test ใน review
- [ ] **S5 compose ชุดเดียว** (M) (R3) ทดสอบแยก: `diff source/20-rules-base/compose.md plugins/int/templates/base/.claude/rules/compose.md`, `diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack`, `jq -e . plugins/int/templates/base/.claude/settings.json` และนำตัวอย่าง compose ในกฎไปรัน `docker compose config -q` นอก repo Done: diff ว่าง และสองคำสั่งหลังคืน 0
  - ไฟล์: `source/20-rules-base/compose.md` + template, `T/base/.claude/settings.json` (deny) + `STD:300-330`, `source/21-rules-nextjs/data.md:19-20`, `data-model.md:28` + template, `K/nextjs-prisma/SKILL.md:197-212,257,282`, `K/nextjs-better-auth/SKILL.md:243-256`, `source/22-rules-supabase/supabase-auth.md:55-60` + template
  - เนื้อหากฎ: `name:` เป็นข้อความตายตัว ห้ามใช้ตัวแปรหรือชื่อโฟลเดอร์ · คำสั่งเปิดมาตรฐาน `docker compose up -d --build --wait --remove-orphans` · ข้อมูลอยู่ใน named volume · port ผูก `127.0.0.1` · ค่าใน compose เป็นค่าสำหรับเครื่องเท่านั้น ห้ามใส่ secret จริง · ข้อมูลสมมติเท่านั้น · บริการของ test อยู่ใน `profiles: [test]` ของไฟล์เดียวกัน · ปิดด้วย `stop` หรือ `down` · มีตัวอย่างสั้นหนึ่งชุด (app, migrate, db, db-test)
  - เนื้อหา deny: `docker compose down *-v*`, `docker compose * down *-v*`, `docker-compose` แบบเดียวกัน, `docker volume rm *`, `docker volume prune*`, `docker system prune *--volumes*`
  - เนื้อหา Prisma: เพิ่มข้อยกเว้นที่สอง บริการ `migrate` ใน compose รัน `migrate deploy` กับบริการ `db` ของชุดเดียวกันได้ ก่อนเปิดตรวจว่า DB ไม่มี migration ที่ branch นี้ไม่มี พบให้หยุดถามเจ้าของ
  - เนื้อหา Supabase: `docker/supabase/` มีชื่อชุดตายตัวอยู่แล้ว ห้ามแก้ บรรทัด `- Local:` ชี้ script ที่เปิดชุดนั้นแล้วเปิดแอป
  - ตาม: `source/20-rules-base/data-protection.md:1-10` (หัวไฟล์และ `paths:`)
  - ไม่ทำ: ไม่แจกไฟล์ compose หรือ Dockerfile สำเร็จรูป (Gate 1 ข้อ 4)
- [ ] **S6 คำสั่งของโปรเจกต์และ stack** (M) (R1, R2, R4, R7, R8) ทดสอบแยก: `jq -r '[.test,.e2e]|@tsv' plugins/int/templates/stacks/*/stack.json`, `grep -n 'TEST_CMD' plugins/int/templates/base/lefthook.yml` และ `diff -r` ของ `21-rules-nextjs`, `23-rules-wordpress` Done: `.test` ไม่มี e2e, grep ว่าง, diff ว่าง
  - ไฟล์: `T/base/AGENTS.md`, `STD:394-412,195-216`, `T/base/lefthook.yml`, `T/stacks/{nextjs,wp-theme,wp-plugin,event-landing}/stack.json`, `source/21-rules-nextjs/testing.md:10,20`, `source/23-rules-wordpress/testing.md:9-21` + template, `K/init/SKILL.md:21-28,85-89,176-181,303-316`
  - เนื้อหา: `AGENTS.md` เพิ่ม `- E2E: {{E2E_CMD}}` และ `- Local: {{LOCAL_CMD}}` แก้หัวข้อ Verifying ให้ตรงลำดับใหม่ · `stack.json` เพิ่ม `e2e`: nextjs `pnpm test:e2e`, wp-theme และ wp-plugin `pnpm e2e:quiet` โดย `test` เป็น `composer test` (เพิ่มใน `allow`), event-landing `ไม่มี` · init ถาม E2E และ Local ในรอบเดียวกับ Check/Test/Build ค่าเริ่มของ Local คือคำสั่งมาตรฐานใน S5 · โหมด `overwrite=unchanged` ไม่ทับ `AGENTS.md` จึงพิมพ์สองบรรทัดที่ต้องเติมในสรุป · โปรเจกต์ไม่มี compose: สรุปบอกให้เปิดงานตั้ง compose ตามกฎ
  - ตาม: `K/init/SKILL.md:87,178` (วิธีที่ `GATE2_CMD` ถูกถามและแทนค่า)
  - ไม่ทำ: ไม่แก้ `package.json` หรือ `composer.json` ของโปรเจกต์
- [ ] **S7 release** (M) (R4, R5) ทดสอบแยก: `claude plugin validate --strict plugins/int`, `grep -nE 'gh pr merge|deploy' plugins/int/skills/release/SKILL.md` Done: validate ผ่าน และทุกบรรทัดที่เจอเป็นข้อห้าม
  - ไฟล์: `K/release/SKILL.md` (ใหม่), `K/pr/SKILL.md:28-33`, `int.md` หัวข้อ Gate (Production), `STD:164-175`
  - เนื้อหา: เงื่อนไข เจ้าของสั่ง release และ `<base>` ล่าสุดไม่มีของค้าง → หา tag `v*` ล่าสุด รวม PR และ commit หลังจากนั้น (ไม่มี tag: ใช้เลขใน manifest เป็นเลขแรกที่เสนอ) → เสนอเลข: มีสิ่งที่ผู้ใช้เดิมต้องปรับตาม = MAJOR, ความสามารถใหม่ = MINOR, แก้บั๊ก = PATCH → branch `release/v<เลข>` แก้ manifest (`package.json`, WordPress เพิ่ม `Version:` ใน `style.css` หรือไฟล์หลักของ plugin และ `Stable tag` ถ้ามี) กับ `CHANGELOG.md` → รัน Check, Build, Test, Gate 2, E2E (คำสั่ง release คือคำสั่งให้รัน test) → **หยุด** แสดงเลข, รายการเปลี่ยนแปลง, ผลจริง, วิธีถอยกลับ → เจ้าของผ่านจึง push และเปิด PR → เจ้าของ merge และบอก → ตรวจ `.github/workflows` ว่า tag ไม่ทำให้ deploy แล้วสร้างและ push tag ถ้า tag ทำให้ deploy ให้เจ้าของกดเอง
  - test ไม่ผ่าน: ไม่แก้ใน branch release หยุดรายงาน เปิดงานแก้ด้วย `/int:intent` แล้วเริ่ม release ใหม่
  - ตาม: `K/pr/SKILL.md:14-33`
  - ไม่ทำ: ไม่ merge ไม่ deploy ไม่สร้าง GitHub Release ไม่เปลี่ยนวิธีออก version ของ int-dev เอง
- [ ] **S8 doctor** (M) (R3, R4, R8, R9) ทดสอบแยก: `bash -n plugins/int/skills/doctor/doctor.sh` และรัน `doctor.sh` กับ repo ชั่วคราวนอก repo ที่มี compose ไม่มี `name:` Done: คืน 0 และพิมพ์ `COMPOSE-NO-NAME`
  - ไฟล์: `K/doctor/doctor.sh` (ข้อ 1 เพิ่ม `compose.md`, หัวข้อ 14 ใหม่), `K/doctor/SKILL.md`
  - เนื้อหา: พิมพ์ `NO-E2E-LINE`, `NO-LOCAL-LINE`, `E2E-IN <บรรทัด>` (Check, Test, Gate 2 มีคำว่า e2e หรือ playwright), `PREPUSH-TEST` (`lefthook.yml` ช่วง pre-push มีคำสั่ง Test), `COMPOSE-NONE`, `COMPOSE-NO-NAME <ไฟล์>`, `COMPOSE-NAME-VAR <ไฟล์>` ทุกข้อเป็น ⚠️ พร้อมวิธีแก้ ข้าม `docker/supabase/`
  - ตาม: `K/doctor/doctor.sh:85-91,191-203`
  - ไม่ทำ: doctor ไม่แก้ไฟล์ ไม่ไล่ดูข้างใน script เช่น `ci:local` (เขียนใน SKILL.md ให้คนดูเอง)
- [ ] **S9 เอกสารและ version 0.35.0** (S) (R9) ทดสอบแยก: `claude plugin validate --strict plugins/int`, `claude plugin validate --strict .`, `diff` ทุกคู่ใน `CLAUDE.md`, `jq -r .version plugins/int/.claude-plugin/plugin.json` Done: ผ่านทั้งหมด และได้ `0.35.0`
  - ไฟล์: `README.md:57-90,106,246-267`, `CLAUDE.md` (รายชื่อ skill, Verify), `CHANGELOG.md`, `plugin.json`, `STD` หัวข้อโครงสร้างโฟลเดอร์และประวัติ, `OPEN-QUESTIONS.md:7`
  - เนื้อหา CHANGELOG "repo ที่ init ไว้แล้ว": รัน `/int:init`, เติม `- E2E:` กับ `- Local:`, ย้าย e2e ออกจาก Test, Gate 2 และ `ci:local`, เอา test ออกจาก pre-push, ใส่ `name:` ใน compose, แล้วรัน `/int:doctor`
  - ตาม: `CHANGELOG.md:1-30`
  - ไม่ทำ: ไม่แก้โปรเจกต์จริง
- [ ] **RV-M1** หม่อนรีวิวไฟล์ที่แก้ (ไม่เปิดระบบ: repo นี้เป็นเอกสารและ script)
- [ ] **T-M1** (R1-R9) หลัง `RV-M1` ผ่าน: เพิ่มกรณีใน `doctor.test.sh` (ทุกข้อความใน S8 ทั้งพบและไม่พบ) และ `deny.test.sh` (ลบ volume ถูกกัน, `down`, `stop`, `up`, `git push origin v1.4.2` ไม่ถูกกัน) แล้วรันเมื่อหม่อนสั่ง: `bash plugins/int/skills/doctor/doctor.test.sh`, `bash plugins/int/skills/init/deny.test.sh`, `bash plugins/int/skills/init/merge-settings.test.sh`, `bash plugins/int/skills/init/antigravity.test.sh`, `node --test plugins/int/skills/init/int-checks.test.mjs`
- [ ] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง

## Risks

- **รู้และรับแล้ว:** งาน JS และ flow ของหน้าใน WordPress มีแต่ e2e จึงไม่มี test อัตโนมัติก่อน push จนถึงตอน release หม่อนรับทราบก่อนตอบ clarify ข้อ 5 → `/int:review` บอกว่าส่วนไหนยังไม่มี test ให้เจ้าของลองเองส่วนนั้น
- e2e ไม่ผ่านตอน release หลังรวมหลาย PR หาต้นเหตุยากกว่าเดิม → แสดงรายการ PR ตั้งแต่ version ก่อน และแก้เป็นงานแยกก่อนเริ่ม release ใหม่
- test ที่เขียนหลังโค้ดอาจผ่านทั้งที่จับบั๊กไม่ได้ เพราะไม่เคยเห็นมัน fail → test ต้องมาจาก "ทดสอบแยก:" ของ story ไม่ใช่จากโค้ด และ verifier ตรวจว่าแต่ละ R# มี test ที่ตรวจผลลัพธ์จริง
- push โดยคนตรงๆ ไม่ผ่าน `/int:pr` จะไม่มีอะไรบังคับ test → hook ยังมี Check และ Build ส่วน test เป็นวินัยของขั้นตอน
- สลับไปงานที่โครงฐานข้อมูลต่างกัน ชุดตรวจอาจเปิดไม่ได้ → หยุดถามเจ้าของ เจ้าของสั่งล้างข้อมูลตรวจเอง (agent ถูก deny)
- deny จับแค่ข้อความคำสั่ง จึงกันการลบ volume ได้ไม่ครบทุกรูปแบบ → กฎใน `compose.md` ห้ามซ้ำอีกชั้น
- `ci:local` ของบางโปรเจกต์มี e2e ข้างใน และ doctor มองไม่เห็น → เขียนเป็นขั้นย้ายใน CHANGELOG
- โปรเจกต์ที่ยังไม่รัน `/int:init` จะได้ skill ใหม่แต่กติกาเก่า → `/int:review` เติม marker เอง และ `/int:doctor` ข้อ 13 บอกว่ากฎเก่า

## ตัดสินใจเอง (technical, decided)

- ชื่อ command ใหม่: `/int:review` และ `/int:release`
- agent รีวิวโค้ดก่อนหม่อน เพื่อให้หม่อนเห็นโค้ดที่แก้ข้อ Important แล้ว
- คำอธิบาย method ใช้รูปแบบของภาษา (TSDoc, PHPDoc) เขียนภาษาไทย เว้นแต่ repo ใช้ภาษาอังกฤษ TypeScript ไม่เขียนชนิดซ้ำ นับรวม component ที่ export, handler และ callback ที่ framework เรียก ไม่นับไฟล์ test และไฟล์ที่สร้างอัตโนมัติ
- ไม่เพิ่ม eslint plugin สำหรับตรวจ comment เพราะเป็น dependency ใหม่ ใช้ข้อตรวจตอน review
- CHANGELOG ของโปรเจกต์เขียนตอน release จาก PR ที่ merge แล้ว ไม่บังคับทุก PR
- ล้างข้อมูลชุดตรวจ: agent พิมพ์คำสั่งให้ เจ้าของรันเอง
- `container_name` ในโปรเจกต์เดิมไม่ต้องแก้ เพราะทำให้ชุดที่สองเปิดไม่ได้ ไม่ได้ทำให้ container เพิ่ม
- version ของ int-dev เองยังใช้ `plugin.json` กับ `CHANGELOG.md` ตามเดิม รอบนี้เป็น 0.35.0

## dev-process นอก repo ที่ต้องปรับให้ตรงกัน (ผู้ประสานงานแก้)

ไม่พบไฟล์ dev-process ในเครื่องนี้ จึงเป็นรายการหัวข้อ ไม่ได้อ้างบรรทัด

1. ลำดับขั้น: build → converge → **review (หม่อนอ่านโค้ดและลองระบบ)** → เขียน test → รันเมื่อหม่อนสั่ง → verify → Gate 2 → pr และ release แยกเป็น Item ของตัวเอง
2. ข้อความใน spec ของ worker "เขียนไฟล์ test ตามแผนได้แต่ยังไม่รัน" เปลี่ยนเป็น "ยังไม่เขียน test จนกว่าหม่อนผ่านรีวิวโค้ด"
3. จบขั้น build: รายงานว่าพร้อมให้รีวิว ไม่ใช่ "ยังไม่ได้ test" ข้อความถึงหม่อนมีลิงก์, สิ่งที่ควรลอง และตาราง method ตอบได้ในครั้งเดียวว่า "ผ่าน" หรือ "ผ่าน และรัน test เลย"
4. กติกา "test รันเมื่อพี่สั่ง" (2026-12-15) คงไว้ เพิ่มว่าคำสั่ง release รวมคำสั่งรัน test เต็มชุดและ e2e
5. กติกา "hook ตอน push อาจรัน test เอง จึงห้าม push จนกว่าพี่จะสั่ง test" ใช้เฉพาะ repo ที่ hook ยังเป็นแบบเก่า repo ใหม่ใช้เงื่อนไขของ `/int:pr`
6. เปิดระบบตรวจทีละงานต่อโปรเจกต์ ผู้ประสานงานไม่ส่งรีวิวสองงานของโปรเจกต์เดียวกันพร้อมกัน
7. worker ห้ามสร้าง compose ชุดใหม่ต่อ worktree ห้ามตั้ง `COMPOSE_PROJECT_NAME` และห้ามลบ volume
8. เพิ่มขั้น `review` และ `release` ในบรรทัด `วัดผล:`
9. หลัง 0.35.0 ออก เปิด Item ต่อโปรเจกต์: รับกติกาใหม่ตามขั้นย้ายใน CHANGELOG และตั้ง compose ถ้ายังไม่มี
10. `~/.claude/CLAUDE.md` ของหม่อน บรรทัด "Run the full e2e / slow suites once per milestone" ขัดกับ R4 หม่อนแก้เอง

## Gate 1 questions

1. เลข version แบบ `1.4.2` ใช้ได้ไหม (เลขแรก = เปลี่ยนใหญ่ที่ผู้ใช้ต้องปรับตาม, กลาง = เพิ่มความสามารถ, ท้าย = แก้บั๊ก) ผู้ช่วยเสนอเลข หม่อนยืนยันทุก release
   - A (แนะนำ): ใช้แบบนี้ เพราะดูเลขแล้วรู้ว่าเปลี่ยนมากแค่ไหน และทุกโปรเจกต์มีเลขแบบนี้ในไฟล์อยู่แล้ว
   - B: ใช้ปีและเดือน เช่น `2026.12.1` รู้ว่าออกเมื่อไร แต่ไม่รู้ว่าเปลี่ยนมากแค่ไหน
   - C: เลขเรียง 1, 2, 3 ง่ายสุด แต่ไม่บอกอะไรเพิ่ม และ WordPress กับ npm ต้องแปลงเลข
2. งานที่ไม่มีระบบให้เปิด (เอกสาร, การตั้งค่า) ข้ามการเปิดบนเครื่องได้ไหม
   - A (แนะนำ): ข้ามได้ แต่หม่อนยังรีวิวสิ่งที่แก้ก่อนส่ง
   - B: ข้ามทั้งการเปิดและรีวิว ไปรอที่ Gate 2 เร็วกว่า แต่หม่อนเห็นช้าลง
   - C: ไม่ข้าม ต้องเปิดระบบทุกงาน แม้ไม่มีอะไรให้ดู
3. เพิ่ม command ใหม่สองตัว `/int:review` และ `/int:release` ได้ไหม กติกาของ int-dev เขียนว่าไม่เพิ่ม command
   - A (แนะนำ): เพิ่มทั้งสอง แต่ละจุดที่หม่อนต้องตอบมี command ของตัวเอง
   - B: เพิ่มเฉพาะ `/int:release` แล้วรวมรีวิวใน `/int:verify` command น้อยลง แต่ตัวเดียวหยุดสองที่
   - C: ไม่เพิ่ม รวมไว้ใน command เดิม แต่ `/int:pr` กับ `/int:verify` จะยาวและสับสน
4. แต่ละโปรเจกต์ได้ชุด docker compose อย่างไร
   - A (แนะนำ): int-dev ให้กฎและตัวอย่างสั้น แต่ละโปรเจกต์ปรับของเดิมหรือตั้งใหม่เป็นงานเล็กหนึ่งงาน เพราะแต่ละระบบใช้บริการไม่เหมือนกัน
   - B: int-dev แจกไฟล์สำเร็จรูปต่อชนิดโปรเจกต์ เริ่มโปรเจกต์ใหม่เร็วกว่า แต่ต้องดูแลหลายชุด และโปรเจกต์เดิมใช้ไม่ได้ตรงๆ
   - C: ให้ `/int:init` สร้างให้ตามที่พบในโปรเจกต์ สะดวกสุด แต่ผลไม่แน่นอนและตรวจยาก

### คำตอบ Gate 1

(รอ PO)
