# int-dev: data design rules (3NF, views, JSON, interoperable tables)

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2026-12-06 · ผู้ขอยืนยัน: หม่อน · Task: Orca task_a0102ee08ea8

Size M: one area of the standard (one new rule, one agent, a few lines in int.md, doctor and source/10). No app code and no data. Review once at the end. Session effort: medium.

## Intent

หม่อนต้องการกฎออกแบบตารางที่ใช้กับทุกระบบของ INT:

1. ตารางอยู่ในระดับ 3NF และวิเคราะห์ความสัมพันธ์ของข้อมูลทุกครั้ง (entity, cardinality, FK, unique/constraint) บันทึกใน plan หรือ ADR ก่อนเขียน migration
2. ค่าที่คำนวณหรือสรุปได้ใช้ query หรือ view แทนการเก็บซ้ำ ถ้าทำเป็น view ได้ ให้ใช้ view
3. คอลัมน์ JSON ใช้ได้เฉพาะเก็บการตั้งค่าของ library หรือระบบ ห้ามใช้เก็บข้อมูลธุรกิจที่ต้องค้น, join หรือประมวลผล
4. ระบบอื่นนำตารางไปประมวลผลต่อได้ง่าย: ชื่อสม่ำเสมอ, key คงที่, ชนิดข้อมูลมาตรฐาน, มี timestamp, หนึ่งคอลัมน์เก็บหนึ่งค่า, view และ export อ่านได้โดยไม่ต้องรู้ logic ของแอป

## สิ่งที่มีอยู่แล้ว (ตรวจจากไฟล์จริง)

`source/21-rules-nextjs/data-model.md` (74 บรรทัด) มีเนื้อหาเกือบครบแล้ว ได้แก่ 3NF/1NF/2NF, ห้าม EAV, denormalize ต้องมี ADR ที่มีตัวเลข, เก็บหรือไม่เก็บค่าที่คำนวณได้ (point-in-time fact พร้อมส่วนประกอบและสูตร), ข้อยกเว้น `system_setting` JSONB + Zod, การตั้งชื่อ, ชนิดข้อมูล, `created_at`/`updated_at`, ข้อตกลงการอ่านผ่าน `reporting.v1_*` และหัวข้อ "Data model" + mermaid ใน plan ช่องว่างที่เหลือคือ:

