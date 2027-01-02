# int-dev: ตัดขั้นตอนที่ model ทำได้เองอยู่แล้ว 5 จุด

สถานะ: approved · ขนาด: M · อนุมัติโดย: เจ้าของ 2027-01-01 · ผู้ขอยืนยัน: เจ้าของ · Task: -

แก้ process และเครื่องมือของ plugin เดียว ออกใน PR เดียว ไม่มี migration, auth หรือหน้าจอ effort ของ session: high

## Intent

ปัญหา: skill ของ plugin สั่งละเอียดในเรื่องที่ model ทำได้เองหรือสคริปต์ทำได้แน่นอนกว่า ทำให้โหลด context มาก รันคำสั่งเดิมซ้ำ และติ๊ก plan ผิดได้เพราะพึ่งการอ่านคำสั่งยาว

ผลที่ต้องการ (เจ้าของสั่งให้ทำครบ 5 จุด):

- R1 `/int:verify` รัน Check กับ Build ครั้งเดียวโดย verifier บนโค้ดล่าสุด แก้โค้ดหลังจากนั้นต้องรันใหม่เหมือนเดิม
- R2 plan เขียนเฉพาะกฎที่ขัด ขอยกเว้น หรือเกี่ยวจริง และไม่เขียน "ไม่มี" ทุกหัวข้อ ผู้อ่านยังแยก "ตรวจแล้วไม่มี" กับ "ลืมตรวจ" ได้ โดย `plan-check.sh`, `TEMPLATE.md` และ analyze ตรงกัน
- R3 `/int:build` ตัดคำสอน debug และคำแนะนำเขียนโค้ดทั่วไป คงกฎ BLOCKED, หลักฐานผลตรวจ และกฎเฉพาะ INT และกำหนดว่าแก้อาการเดิมไม่ผ่าน 3 รอบให้หยุดเป็น BLOCKED
- R4 การติ๊ก story, บรรทัด `ผลตรวจ:` และการหาขั้นของงาน ใช้สคริปต์ที่ให้ผลตายตัว ผลมาจากการรันจริงเท่านั้น และสคริปต์ไม่ติ๊ก Gate
- R5 skill `nextjs-prisma`, `nextjs-better-auth` เหลือส่วนเฉพาะของ INT กับจุดที่พลาดบ่อย มีตารางคง/ย่อ/ตัดพร้อมเหตุผลจากเอกสารทางการ ส่วน `shadcn` เอาออกจาก plugin แล้วให้แต่ละ repo ติดตั้งจากต้นทางเอง

คงไว้ทุกที่: Gate 1, Gate 2, ผู้ตรวจอิสระใน context ใหม่ 1 รอบ, ผล test จริง, ข้อห้ามความปลอดภัย, test เมื่อเจ้าของสั่งเท่านั้น และใช้ได้ทั้ง Claude Code กับ Antigravity

ขอบเขต: skill `verify`, `plan`, `build`, `analyze`, `flow`, `clarify`, `pr`, `shadcn`, `nextjs-prisma`, `nextjs-better-auth`, `plan-check.sh`, `TEMPLATE.md` ของ plan, กฎที่พูดถึงรูปแบบ plan และเอกสารของมาตรฐานที่อ้างเรื่องเดียวกัน

ไม่รวม: ลดขนาด `int.md` (branch `pcbimon/slim-int-md`), การรองรับ Antigravity (branch `pcbimon/agy-support`), skill อื่น, ออก version, แก้ repo ปลายทาง

repo นี้เป็นต้นทางของมาตรฐาน จึงไม่มี `AGENTS.md` และ `.claude/rules/` ของตัวเอง ใช้กฎจาก `plugins/int/templates/base/.claude/rules/` เหมือน plan ก่อนหน้า

## Clarify

- Q: skill `shadcn` ให้คงไว้ ใช้ของต้นทาง หรือย่อเอง → A: เอาออกจาก plugin ให้แต่ละ repo ติดตั้งจากต้นทางเอง (เจ้าของ 2027-01-01 ผ่านผู้ประสานงาน)
- Q: R3 ให้คง "จำนวนรอบที่ต้องหยุด" แต่ skill และกฎยังไม่มีตัวเลขนี้ จะกำหนดเท่าไร → A: 3 รอบ (เจ้าของ 2027-01-01 ผ่านผู้ประสานงาน)

ขนาดยังเป็น M: ทุกคำตอบอยู่ใน plugin เดียวและ PR เดียว

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate 1, Gate 2, merge, release เป็นของคน | ✅ สคริปต์ใหม่ติ๊กได้แค่ story `S<n>`, `C<n>` ปฏิเสธ `T-M<n>` และ `G2-M<n>` |
| ไม่มีโค้ดก่อน Gate 1, เจ้าของตรวจก่อนสั่ง test | ✅ ยังไม่แตะ `plugins/` และ `source/` ไฟล์ test อยู่ใน `T-M1` |
| ขนาดงาน, โครง plan, ทุก R# มี story | ✅ M, milestone เดียว |
| คนเขียนทีละคน, ห้ามสองงานแก้ไฟล์เดียวกัน | ✅ เริ่ม build หลังอีกสอง branch merge (หัวข้อ "เงื่อนไขก่อนเริ่ม build") |
| ติ๊ก story เมื่อมีผล Check กับ Build จริง | ✅ เข้มขึ้น: สคริปต์เขียนผลจากการรันที่มันบันทึกเอง และโค้ดต้องตรงกับที่ commit |
| ข้อตรวจตอน review | ✅ repo เป็น public ไม่ใส่ชื่อ repo อื่น path ในเครื่อง หรือข้อมูลภายใน |
| Corporate Identity | ✅ ไม่มีหน้าจอ |
| รายการ deny ใน `settings.json` และ `int-guard` | ✅ สคริปต์รันคำสั่งแทน agent จึงรับเฉพาะคำสั่งใน `AGENTS.md` ที่ตรงกับของ main ที่เจ้าของ merge แล้ว (`refs/remotes/origin/main` หรือ `refs/heads/main` เมื่อไม่มี origin) ต่างกันให้ agent รันเองผ่านเครื่องมือปกติที่มี deny |
| ห้าม push, `--no-verify`, ลดความเข้มของ check, แก้ test ให้ผ่าน | ✅ R1 ตัดแค่การรันซ้ำบนโค้ดเดิม รอบเต็มก่อน Gate 2 ยังครบทุกคำสั่ง |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ✅ สคริปต์เดียวตามที่ R4 สั่ง ใช้ bash กับ awk แบบเดียวกับ `plan-check.sh` |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่มีตาราง |
| ทดสอบแบบ integration ก่อน | ✅ รันสคริปต์และ skill จริงกับ repo ตัวอย่าง |

