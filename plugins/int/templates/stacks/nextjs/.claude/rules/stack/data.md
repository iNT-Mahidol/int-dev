---
paths:
  - "**/src/domains/**/infrastructure/**"
  - "**/src/composition/queries/**"
  - "**/prisma/**"
---
# Data และ Prisma (ที่มา: Profile: Next.js → Prisma relation, Single write gateway, Result และ error)

ใช้เฉพาะเมื่อโปรเจกต์ใช้ Prisma โปรเจกต์ที่ใช้อย่างอื่น (เช่น postgres.js, Supabase client, SQL migration ตรง) ข้ามไฟล์นี้ กฎการออกแบบตารางยังใช้ `.claude/rules/data-design.md`

- Prisma ปรากฏได้เฉพาะ infrastructure/db-functions/ และ composition/queries/ (อ่านอย่างเดียว) ยกเว้นไฟล์ที่ไม่ query: client ตัวเดียว (`src/shared/db/prisma.ts`), config ของ Better Auth ที่ส่ง client ให้ `prismaAdapter` และ `prisma/seed.ts`
- schema: schema.prisma มีแค่ datasource + generator, _shared.prisma สำหรับ enum ข้ามโดเมน, 1 ไฟล์ต่อ 1 โดเมน ชื่อตรงกับโดเมน
- relation ข้ามโดเมนชี้ขึ้นต้นน้ำทางเดียว ทุกโดเมนอ้าง identity ได้ แต่ identity ไม่อ้างใคร
- single write gateway: 1 mutation มีฟังก์ชันเขียนทางเดียว ห้ามเขียนข้ามมัน (เช่น postStockMovement())
- entity เดียวใช้ได้ทุกทีม ห้ามแตกตารางตามทีม
- ค่าคำนวณและรายงานอยู่ใน view หรือ snapshot ไม่ปนกับตารางดิบ
- db-functions แปลง error ที่คาดได้: P2002 → CONFLICT, P2025 → NOT_FOUND ที่เหลือ throw ต่อ
- ห้ามแก้ src/generated/prisma/ (สร้างใหม่ด้วย postinstall)
- ห้ามรัน prisma migrate reset, migrate deploy หรือ db push เอง
- ข้อยกเว้นที่หนึ่ง: script `pnpm test:db` ของโปรเจกต์ apply migration ลง DB ทดสอบใน docker ได้ script ต้องหยุด (exit ≠ 0) ก่อนแตะ DB ถ้าชื่อ DB ไม่ลงท้าย `_test`, host ไม่ใช่ `localhost`, `127.0.0.1` หรือชื่อ service ของ test ใน compose, URL มี query string หรือไม่ตรงกับ `.env.test` agent รัน `pnpm test:db` ได้ แต่ยังห้ามรัน `migrate deploy` ตรง และห้ามชี้ไปที่ DB อื่นที่รันอยู่ในเครื่องหรือ production
- ข้อยกเว้นที่สอง: บริการ `migrate` ใน compose ของโปรเจกต์รัน `migrate deploy` กับบริการ `db` ของชุดเดียวกันตอนเปิดระบบได้ ห้ามชี้ไปที่ DB อื่น DB มี migration ที่ branch นี้ไม่มีให้หยุดถามเจ้าของ

Review: แก้ไฟล์ในโฟลเดอร์นี้ = `db-reviewer` ตรวจ query, index และ transaction งาน S ที่ไม่มี review ให้ session หลักตรวจเอง
บังคับด้วย: pnpm check:prisma-boundary (ทิศ relation และ single write gateway ยังไม่มี check)
