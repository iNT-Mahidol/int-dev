# int-dev: skill Better Auth, Prisma และ RBAC สำหรับ stack nextjs

สถานะ: draft · ขนาด: L · อนุมัติโดย: - · ผู้ขอยืนยัน: หม่อน · Task: task_cddb8cfd01eb

สาม skill ครอบ auth, schema/migration และสิทธิ์ ตรงแถว L "auth" และ "ข้ามโดเมน" effort ของ session: high (บังคับตาม `agents.md` เพราะเป็น auth/security และ schema)

## Intent

ดู `.claude/prds/int-dev-nextjs-stack-skills.prd.md`

## Clarify

ถามผ่าน coordinator หม่อนตอบตามที่แนะนำทุกข้อ ข้อเท็จจริงที่ใช้ตั้งคำถามอยู่ใน "แหล่งอ้างอิงที่ตรวจแล้ว"

- Q1: vendor skill ทางการหรือเขียนเอง → A: เขียนเองทั้งสาม skill อ้างเอกสารทางการเวอร์ชันปัจจุบันเป็นลิงก์ (Better Auth skills ไม่มี license จึง vendor ไม่ได้, prisma/skills เป็น MIT แต่สอน migrate deploy/reset และบริการเสียเงิน ขัด `data.md`) (หม่อน 2026-12-09 ผ่าน coordinator)
- Q2: รูปแบบและการเรียก → A: สาม skill แยก `nextjs-better-auth`, `nextjs-prisma`, `nextjs-rbac` agent เรียกเองได้เมื่อทำเรื่องนั้นในโปรเจกต์ INT stack nextjs ยกเว้นกฎลงท้าย description "/int:<name> เท่านั้น" แบบ `owasp-top-10` (หม่อน 2026-12-09 ผ่าน coordinator)
- Q3: scaffold อยู่ในรูปไหน → A: RBAC มีไฟล์ตัวอย่างโค้ดจริงใน skill (schema, seed, can(), guard, test) ให้คัดแล้วปรับ Better Auth และ Prisma เป็นขั้นตอน + snippet สั้น (หม่อน 2026-12-09 ผ่าน coordinator)
- Q4: login แต่ละสภาพแวดล้อม → A: production ADFS ผ่าน plugin `genericOAuth` (OIDC), e2e/test ใช้ mock OIDC server ผ่าน code path เดียวกัน, local dev login = magic link ที่พิมพ์ลิงก์ลง log เปิดเมื่อ `DEV_AUTH_ENABLED` และอีเมลอยู่ใน `DEV_AUTH_ALLOW_EMAILS` ปิดเสมอเมื่อ `NODE_ENV=production`, magic link ส่งอีเมลจริงเฉพาะเมื่อ plan ของโปรเจกต์ระบุ ไม่แก้ `nextjs.md` (หม่อน 2026-12-09 ผ่าน coordinator)
- Q5: test กับ DB จริง → A: script ของโปรเจกต์ (`pnpm test:db`) apply migration ได้เฉพาะ DB ทดสอบใน docker ที่ชื่อลงท้าย `_test` script หยุดถ้าไม่ใช่, agent ยังห้ามรัน `migrate deploy` ตรงๆ, ห้ามแตะ port 5433/5442 และ production, เพิ่มข้อยกเว้นนี้ในกฎ source (หม่อน 2026-12-09 ผ่าน coordinator)