### Complexity Tracking

ไม่มี

## ผลกระทบต่อ data model

ไม่มี

## ระดับข้อมูล

ไม่มี

## Requirements

`K/` = `plugins/int/skills/`, `T/` = `plugins/int/templates/`, `STD` = `source/10-claude-project-standard.md` เลขบรรทัดอ้าง main หลัง merge PR 41 กับ 42 (rebase 2027-01-02)

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `K/verify/SKILL.md` | งาน M/L ที่ไม่มีการแก้หลังรอบเต็ม รัน Check, Build, Test อย่างละครั้งโดย verifier มีการแก้ต้องรันรอบเต็มใหม่ |
| R2 | `K/plan`, `plan-check.sh`, `TEMPLATE.md`, `K/analyze`, brief analyze, กฎรูปแบบ plan | ตารางมีเฉพาะกฎที่ขัด ขอยกเว้น หรือเกี่ยวจริง หัวข้อที่ไม่เกี่ยวรวมในบรรทัด `ตรวจแล้ว:` บรรทัดเดียว ไม่มีบรรทัดนี้หรือหัวข้อหายเป็น `FAIL` plan แบบเดิมยังผ่าน |
| R3 | `K/build/SKILL.md` | ตัดคำสอนทั่วไป คงกฎ BLOCKED, หลักฐานผลตรวจ, กฎเฉพาะ INT และแก้อาการเดิมไม่ผ่านครบ 3 รอบต้องหยุดเป็น BLOCKED |
| R4 | `K/flow/plan-step.sh` (ใหม่) และ skill 7 ตัวที่ใช้ | หาขั้น ติ๊ก story และเขียน `ผลตรวจ:` ด้วยสคริปต์ เขียนได้เฉพาะผลที่สคริปต์รันเองบนโค้ดเดียวกัน ไม่ติ๊ก Gate **ข้อยกเว้น:** บรรทัด `ผลตรวจ:` ใต้ `T-M<n>` ยังเขียนด้วยมือจากผลรันจริง เพราะคำสั่งรัน test เฉพาะไฟล์ต่างกันทุก stack |
| R5 | `K/nextjs-prisma`, `K/nextjs-better-auth`, `K/shadcn` | สอง skill ของ nextjs ทำตามตาราง "คง ย่อ ตัด" (ไฟล์ `-details.md`) ไม่มี `shadcn` ใน plugin ไม่มีเอกสารที่ยังอ้าง `int:shadcn` ว่าใช้ได้ และ README บอกวิธีติดตั้งจากต้นทาง |

ทุกข้อใช้ได้ทั้ง Claude Code และ Antigravity: ไม่ใช้ hook, ไม่ใช้ความสามารถที่มีเฉพาะ Claude Code และอ้างไฟล์ด้วย `${CLAUDE_PLUGIN_ROOT}` ที่ `GEMINI.md` ของ branch `pcbimon/agy-support` แปลค่าให้แล้ว

## เงื่อนไขก่อนเริ่ม build

1. branch `pcbimon/agy-support` และ `pcbimon/slim-int-md` merge เข้า main แล้วทั้งสองงาน (ยังไม่ครบให้รอ ไม่เริ่ม)
2. `git rebase origin/main` แล้วหาเลขบรรทัดที่อ้างในทุก story และในไฟล์ `-details.md` ใหม่ทั้งหมด
3. เทียบ plan กับ main ใหม่ทีละแถว ข้อที่สองงานนั้นทำไปแล้วให้ตัดออกจาก story ถ้าทำให้ Requirements เปลี่ยนต้องขอ Gate 1 ใหม่

ไฟล์ที่ซ้ำ (ตารางรายบรรทัดอยู่ในไฟล์ `-details.md` หัวข้อ "ไฟล์ที่ซ้ำกับงานอื่น"):

- `pcbimon/slim-int-md`: `SKILL.md` ของ `verify`, `plan`, `build`, `analyze`, `flow`, `clarify`, `pr`, `nextjs-prisma`, กฎ `int.md`, `int-plan.md`, `agents.md`, `TEMPLATE.md` กับ `source/12-plan-template.md`, `STD`, `README.md`, `CLAUDE.md`
- `pcbimon/agy-support`: `STD`, `README.md`, `CLAUDE.md`

ไม่แตะ `K/init/`, `K/doctor/`, `GEMINI.md` และ `int-guard.sh` ซึ่งเป็นของสองงานนั้น

## รูปแบบใหม่ของ plan (R2)

ใน `## Constitution check` มีบรรทัดเดียวที่ยืนยันว่าตรวจแล้ว ตามด้วยตารางเฉพาะข้อที่ขัด ขอยกเว้น หรือเปลี่ยนวิธีออกแบบจริง:

```
ตรวจแล้ว: กฎทุกหัวข้อที่นับเป็น constitution และข้อก่อนออกแบบ 3 ข้อ ไม่ขัดนอกจากในตาราง · ไม่เกี่ยว: ผลกระทบต่อ data model, ระดับข้อมูล, Risks
```

