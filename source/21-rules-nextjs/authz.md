---
paths:
  - "**/src/domains/**/application/**"
  - "**/src/domains/identity/**"
  - "**/src/app/(admin)/**"
  - "**/src/app/api/**"
  - "**/src/lib/auth/**"
  - "**/src/**/accounts/**"
  - "**/src/**/actions.ts"
---
# Authorization (RBAC)

มาตรฐานเดียวของทุกโปรเจกต์ Next.js ทั้งแบบ `src/domains/` (Clean Architecture) และแบบ feature folder โปรเจกต์ที่มี addon supabase ทำตาม `supabase/rbac.md` เพิ่ม (ฝั่ง SQL และ RLS) ไฟล์นี้ชนะเมื่อขัดกัน

## ที่อยู่ของสิทธิ์
- permission ประกาศในโค้ดที่เดียว: รายการ `PERMISSIONS` (`src/domains/identity/domain/` หรือ feature accounts) รหัสรูปแบบ `<domain>:<action>`
- role และ grant (role → permission) เป็นแถวในฐานข้อมูล grant เก็บครบชุด ไม่ใช่ override map role → permission ในโค้ดใช้เป็น seed, demo หรือ test เท่านั้น
- role ใหม่ไม่ต้องแก้โค้ดหรือ deploy: super admin สร้างในหน้าจัดการ role ถ้างานสั่งให้เพิ่ม role ในโค้ด ให้หยุดและอ้างข้อนี้ ห้ามเก็บรายชื่อ role ใน enum หรือ check constraint
- permission ใหม่ = เพิ่มใน `PERMISSIONS`, ใช้ใน `can()`/gate, seed grant แบบ idempotent, อัปเดต test matrix และเอกสาร permission matrix ใน commit เดียวกัน และระบุใน plan
- super-admin-only permission (เช่น จัดการ user, มอบ super admin) มาจากโค้ดเสมอ ไม่อ่านจากแถว grant และห้ามมีแถว grant ของ permission เหล่านี้
- role key ไม่เปลี่ยน (label เปลี่ยนได้) role ที่มีคนใช้อยู่ให้ปิด ไม่ลบ
- Better Auth ใช้ยืนยันตัวตนเท่านั้น (ดู `nextjs.md`) config อยู่ที่ `src/domains/identity/infrastructure/auth/better-auth.ts` (แบบ `src/domains/`)

## ตรวจที่ไหน
- ตรวจ `can(actor, "<domain>:<action>")` ใน use-case หรือ data access layer (DAL) ที่เดียวที่เชื่อถือได้ (ASVS 8.3.1, Next.js authentication guide) ไม่มีสิทธิ์คืน `err("FORBIDDEN")` แบบ feature folder ใช้ gate ใน `src/lib/auth/gates.ts` และ guard ใน `src/lib/auth/guard.ts` บรรทัดแรก
- server action (ทุก export ของ `'use server'`) และทุก route handler คือ public API endpoint เรียกได้ตรงโดยไม่ผ่านหน้าเว็บ ต้องผ่านการตรวจใน use-case/DAL หรือ gate เสมอ
- proxy (middleware) ทำแค่ refresh session และ redirect ไม่นับเป็นการป้องกัน (CVE-2025-29927 ข้าม middleware ได้ด้วย header `x-middleware-subrequest`)
- UI ใช้ `can()` ซ่อนปุ่มได้ layout ของ `(admin)/` กันการเข้าหน้าได้ แต่ไม่แทนการตรวจใน use-case/gate
- โปรเจกต์ supabase: RLS + `public.authorize()` เป็นอีกชั้นของตารางที่เข้าผ่าน supabase-js (ดู `supabase/rbac.md`) ไม่แทนการตรวจในโค้ด

