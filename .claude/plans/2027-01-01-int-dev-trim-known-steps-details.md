# รายละเอียดประกอบ plan trim-known-steps

## ไฟล์ที่ซ้ำกับงานอื่น

| ไฟล์ | agy-support | slim-int-md | งานนี้แตะตรงไหน |
| --- | --- | --- | --- |
| `K/verify/SKILL.md` | - | `:21` | S1 `:40-41`, S4 `:12-23`, `:43` |
| `K/plan/SKILL.md` | - | `:16,20,31` | S2 `:31-33,40` และบรรทัดหัวข้อไม่เกี่ยว, S4 `:10-16` |
| `K/build/SKILL.md` | - | `:16,53` | S3 `:42,76`, S4 `:10-18,35,43,45` |
| `K/analyze/SKILL.md` | - | `:18,31,33` | S2 เงื่อนไขเรียก agent ซ้ำ, S4 `:12-20` |
| `K/flow/SKILL.md` | - | `:30,36` | S4 ทั้งไฟล์ |
| `K/clarify/SKILL.md`, `K/pr/SKILL.md` | - | `:16,20` และ `:23` | S4 หัวข้อ "เลือก plan" และเงื่อนไข |
| `T/base/.claude/rules/int.md`, `int-plan.md` (ใหม่ของ slim-int-md) | - | ทั้งไฟล์ | S2 บรรทัดโครง plan, Constitution check, Complexity Tracking, data model |
| `T/base/.claude/rules/agents.md` | - | `:30` | S2 `:30` (brief analyze) |
| `TEMPLATE.md`, `source/12-plan-template.md` | - | `:20` | S2 `:9,18-52`, S4 คอมเมนต์เรื่องการติ๊ก |
| `STD`, `README.md` | แก้หลายจุด | แก้หลายจุด | S2, S4, S5 เฉพาะบรรทัดเรื่องเดียวกัน |
| `CLAUDE.md` | Layout, กฎ hooks | Verify | S4 Layout หนึ่งบรรทัด, `T-M1` Verify หนึ่งบรรทัด |
| `K/nextjs-prisma/SKILL.md` | - | `:199` | S5 |

## รูปแบบใหม่ของ plan (R2, S2)

ใน `## Constitution check` มีบรรทัดนี้หนึ่งบรรทัด ตามด้วยตารางเฉพาะข้อที่ต้องพูดถึง (ไม่มีข้อไหนเลยก็ไม่ต้องมีตาราง):

```
ตรวจแล้ว: กฎทุกหัวข้อที่นับเป็น constitution และข้อก่อนออกแบบ 3 ข้อ ไม่ขัดนอกจากในตาราง · ไม่เกี่ยว: ผลกระทบต่อ data model, ระดับข้อมูล, Risks
```

- สคริปต์อ่านสองส่วน: บรรทัดต้องขึ้นต้น `ตรวจแล้ว:` และหลัง ` · ไม่เกี่ยว: ` เป็นชื่อหัวข้อตรงตัวคั่นด้วย `, ` ข้อความระหว่างนั้นไม่ตรวจ ไม่มีหัวข้อที่ข้ามให้ตัดส่วน ` · ไม่เกี่ยว: …` ออก
- ตาราง "กฎ" มีแถวได้สามแบบ: ❌ ที่ขัดพร้อมเหตุผล, ❌ ที่ขอยกเว้นพร้อมเหตุผล และ ✅ ที่กฎนั้นเปลี่ยนวิธีออกแบบจริง ไม่ใส่ ✅ ที่แค่บอกว่าทำตามกฎ
- ข้อก่อนออกแบบที่ไม่ผ่านอยู่ในตารางหัว "ก่อนออกแบบ" เหมือนเดิม แต่ใส่เฉพาะแถว ❌ และต้องมีแถวใน Complexity Tracking ตามเดิม
- หัวข้อที่ข้ามได้เมื่ออยู่ใน `ไม่เกี่ยว:` มี 5 หัวข้อ: Complexity Tracking, ผลกระทบต่อ data model, ระดับข้อมูล, Risks, ตัดสินใจเอง ที่เหลือต้องมีเสมอ (`## Clarify` ใช้หาขั้นของงาน และ `## Gate 1 questions` ใช้เขียนผล analyze)
- ไม่ระบุรายชื่อกฎในบรรทัดนี้ เพราะรายชื่ออยู่ที่เดียวใน `int.md` หัวข้อ Plan

`plan-check.sh` ตรวจ:

| กรณี | ผล |
| --- | --- |
| ไม่มี `ตรวจแล้ว:` และไม่มีตาราง "ก่อนออกแบบ" แบบเดิมที่ตอบครบ 3 แถว | `FAIL` ลืมตรวจ |
| ก่อนออกแบบมี ❌ แต่ Complexity Tracking ไม่มีแถว หรืออยู่ใน `ไม่เกี่ยว:` | `FAIL` เหมือนเดิม |
| หัวข้อที่ข้ามได้หายไป และไม่อยู่ใน `ไม่เกี่ยว:` | `FAIL` ชื่อหัวข้อ |
| อยู่ใน `ไม่เกี่ยว:` แต่หัวข้อนั้นมีเนื้อหา หรือเป็นชื่อที่ข้ามไม่ได้ | `FAIL` ขัดกันเอง |
| ผลกระทบต่อ data model มีเนื้อหา แต่ระดับข้อมูลอยู่ใน `ไม่เกี่ยว:` | `WARN` ให้ยืนยันว่าไม่มีคอลัมน์ใหม่ |
| plan แบบเดิมที่มีครบทุกหัวข้อ | ผ่านเหมือนเดิม |

สคริปต์รู้แค่ว่ามีบรรทัดครบ ไม่รู้ว่าตรวจจริงไหม ส่วนนี้ agent ของ analyze ตรวจ: brief เพิ่มให้เทียบกฎทุกหัวข้อกับ plan เองโดยไม่เชื่อบรรทัด `ตรวจแล้ว:` และยืนยันทุกชื่อใน `ไม่เกี่ยว:`

## สคริปต์ plan-step.sh (R4, S4)

`CLAUDE.md` ห้ามเพิ่ม hook และ command ใน plugin (branch `pcbimon/agy-support` ยกเว้นให้เฉพาะ `.agents/hooks.json` ที่ `/int:init` สร้างใน repo ปลายทาง) จึงใช้สคริปต์ที่ skill เรียก แบบเดียวกับ `plan-check.sh`

| คำสั่ง | ทำอะไร | เขียนที่ไหน |
| --- | --- | --- |
| `where [plan]` | เลือก plan แล้วพิมพ์ขนาด, สถานะ, milestone, ขั้น, หลักฐาน และ command ถัดไปหรือสิ่งที่รอเจ้าของ หลาย plan พิมพ์ทุกไฟล์ | ไม่เขียน |
| `check` | รัน Check และ Build จาก `AGENTS.md` บนโค้ดตอนนี้ | บันทึกผลและ log ใน `<git common dir>/int/` |
| `full` | ต้องไม่มีไฟล์ค้างนอก `.claude/plans/` รัน Check, Test, Build และ Gate 2 ครบทุกตัว | ที่เดียวกัน ระบุว่าเป็นรอบเต็ม |
| `tick <plan> <S1 หรือ C1>` | เขียน `ผลตรวจ:` แล้วติ๊ก story | plan |
| `record <plan> G2-M<n>` | เขียน `ผลตรวจ:` พร้อม commit ใต้ `G2-M<n>` โดยไม่ติ๊ก | plan |