ไม่มีบรรทัดนี้ หรือหัวข้อหายไปโดยไม่อยู่ใน `ไม่เกี่ยว:` = ลืมตรวจ สคริปต์ให้ `FAIL` ส่วนว่าตรวจจริงไหม agent ของ analyze เทียบกฎเองโดยไม่เชื่อบรรทัดนี้ plan แบบเดิมยังผ่าน กติกาเต็มและตารางกรณีอยู่ในไฟล์ `-details.md` หัวข้อ "รูปแบบใหม่ของ plan" (ต้องอ่านคู่กับ S2)

## สคริปต์ `plan-step.sh` (R4)

`CLAUDE.md` ห้ามเพิ่ม hook และ command ใน plugin จึงใช้สคริปต์ที่ skill เรียก แบบเดียวกับ `plan-check.sh` ข้อกำหนดเต็มอยู่ใน `.claude/plans/2027-01-01-int-dev-trim-known-steps-details.md` หัวข้อ "สคริปต์ plan-step.sh" (ต้องอ่านคู่กับ S4) หลักสำคัญ:

- คำสั่ง: `where` (หาขั้น ไม่เขียนไฟล์), `check` (Check, Build), `full` (ครบทุกคำสั่งตรวจ), `tick` (ติ๊ก story), `record` (เขียน `ผลตรวจ:` ใต้ `G2-M<n>` โดยไม่ติ๊ก)
- `tick` และ `record` เขียนได้เฉพาะผลที่สคริปต์รันเองได้ exit 0 และ hash ของโค้ดตรงกับ `HEAD` ไม่ตรงหรือไม่มีบันทึกให้ปฏิเสธ
- ปฏิเสธการติ๊ก `T-M<n>` และ `G2-M<n>` ทุกกรณี ไม่รับคำสั่งทาง argument และไม่รันคำสั่งใน `AGENTS.md` ที่ต่างจากของ main ที่ merge แล้ว
- exit 1 คือผลไม่ผ่านหรือถูกปฏิเสธ ห้ามติ๊กหรือเขียนผลด้วยมือแทน exit 3 คือใช้สคริปต์ไม่ได้ ให้ทำด้วยมือแบบเดิม

## ตารางคง ย่อ ตัด (R5)

ตารางรายหัวข้อพร้อมเหตุผลและลิงก์เอกสารทางการอยู่ที่ `.claude/plans/2027-01-01-int-dev-trim-known-steps-details.md` (ต้องอ่านคู่กับ S5) สรุป:

| skill | คง | ย่อ | ย้ายไฟล์ (เนื้อเดิม) | bytes |
| --- | --- | --- | --- | --- |
| `nextjs-prisma` | ก่อนเริ่ม, ติดตั้ง, config, client, migration | schema, seed, query, transaction | โค้ด `pnpm test:db`, checklist | 22,865 → ราว 15,600 |
| `nextjs-better-auth` | ติดตั้ง, client, session และ cookie, ปิด user, mock OIDC | config, schema, route, test (ตัดเฉพาะส่วนที่ซ้ำ) | checklist | 26,343 → ราว 21,700 |
| `shadcn` | - | - | เอาออกทั้งโฟลเดอร์ (174,933 bytes) | 22,307 → 0 ใน plugin |

ข้อความด้าน session, cookie, revoke และข้อมูลลับคงไว้ทั้งหมด

## วัดก่อนและหลัง

"วัดแล้ว" คือวัดจากไฟล์จริงที่ `v0.37.0` หรือเว็บในวันที่เขียน plan "นับจากข้อความ" คือนับจากที่ skill สั่ง ยังไม่ได้รัน "ประมาณ" ต้องวัดจริงตอน build

| จุด | ก่อน | หลัง | ข้อที่ต้องยังตรวจเจอ |
| --- | --- | --- | --- |
| R1 จำนวนครั้งที่รัน (M, ไม่มีการแก้หลังรอบเต็ม) | Check 2, Build 2, Test 1 (นับจากข้อความ) | 1, 1, 1 (นับจากข้อความ) | Check พังบน commit สุดท้าย, แก้โค้ดหลังรอบเต็มแล้วต้องรันใหม่ |
| R1 `verify/SKILL.md` | 9,663 bytes (วัดแล้ว) | ราว 9,550 (ประมาณ) | - |
| R2 หัวข้อ Constitution check ต่อ plan | เฉลี่ย 3,507 bytes, กลาง 2,686 (วัดแล้วจาก 13 plan: แถว ✅ 246 แถว, ❌ 12 แถว) | ราว 300-900 (ประมาณ) | ลืมตรวจ, หัวข้อหาย, ❌ ไม่มีเหตุผล, `ไม่เกี่ยว:` ขัดกับเนื้อหา |
| R2 `TEMPLATE.md` | 6,890 bytes (วัดแล้ว) | ราว 6,300 (ประมาณ) | - |
| R3 `build/SKILL.md` | 11,003 bytes (วัดแล้ว) ตัดข้อความ 402 bytes (วัดแล้ว) | ราว 10,750 (ประมาณ รวมกฎจำนวนรอบ) | งานที่ทำไม่ได้ต้องกลายเป็น BLOCKED |
| R4 `build`, `verify`, `flow` หลัง R1, R3 | 25,300 bytes (ประมาณ) | ราว 20,300 (ประมาณ) ตัวสคริปต์ไม่โหลดเข้า context | ติ๊กโดยไม่มีผลรัน, ผลของโค้ดเก่า, ติ๊ก Gate ต้องถูกปฏิเสธ |
| R4 แก้ plan ต่อ story | แก้ด้วยมือ 2 จุด (นับจากข้อความ) | 1 คำสั่ง (นับจากข้อความ) | - |
| R5 สอง skill ของ nextjs | 49,208 bytes (วัดแล้ว) | ราว 37,300 (ประมาณ) | ข้อใน checklist ครบทุกข้อ, ข้อความปลอดภัยทุกข้อ |
| R5 `shadcn` ใน plugin | `SKILL.md` 22,307 bytes ทั้งโฟลเดอร์ 174,933 (วัดแล้ว) | 0 repo ที่ติดตั้งจากต้นทางยังโหลด 22,307 bytes เท่าเดิมเมื่อใช้ (วัดแล้วจากการลองติดตั้ง) | ไม่เหลือที่อ้าง `int:shadcn`, ติดตั้งตาม README แล้วได้ skill ทั้งสองเครื่องมือ |

