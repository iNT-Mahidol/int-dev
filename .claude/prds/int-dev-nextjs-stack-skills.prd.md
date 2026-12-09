# int-dev: skill ทีละขั้นสำหรับ Better Auth, Prisma และ RBAC ใน stack nextjs (PRD)

สถานะ: draft · plan: `.claude/plans/2026-12-09-int-dev-nextjs-stack-skills.plan.md`

## ปัญหา

กฎของ stack nextjs (`stack/nextjs.md`, `authz.md`, `data.md`, `data-model.md`, `data-protection.md`, `storage.md` และ `data-design.md`) บอกว่าต้องได้อะไร แต่ไม่บอกวิธีทำทีละขั้น แต่ละโปรเจกต์จึงตั้ง Better Auth, จัด Prisma และเขียน RBAC ต่างกัน (ชื่อไฟล์, ตาราง, helper, test) ทำให้ย้ายคนข้ามโปรเจกต์และ review ยาก

## ผู้ใช้

- agent และนักพัฒนาในโปรเจกต์ INT ที่ใช้ stack nextjs: ต้องตั้งค่า scaffold และตรวจสามเรื่องนี้ให้เหมือนกันทุกโปรเจกต์
- ผู้ดูแลมาตรฐาน (หม่อน): ต้องการ checklist ตรวจโปรเจกต์เดิม

## User stories

- US1: ในฐานะ agent ฉันต้องการขั้นตั้ง Better Auth กับ App Router + Prisma adapter (session/cookie, ban/revoke ตอนปิด user, OIDC เช่น ADFS หรือ mock OIDC, magic link, test) เพื่อทำเหมือนกันทุกโปรเจกต์
- US2: ในฐานะ agent ฉันต้องการขั้นใช้ Prisma (schema หลายไฟล์, naming ตาม data-design.md, migration dev, seed, query ใน DAL/use-case, transaction, test กับ DB จริง) โดยไม่ deploy migration เอง
- US3: ในฐานะ agent ฉันต้องการ scaffold RBAC ชุดมาตรฐานตาม `authz.md` (ตาราง, seed, can(), escalation guard, super admin คนสุดท้าย, revoke session, audit, test) และ checklist ตรวจโปรเจกต์เดิม
- US4: ในฐานะผู้ดูแลมาตรฐาน ฉันต้องการรู้ว่ามี skill ทางการหรือชุมชนที่ฟรีและ license เปิดให้ vendor หรือไม่ เพื่อเลือก vendor หรือเขียนเอง

## Acceptance criteria

- AC1 (US1–US3): มี skill ใน `plugins/int/skills/` ครบสามเรื่อง แต่ละ skill อ้างไฟล์กฎแทนการคัดกฎ (grep ไม่พบประโยคที่ขัดกับกฎ, reviewer อ่านเทียบ)
- AC2 (US1): skill Better Auth ครอบทุกหัวข้อใน US1 และ API/ชื่อ option ตรงกับเอกสาร Better Auth เวอร์ชันปัจจุบัน (ตรวจกับเอกสารทางการ)
- AC3 (US2): skill Prisma ครอบทุกหัวข้อใน US2, ไม่มีขั้นที่ให้ agent รัน `migrate deploy`/`migrate reset`/`db push` และคำสั่งตรงกับเอกสาร Prisma เวอร์ชันที่กฎใช้ (Prisma 7)
- AC4 (US3): skill RBAC มี scaffold (ตาราง + seed + helper + test) ที่ตรงทุกข้อของ `authz.md` และ checklist ตรวจโปรเจกต์เดิม
- AC5 (US4): plan มีผลวิจัย skill ทางการ/ชุมชน (ชื่อ, license, ฟรีหรือไม่) และข้อสรุป vendor หรือเขียนเอง ถ้า vendor มี `ATTRIBUTION.md` แบบ `owasp-top-10`
- AC6: `claude plugin validate --strict` ผ่านทั้งสองตัว, diff ใน CLAUDE.md ว่าง, version ถัดจาก 0.18.0 + CHANGELOG
- AC7: ไม่มี file:line, branch หรือ commit ของ repo อื่นนอก int-dev (repo public)

## นอกขอบเขต

- แก้กฎใน `source/` เว้นแต่พบว่ากฎขัดกับเอกสารทางการ (แยกเป็น R# และถามก่อน)
- แก้โปรเจกต์อื่น
- stack อื่นนอก nextjs, hook, command ใหม่
- check อัตโนมัติ (เช่น `check:prisma-naming`)

## Design

[NEEDS CLARIFICATION: แยกสาม skill หรือรวมเป็น skill เดียว และ skill เรียกเองได้ (model-invocable) หรือเรียกเมื่อสั่งเท่านั้น]
[NEEDS CLARIFICATION: vendor skill ทางการ/ชุมชนหรือเขียนเอง (รอผลวิจัย)]
[NEEDS CLARIFICATION: scaffold เป็นไฟล์ตัวอย่างโค้ดใน skill หรือเป็นขั้นตอนข้อความให้ agent เขียนตามโปรเจกต์]
[NEEDS CLARIFICATION: skill ส่งให้ทุกโปรเจกต์ผ่าน plugin หรือคัดเข้าโปรเจกต์ด้วย /int:init เฉพาะ stack nextjs]