| # | ช่องว่าง | ที่ |
| --- | --- | --- |
| G1 | มีเฉพาะ stack nextjs ส่วน supabase addon และ wp-plugin (ตาราง custom ผ่าน `dbDelta`) ไม่มีกฎนี้ | `source/21` เท่านั้น |
| G2 | ไม่ได้บังคับให้วิเคราะห์ cardinality (1:1, 1:N, M:N → ตารางเชื่อม), `ON DELETE` และไม่ได้บอกว่าต้องทำก่อนเขียน migration | `data-model.md` หัวข้อ "ตอนวางแผน" |
| G3 | ค่าที่คำนวณได้ให้ใช้ "query, view หรือ snapshot" แต่ไม่ได้บอกว่าควรใช้ view ก่อน | `data-model.md:24` |
| G4 | JSON ยกเว้นให้แค่ตาราง setting ไม่ครอบคอลัมน์ config ของ library (เช่น option ของ editor หรือ chart) | `data-model.md:44-47` |
| G5 | "key คงที่" ยังไม่ได้เขียนไว้ตรงๆ (id ห้ามเปลี่ยนหรือใช้ซ้ำ) และไม่ได้พูดถึง export | `data-model.md:49-60` |
| G6 | `db-reviewer` ตรวจ migration, index, สิทธิ์, transaction แต่ไม่มีข้อตรวจเรื่อง 3NF, JSON หรือค่าที่เก็บซ้ำ | `templates/base/.claude/agents/db-reviewer.md:16-20` |
| G7 | บอกว่าสร้าง view ใน migration SQL แต่ไม่ได้บอกว่าแอปอ่าน view ผ่าน Prisma อย่างไร (`views` ยังเป็น Preview ใน Prisma 7, migrate ไม่สร้าง view และ view เขียนไม่ได้) | `data-model.md:68` |

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `source/20-rules-base/data-design.md` (ใหม่) → `templates/base/.claude/rules/data-design.md` | กฎกลางที่ไม่ผูกกับ stack (Q1) หัวข้อ: วิเคราะห์ก่อน migration (G2), 3NF, ค่าที่คำนวณได้ (ใช้ view ก่อน, G3), JSON (Q2), ข้อยกเว้น denormalize (Q3), ตารางที่ระบบอื่นอ่านได้ (G5), ข้อตกลงการอ่านผ่าน `reporting` เนื้อหาย้ายมาจาก `data-model.md` ไม่เขียนซ้ำ ไม่เกิน 90 บรรทัด |
| R2 | `source/21-rules-nextjs/data-model.md` | เหลือเฉพาะวิธีทำใน Prisma (`@map`/`@@map`, `Decimal(14,2)`, enum กับ lookup table, `///` comment, view ผ่าน migration SQL และการอ่าน view ตาม Q4) บรรทัดแรกชี้ไป `.claude/rules/data-design.md` |
| R3 | `templates/base/.claude/rules/int.md` หัวข้อ Plan + `source/10` | เพิ่มหนึ่งบรรทัด: งานที่เพิ่มหรือแก้ตารางต้องมีหัวข้อ "Data model" ตาม `.claude/rules/data-design.md` ใน plan (หรือ ADR เมื่อเป็นการตัดสินใจเชิงโครงสร้าง) ก่อนเขียน migration (int.md โหลดทุก session ส่วน data-design.md โหลดตาม `paths:` บรรทัดนี้จึงช่วยให้กฎถูกใช้ตอนเขียน plan ด้วย) |
| R4 | `templates/base/.claude/agents/db-reviewer.md` | อ่าน `.claude/rules/data-design.md` เพิ่ม และเพิ่มข้อตรวจ "ออกแบบตาราง": ตารางที่ผิด 3NF (เก็บชื่อซ้ำกับ FK, หลายค่าในคอลัมน์เดียว), JSON ที่ผิดที่, ค่าที่คำนวณได้แต่เก็บไว้โดยไม่มีเหตุผลตามข้อยกเว้น, FK/unique/CHECK ที่ขาด, migration ที่ไม่มีหัวข้อ Data model ใน plan |
| R5 | `data-model.md` (nextjs) | Prisma กับ view ตาม Q4=B: SQL ของ view อยู่ใน migration (`migrate dev --create-only` แล้วแก้ไฟล์) แอปอ่าน view ด้วย `$queryRaw` (tagged template) เฉพาะใน `composition/queries/` แล้ว parse ผลด้วย Zod ห้ามเปิด `previewFeatures = ["views"]` คงกฎ "ห้ามรัน `prisma migrate reset`, `migrate deploy` หรือ `db push` เอง" ใน `data.md` agent สร้างไฟล์ migration ด้วย `prisma migrate dev --create-only` แล้วแก้ SQL ถ้า Prisma ขอ reset ให้หยุดแล้วบอกคน |
| R6 | `data-design.md` | ข้อยกเว้น denormalize ตาม Q3 |
| R7 | `skills/doctor/SKILL.md` ข้อ 1 | ตาม Q5 |
| R8 | `CLAUDE.md`, `README.md` | เพิ่ม `diff source/20-rules-base/data-design.md plugins/int/templates/base/.claude/rules/data-design.md` ในรายการตรวจ |
| R9 | `plugin.json`, `CHANGELOG.md` | 0.7.0 + รายการใน changelog |
| R10 | `data-design.md`, `db-reviewer.md` | ไม่สร้างตารางเกินจำเป็น (หม่อนเพิ่มหลัง Gate 1 ผ่าน coordinator, ไม่เปลี่ยนคำตอบ Gate 1): ไม่แตก 1:1 โดยไม่มีเหตุผล, ไม่สร้าง snapshot/history/latest เป็นค่าเริ่มต้น, สถานะล่าสุดจาก query/view, ทุกตารางใหม่มีเหตุผลหนึ่งบรรทัด, db-reviewer ตรวจ |
| R11 | `data-design.md`, `supabase-auth.md` | แก้ Important จาก review: ระบุว่ากฎเขียนตาม PostgreSQL พร้อมทางเทียบของ MySQL/WordPress, reporting view บน Supabase อ่านเฉพาะ schema ข้อมูลของแอป |