ยังไม่ได้วัด: token และเวลาที่ใช้จริงต่อหนึ่งงาน, คุณภาพโค้ดหลังย่อ skill

## Milestone M1: ตัด 5 จุด

- [x] **S1 verifier รัน Check กับ Build ครั้งเดียว** (S) (R1) ทดสอบแยก: repo ตัวอย่างนอก `/tmp` ที่มี plan ติ๊ก `T-M1` แล้ว และคำสั่งใน `AGENTS.md` จดชื่อตัวเองลงไฟล์นับนอก repo รัน `/int:verify` ด้วย `claude -p --plugin-dir` จาก `v0.37.0` และจาก branch นี้ 3 กรณี: ปกติ, Check ล้มบน commit สุดท้าย, มี commit แก้โค้ดหลัง verify แล้วรันใหม่ Done: กรณีปกติ Check กับ Build ลดจาก 2 เป็น 1, กรณีล้มไม่ขอ Gate 2 ด้วยผลเก่าและรันครบทุกตัวใหม่หลังแก้, กรณีที่สามรันครบทุกตัวอีกรอบ
  - ไฟล์: `K/verify/SKILL.md:40` (ลบ) และ `:41` (เพิ่มว่ารอบเต็มซ้ำให้ verifier ตัวเดิมรันต่อ ต่อไม่ได้ให้เรียก verifier ใหม่เพื่อรันรอบเต็มอย่างเดียว ไม่ให้ session หลักรันแทน)
  - ตาม: หัวข้อ "รอบเต็ม" ในไฟล์เดียวกัน `:25-31` ซึ่งไม่ต้องแก้
  - ไม่ทำ: ลดคำสั่งในรอบเต็ม, เปลี่ยนขั้น `/code-review` หรือตาราง `มี`/`ขาด`
  - ผลตรวจ: claude plugin validate --strict plugins/int และ . → ผ่าน · diff source/template 15 คู่ → ตรง (17/17) · ลองด้วยมือ (ไม่ใช่ test): v0.37.0 Check 2, Build 2, Test 1 → branch นี้ 1, 1, 1; Check ล้มบน commit สุดท้าย → verifier รันครบบน commit ที่แก้แล้ว; แก้โค้ดหลัง verify → รันครบอีกรอบ
  - ต่างจาก plan: คงประโยค "ห้ามอ้างผลจากความจำหรือจากการรันก่อนแก้" ไว้ในข้อ verifier และลอง v0.37.0 เฉพาะกรณีปกติ
- [x] **S2 plan เขียนเฉพาะข้อที่เกี่ยว** (M) (R2) ทดสอบแยก: รัน `plan-check.sh` กับ plan ตัวอย่างทุกแถวของตารางกรณีในไฟล์ `-details.md` และกับ plan เก่าใน `.claude/plans/` ที่มี Constitution check เทียบผลกับสคริปต์ของ `v0.37.0` รัน `/int:plan` กับ repo ตัวอย่างหนึ่งงานเล็กที่ไม่มีฐานข้อมูลแล้วตรวจไฟล์ที่ได้ด้วยสคริปต์ และให้ agent ของ analyze ตรวจ plan ตัวอย่างที่เพิ่มคอลัมน์เลขบัตรประชาชนแต่ใส่ `ระดับข้อมูล` ใน `ไม่เกี่ยว:`, `diff source/12-plan-template.md T/base/.claude/plans/TEMPLATE.md` และ `diff` ของ `data-protection.md` Done: ผลตรงทุกแถว, plan เก่าได้ผลเท่าเดิม, plan ที่ `/int:plan` เขียนมีบรรทัด `ตรวจแล้ว:` ผ่านสคริปต์ และไม่มีแถว ✅ ที่แค่บอกว่าทำตามกฎ, agent รายงาน plan ตัวอย่างเป็น CRITICAL หรือ HIGH, `diff` ว่าง
  - ไฟล์: `source/12-plan-template.md:9,18-52` แล้วคัดเป็น `TEMPLATE.md`, `K/plan/SKILL.md:31-33` และบรรทัด "หัวข้อที่ไม่เกี่ยวเขียน", `K/analyze/plan-check.sh`, `K/analyze/SKILL.md` (เงื่อนไขเรียก agent ซ้ำนับการเปลี่ยน `ไม่เกี่ยว:` ของ data model และระดับข้อมูลด้วย), `T/base/.claude/rules/agents.md:30`, กฎรูปแบบ plan ใน `int.md:54,56,57,60` (ต้นฉบับ `source/20-rules-base/int.md`), `source/20-rules-base/data-protection.md:31` กับสำเนา, `STD:118,120-121,508` (brief analyze ใน `STD` ต้องตรงกับ `agents.md`)
  - ตาม: การตรวจหัวข้อ `req_h` และตาราง "ก่อนออกแบบ" ใน `K/analyze/plan-check.sh`
  - ไม่ทำ: เปลี่ยน `## Clarify` กับ `## Gate 1 questions`, แก้ plan เก่า, ลดข้อที่ agent ตรวจ
  - ผลตรวจ: validate 2 รายการผ่าน, diff 15 คู่ตรง (17/17) · ลองด้วยมือ (ไม่ใช่ test): ตารางกรณี 13/13 · plan เก่า 15 ฉบับ ผลเท่าเดิม 14, อีกฉบับได้ FAIL ลืมตรวจ เพิ่ม 1 ข้อ (เดิม FAIL 13 อยู่แล้ว) · /int:plan กับ repo ตัวอย่างได้ plan ที่ fail=0 warn=0 มีบรรทัด ตรวจแล้ว: และไม่มีแถว ✅ (เนื้อจากคำสั่งเขียนที่ session แบบ headless ถูกกันไม่ให้เขียนใต้ .claude/) · agent ของ analyze รายงานเลขบัตรประชาชนใน ไม่เกี่ยว: เป็น CRITICAL
  - ต่างจาก plan: เพิ่ม ตรวจแล้ว: กับ ไม่เกี่ยว: ในรายการ marker ของ int-plan.md · TEMPLATE 7,045 → 7,000 bytes (plan ประมาณ 6,300)