- **ผลต้องมาจากการรันจริง**: บันทึกผูกกับ hash ของโค้ดทั้งหมดนอก `.claude/plans/` (git tree ที่คิดจาก index ชั่วคราว รวมไฟล์ใหม่ที่ยังไม่ add) `tick` และ `record` ทำเมื่อ hash ของ `HEAD` ตรงกับบันทึกและทุกคำสั่งได้ exit 0 เท่านั้น จึงรันก่อน commit ครั้งเดียวแล้วใช้หลัง commit ได้ แก้โค้ด ลืม add ไฟล์ หรือ hook แก้ไฟล์ หลังรันแล้ว hash ไม่ตรงจะถูกปฏิเสธ คำสั่งที่แก้ไฟล์ระหว่างรันก็ปฏิเสธ
- `record` ใช้ได้เฉพาะผลจาก `full` ผลจาก `check` ใช้แทนไม่ได้
- exit code: 0 สำเร็จ · 1 คำสั่งล้มหรือถูกปฏิเสธ skill เขียนชัดว่า**ห้ามติ๊กหรือเขียน `ผลตรวจ:` ด้วยมือแทน** ให้แก้เหตุแล้วรันใหม่ · 2 เรียกผิดรูปแบบ · 3 ใช้สคริปต์กับ repo นี้ไม่ได้ (ไม่มี `awk`, ไม่มี `AGENTS.md`, อ่านบรรทัด Check หรือ Build ไม่ออก หรือคำสั่งต่างจาก main ที่ merge แล้ว) กรณีนี้เท่านั้นที่ทำด้วยมือแบบเดิม
- **ปฏิเสธ** (exit 1): `record` ที่ไม่ใช่ milestone ปัจจุบัน หรือยังมี story หรือ `T-M<n>` ค้าง, `where` เมื่อ slug ตรงหลาย plan, ไม่มีบันทึกหรือ hash ไม่ตรง, id ที่ไม่ใช่ `S<n>`/`C<n>` ใน `tick` (รวม `T-M<n>`, `G2-M<n>`), story ที่เป็น `- [!]`, id ซ้ำหรือไม่เจอ, plan ที่ไม่ใช่ `approved`, ไม่มี commit ใน `<base>..HEAD` ที่ subject มีรหัส story ทั้งคำ (`S1` ไม่ตรงกับ `S10`) และแก้ไฟล์นอก `.claude/plans/`
- verifier ต้องรันด้วย `full` (brief ใน `agents.md` และ `STD` บอก) รันคำสั่งเองแล้ว `record` จะไม่มีบันทึกและถูกปฏิเสธ
- บรรทัดที่ `tick` เขียน: `ผลตรวจ: <คำสั่ง> → exit 0, <ยอดรวม> · <คำสั่ง> → …` บรรทัดที่ `record` เขียนเหมือนกันแล้วต่อท้าย ` (<short commit>)` ที่ `/int:pr` ใช้เทียบ มีบรรทัด `ผลตรวจ:` เดิมใต้ข้อนั้น (รวม `รอ test` ของ plan เก่า) ให้แทนที่
- ยอดรวม: หาบรรทัดใน log ที่มีตัวเลขกับ passed, failed, errors หรือ problems ไม่เจอใช้บรรทัดสุดท้ายที่ไม่ว่าง
- หน้าจอพิมพ์แค่คำสั่ง, exit code, ยอดรวม และ path ของ log ตัวที่ล้มพิมพ์ 40 บรรทัดท้าย
- รับคำสั่งจาก `AGENTS.md` เท่านั้น ไม่รับคำสั่งทาง argument เพราะจะข้ามรายการ deny ได้ ตัดวงเล็บหมายเหตุท้ายบรรทัดตาม template พิมพ์คำสั่งก่อนรัน `Gate 2: ไม่มี` ข้าม
- คำสั่งที่สคริปต์รันข้างในไม่ผ่านรายการ deny ของ Claude Code และ `int-guard` ของ Antigravity จึงเทียบบรรทัด Check, Test, Build, Gate 2 กับ `AGENTS.md` ของ main ที่เจ้าของ merge แล้ว (`refs/remotes/origin/main` หรือ `refs/heads/main` เมื่อไม่มี origin) ก่อน ไม่ขึ้นกับ `<base>` ที่ตั้งเองหรือ branch ซ้อน อ่านด้วย ref เต็ม ไม่รับ symref และ `git replace` หา ref ไม่เจอ ต่างกัน หรือไม่มีบรรทัดนั้นบน main (เช่น branch ที่เพิ่งรัน `/int:init`) ให้ exit 3 โดยไม่รัน
- รันด้วย `bash -e -o pipefail` คำสั่งล้มกลางบรรทัดหรือกลาง pipe นับว่าล้ม บรรทัดที่ `-e` มองไม่เห็นการล้ม (`a && b; c`, `! a; b` หรือมี `&` รันเบื้องหลัง) ให้ exit 3 ตัดสินได้เฉพาะบรรทัดคำสั่ง ไม่รวม script ที่บรรทัดนั้นเรียก
- `where` ทำตามรายการ "รู้ขั้นจากไฟล์" ซึ่งยังเป็นต้นฉบับอยู่ใน `int-plan.md` (ของ `slim-int-md`) หัวไฟล์สคริปต์บอกว่าแก้ที่หนึ่งต้องแก้อีกที่ มี `gh` จึงดู PR ไม่มีให้พิมพ์ "ตรวจ PR ไม่ได้"
- ใส่ `allowed-tools` ให้เฉพาะ `where` คำสั่งที่รันหรือเขียนไฟล์ยังถามตามสิทธิ์ปกติ
- `T-M<n>` ยังทำด้วยมือเหมือนเดิม เพราะคำสั่งรัน test เฉพาะไฟล์ต่างกันทุก stack และต้องมีชื่อเจ้าของที่ตรวจ

