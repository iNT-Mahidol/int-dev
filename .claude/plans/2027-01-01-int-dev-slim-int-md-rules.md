# ตารางเทียบกฎของ int.md

ใช้กับ `2027-01-01-int-dev-slim-int-md.plan.md` บรรทัดเดิมอ้าง `plugins/int/templates/base/.claude/rules/int.md` ที่ tag `v0.37.0` (132 แถว: คงไว้ 83, ย่อ 16, ย้าย 27, ตัด 6)

- คงไว้: กฎยังอยู่ใน `int.md` ใจความครบ คำอาจสั้นลง
- ย่อ: รวมกับกฎที่พูดเรื่องเดียวกัน หรือเหลือเฉพาะตัวกฎ
- ย้าย: ต้นฉบับอยู่ในไฟล์ปลายทางที่เดียว
- ตัด: ไม่มีในไฟล์ไหนแล้ว ช่องสุดท้ายคือเหตุผล

ช่อง "ข้อความยืนยัน" ต้องพบตรงตัวในไฟล์ปลายทาง ตรวจด้วย `python3 .claude/plans/2027-01-01-int-dev-slim-int-md-check.py` ซึ่งตรวจด้วยว่าทุกบรรทัดเดิมมีแถว

| # | บรรทัดเดิม | กฎเดิม | ผล | อยู่ที่ | ข้อความยืนยัน หรือเหตุผลที่ตัด |
| --- | --- | --- | --- | --- | --- |
| G1 | 3 | ไฟล์นี้เป็นกฎของ INT และข้อตรวจของ `/code-review` | คงไว้ | int.md | กฎการทำงานของ INT และข้อตรวจของ `/code-review` |
| G2 | 6 | ลำดับ Plan → Build → Test → Review → Verify และ commit ทีละ story มี story id | คงไว้ | int.md | commit ทีละ story มี story id ใน subject |
| G3 | 6 | test ไม่ผ่านให้แก้โค้ด ห้ามแก้ test ให้ผ่าน | คงไว้ | int.md | ห้ามแก้ test ให้ผ่าน |
| G4 | 6 | verifier รัน Check, Test, Build ยกผลจริง | คงไว้ | int.md | verifier รัน Check, Test, Build ยกผลจริงมา |
| G5 | 11 | Requirement: PRD ตาม TEMPLATE (L หรือกำกวม) หรือ `## Intent` | ย่อ | int.md | `.claude/prds/<name>.prd.md` ตาม `.claude/prds/TEMPLATE.md` |
| G6 | 12 | Design: เขียน ADR ใน `docs/adr/` | คงไว้ | int.md | เขียน ADR ใน `docs/adr/` |
| G7 | 12 | Design: agent Plan และ `a11y-reviewer` เมื่อมีหน้าจอใหม่ | ย่อ | agents.md | `a11y-reviewer` เมื่อมีหน้าจอใหม่ |
| G8 | 13 | Plan: เขียนที่ `.claude/plans/` ตาม TEMPLATE | ย่อ | int.md | โครงตาม `.claude/plans/TEMPLATE.md` ทุกหัวข้อ |
| G9 | 14 | Build: หา root cause ก่อนแก้ | คงไว้ | int.md | หา root cause ก่อนแก้ |
| G10 | 14 | Build: เจ้าของตรวจก่อนเขียน test | ย่อ | int.md | ห้ามเขียน test จนกว่าเจ้าของอ่านโค้ด |
| G11 | 14 | Build: `modern-web-guidance` กับงาน HTML/CSS/JS ฝั่ง client | คงไว้ | int.md | งาน HTML/CSS/JS ฝั่ง client ใช้ skill `modern-web-guidance` |
| G12 | 15 | Review, Verify: เครื่องมือและ reviewer ที่ใช้ | ย่อ | agents.md | `/security-review` (auth, permission/authz |
| G13 | 16 | Deploy: `git push -u` branch งาน + `gh pr create` คนเป็นผู้ merge | คงไว้ | int.md | `/int:pr` ทำ `git push -u` branch งานและ `gh pr create` คนเป็นผู้ merge |
| G14 | 16 | release: version, `CHANGELOG.md`, e2e, tag | ย่อ | int.md | บันทึกใน `CHANGELOG.md` tag `v<เลข>` |
| G15 | 18 | `modern-web-guidance` ทำตาม SKILL.md ของ skill | คงไว้ | int.md | ตาม SKILL.md ของ skill |
| G16 | 18 | ไม่มีเน็ตหรือ Node ต่ำกว่า 22 ทำต่อโดยไม่ใช้ guide และบอกในสรุป | คงไว้ | int.md | Node ต่ำกว่า 22 ให้ทำงานต่อโดยไม่ใช้ guide |
| G17 | 18 | repo ที่ไม่มีหน้าเว็บตั้ง `false` ได้ init ไม่เปลี่ยนกลับ | ย้าย | int-override.md | `"modern-web-guidance@googlechrome": false` |
| G18 | 18 | plugin เปิดทุก repo และล็อก commit ของ marketplace ใน `settings.json` | ตัด | - | เป็นคำอธิบายค่าที่อยู่ใน `settings.json` แล้ว และ `/int:init` เป็นคนตั้งให้ |
| G19 | 18 | คำสั่งรัน `modern-web-guidance@latest` ผ่าน `npx -y` หรือ `pnpx` | ตัด | - | SKILL.md ของ skill บอกคำสั่งเอง และ allow อยู่ใน `settings.json` |
| G20 | 18 | ได้ skill `chrome-extensions` มาด้วยเพราะอยู่ใน plugin เดียวกัน | ตัด | - | เป็นข้อมูลประกอบ ไม่ได้สั่งให้ทำอะไร |
| G21 | 19 | ไม่ใช้ skill ภายนอกที่แย่งขั้นของ INT (6 ตัว) | คงไว้ | int.md | `finishing-a-development-branch`, `executing-plans` |
| G22 | 22 | `<base>` = `git config branch.<branch งาน>.base` ไม่ตั้งคือ `main` | คงไว้ | int.md | `git config branch.<branch งาน>.base` ถ้าตั้งไว้ ไม่ตั้งคือ `main` |
| G23 | 22 | ตัวอย่างโปรเจกต์หลาย release line (`self-host`) | ตัด | - | เป็นตัวอย่างการใช้ `git config` กฎครบโดยไม่ต้องมีตัวอย่าง |
| G24 | 24 | คนหรือ coordinator สั่งทีละขั้น worker เรียกผ่าน Skill tool ได้ | คงไว้ | int.md | คนหรือ coordinator ใน Orca สั่งทีละขั้น |
| G25 | 24 | Claude ไม่เรียก skill ของขั้นเอง และไม่เรียก command ถัดไปต่อเอง | ย่อ | int.md | Claude ไม่เรียก skill ของขั้นหรือ command ถัดไปเองถ้าไม่ได้ถูกสั่ง |
| G26 | 24 | skill how-to และ skill ออกแบบเรียกเองได้เมื่องานตรง description | ย่อ | int.md | ที่เรียกเองได้เมื่องานตรงกับ description |
| G27 | 24 | ทุก command ตรวจเงื่อนไขก่อนเริ่ม ไม่ผ่านบอก command ที่ถูกแล้วหยุด | คงไว้ | int.md | ไม่ผ่านให้บอก command ที่ควรเรียกแทนแล้วหยุด |
| G28 | 24 | `/int:flow` บอกขั้นแบบอ่านอย่างเดียว | คงไว้ | int.md | `/int:flow` บอกขั้นปัจจุบันแบบอ่านอย่างเดียว |
| G29 | 24 | `/int:ui-brief` ไม่บังคับ เก็บที่ `docs/mockups/<slug>/brief.md` | ย่อ | int.md | `/int:ui-brief` ก่อนหรือหลัง intent ได้ |
| G30 | 24 | skill ที่ไม่มี `int:` นำหน้าเป็นของโปรเจกต์ | คงไว้ | int.md | คือ skill ของโปรเจกต์ ไม่ใช่ `/int:intent` |
| G31 | 25 | ลำดับ command ของงาน S | คงไว้ | int.md | `/int:verify` (แค่ Check, Test, Build) → Gate 2 → `/int:pr` |
| G32 | 26 | ลำดับ command ของงาน M/L | ย่อ | int.md | `/int:analyze` → Gate 1 → `/int:build` → ต่อเหมือน S |
| G33 | 26 | L: Gate 2 ทุก milestone PO เลือกแบบเปิด PR | คงไว้ | int.md | PO เลือกว่าจะเปิด PR ทุก milestone หรือ PR เดียวตอนจบ |
| G34 | 26 | บันทึกบรรทัด `PR ของ L:` ใต้ `### คำตอบ Gate 1` | ย้าย | int-plan.md | `PR ของ L:` ใต้ `### คำตอบ Gate 1` |
| G35 | 27 | release: PO สั่ง → ยืนยันเลข → PO merge → tag | คงไว้ | int.md | PO ยืนยันเลขและผล → PO merge → ติด tag |
| G36 | 28 | รู้ขั้นจากไฟล์ (16 ข้อ ตามลำดับเดิม ข้อความเดิม) | ย้าย | int-plan.md | ## รู้ขั้นจากไฟล์ |
| G37 | 31 | Gate 1: PO อนุมัติ plan ไม่มีโค้ดก่อน Gate 1 (ยกเว้น S) | คงไว้ | int.md | ไม่มีโค้ดก่อน Gate 1 (ยกเว้นงาน S) |
| G38 | 31 | ขอ Gate 1 ได้เมื่อแก้ CRITICAL/HIGH รันสคริปต์ซ้ำผ่าน และมีบันทึกผล | คงไว้ | int.md | รัน `plan-check.sh` ซ้ำไม่มี `FAIL` และ plan มีบันทึกผล analyze |
| G39 | 31 | บรรทัด `Analyze: สะอาด` และตาราง `### สิ่งที่แก้หลัง analyze` | ย้าย | int-plan.md | `Analyze: สะอาด <วันที่>` และตาราง `### สิ่งที่แก้หลัง analyze` |
| G40 | 31 | PO ตอบแล้วแก้หัวเป็น `approved` ใส่ชื่อและวันที่ | ย้าย | int-plan.md | แก้หัวเป็น `approved` ใส่ `อนุมัติโดย: <ชื่อ> <วันที่>` |
| G41 | 32 | โค้ดครบแล้วเปิดระบบ ส่งสามบรรทัด แล้วหยุด | คงไว้ | int.md | ส่งข้อความสามบรรทัด `เปลี่ยน:` |
| G42 | 32 | ห้ามเขียน test จนกว่าเจ้าของอ่านโค้ด ลอง และสั่ง test | คงไว้ | int.md | ห้ามเขียน test จนกว่าเจ้าของอ่านโค้ด ลองระบบ และสั่ง test |
| G43 | 32 | ไม่มีระบบให้เปิดส่งแค่ข้อความ แก้เพิ่มแจ้งแบบเดียวกัน | ย่อ | int.md | ไม่มีระบบให้เปิดส่งแค่ข้อความ แก้เพิ่มภายหลังแจ้งแบบเดียวกัน |
| G44 | 32 | requirement ใหม่กลับ Gate 1 | ย่อ | int.md | Requirements เปลี่ยนหลัง Gate 1 ให้แก้ plan แล้วขอ Gate 1 ใหม่ |
| G45 | 33 | Gate 2: PO อ่าน findings, สิ่งที่แก้ และผลรันจริง ไม่ใช่คำสรุป | คงไว้ | int.md | และผลรันจริง ไม่ใช่คำสรุป |
| G46 | 33 | PO ผ่านแล้ว `/int:pr` ติ๊ก `G2-M<n>` ก่อน push | คงไว้ | int.md | `/int:pr` จึงติ๊ก `G2-M<n>` ก่อน push |
| G47 | 34 | ผล Gate 2 มาจากทุกคำสั่งผ่านหมดบน commit เดียว ไม่มีโค้ดค้าง | คงไว้ | int.md | ครบทุกคำสั่งและผ่านหมดบน commit เดียวกัน โดยไม่มีโค้ดค้าง commit |
| G48 | 34 | แก้ไฟล์นอก `.claude/plans/` แล้วต้องรันครบใหม่ | ย่อ | int.md | แล้วต้องรันครบใหม่บน commit ใหม่ |
| G49 | 34 | `/int:pr` ไม่ push จนกว่าผลตรงกับโค้ด | คงไว้ | int.md | `/int:pr` ไม่ push จนกว่าผลตรงกับโค้ด |
| G50 | 34 | รูปแบบ `ผลตรวจ:` ใต้ `G2-M<n>` และที่ของงาน S | ย้าย | int-plan.md | `ผลตรวจ: <คำสั่ง> → <ยอดรวม> (<commit>)` ใต้ `G2-M<n>` |
| G51 | 34 | โค้ดเปลี่ยนหลังติ๊ก `G2-M<n>`: เปิดกลับ ลบผล แล้วขอ Gate 2 ใหม่ (ตัวกฎอยู่ `int.md` การแก้ plan อยู่ `int-plan.md`) | คงไว้ | int.md | ยังไม่ merge ต้อง `/int:verify` และขอ Gate 2 ใหม่ก่อน push |
| G52 | 35 | Merge เข้า main เมื่อ PO พูดว่า "merge" เท่านั้น | คงไว้ | int.md | เข้า main เมื่อ PO พูดว่า "merge" เท่านั้น |
| G53 | 36 | Release เมื่อ PO สั่ง หนึ่ง version บันทึก `CHANGELOG.md` และ tag | คงไว้ | int.md | เป็นหนึ่ง version `MAJOR.MINOR.PATCH` |
| G54 | 36 | e2e รันตอน release เท่านั้น ห้ามอยู่ในบรรทัด Check, Test, Gate 2 | คงไว้ | int.md | บรรทัด Check, Test และ Gate 2 ห้ามมี e2e |
| G55 | 37 | Production: คนอนุมัติและกดเอง ต้องมีผู้อนุมัติอีกคนถ้า PO เป็นผู้พัฒนา | คงไว้ | int.md | ต้องมีผู้อนุมัติอีกคน |
| G56 | 38 | Requirements เปลี่ยนหลัง Gate 1 ขอใหม่ ทำต่างจาก plan แก้ plan ใน commit เดียวกัน | คงไว้ | int.md | ทำต่างจาก plan ให้แก้ plan ใน commit เดียวกัน |
| G57 | 41 | ตัดสินขนาดก่อนเริ่ม ไม่แน่ใจให้ถามหนึ่งข้อ ไม่เผื่อใหญ่ เขียนเหตุผล | คงไว้ | int.md | ไม่เผื่อขนาดใหญ่เอง เขียนเหตุผลหนึ่งบรรทัดใน plan |
| G58 | 45 | แถว S | คงไว้ | int.md | แก้คำผิด, ไฟล์เดียว, ปรับ style |
| G59 | 46 | แถว M | คงไว้ | int.md | ฟีเจอร์เล็กในโดเมนเดียว |
| G60 | 47 | แถว L และ 1 milestone = 1 session | คงไว้ | int.md | 1 milestone = 1 session |
| G61 | 47 | คำขยาย "แตะ CI, git hook และวิธีทำงานของทั้งทีม" | ตัด | - | ขยายความตัวอย่าง "รับ INT ครั้งแรก" ที่ยังอยู่ |
| G62 | 47 | มี `C<n>` หลัง review ให้ review เฉพาะส่วนที่เพิ่ม (เดิมเขียนซ้ำในแถว M และ L) | ย่อ | int.md | มี `C<n>` เพิ่มหลัง review ให้ review เฉพาะส่วนที่เพิ่ม |
| G63 | 49 | requirement กำกวมไม่ใช่ S | คงไว้ | int.md | ตอน intent) ไม่ใช่ S |
| G64 | 49 | ข้อที่เจ้าของตอบไม่ได้หลัง clarify ทำให้ต้องมี PRD แม้เป็น M | คงไว้ | int.md | ทำให้งานต้องมี PRD แม้เป็น M |
| G65 | 49 | เหตุผล "ขนาดวัดจากโค้ดที่แตะ ไม่ได้วัดความไม่แน่นอน" | ตัด | - | เป็นเหตุผลของกฎ ตัวกฎยังอยู่ครบ |
| G66 | 50 | ทบทวนขนาดหลัง clarify: ใหญ่ขึ้นแก้เอง เล็กลงถาม PO | คงไว้ | int.md | ใหญ่ขึ้นให้แก้เอง เล็กลงต้องถาม PO ก่อน |
| G67 | 50 | รูปแบบบรรทัด `ปรับจาก … เป็น … หลัง clarify` | ย้าย | int-plan.md | `ปรับจาก <เดิม> เป็น <ใหม่> หลัง clarify: <เหตุผล>` |
| G68 | 51 | บันทึก `ผลจริง:` ตอนเปิด PR | ย้าย | int-plan.md | `ผลจริง: ขนาด <ตอน intent>→<ตอนนี้> |
| G69 | 54 | plan อยู่ที่ `.claude/plans/` ที่เดียว 1 change = 1 ไฟล์ ครบทุกหัวข้อ | คงไว้ | int.md | ที่เดียว 1 change = 1 ไฟล์ |
| G70 | 54 | เครื่องมือไม่อ่าน plan ที่อื่น โฟลเดอร์ spec เดิมให้เขียนใหม่ที่นี่ | ย้าย | int-plan.md | โปรเจกต์ที่มีโฟลเดอร์ spec เดิมให้เขียน plan ใหม่ |
| G71 | 55 | Clarify ไม่เกิน 5 ข้อ บันทึกใต้ `## Clarify` | ย่อ | int.md | ไม่เกิน 5 ข้อ เรื่อง scope, requirement, data model บันทึกใต้ `## Clarify` ไม่มีจุดกำกวมเขียน "ไม่มี" |
| G72 | 56 | Constitution check: ไฟล์นี้คือ constitution และรายชื่อหัวข้อที่นับ | คงไว้ | int.md | ไฟล์นี้คือ constitution หนึ่งบรรทัดต่อกฎ |
| G73 | 57 | Complexity Tracking 3 ข้อ และตารางเหตุผล | คงไว้ | int.md | ทดสอบแบบ integration ก่อน |
| G74 | 58 | ไม่แน่ใจใส่ป้ายแทนการเดา ป้ายค้างต้องถามเจ้าของ | คงไว้ | int.md | แทนการเดา ป้ายค้างตอน analyze ต้องถามเจ้าของก่อนแก้ |
| G75 | 58 | clarify ตั้งคำถามจากป้ายแล้วลบป้าย ป้ายค้างเป็น `FAIL` | ย้าย | int-plan.md | clarify ตั้งคำถามจากป้ายแล้วลบป้ายเมื่อได้คำตอบ |
| G76 | 59 | R# ทุกข้อมี story ทุก story มี R# และวิธีทดสอบแยก | คงไว้ | int.md | ทุก story ระบุ R# และวิธีทดสอบแยก ทุก R# มี story |
| G77 | 59 | story ใหญ่เกินหนึ่ง commit ให้หั่น | ย่อ | int.md | ใหญ่เกินหนึ่ง commit ให้หั่นเป็นหลาย story ที่ละชิ้นทดสอบได้เอง |
| G78 | 59 | PRD เฉพาะ L หรือกำกวม M ใช้ `## Intent` | คงไว้ | int.md | เฉพาะงาน L หรือกำกวม งาน M ใช้ `## Intent` |
| G79 | 60 | รูปแบบบรรทัดหัวและ marker ที่ห้ามแปล | ย้าย | int-plan.md | ให้คัดตรงตัว ห้ามแปลแม้ repo ใช้ภาษาอังกฤษ |
| G80 | 61 | ผลกระทบต่อ data model มีทุก plan เขียนก่อน migration | คงไว้ | int.md | (หรือ ADR เมื่อเป็นการตัดสินใจเชิงโครงสร้าง) ก่อนเขียน migration |
| G81 | 62 | ติ๊ก story ได้หลัง commit และมีผลรันจริง ไม่รวมติ๊กตอนจบ | คงไว้ | int.md | ไม่ติ๊กก่อน ไม่รวมติ๊กตอนจบ |
| G82 | 62 | ไม่รัน test ต่อ story | คงไว้ | int.md | ไม่รัน test ต่อ story |
| G83 | 62 | รูปแบบบรรทัด story และบรรทัดย่อย | ย้าย | int-plan.md | `- [ ] **S1 <ชื่อ>** (R1) ทดสอบแยก: <...>` |
| G84 | 62 | `- [!]` กับ `BLOCKED:` และการปลด | ย้าย | int-plan.md | ปลดแล้วกลับเป็น `- [ ]` และลบบรรทัด BLOCKED |
| G85 | 63 | `T-M<n>` แล้ว `G2-M<n>` ท้าย milestone เงื่อนไขติ๊ก และ `C<n>` เปิด `T-M<n>` กลับ | ย้าย | int-plan.md | เปิด `T-M<n>` ของ milestone นั้นกลับเป็น `- [ ]` |
| G86 | 64 | plan เก่าที่ไม่มี `T-M<n>` หรือค้าง `รอ test` | ย้าย | int-plan.md | `ผลตรวจ: รอ test` นับว่าโค้ดเสร็จ |
| G87 | 65 | L หลาย milestone แบ่งเป็นส่วนที่ลองได้ ไม่แบ่งตามชั้น | คงไว้ | int.md | แบ่งเป็นส่วนที่ลองใช้ได้จริงต้นจนจบ ไม่แบ่งตามชั้น |
| G88 | 65 | บรรทัด `จบแล้วลองได้:` | ย้าย | int-plan.md | ใต้หัวข้อ milestone มี `จบแล้วลองได้:` |
| G89 | 66 | งานที่ขาดตอน verify ต่อท้ายเป็น `C<n>` R# ใหม่ขอ Gate 1 ใหม่ | ย้าย | int-plan.md | ต้องมี R# ใหม่ให้ขอ Gate 1 ใหม่ |
| G90 | 67 | plan เกิน 40 KB ย้ายไป history | ย้าย | int-plan.md | plan เกิน 40 KB |
| G91 | 70 | Clarify ถามก่อนเขียน plan Gate 1 ถามเฉพาะ design | คงไว้ | int.md | Gate 1 ถามเฉพาะ design ที่เกิดตอนเขียน plan |
| G92 | 71 | ข้อเท็จจริง AI หาเองก่อนถาม | คงไว้ | int.md | ต้องเปิดไฟล์หรือรันคำสั่งก่อนถาม |
| G93 | 72 | เรื่องที่ถามคน และเรื่องที่ AI ตัดสินเอง | คงไว้ | int.md | ค่า default ให้ AI ตัดสินเองและบอกในบรรทัดเดียว |
| G94 | 73 | ทุกข้อมีคำแนะนำ ผลที่ตามมา และ A/B/C | คงไว้ | int.md | ห้ามถามปลายเปิดเชิงเทคนิค |
| G95 | 74 | "ตามที่แนะนำ" คือยืนยันทั้งชุด บันทึกว่าใครตัดสิน | คงไว้ | int.md | บันทึกใน plan ว่าใครตัดสิน |
| G96 | 77 | worktree ละหนึ่งคนเขียน ใช้ worktree ที่ Orca สร้าง | คงไว้ | int.md | เขียนโค้ดได้ worktree ละหนึ่ง session หรือ worker เท่านั้น |
| G97 | 77 | เงื่อนไขทำหลาย worktree (ไฟล์ไม่ซ้ำ, แยก DB กับพอร์ต, คิว migration, เปิดทีละงาน) | คงไว้ | int.md | ซ้ำกันให้รอคิว), แยก DB ตอนเขียนโค้ดและพอร์ต dev server ต่อ worktree |
| G98 | 78 | ห้ามสร้าง git worktree เองนอก Orca | คงไว้ | int.md | ห้ามสร้าง git worktree เองนอก Orca |
| G99 | 79 | subagent ที่แก้ไฟล์ทำทีละตัว ตัวที่อ่านอย่างเดียวทำพร้อมกันได้ | คงไว้ | int.md | subagent ที่แก้ไฟล์ได้ทำงานทีละตัว |
| G100 | 82 | เลือก subagent ตาม `agents.md` และ CLAUDE.md | คงไว้ | int.md | รูปแบบผลลัพธ์ตาม `.claude/rules/agents.md` และ CLAUDE.md |
| G101 | 85 | ตรงกับ Requirements ไม่มีงานนอกขอบเขต ไม่มี secret หรือข้อมูลส่วนบุคคลใน log | คงไว้ | int.md | ไม่มี secret หรือข้อมูลส่วนบุคคลใน log |
| G102 | 86 | คอลัมน์ใหม่มีระดับข้อมูล ระดับอ่อนไหวผ่าน `/security-review` A04 | คงไว้ | int.md | ต้องผ่าน `/security-review` ด้วย `int:owasp-top-10` หมวด A04 |
| G103 | 87 | โค้ดทำตาม rule ใน `stack/` ที่ `paths:` ตรง | คงไว้ | int.md | โค้ดทำตาม rule ใน `.claude/rules/stack/` |
| G104 | 88 | นิยาม Important กับ Nit | คงไว้ | int.md | Important คือสิ่งที่ทำให้ระบบพัง |
| G105 | 89 | test ครอบ 80% ห้ามเขียน test หลอก | คงไว้ | int.md | ห้ามเขียน test หลอก |
| G106 | 92 | ลำดับแหล่งอ้างอิงของ Corporate Identity | คงไว้ | int.md | INT Brand Guidelines → INT System Standard |
| G107 | 93 | ใช้ token ตาม `DESIGN.md` ห้ามใส่ค่าตรงๆ | คงไว้ | int.md | ห้ามใส่ค่าสี ฟอนต์ หรือระยะตรงๆ |
| G108 | 94 | pattern ใหม่ทำ mockup ให้ PO อนุมัติ ออกนอก CI ต้องมี ADR | คงไว้ | int.md | ทำ mockup ให้ PO อนุมัติก่อน |
| G109 | 95 | งานลูกค้าภายนอกใช้ `DESIGN.md` ของลูกค้า | คงไว้ | int.md | ตามแบรนด์ลูกค้า |
| G110 | 98 | ไฟล์จาก template แก้ตรงๆ ไม่ได้ ใช้ `> override:` ใต้กฎ และชนะกฎข้างบน | คงไว้ | int.md | บรรทัดนี้ชนะกฎข้างบน |
| G111 | 98 | วิธีเขียน override, รูปแบบเก่า, ผลกับ doctor และ init, ใช้เพิ่มกฎ | ย้าย | int-override.md | เขียนคำว่า `override:` ตรงตัว |
| G112 | 99 | `> override: lefthook` ใน `AGENTS.md` | ย้าย | int-override.md | `> override: lefthook <ใช้อะไรแทนและเพราะอะไร>` |
| G113 | 102 | compose ชุดเดียวต่อโปรเจกต์ ทุก worktree ใช้ชุดเดิม เปิดทีละงาน | คงไว้ | int.md | compose มีชุดเดียวต่อโปรเจกต์ ทุกงานและทุก worktree ใช้ชุดเดิม |
| G114 | 102 | `name:` ตายตัว ไม่ตั้ง `COMPOSE_PROJECT_NAME` | ย้าย | int-local.md | ไม่ตั้ง `COMPOSE_PROJECT_NAME` |
| G115 | 103 | วิธีแยก DB กับพอร์ตต่อ worktree และการใช้ `db-test` | ย้าย | int-local.md | เริ่ม `db-test` ใหม่ก่อนรัน |
| G116 | 104 | คำสั่งเปิดระบบ | ย้าย | int-local.md | docker compose up -d --build --wait --remove-orphans |
| G117 | 105 | ไม่ใส่ secret จริงใน compose | คงไว้ | int.md | ไม่ใส่ secret จริงใน compose |
| G118 | 105 | ใช้ข้อมูลสมมติ | คงไว้ | int.md | ใช้ข้อมูลสมมติ |
| G119 | 105 | named volume และ `profiles: [test]` | ย้าย | int-local.md | อยู่ใน `profiles: [test]` |
| G120 | 105 | port ผูก `127.0.0.1` | คงไว้ | int.md | port ผูก `127.0.0.1` |
| G121 | 106 | ปิดห้ามใส่ `-v` ล้างข้อมูลให้เจ้าของรันเอง | คงไว้ | int.md | ปิดระบบห้ามใส่ `-v` |
| G122 | 106 | คำสั่งปิดระบบ | ย้าย | int-local.md | docker compose --profile test down |
| G123 | 107 | ห้ามรัน `docker compose config` เพราะพิมพ์ค่าจาก `.env` | คงไว้ | int.md | ห้ามรัน `docker compose config` |
| G124 | 107 | ก่อนเปิดครั้งแรกตรวจว่า DB อยู่ในชุดเดียวกัน ตรวจไม่ได้ให้ถาม | คงไว้ | int.md | ต้องเป็นบริการในชุดเดียวกัน |
| G125 | 108 | DB ของ compose เป็น DB กลาง ขอคิวก่อนเมื่อมี migration เปิดไม่ขึ้นให้หยุดถาม | ย้าย | int-local.md | นับเป็น DB กลาง |
| G126 | 109 | Supabase ใช้ชุด `docker/supabase/` ห้ามแก้ | ย้าย | int-local.md | `docker/supabase/` |
| G127 | 112 | ผิดซ้ำสองครั้งให้เสนอกฎ เพิ่มหลัง PO ตอบโอเค | คงไว้ | int.md | ทำผิดเรื่องเดียวกันครั้งที่สอง |
| G128 | 115 | ห้าม push main, force push, `--no-verify` | คงไว้ | int.md | ห้าม push เข้า main ห้าม force push และห้ามข้าม git hook ด้วย `--no-verify` |
| G129 | 116 | ห้ามอ่านหรือแก้ `.env` และ secret | คงไว้ | int.md | ห้ามอ่านหรือแก้ `.env` และ secret |
| G130 | 117 | ห้ามลดความเข้มของ check | คงไว้ | int.md | ห้ามลดความเข้มของ lint, tsconfig, coverage threshold หรือ check |
| G131 | 118 | อ้าง commit จาก `git log` ที่รันจริง | คงไว้ | int.md | อ้าง commit จากผล `git log --oneline` ที่รันจริงเท่านั้น |
| G132 | 119 | คำสั่งถูก deny ให้เขียน BLOCKED แล้วหยุด | คงไว้ | int.md | คำสั่งถูก deny ให้เขียน `BLOCKED: <เหตุผล>` แล้วหยุด ห้ามลองซ้ำ |