## กติกาการตัดสิน
- deny by default: permission ที่ไม่มี grant = ไม่มีสิทธิ์, อ่านสิทธิ์ไม่สำเร็จ = ปฏิเสธ, รหัส permission ที่ไม่รู้จักจาก DB ให้ข้าม (ASVS 8.2.1)
- ตรวจ permission ไม่ใช่ชื่อ role: ห้าม `role === "…"`, `roles.includes(…)` หรือ `role in (…)` ใน TS และ SQL ยกเว้น helper super admin ตัวเดียว (`isSuperAdmin`)
- อ่าน grant และ `status` ของ account จาก DB ทุก request cache ได้แค่ภายใน request เดียว (React `cache()`) ห้าม cache ข้าม request (`'use cache'`, `unstable_cache`, ตัวแปรระดับ module) เพื่อให้การเปลี่ยนสิทธิ์มีผลทันที (ASVS 8.3.2)
- ห้ามตัดสินสิทธิ์จาก role ใน JWT, claim ของ session หรือ `user_metadata`

## Scope
- ระบบที่มีมากกว่าหนึ่งหน่วยงาน (หน่วยงาน, unit, org) ที่เห็นข้อมูลต่างกัน: grant หรือ role assignment มีคอลัมน์ scope (`null` = ทั้งองค์กร) `can()` คืนหรือรับ scope และทุก query กรองตาม scope (ASVS 8.4.1)
- ระบบหน่วยเดียวเขียน "ไม่มี scope" ใน plan การเพิ่มหน่วยงานทีหลังต้องเพิ่ม scope ก่อน

## กันการยกสิทธิ์
- ผู้ที่แก้ grant หรือมอบ role ได้ ให้ได้เฉพาะ permission ที่ตัวเองมี (แบบ Better Auth dynamic access control)
- ห้ามแก้ role, grant หรือ assignment ของตัวเอง super admin คนสุดท้ายถอดตัวเองไม่ได้

## ข้อมูลระดับ record
- สิทธิ์ระดับเจ้าของข้อมูลหรือ record (เช่น แก้ได้เฉพาะร่างของตัวเอง) เป็น policy ใน `domain/policies/` (หรือ `rules.ts` ของ feature) ตรวจหลัง `can()` (ASVS 8.2.2)
- ข้อมูลที่ผู้ใช้ไม่มีสิทธิ์เห็นคืน `NOT_FOUND` ไม่ใช่ `FORBIDDEN`

## Session, audit, SoD
- ปิด user = revoke ทุก session ทันที (Better Auth `revokeUserSessions`, Supabase `signOut` scope `global`) และทุก request ตรวจ `status` จาก DB การเปลี่ยน role ไม่ต้องตัด session เพราะอ่าน grant ใหม่ทุก request
- การเปลี่ยน role, grant และ assignment ลง audit table (ใคร, อะไร, ค่าเดิม, ค่าใหม่, เมื่อไร) ใน transaction เดียวกับการเปลี่ยน
- ทุก `FORBIDDEN` ลง log แบบมีโครงสร้าง (actor, permission, resource, เวลา) ไม่มีข้อมูลส่วนบุคคลเกินจำเป็น จะลง audit table ด้วยก็ได้
- ระบบที่มี flow อนุมัติ: maker ≠ checker คนที่สร้างหรือแก้รายการอนุมัติรายการนั้นเองไม่ได้ ตรวจใน use-case และมี test (NIST RBAC separation of duty)

## Test และเอกสาร
- test matrix: snapshot ของ role → permission ตั้งต้น และทุก use-case/gate ที่มี permission มี test ทั้งกรณีมีสิทธิ์และไม่มีสิทธิ์ (ได้ `FORBIDDEN` หรือ `NOT_FOUND`)
- test ของ scope (นอก scope ไม่เห็น), กันยกสิทธิ์, ปิด user และ maker ≠ checker ถ้าระบบมี
- เอกสาร permission matrix ตารางเดียวใน `docs/` (permission, คำอธิบาย, super-admin-only, role ตั้งต้น) อัปเดตพร้อม permission ใหม่

Review: แก้ permission, การตรวจสิทธิ์, gate/guard หรือไฟล์ใน identity/accounts = เรียก `/security-review` ตอน review
บังคับด้วย: test ใน pnpm test (ยังไม่มี check ที่ตรวจว่าทุก use-case เรียก can())
