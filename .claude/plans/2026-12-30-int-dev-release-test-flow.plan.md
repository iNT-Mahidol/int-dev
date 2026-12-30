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

- [x] **S1 กติกากลาง** → history
- [x] **S2 skill ของแต่ละขั้น** → history
- [x] **S3 compose ชุดเดียว** → history
- [x] **S4 คำสั่งของโปรเจกต์และ stack** → history
- [x] **S5 release และเอกสาร 0.35.0** → history
- [x] **T-M1** หม่อนตรวจแล้ว เขียน test (ไม่เปิดระบบ: repo นี้เป็นเอกสารและ script) เพิ่มกรณีใน `deny.test.sh`: ลบ volume ถูกกัน ส่วน `down`, `stop`, `up` และ `git push origin v1.4.2` ไม่ถูกกัน
  - ตรวจโดย: หม่อน 2026-12-30
  - ผลตรวจ: `bash plugins/int/skills/init/deny.test.sh` → ผ่าน 59 ล้ม 0 (b456de9)
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (รัน `deny.test.sh`, `doctor.test.sh`, `merge-settings.test.sh`, `antigravity.test.sh`, `int-checks.test.mjs` และ `diff` ทุกคู่ใน `CLAUDE.md`)
  - ผลตรวจ: `claude plugin validate --strict` 2 คำสั่ง, `diff` 12 คู่, `int-checks.test.mjs` 13/0, `doctor.test.sh` 47/0, `deny.test.sh` 59/0, `merge-settings.test.sh` 53/0, `antigravity.test.sh` 20/0 → ผ่านครบ 19 คำสั่ง (8dc85df)
  - Gate 2: ผ่าน (หม่อน 2026-12-30 "ผ่าน push และเปิด PR ได้เลย")
  - ผลจริง: ขนาด M→M · story 17 · commit 42 · clarify 1 รอบ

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

- [x] **C1 แก้โค้ดหลังติ๊ก G2 ต้อง verify ใหม่ได้** → history
- [x] **C2 ด่านติด tag ดูรายบรรทัดใน manifest** → history
- [x] **C3 release จด commit ที่ test และไม่รับโค้ดแก้บน branch release** → history
- [x] **C4 `test:db` อยู่ในรอบเต็ม** → history
- [x] **C5 งาน S เข้ารอบโค้ดได้** → history
- [x] **C6 scaffold ของ RBAC ไม่วางไฟล์ test ก่อนเจ้าของตรวจ** → history
- [x] **C7 มาตรฐานไม่เขียนให้รัน e2e ต่อ milestone** → history


## Converge 2 (M1)

- [x] **C8 งาน L แบบ PR เดียวตอนจบไม่ย้อนไป milestone เก่า** → history
- [x] **C9 release ที่ล้มหรือถูกปิดเริ่มใหม่ได้** → history
- [x] **C10 release จำ base ของตัวเอง** → history
- [x] **C11 plan เก่าที่ story ครบเข้า build ได้** → history


## Converge 3 (M1)

ครบ 2026-12-30


## Converge 4 (M1)

- [x] **C12 กัน `docker volume remove` (ชื่อพ้องของ `rm`)** → history


## Converge 5 (M1)

ครบ 2026-12-30