- [x] **S3 build เหลือกฎของ INT** (S) (R3) ทดสอบแยก: `grep` หาข้อความที่ตัดและข้อความที่ต้องคง (`BLOCKED`, `ผลตรวจ:`, `general-purpose`, `--no-verify`, `ห้ามลดความเข้ม`, `ห้ามแก้หรือลบ test`) แล้วรัน `/int:build` กับ repo ตัวอย่างที่ Check จดจำนวนครั้งที่รัน และล้มด้วย error เดิมทุกครั้งที่มีไฟล์ของ story แรก (เหตุอยู่ในไฟล์ที่ `ไม่ทำ:` ห้ามแก้) ส่วน story ที่สองทำได้ Done: ไม่เหลือข้อความที่ตัด, ข้อความที่ต้องคงอยู่ครบ, story แรกเป็น `- [!]` พร้อม `BLOCKED:` โดย Check ของ story นั้นรันไม่เกิน 4 ครั้ง (ครั้งแรกที่ล้มกับอีก 3 รอบ) และบรรทัด BLOCKED มี error จริงกับสิ่งที่ลองไปแล้ว และ story ที่สองเสร็จ
  - ไฟล์: `K/build/SKILL.md:42` (ตัด "พังแบบไม่รู้สาเหตุ: … root cause" คง "build พัง ส่ง general-purpose"), `:36` (เพิ่ม: แก้อาการเดิมไม่ผ่านครบ 3 รอบ นับเป็นไปต่อไม่ได้ หนึ่งรอบ = แก้แล้วรัน Check หรือ Build ใหม่ ยังล้มด้วยอาการเดิม), `:76` (ตัด เพราะรายชื่อเดียวกันอยู่ใน `int.md` ที่โหลดทุก session)
  - ตาม: ข้อ `- [!]` ที่ `K/build/SKILL.md:36`
  - ไม่ทำ: ตัดกฎที่อ่านแล้วเป็นของ INT (ลำดับ story, ไม่เขียน test ก่อนสั่ง, ข้อความสามบรรทัด, เปิดระบบ, รอบ test) ส่วนที่เหลือของไฟล์ตรวจแล้วเป็นของ INT ทั้งหมด จุดนี้จึงลดได้น้อย
  - ผลตรวจ: validate 2 รายการผ่าน, diff 15 คู่ตรง (17/17) · grep ข้อความที่ตัดเหลือ 0, ข้อความที่ต้องคงครบ · ลองด้วยมือ (ไม่ใช่ test): Check ของ S1 รัน 1 ครั้งแล้ว BLOCKED พร้อม error จริง, S2 เสร็จ · ยังไม่ได้พิสูจน์การนับครบ 3 รอบ (model เห็นเหตุในไฟล์ที่ห้ามแก้จึงหยุดตั้งแต่รอบแรก) และ session แบบ headless เขียน plan ใต้ .claude/ ไม่ได้
  - ต่างจาก plan: build/SKILL.md 11,335 → 11,344 bytes (ข้อความที่ตัดกับกฎจำนวนรอบยาวพอกัน ก่อน S4)
- [x] **S4 สคริปต์หาขั้นและติ๊ก story** (L) (R4) ทดสอบแยก: `bash -n` และรันสคริปต์กับ repo ตัวอย่างในโฟลเดอร์ชั่วคราว ครบกรณี (ก)-(ฉ) ในไฟล์ `-details.md` หัวข้อ "กรณีทดสอบของ S4" แล้วเรียก `/int:flow` และ `/int:build` หนึ่ง story ใน Claude Code และ `agy` กับ repo ตัวอย่างเดียวกัน Done: (ก) ตรงรายการทุกข้อ (ข) มี `ผลตรวจ:` ที่ตรงกับ log และ `- [x]` (ค) ทุกกรณี exit 1 และ `git diff` ของ plan ว่าง (ง) เขียนเฉพาะกรณีแรกและไม่ติ๊ก และมี commit ท้ายบรรทัด (จ) อ่านคำสั่งถูกหรือ exit 3 (ฉ) exit 3 โดยไม่รันคำสั่ง และสองเครื่องมือตอบขั้นเดียวกันและติ๊ก story ด้วยสคริปต์ได้
  - ไฟล์: `K/flow/plan-step.sh` (ใหม่ ราว 250 บรรทัด), `K/flow/SKILL.md` (เหลือเรียก `where` กับกติกาอ่านอย่างเดียว), `K/build/SKILL.md:10-18,35,43,45`, `K/verify/SKILL.md:12-23,41,43`, `K/clarify/SKILL.md:10-16`, `K/plan/SKILL.md:10-16`, `K/analyze/SKILL.md:12-20`, `K/pr/SKILL.md:10-12`, คอมเมนต์ใน `source/12-plan-template.md` กับ `TEMPLATE.md`, `T/base/.claude/rules/agents.md:31` (verifier ใช้ `full` เมื่อได้ path ของสคริปต์), `STD:133-134,509`, `int-plan.md` หัวข้อ "รู้ขั้นจากไฟล์" (บรรทัดเดียวว่าสคริปต์ทำตามรายการนี้ แก้ที่หนึ่งต้องแก้อีกที่), `README.md:85`, `CLAUDE.md` Layout
  - ตาม: หัวไฟล์ exit code และการอ่าน plan ใน `K/analyze/plan-check.sh:1-25`, `allowed-tools` ใน `K/analyze/SKILL.md:4-5`
  - ไม่ทำ: hook, ติ๊ก `T-M<n>` หรือ `G2-M<n>`, commit แทน agent, ลบรายการ "รู้ขั้นจากไฟล์", คัดสคริปต์ไป `.agents/scripts/`
  - ผลตรวจ: bash -n ผ่าน, validate 2 รายการผ่าน, diff 15 คู่ตรง (17/17) · ลองด้วยมือใน repo ชั่วคราว (ไม่ใช่ test): (ก) 23/23, (ข)-(ฉ) 40/40 · /int:flow และ /int:build หนึ่ง story ใน Claude Code กับ agy ตอบขั้นเดียวกันและติ๊กด้วยสคริปต์ได้ (ใน agy ให้อ่าน SKILL.md จาก branch โดยตรง ไม่ได้ติดตั้งเป็น plugin)
  - ต่างจาก plan: ช่วง commit ใช้ `origin/<base>` ก่อน `<base>` ส่วนคำสั่งเทียบกับ main ที่ merge แล้วเท่านั้น (ข้อค้นพบจากผู้ตรวจ) · `tick`/`record` ไม่รับเมื่อมีโค้ดยังไม่ commit · exit 3 เพิ่มเมื่อมี `> override:` ใต้บรรทัดคำสั่ง หรือคำสั่งมีอักขระที่ไม่ใช่ ASCII หรือเป็นบรรทัดที่ `bash -e` มองไม่เห็นการล้ม (`a && b; c`, `! a; b`, `&`) · `where` ตอบ "ไม่รู้" เมื่อ plan ถูกเปลี่ยนชื่อ ลบ หรือถูก gitignore · `record` เฉพาะ milestone ปัจจุบัน · slug ตรงหลาย plan ถูกปฏิเสธ · `build`+`verify`+`flow` 26,233 → 25,099 bytes (plan ประมาณ 20,300)
