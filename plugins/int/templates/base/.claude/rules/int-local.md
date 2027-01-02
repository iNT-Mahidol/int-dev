---
paths:
  - "**/compose*.yaml"
  - "**/compose*.yml"
  - "**/docker-compose*.yaml"
  - "**/docker-compose*.yml"
  - "**/docker/**"
---
# เปิดระบบบนเครื่อง

ข้อห้ามอยู่ใน `int.md`

- `name:` ของ compose เป็นข้อความตายตัว ไม่ใช้ตัวแปร และไม่ตั้ง `COMPOSE_PROJECT_NAME`
- ทำงานขนานหลาย worktree: แยกเฉพาะ DB ตอนเขียนโค้ดชื่อ `<app>_<งาน>` ใน Postgres ตัวเดิม (`docker compose exec db createdb`) และแยกพอร์ต dev server ต่อ worktree เจ้าของตั้ง `DATABASE_URL` กับพอร์ตใน `.env` ครั้งหนึ่งต่อ worktree และเป็นคนรัน migration ส่วน `db-test` ใช้ร่วมกัน จึงรัน test ที่แตะ DB ทีละ worktree และเริ่ม `db-test` ใหม่ก่อนรัน repo ที่แยก DB แบบนี้ไม่ได้ (Supabase, WordPress) งานที่แตะ DB รอคิว
- เปิดด้วย `docker compose up -d --build --wait --remove-orphans` (บรรทัด `- Local:` ของ `AGENTS.md`)
- ข้อมูลอยู่ใน named volume บริการของ test อยู่ใน `profiles: [test]` ของไฟล์เดียวกัน
- ปิดด้วย `docker compose --profile test down` หรือ `docker compose --profile test stop`
- DB ของ compose ที่เปิดให้เจ้าของลองนับเป็น DB กลาง งานที่มี migration ใหม่ต้องขอคิวจากผู้ประสานงานก่อนเปิดระบบ เปิดไม่ขึ้นหรือเจอ migration ของงานอื่นที่ branch นี้ไม่มีให้หยุดถามเจ้าของ
- Supabase ใช้ชุด `docker/supabase/` ที่มีชื่อตายตัวอยู่แล้ว ห้ามแก้
