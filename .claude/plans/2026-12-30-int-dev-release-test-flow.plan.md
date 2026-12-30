# int-dev: เจ้าของรีวิวโค้ดและตรวจบนเครื่องก่อนเขียน test, e2e ตอน release และระบบ version

สถานะ: draft · ขนาด: M · อนุมัติโดย: - · ผู้ขอยืนยัน: หม่อน · Task: Item 382 (task_697c944f943c)

ตรงกับแถว M "อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process": แก้เอกสารมาตรฐาน skill และแม่แบบใน plugin เดียว ไม่แตะระบบหรือข้อมูลจริง effort ของ session: high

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

### จุดที่ต้องแก้ (สำรวจแล้ว ไม่ขึ้นกับคำตอบ clarify)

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

ข้อเท็จจริงจากการลอง (2026-12-30, `docker compose config` นอก repo ไม่ได้สร้าง container, Docker Compose 5.8.1): ไม่มี `name:` ใช้ชื่อโฟลเดอร์เป็นชื่อชุด, มี `name:` เดียวกันสองโฟลเดอร์ได้ชื่อชุดเดียวกัน, `COMPOSE_PROJECT_NAME` ชนะ `name:` และ `down -v` ลบ named volume

### เรื่องเทคนิคที่ตัดสินแล้ว

- ชื่อชุด compose ตายตัวด้วย `name:` ในไฟล์ ไม่ใช้ `container_name` และไม่ตั้ง `COMPOSE_PROJECT_NAME` ต่างกันต่อ worktree ผล: ทุก worktree ใช้ชุดเดียวกัน เปิดดูได้ทีละงาน
- ปิดชุดใช้ `docker compose stop` หรือ `down` (ไม่มี `-v`) การล้างข้อมูลเป็นคำสั่งแยกที่ agent รันได้เมื่อเจ้าของสั่งเท่านั้น
- DB ในชุดตรวจอาจมี migration ของอีก branch ค้างอยู่ พบว่าไม่ตรงให้หยุดถามเจ้าของ ห้าม reset เอง
- โปรเจกต์ที่ init แล้วไม่ถูกแก้เอง: `lefthook.yml` และ `AGENTS.md` เป็นของโปรเจกต์ ต้องมีวิธีย้ายใน CHANGELOG
- version ของ int-dev เองยังอยู่ที่ `plugin.json` กับ `CHANGELOG.md` ตามกติกาเดิม

### dev-process นอก repo ที่ต้องปรับให้ตรงกัน (ผู้ประสานงานแก้)

ไม่พบไฟล์ dev-process ในเครื่องนี้ รายการนี้จึงเป็นหัวข้อ ไม่ได้อ้างบรรทัด รายละเอียดเติมหลัง clarify

- ลำดับขั้นของงาน: เพิ่มจุดที่เจ้าของรีวิวโค้ดและเปิดระบบ ก่อนเขียน test และก่อน Gate 2
- ข้อความใน spec ของ worker เรื่อง "เขียนไฟล์ test ตามแผนได้แต่ยังไม่รัน" ขัดกับ R7 ต้องเป็น "ยังไม่เขียน test จนกว่าเจ้าของรีวิวโค้ดแล้ว"
- กติกา "test รันเมื่อพี่สั่ง" (2026-12-15) คงไว้ เพิ่มว่า e2e อยู่ในคำสั่ง release
- กติกา "hook ตอน push อาจรัน test เอง จึงห้าม push" ปรับตามคำตอบเรื่อง hook
- รายงานจบของขั้น build: เพิ่มรายการ method ที่เพิ่มหรือแก้ และวิธีเปิดระบบบนเครื่อง
- ชนิดงานใหม่ `release`: ใครสั่ง, เลข version, ผล e2e และใครกด deploy
- worker ห้ามสร้าง compose ชุดใหม่ต่อ worktree และห้าม `down -v`
- `~/.claude/CLAUDE.md` ของหม่อน บรรทัด "Run the full e2e / slow suites once per milestone" ขัดกับ R4 (หม่อนแก้เอง)

## Clarify

หม่อนตอบผ่าน coordinator 2026-12-30 เลือก A ทุกข้อ

- Q: รีวิวโค้ดและเปิดระบบดูตอนไหน → A: ครั้งเดียวเมื่อโค้ดเสร็จครบ (งานใหญ่ครั้งเดียวต่อช่วง) อ่านโค้ดและลองระบบในรอบเดียวกัน แล้วค่อยเขียน test (หม่อน 2026-12-30)
- Q: คำอธิบาย method อยู่ที่ไหน ครอบแค่ไหน → A: เป็น comment ในโค้ด เฉพาะ method ที่ไฟล์อื่นเรียกใช้ พร้อมตารางสรุปตอนส่งรีวิว (หม่อน 2026-12-30)
- Q: compose ที่ใช้ตรวจมีอะไรบ้าง → A: ทั้งระบบ (เว็บ ฐานข้อมูล บริการประกอบ) ชุดเดียวต่อโปรเจกต์ build ใหม่เมื่อสลับงาน (หม่อน 2026-12-30)
- Q: release หนึ่งครั้งคืออะไร → A: เมื่อหม่อนสั่ง รวมหลาย PR ที่ merge แล้วเป็นหนึ่ง version รัน test เต็มชุดและ e2e ตอนนั้น (หม่อน 2026-12-30)
- Q: hook ตอน push ยังรัน test ไหม → A: ตรวจรูปแบบโค้ดกับ build และยังกัน push เข้า main ส่วน test ใช้ผลรอบที่หม่อนสั่งก่อนส่งโค้ด หม่อนรับทราบก่อนตอบว่างาน WordPress ส่วนที่มีแต่ e2e จะไม่มี test อัตโนมัติก่อน push (หม่อน 2026-12-30)