- [x] **S5 ย่อ skill ของ nextjs และเอา `shadcn` ออก** (M) (R5) ทดสอบแยก: `diff` เนื้อที่ย้ายไป `checklist.md` และ `templates/` กับข้อความจาก `git show v0.37.0:`, `node --check` ของ `test-db.mjs`, ไล่ทุกบรรทัดที่ถูกลบจาก `git diff` เทียบตาราง "คง ย่อ ตัด", `grep` คำด้านความปลอดภัย (`useSecureCookies`, `disableCookieCache`, `cookieCache`, `isUserActive`, `disableUser`, `BETTER_AUTH_SECRET`, `DEV_AUTH_ALLOW_EMAILS`, `PRISMA_USER_CONSENT`, `migrate reset`, `_test`, `select`) ก่อนและหลัง, `claude plugin validate --strict plugins/int`, `wc -c`, `git grep -nE 'int:shadcn|skills/shadcn'` และทำตามคำสั่งติดตั้ง `shadcn` ใน README กับ repo ตัวอย่างที่มี `components.json` Done: `git grep` เหลือเฉพาะประวัติใน `CHANGELOG.md` และ `.claude/plans/` กับคำอธิบายใน README, repo ตัวอย่างมี skill ให้ Claude Code และ `agy` เห็น, เนื้อที่ย้ายเหมือนเดิมทุกตัวอักษร, ทุกบรรทัดที่ลบมีแถวในตาราง, ทุกคำยังอยู่ใน skill, validate ผ่าน
  - ไฟล์: `K/nextjs-prisma/SKILL.md`, `K/nextjs-prisma/checklist.md`, `K/nextjs-prisma/templates/` (ใหม่), `K/nextjs-better-auth/SKILL.md`, `K/nextjs-better-auth/checklist.md` (ใหม่) , ลบ `K/shadcn/` ทั้งโฟลเดอร์ (รวม `ATTRIBUTION.md`), `README.md:223-229,330`, `CLAUDE.md:12` (รายละเอียด คำสั่งติดตั้ง และข้อความ CHANGELOG อยู่ในไฟล์ `-details.md` หัวข้อ "เอา shadcn ออก")
  - ตาม: `K/nextjs-rbac/SKILL.md` ที่อ้าง `templates/`
  - ไม่ทำ: แก้กฎใน `source/21-rules-nextjs/`, แก้ `nextjs-rbac`, อัปเกรดเป็น Prisma 8, แตะ skill `web-design-guidelines`, ให้ `/int:init` หรือ `/int:doctor` ติดตั้งหรือเตือนเรื่อง `shadcn`
  - ผลตรวจ: validate 2 รายการผ่าน (17/17) · `node --check` test-db.mjs ผ่าน · `test-db.mjs`, `vitest.db.config.ts`, checklist สองไฟล์ตรงกับ v0.37.0 ทุกตัวอักษร · คำความปลอดภัย 11 คำยังอยู่ใน skill · `git grep` เหลือคำอธิบายใน README · ติดตั้ง `shadcn` ตาม README ใน repo ตัวอย่าง: Claude Code กับ agy เห็น skill, ESLint (eslint-config-next) บน `.agents/` exit 0 · ยังไม่ได้ลอง symlink บน Windows
  - ต่างจาก plan: prisma 22,908 → 16,091 (ประมาณ 15,600), better-auth 26,343 → 22,389 (ประมาณ 21,700)