ไม่เปลี่ยน: agent ห้ามรัน `migrate deploy` ทุกกรณี (OPEN-QUESTIONS #23 ยังเปิด), Supabase ยังรัน migration เองใน SQL Editor ตาม `supabase-auth.md:44`, view บน Supabase ยังใช้ `security_invoker = true`

## ตัดสินใจเอง (technical, decided)

- `paths:` ของ data-design.md: `prisma/**`, `supabase/migrations/**`, `**/migrations/**`, `**/*.sql`, `**/*schema*`, `docs/adr/**` ไม่ใส่ `.claude/plans/**` เพราะจะโหลดกับทุก plan ของทุก stack (รวม event-landing ที่ไม่มีฐานข้อมูล) ให้บรรทัดใน int.md (R3) ทำหน้าที่นั้นแทน
- init คัด `templates/base/.` ทั้งโฟลเดอร์อยู่แล้ว (`init/SKILL.md:80`) ไฟล์ใหม่ไปถึงทุก repo โดยไม่ต้องแก้ init
- WordPress: ค่า option ของ plugin ใน `wp_options` นับเป็นการตั้งค่า (JSON ได้) ตาราง custom ใช้กฎเดียวกันทั้งหมด ไม่ต้องเพิ่มไฟล์ใน stack wordpress
- ไม่เพิ่ม check script, hook หรือ command ข้อเสนอ `check:prisma-naming` ที่มีอยู่แล้วใน `data-model.md` ยังคงเป็นข้อเสนอเหมือนเดิม
- เวอร์ชัน 0.7.0 เพราะทุก repo ได้ไฟล์กฎใหม่

## Milestone M1

- [x] **S1 source/** (M): R1, R2, R3 (source/10), R5, R6 Done: `grep -c` ไม่เจอหัวข้อซ้ำระหว่าง `data-design.md` กับ `data-model.md`, data-design.md ไม่เกิน 70 บรรทัด
- [x] **S2 templates** (S): คัด source ไป `plugins/int/` (base rule + nextjs stack), R3 ใน int.md, R4 db-reviewer Done: diff ทั้ง 8 รายการว่าง
- [x] **S3 doctor + docs** (S): R7, R8 Done: ข้อ 1 ของ doctor มี `.claude/rules/data-design.md`
- [x] **S4 housekeeping** (S): R9 Done: validate ×2 ผ่าน
- [ ] **G2-M1** Gate 2: `/code-review` ใน context ใหม่บน `git diff main...HEAD` แก้ Important แล้ว push branch และเปิด PR เข้า main พร้อมผลตรวจจริงใน body หม่อน merge เอง

## Risks

| Risk | Handling |
| --- | --- |
| repo เก่าที่ init ไว้แล้วมี `data-model.md` ฉบับเต็ม หลังอัปเดตจะได้เนื้อหาซ้ำสองไฟล์จนกว่าจะรัน init ใหม่ | doctor ข้อ 6 แสดง diff ของ `data-model.md` อยู่แล้ว CHANGELOG บอกให้รัน `/int:init` ใหม่ |
| ผลของ `$queryRaw` ไม่มี type และ view อาจเปลี่ยนคอลัมน์โดยโค้ดไม่รู้ | parse ด้วย Zod ทุกครั้ง (Q4=B) ถ้าไม่ตรงจะ fail ทันทีแทนที่จะได้ข้อมูลผิด |
| `**/*schema*` กว้างไป (เช่น Zod schema) ทำให้กฎโหลดเกินจำเป็น | ไฟล์สั้น (≤70 บรรทัด) ถ้าเจอว่าโหลดบ่อยเกิน ค่อยแคบลงทีหลัง |
| JSON audit log ของ supabase (`rbac.md:16`) ขัดกับกฎ JSON ถ้าเลือก Q2=A | Q2=B ครอบกรณีนี้ |

## Gate 1 questions (สำหรับหม่อน ตอบทีละข้อ)

**Q1. กฎใหม่อยู่ที่ไหน**
- A: กฎกลาง `.claude/rules/data-design.md` ใน base (ทุก stack ได้) มี `paths:` เฉพาะไฟล์ schema, migration, SQL และ ADR ส่วน `data-model.md` ของ nextjs เหลือแค่วิธีทำใน Prisma แล้วชี้ไปกฎกลาง และเพิ่มหนึ่งบรรทัดใน int.md ให้ทำหัวข้อ Data model ใน plan
- B: ไว้ใน stack อย่างเดียว: ขยาย `data-model.md` ของ nextjs แล้วทำสำเนาลง supabase และ wp-plugin มีสามฉบับที่อาจไม่ตรงกัน
- C: กฎกลางแบบไม่มี `paths:` โหลดทุก session ทุก repo (รวม event-landing ที่ไม่มีฐานข้อมูล) context เพิ่มประมาณ 70 บรรทัดต่อ session
- **แนะนำ A** มีที่เดียว supabase กับ wp-plugin ได้กฎด้วย และโหลดเฉพาะตอนแตะไฟล์ข้อมูลหรือตอนเขียน plan

**Q2. JSON ใช้ได้แค่ไหน**
- A: เฉพาะการตั้งค่าของ library หรือระบบเท่านั้น (ตาราง setting หรือคอลัมน์ config) ทุก key มี Zod schema และค่า default ในโค้ด นอกนั้นห้ามทั้งหมด
- B: A + เก็บ payload ดิบไว้ตามจริงเพื่อตรวจย้อน (body ของ webhook, ค่าก่อน/หลังใน audit log) ได้ โดยห้ามค้น join หรือประมวลผลจากมัน ค่าไหนที่ต้องค้นให้แยกเป็นคอลัมน์ของตัวเอง
- C: ห้าม JSON ทุกกรณี การตั้งค่าก็ต้องเป็นตารางที่มีคอลัมน์ชัดเจน
- **แนะนำ B** audit log ที่ trigger เขียน (`rbac.md:16`) และ webhook ต้องเก็บของดิบไว้เป็นหลักฐาน ถ้าเลือก A ระบบที่มีอยู่จะผิดกฎทันที และข้อห้ามที่หม่อนต้องการ (ห้ามค้น join ประมวลผล) ยังอยู่ครบ

**Q3. ข้อยกเว้นที่ยอมให้เก็บค่าซ้ำ (denormalize)**
- A: แยกสองแบบ (1) snapshot ทางกฎหมายหรือการเงิน (ราคา, ภาษี, งบ ณ วันอนุมัติ): ไม่ต้องมี ADR แต่ต้องเขียนใน Data model ของ plan ว่าเป็นค่า ณ เวลาไหน เก็บส่วนประกอบและสูตรครบ เขียนครั้งเดียว แก้ด้วยเอกสารปรับปรุง (2) cache เพื่อความเร็ว: ต้องมี ADR ที่มีตัวเลขวัดจริง (query ช้ากี่ ms ที่กี่แถว เป้าหมายเท่าไร) มีจุดอัปเดตทางเดียว ใช้ materialized view ก่อน พร้อมรอบ refresh และ query ตรวจว่าค่ายังตรงกับต้นทาง
- B: ทั้งสองแบบต้องมี ADR
- C: ทั้งสองแบบเขียนใน plan พอ ไม่ต้องมี ADR
- **แนะนำ A** snapshot เป็นเรื่องปกติของเอกสารการเงิน ถ้าต้องมี ADR ทุกครั้งจะมี ADR เต็มไปหมด ส่วน cache เป็นการเลือกที่มีผลยาวและพลาดง่าย จึงควรมีหลักฐานเป็นตัวเลข

**Q4. แอป nextjs อ่าน view ผ่าน Prisma อย่างไร**
- A: เขียน SQL ของ view ใน migration (`migrate dev --create-only` แล้วแก้ไฟล์) แอปอ่านด้วย block `view` ใน schema โดยเปิด `previewFeatures = ["views"]` ได้ type และอ่านอย่างเดียว block ต้องตรงกับ SQL และต้องรัน test ของ query ที่อ่าน view ทุกครั้งที่อัปเกรด Prisma
- B: เขียน SQL ของ view ใน migration แอปอ่านด้วย `$queryRaw` เฉพาะใน `composition/queries/` แล้ว parse ผลด้วย Zod ไม่พึ่ง Preview แต่โค้ดมากกว่า
- C: view มีไว้ให้ระบบอื่นอ่าน (`reporting`) เท่านั้น แอปคำนวณเองใน Prisma query
- **แนะนำ A** โค้ดน้อยที่สุดและได้ type `views` อยู่ใน Preview มาตั้งแต่ Prisma 4.9 และยังเป็น Preview ใน Prisma 7 ความเสี่ยงอยู่ที่ตอนอัปเกรด ซึ่ง test จับได้ ถ้า repo ไหนไม่อยากใช้ Preview ให้ใช้ B

**Q5. doctor ตรวจอะไรเพิ่ม**
- A: เพิ่ม `.claude/rules/data-design.md` ในรายการไฟล์บังคับ (ข้อ 1) เท่านั้น ข้อ 6 ตรวจ `data-model.md` ของ nextjs อยู่แล้ว
- B: A + เตือน ⚠️ เมื่อ grep เจอ `Json`, `String[]` หรือ `jsonb` ใน schema นอกตาราง setting
- C: ไม่เพิ่มอะไร
- **แนะนำ A** doctor ตรวจว่า repo ตั้งค่าตามมาตรฐานหรือไม่ ไม่ได้ตรวจโค้ด ถ้าเลือก B จะเตือนผิดบ่อย (คอลัมน์ config, audit payload) งานตรวจการออกแบบเป็นของ `db-reviewer`

### คำตอบ Gate 1 (หม่อน ผ่าน coordinator, 6 Dec 2026)

- Q1: **A**. กฎกลาง `data-design.md` ใน base มี `paths:` และ `data-model.md` ของ nextjs เหลือแค่วิธีทำใน Prisma
- Q2: **B**. JSON ใช้กับการตั้งค่าของ library/ระบบ และ payload ดิบที่เก็บเป็นหลักฐาน ห้ามค้น join หรือประมวลผล
- Q3: **A**. snapshot ทางกฎหมาย/การเงินอยู่ใน Data model ของ plan ไม่ต้องมี ADR ส่วน cache เพื่อความเร็วต้องมี ADR ที่มีตัวเลขวัดจริง, จุดอัปเดตทางเดียว, materialized view ก่อน และ query ตรวจความตรงกัน
- Q4: **B** (ไม่ตรงกับที่แนะนำ). SQL ของ view อยู่ใน migration แอปอ่านด้วย `$queryRaw` ใน `composition/queries/` + Zod ไม่ใช้ Preview `views`
- Q5: **A**. doctor เพิ่ม `data-design.md` ในไฟล์บังคับข้อ 1 เท่านั้น
