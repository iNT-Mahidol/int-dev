# Checklist ตรวจโปรเจกต์เดิม (Prisma)

ตอบทีละข้อพร้อม `file:line` ข้อที่ไม่ผ่านให้จดเป็นหนี้แล้วทำ plan แยก ไม่แก้ในงานอื่น

- [ ] Prisma เป็นรุ่น 7.x มี `prisma.config.ts` และไม่มี `url = env(...)` ค้างใน `datasource`
- [ ] โครง `prisma/schema/` มี `schema.prisma` (generator + datasource), `_shared.prisma` และไฟล์ต่อโดเมน ตาม `data.md`
- [ ] generator เป็น `prisma-client` มี `output` ไปที่ `src/generated/prisma` มี postinstall และ `src/generated/` อยู่ใน `.gitignore`
- [ ] client มี instance เดียว และใช้ `@prisma/adapter-pg`
- [ ] ทุก model และ enum มี `@@map` เป็น snake_case เอกพจน์ คอลัมน์มี `@map` เวลาเป็น `@db.Timestamptz` เงินเป็น `Decimal @db.Decimal(14, 2)` ตาม `data-model.md`
- [ ] ไม่มี `Json` หรือ `String[]` เก็บข้อมูลธุรกิจนอกกรณีที่ `data-design.md` อนุญาต
- [ ] import Prisma อยู่แค่ใน `infrastructure/db-functions/`, `composition/queries/` และข้อยกเว้นใน `data.md` (client, config ของ Better Auth, seed) ตรวจด้วย `pnpm check:prisma-boundary` หรือ grep `generated/prisma` และ `shared/db/prisma`
- [ ] db-function แปลง P2002 เป็น CONFLICT และ P2025 เป็น NOT_FOUND ที่เหลือ throw
- [ ] transaction ไม่มี I/O ภายนอกข้างใน
- [ ] migration มี COMMENT ON และ CHECK ที่ plan ระบุ และไม่มีไฟล์ migration ที่ถูกแก้หลัง apply แล้ว
- [ ] seed idempotent (รัน 2 ครั้งแล้วจำนวนแถวเท่าเดิม) ไม่มีข้อมูลส่วนบุคคลจริง
- [ ] มี `pnpm test:db` พร้อมด่านกัน (`_test`, host ตายตัว, ไม่มี query string, ตรง `.env.test`) และมี test ของด่านกัน
- [ ] ไม่มี script หรือ CI step ที่รัน `migrate reset` หรือ `db push` และ `migrate deploy` อยู่เฉพาะใน `test:db` หรือขั้น deploy ที่คนกด