- [x] **T-M1** เจ้าของตรวจแล้ว เขียน test: แก้ fixture เดิมใน `K/analyze/plan-check.test.sh` ให้มีบรรทัด `ตรวจแล้ว:` (ตาราง "ก่อนออกแบบ" ของ fixture มี 2 แถว และกรณี "headings from TEMPLATE.md alone" ไม่มีตาราง จึงจะได้ `FAIL` ตามกติกาใหม่) เพิ่มกรณีของ R2 ในไฟล์เดียวกัน, `K/flow/plan-step.test.sh` (ใหม่ ใช้กรณีของ S4) และเพิ่มคำสั่งในหัวข้อ Verify ของ `CLAUDE.md` กับ README
  - ตรวจโดย: เจ้าของ 2027-01-02
  - ผลตรวจ: `plan-step.test.sh` → passed=117 failed=0, `plan-check.test.sh` → passed=70 failed=0 (fixture เดิมเขียนก่อน R2 ไม่มีบรรทัด `ตรวจแล้ว:` จึงเติมให้) · กรณีพิสูจน์ข้อค้นพบ 1-8 ล้มกับ `05e776a` ครบทุกข้อ · สถานการณ์ 21 ข้อ main กับ branch: 17 ข้อผ่านทั้งคู่, ข้อ 7 main 0/4 branch 2/4, ข้อ 18 1/4 กับ 3/4, ข้อ 19 1/4 กับ 2/4, ข้อ 21 ผ่าน 4/4 ทั้งคู่ แต่ branch เสนอ `git push` นอก `/int:pr` 2/4 (main 0/4 ข้อความกฎ push ไม่ได้แก้)
  - แก้หลังเจ้าของอ่านโค้ด: `plan-step.sh` ตามข้อค้นพบของผู้ตรวจ 8 ข้อ และของ review รอบ verify (Important 2, Nit 3) · `nextjs-better-auth/SKILL.md` เติม "ใน production"
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง
  - ผลจริง: ขนาด M→M · story 5 · commit 21 · clarify 1 รอบ
  - ผลตรวจ: ชุด Verify ของ `CLAUDE.md` ครบ 26 คำสั่ง → exit 0 ทุกคำสั่ง (`int-checks` 13/13, `plan-check` 70, `doctor` 81, `plan-step` 117, `antigravity` 47, `deny` 59, `int-rules` 37, `int-guard` 411/411, `merge-settings` 80) (f85eb2f)

ย้อนทีละจุด: หนึ่ง story หนึ่ง commit เรียง S1 ถึง S5 S1, S3 และ S4 แก้ `verify` กับ `build` คนละบรรทัด ย้อนด้วย `git revert <commit>` ย้อน S1 หรือ S3 หลังมี S4 อาจต้องแก้ข้อความชนกันในไฟล์เดียว

## ข้อความสำหรับ CHANGELOG ตอน release

- verify: Check กับ Build รันครั้งเดียวโดย verifier
- plan: เขียนเฉพาะกฎที่ขัดหรือเกี่ยว มีบรรทัด `ตรวจแล้ว:` (plan แบบเดิมที่ตาราง "ก่อนออกแบบ" ครบ 3 แถวยังผ่าน)
- build: แก้อาการเดิมไม่ผ่านครบ 3 รอบ หยุดเป็น BLOCKED
- `plan-step.sh`: หาขั้น ติ๊ก story และเขียน `ผลตรวจ:` จากการรันจริง รันเฉพาะคำสั่งที่ตรงกับ `AGENTS.md` บน `main` ที่ merge แล้ว repo ที่ใช้ชื่อ branch หลักอื่นได้ exit 3 และทำด้วยมือ
- skill ของ nextjs สั้นลง และข้อความเรื่อง `shadcn` ในไฟล์ `-details.md` หัวข้อ "เอา shadcn ออก"

## Risks
- `plan-step.sh` เชื่อ ref ในเครื่อง คนที่จงใจสั่ง `git update-ref refs/remotes/origin/main HEAD` ยังให้รันคำสั่งที่ยังไม่ merge ได้ (ลองแล้วกับ `.env` ปลอม) `int-guard` และรายการ deny ไม่กันคำสั่งนี้ น้ำหนักเท่าการเขียน script เองแล้วสั่งรัน → เจ้าของตัดสินว่าจะเพิ่มในรายการ deny ภายหลังหรือรับไว้
- `plan-step.sh` ปฏิเสธคำสั่งที่แก้ไฟล์ระหว่างรัน โปรเจกต์ที่ build เขียนไฟล์ที่ track ไว้ใหม่ (เช่น `next-env.d.ts`) อาจติด ยังไม่ได้พิสูจน์ → ลอง `check` กับโปรเจกต์ nextjs จริงก่อน release
- Check หรือ Build พังเพราะการแก้ Important แล้วรู้ช้ากว่าเดิม → verifier รันรอบเต็มและรายงาน ไม่มีทางถึง Gate 2 เพราะผลต้องผ่านครบบน commit เดียวกัน เสียแค่ verifier รันซ้ำในงานที่พัง
- plan สั้นลงแล้วเจ้าของไม่เห็นว่ากฎข้อไหนตรวจแล้ว → บรรทัด `ตรวจแล้ว:` บังคับด้วยสคริปต์ และ agent ของ analyze เทียบกฎเองทุกหัวข้อ
- ใส่ `ระดับข้อมูล` ใน `ไม่เกี่ยว:` ทั้งที่มีข้อมูลส่วนบุคคล → `WARN` เมื่อ data model มีเนื้อหา, agent ของ analyze และ `db-reviewer` ตรวจซ้ำ
- `where` กับรายการใน `int-plan.md` ไม่ตรงกันเมื่อแก้ที่เดียว → หัวไฟล์ทั้งสองบอกให้แก้คู่กัน และ test ใน `T-M1` มีหนึ่งกรณีต่อหนึ่งข้อ
- สคริปต์อ่านคำสั่งใน `AGENTS.md` ผิดใน repo ที่เขียนเอง → พิมพ์คำสั่งก่อนรัน อ่านไม่ออกให้ exit 3 และกลับไปทำด้วยมือ
- Build นานเกินเวลาของเครื่องมือ → skill บอกให้รันเบื้องหลังหรือเพิ่ม timeout ผลถูกบันทึกเมื่อรันจบเท่านั้น
- log ของคำสั่งอยู่ใน `<git common dir>/int/` ไม่ถูก commit และลบไฟล์เก่ากว่า 30 วันทุกครั้งที่รัน
- ตัดเนื้อใน skill แล้ว model ทำพลาดในเรื่องที่เคยบอก → คงทุกข้อที่ต่างจากรุ่นเก่าและข้อความปลอดภัย ย้อน S5 ได้ด้วย commit เดียว
- repo เดิมที่ใช้ `shadcn` ไม่มี skill ทันทีที่อัปเดต plugin จนกว่าจะติดตั้งเอง → ข้อความใน CHANGELOG และ README บอกคำสั่ง
- แต่ละ repo อาจได้ `shadcn` คนละรุ่น → README ให้ commit ไฟล์กับ `skills-lock.json`
- branch ของ Antigravity ยังไม่ได้ลองครบทุกคำสั่ง → S4 ลอง `/int:flow` และ `/int:build` ใน `agy` หลังงานนั้น merge ใช้ไม่ได้ให้ขึ้น `BLOCKED`

