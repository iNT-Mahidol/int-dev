# รายละเอียดประกอบ plan trim-known-steps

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
- **ปฏิเสธ** (exit 2): id ที่ไม่ใช่ `S<n>`/`C<n>` ใน `tick` (รวม `T-M<n>`, `G2-M<n>`), story ที่เป็น `- [!]`, id ซ้ำหรือไม่เจอ, ไม่มี commit ใน `<base>..HEAD` ที่ subject มีรหัส story, plan ที่ไม่ใช่ `approved`
- บรรทัดที่เขียน: `ผลตรวจ: <คำสั่ง> → exit 0, <บรรทัดยอดรวมจาก log>` คั่นด้วย ` · ` หาบรรทัดที่มีตัวเลขกับ passed, failed, errors หรือ problems ไม่เจอใช้บรรทัดสุดท้ายที่ไม่ว่าง
- หน้าจอพิมพ์แค่คำสั่ง, exit code, ยอดรวม และ path ของ log ตัวที่ล้มพิมพ์ 40 บรรทัดท้าย
- รับคำสั่งจาก `AGENTS.md` เท่านั้น ไม่รับคำสั่งทาง argument เพราะจะข้ามรายการ deny ได้ ตัดวงเล็บหมายเหตุท้ายบรรทัดตาม template พิมพ์คำสั่งก่อนรัน อ่านไม่ออกหรือไม่มีบรรทัดให้ exit 2 และทำด้วยมือแบบเดิม (เช่น repo นี้ที่ไม่มี `AGENTS.md`) `Gate 2: ไม่มี` ข้าม
- `where` ทำตามรายการ "รู้ขั้นจากไฟล์" ซึ่งยังเป็นต้นฉบับอยู่ใน `int-plan.md` (ของ `slim-int-md`) หัวไฟล์สคริปต์บอกว่าแก้ที่หนึ่งต้องแก้อีกที่ มี `gh` จึงดู PR ไม่มีให้พิมพ์ "ตรวจ PR ไม่ได้"
- ใส่ `allowed-tools` ให้เฉพาะ `where` คำสั่งที่รันหรือเขียนไฟล์ยังถามตามสิทธิ์ปกติ
- `T-M<n>` ยังทำด้วยมือเหมือนเดิม เพราะคำสั่งรัน test เฉพาะไฟล์ต่างกันทุก stack และต้องมีชื่อเจ้าของที่ตรวจ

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

### shadcn (`SKILL.md` 22,307 bytes ไฟล์ประกอบโหลดเมื่อเปิดอ่าน)

| หัวข้อ | bytes | ถ้าย่อเอง (ทางเลือก C) | เพราะอะไร |
| --- | --- | --- | --- |
| Project Context, Key Fields | 1,812 | คง | ต้องรู้ base, alias และ icon ก่อนเขียน |
| Principles, Critical Rules | 5,366 | ย่อ | คง `Field`, `data-icon`, `data-invalid`, Title ของ Dialog ที่พลาดบ่อย ตัดกฎ Tailwind ทั่วไป และ chat |
| Key Patterns, Component Selection | 3,263 | ตัด | ซ้ำกับ Critical Rules และ model เลือก component เองได้ |
| Docs, Workflow, Updating Components | 5,252 | ย่อ | คงเปิด docs ก่อนใช้, ห้าม `--overwrite` โดยไม่ถาม, ห้ามเดา registry ตัดเรื่อง preset |
| Design Systems from DESIGN.md, Quick Reference, Detailed References | 5,481 | ตัด | INT มี `DESIGN.md` ของตัวเอง ที่เหลือเปิด `--help` และ docs ได้ |

ข้อเท็จจริงสำหรับเลือก: สำเนาใน plugin ตรงกับต้นทางล่าสุด (ไม่มีไฟล์ใน `skills/shadcn` เปลี่ยนหลัง commit ที่คัดมา) ต้นทางแก้โฟลเดอร์นี้ 12 commit ตั้งแต่ 2026-04-21 ถึง 2026-12-07 และหลายครั้งเป็นของใหม่ที่ model ไม่รู้ (Trace, UI SDK, preset) ต้นทางมีวิธีติดตั้งเองคือ `npx skills add shadcn/ui` ([docs](https://ui.shadcn.com/docs/skills)) ซึ่งวางไฟล์ในแต่ละ repo กฎ shadcn ของ INT อยู่ใน `DESIGN.md` และ `components.md` แล้ว