### กรณีทดสอบของ S4

- (ก) `where` ครบทุกข้อของ "รู้ขั้นจากไฟล์" รวมหลาย plan, งาน S, branch `release/` และไม่มี `gh`
- (ข) `tick` หลัง `check` ผ่านแล้ว commit
- (ค) กรณีที่ต้องปฏิเสธ: ไม่มีบันทึก, มีแต่ commit ของ `S10` ตอนติ๊ก `S1`, มีแต่ commit ที่แก้ plan, Check ล้ม, แก้โค้ดหลังรัน, ลืม add ไฟล์ใหม่, คำสั่งที่แก้ไฟล์ระหว่างรัน, `- [!]`, ไม่มี commit ของ story, plan `draft`, `T-M1`, `G2-M1`
- (ง) `record` หลัง `full`, หลัง `check` อย่างเดียว และเมื่อมีไฟล์ค้าง
- (จ) `AGENTS.md` จาก template ทุก stack และแบบไม่มีบรรทัด Check
- (ฉ) คำสั่งใน `AGENTS.md` ของ branch ต่างจาก main รวม `<base>` ที่ตั้งเอง, branch ซ้อน และ branch ในเครื่องชื่อ `origin/main`

## ตารางคง ย่อ ตัด (R5, S5)

เทียบกับเอกสารทางการเมื่อ 2027-01-01: Prisma v7 ([upgrade](https://www.prisma.io/docs/guides/upgrade-prisma-orm/v7), [migrate dev](https://www.prisma.io/docs/cli/v7/migrate/dev), [migrate reset](https://www.prisma.io/docs/cli/v7/migrate/reset), [config](https://www.prisma.io/docs/orm/v7/reference/prisma-config-reference), [transactions](https://www.prisma.io/docs/orm/v7/prisma-client/queries/transactions), [seeding](https://www.prisma.io/docs/orm/v7/prisma-migrate/workflows/seeding)) และ Better Auth 1.7 ([upgrade guide](https://better-auth.com/docs/guides/1-7-upgrade-guide), [generic OAuth](https://better-auth.com/docs/plugins/generic-oauth), [session](https://better-auth.com/docs/concepts/session-management), [Prisma adapter](https://better-auth.com/docs/adapters/prisma), [Next.js](https://better-auth.com/docs/integrations/next), [options](https://better-auth.com/docs/reference/options), [test utils](https://better-auth.com/docs/plugins/test-utils)) ขนาดเดิมวัดแล้ว ขนาดใหม่เป็นค่าประมาณ

### nextjs-prisma (22,865 → ราว 15,600 bytes)

| หัวข้อ | เดิม | ทำ | ใหม่ | เพราะอะไร |
| --- | --- | --- | --- | --- |
| หัวไฟล์ | 1,637 | คง | 1,640 | ลำดับว่ากฎไหนชนะ |
| 0 ก่อนเริ่ม | 769 | คง แก้ข้อเท็จจริง | 750 | ตอนนี้ npm `latest` ของ `prisma` คือ 8.0.2 ตัวจริง ไม่ใช่ rc แล้ว ยังต้องติดตั้งด้วย `@7` |
| 1 ติดตั้ง | 591 | คง | 600 | adapter แยก package เป็นของรุ่น 7 ใส่ `@7` ให้ adapter ตามเอกสาร |
| 2 `prisma.config.ts` | 909 | คง | 910 | ต่างจากรุ่น 6: ไม่โหลด `.env` เอง, url อยู่ใน config, `env()` throw แม้ตอน generate |
| 3 schema หลายไฟล์ | 1,579 | ย่อ | 650 | คง generator `prisma-client` + `output` และ datasource ที่ไม่มี url (ต่างจากรุ่น 6) คง `uuid(7)` และ `@@map` ของ enum ตัดผังโฟลเดอร์ ตัวอย่าง model และกฎตั้งชื่อที่ซ้ำกับ `data.md`, `data-model.md` |
| 4 client | 986 | คง | 950 | บังคับใช้ adapter เป็นของรุ่น 7 มี `sslmode=verify-full` |
| 5 migration | 1,084 | คง เพิ่มหนึ่งบรรทัด | 1,200 | ความปลอดภัย: คนเป็นคน apply, หยุดเมื่อขอ consent เพิ่ม "รุ่น 7 `migrate dev` ไม่รัน `prisma generate` ให้แล้ว ต้องรันเอง" ซึ่ง skill เดิมตกไป |
| 6 seed | 940 | ย่อ | 450 | ตัดตัวอย่าง upsert ที่ model เขียนได้ คง: รันซ้ำได้, รุ่น 7 ไม่รัน seed เอง, ห้ามมีข้อมูลจริงหรือ secret |
| 7 query และ db-function | 1,407 | ย่อ | 700 | ตัดตัวอย่างแปลง P2002/P2025 ที่กฎอยู่ใน `data.md` แล้ว คง `select` เฉพาะคอลัมน์, กรองสิทธิ์ใน `where`, `server-only` (ความปลอดภัย) |
| 8 transaction | 1,066 | ย่อ | 550 | ตัดวิธีใช้ `$transaction` และ isolation ทั่วไป คงห้าม I/O ข้างใน, เวลา 5000/2000 ms, รับ `tx`, audit ใน transaction เดียวกัน |
| 9 `pnpm test:db` | 9,288 | ย้ายโค้ด | 7,100 | เนื้อหาเป็นของ INT ทั้งหมด ย้าย `test-db.mjs` และ `vitest.db.config.ts` (2,304 bytes) ไป `templates/` แบบ `nextjs-rbac` เนื้อเดิมทุกตัวอักษร ใช้ `cp` แทนให้ model พิมพ์ซ้ำ |
| Checklist โปรเจกต์เดิม | 2,609 | ย้ายไฟล์ | 130 | ใช้ตอนตรวจโปรเจกต์เดิมเท่านั้น ย้ายไป `checklist.md` เนื้อเดิม |

### nextjs-better-auth (26,343 → ราว 21,700 bytes)

| หัวข้อ | เดิม | ทำ | ใหม่ | เพราะอะไร |
| --- | --- | --- | --- | --- |
| หัวไฟล์, 0 ก่อนเริ่ม | 2,710 | คง | 2,710 | เอกสารยืนยันว่า adapter ยังไม่รองรับ Prisma 8 และต้องเรียก `/security-review` |
| 1 ติดตั้ง | 728 | คง | 730 | ชื่อ env และข้อมูลลับ |
| 2 config | 7,347 | ย่อเล็กน้อย | 6,600 | คงโค้ดและข้อความปลอดภัยทุกข้อ (secret, cookie, `cookieCache`, hook กัน user ที่ปิด, dev login, ห้าม plugin `admin`) ตัดเฉพาะคำอธิบายที่บอกซ้ำกับคอมเมนต์ในโค้ด |
| 3 schema | 2,136 | ย่อ | 1,600 | คง CLI `auth` (ชื่อใหม่ของรุ่น 1.7) และขั้นคัด model ตัดตัวอย่าง `User` ที่มีใน template ของ `nextjs-rbac` แล้ว |
| 4 route และ session | 2,196 | ย่อเล็กน้อย | 2,000 | คง DAL กับ `disableCookieCache`, `proxy.ts` ของ Next.js 16 ตัดโค้ด route handler สองบรรทัดที่เหมือนเอกสาร เหลือ path |
| 5 client | 644 | คง | 640 | ต่างจาก 1.6: ใช้ `signIn.social` และไม่มี `genericOAuthClient` |
| 6 session และ cookie, 7 ปิด user | 2,284 | คง | 2,280 | ความปลอดภัยทั้งหมด |
| 8 mock OIDC | 1,566 | คง | 1,570 | ของ INT และจุดที่พลาดบ่อย callback เป็น `/api/auth/callback/:id` (1.6 ใช้ `/oauth2/callback/:id`) |
| 9 test | 4,281 | ย่อเล็กน้อย | 3,450 | คงทุกกรณีที่ต้องทดสอบ ตัดโค้ดตัวอย่างหนึ่งชุดที่ bullet บอกครบแล้ว |
| Checklist โปรเจกต์เดิม | 2,451 | ย้ายไฟล์ | 130 | ย้ายไป `checklist.md` เนื้อเดิม เพราะมีข้อความปลอดภัย |

### เอา shadcn ออก

เจ้าของเลือกให้ใช้ของต้นทาง เนื้อใน plugin ตรงกับต้นทางล่าสุดทุกไฟล์ (เทียบเมื่อ 2027-01-01 ต่างแค่ `ATTRIBUTION.md` ที่ INT เพิ่ม) จึงไม่มีเนื้อของ INT หาย

| ที่ | ทำอะไร |
| --- | --- |
| `K/shadcn/` | ลบทั้งโฟลเดอร์ 23 ไฟล์ รวม `ATTRIBUTION.md` (ข้อความ MIT ต้องอยู่เฉพาะเมื่อแจกสำเนา) |
| `README.md:223-229` | เปลี่ยนหัวข้อเป็น `web-design-guidelines` อย่างเดียว แก้ "อีกสองตัว" เป็นหนึ่งตัว ลบบรรทัด `int:shadcn` แล้วเพิ่มหัวข้อ "shadcn (ติดตั้งเองในแต่ละ repo)" มีคำสั่งด้านล่าง และย้ายข้อความเรื่องความเสี่ยงของ `npx shadcn@latest` มาไว้ที่นี่ เพราะ skill ของต้นทางยังทำแบบเดิม |
| `README.md:330` | ตัด `shadcn` ออกจากขั้นอัปเดต เหลือ `web-design-guidelines` |
| `CLAUDE.md:12` | ตัด `plugins/int/skills/shadcn/` กับ `shadcn-ui/ui` ออก เหลือ `web-design-guidelines` |
| `CHANGELOG.md` | ไม่แก้รายการเก่า (`:155-158`) เพิ่มข้อความใหม่ตอน release (ด้านล่าง) |

ตรวจแล้วไม่มีที่อ้าง skill นี้: `/int:init`, `/int:doctor`, `plugin.json`, `marketplace.json`, `T/`, `source/10-claude-project-standard.md`, agents และ `OPEN-QUESTIONS.md` (ข้อ 25 พูดถึงโฟลเดอร์ component ไม่ใช่ skill) `DESIGN.md` และกฎ `stack/components.md` พูดถึง shadcn/ui กับ CLI ไม่ใช่ skill จึงไม่แก้ หลัง rebase ให้รัน `git grep -nE 'int:shadcn|skills/shadcn'` ซ้ำ

คำสั่งติดตั้ง ใช้คำสั่งทางการ `npx skills add shadcn/ui` ([shadcn docs](https://ui.shadcn.com/docs/skills)) เพิ่มตัวเลือกจาก [เอกสารของ skills CLI](https://github.com/vercel-labs/skills/blob/main/docs/commands.md) เพราะต้นทางมี 2 skill (`shadcn` และ `migrate-radix-to-base`):

```bash
npx skills add shadcn/ui --skill shadcn -a claude-code antigravity   # ใช้แค่ Claude Code ให้ตัด antigravity
npx skills update shadcn                                             # อัปเดตภายหลัง
```

ลองติดตั้งจริงใน repo เปล่าแล้วเมื่อ 2027-01-01 (`skills` 1.13.1): ได้ไฟล์จริงใน `.agents/skills/shadcn/`, symlink `.claude/skills/shadcn` และ `skills-lock.json` ที่จด commit ของต้นทาง ให้ commit ทั้งสามอย่าง สิ่งที่ README ต้องบอกเพิ่ม:

- รันที่ราก repo ที่มี `components.json` เท่านั้น ชื่อ skill เปลี่ยนจาก `int:shadcn` เป็น `shadcn`
- `.agents/skills/` เป็นของ skills CLI ไม่ใช่ไฟล์ที่ `/int:init tool=both` สร้าง
- CLI ส่งข้อมูลการใช้งานแบบไม่ระบุตัวตน ปิดด้วย `DISABLE_TELEMETRY=1`
- อ่านไฟล์ที่ได้ก่อน commit เพราะ skill ทำงานด้วยสิทธิ์ของ agent

ยังไม่ได้ลอง ให้ลองใน S5: การโหลด skill จริงใน Claude Code กับ `agy`, lint ตอน commit กับไฟล์ `.tsx` ใน `.agents/skills/shadcn/assets/` (ถ้าล้มให้ README บอกให้ ESLint ข้าม `.agents/`) และ symlink บน Windows (CLI มี `--copy`)

ข้อความที่ต้องใส่ใน `CHANGELOG.md` ตอน release:

```
- **เอา skill `int:shadcn` ออกจาก plugin**: ใช้ของต้นทางแทน เพื่อให้ได้รุ่นล่าสุดและ plugin เล็กลงราว 175 KB
- repo ที่ init ไว้แล้ว และมี `components.json`: หลังอัปเดต plugin จะไม่มี skill นี้จนกว่าจะติดตั้งเอง รัน `npx skills add shadcn/ui --skill shadcn -a claude-code` (ใช้ Antigravity ด้วยให้ต่อท้าย `antigravity`) แล้ว commit `.agents/skills/shadcn/`, `.claude/skills/shadcn` และ `skills-lock.json` component ในโปรเจกต์ไม่ต้องแก้
```