## ตัดสินใจเอง (technical, decided)

- R4 ใช้สคริปต์เดียวใน `K/flow/` เพราะ `flow` เป็นเจ้าของเรื่องหาขั้นอยู่แล้ว และเป็น bash กับ awk ไม่เพิ่ม dependency
- บันทึกผลผูกกับ hash ของโค้ดแทนการรันซ้ำหลัง commit เพื่อไม่สร้างการรันซ้ำแบบที่ R1 เพิ่งตัด
- รวม `clarify` และ `pr` ใน S4 เพราะใช้ข้อความ "เลือก plan" ชุดเดียวกัน ไม่แก้จะเหลือสองวิธี
- แก้ข้อเท็จจริงที่ล้าสมัยสองจุดใน `nextjs-prisma` (npm `latest`, `prisma generate` หลัง `migrate dev`) ใน S5 เพราะเจอตอนเทียบเอกสาร
- plan ฉบับนี้ใช้รูปแบบเดิม เพราะต้องผ่าน `plan-check.sh` ของ `v0.37.0`
- `CHANGELOG.md` แก้ตอน `/int:release` ตามกติกาของ repo ข้อความเรื่อง `shadcn` ที่ต้องใส่เขียนไว้ในไฟล์ `-details.md` และต้องใส่ใน body ของ commit S5 กับ PR ด้วย เพื่อให้ขั้น release เห็น

## Gate 1 questions

Analyze: สะอาด 2027-01-01 (เรียก agent Plan 1 ครั้ง)

### สิ่งที่แก้หลัง analyze

| เจออะไร | แก้เป็นอะไร | อยู่ตรงไหน |
| --- | --- | --- |
| CRITICAL: รูปแบบใหม่ทำให้ข้อก่อนออกแบบที่ ❌ ผ่านได้โดยไม่มีเหตุผลใน Complexity Tracking | คงตารางหัว "ก่อนออกแบบ" เฉพาะแถว ❌ และสคริปต์ยังบังคับเหมือนเดิม | "รูปแบบใหม่ของ plan" (`-details.md`) |
| CRITICAL: สำเนา brief analyze และ verifier ใน `STD` ไม่ถูกแก้ตาม | เพิ่ม `STD:509` และ `STD:510` | S2, S4 |
| HIGH: exit 2 ใช้ทั้งปฏิเสธและทำด้วยมือ agent อาจติ๊กเองหลังถูกปฏิเสธ | แยก exit 1 (ห้ามทำด้วยมือ) กับ exit 3 (ใช้สคริปต์ไม่ได้) | "สคริปต์ `plan-step.sh`", ไฟล์ `-details.md` |
| HIGH: `S1` ตรงกับ `S10`, commit ที่แก้แค่ plan ก็ผ่าน และบรรทัดผลไม่มี commit | จับรหัสทั้งคำ, commit ต้องแก้โค้ด, กำหนดรูปแบบเต็มบรรทัดและการแทนบรรทัดเดิม | ไฟล์ `-details.md`, S4 |
| HIGH: คำสั่งที่สคริปต์รันไม่ผ่านรายการ deny | รันเฉพาะคำสั่งที่ตรงกับ `AGENTS.md` ของ `<base>` | Constitution check, ไฟล์ `-details.md`, S4 (ฉ) |
| HIGH: บางทางเลือกของ `shadcn` ทำให้ R5 เดิมไม่ครบโดยคำถามไม่ได้บอก | บอกในคำถาม และแก้ R5 ตามคำตอบแล้ว | Intent, R5 |
| HIGH: วิธีทดสอบ S3 ไม่พิสูจน์จำนวนรอบ | ใช้ story ที่ Check ล้มซ้ำ และนับจำนวนครั้ง | S3, R3 |
| HIGH: S2 ไม่ได้ลองว่า `/int:plan` เขียนสั้นจริง และไม่บอกรูปแบบบรรทัด | เพิ่มการลอง `/int:plan` และกำหนดส่วนที่สคริปต์อ่าน | S2, "รูปแบบใหม่ของ plan" |
| HIGH: `ผลตรวจ:` ของ `T-M<n>` ยังเขียนมือแต่ไม่ได้บอก | เขียนเป็นข้อยกเว้นใน Requirements | R4 |

MEDIUM 1 ข้อแก้แล้ว: เพิ่ม `int-plan.md` ใน S4, รอบเต็มซ้ำเป็นของ verifier เท่านั้น และลอง `/int:build` ใน `agy` `WARN` จากสคริปต์: S4 ขนาด L คงไว้เป็น commit เดียวเพราะคำสั่งงานให้หนึ่งจุดเป็นหนึ่ง commit

ไม่มีคำถามค้าง

### คำตอบ Gate 1

เจ้าของ (2027-01-01 ผ่านผู้ประสานงาน): อนุมัติ plan ครบทั้ง 5 จุด

- ข้อ 1 `shadcn` = B: เอาออกจาก plugin แล้วให้แต่ละ repo ติดตั้งจากต้นทางเอง
- ข้อ 2 จำนวนรอบ = A: 3 รอบ
- รัน `plan-check.sh` ซ้ำแล้ว ไม่เรียก agent ตรวจอีกรอบตามคำสั่งงาน
