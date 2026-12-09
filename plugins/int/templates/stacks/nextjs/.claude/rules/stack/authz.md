---
paths:
  - "**/src/domains/**"
  - "**/src/app/**/page.tsx"
  - "**/src/app/**/route.ts"
  - "**/src/app/(admin)/**"
  - "**/src/lib/auth/**"
  - "**/src/**/accounts/**"
  - "**/src/**/actions.ts"
  - "**/src/**/queries.ts"
  - "**/src/**/mutations.ts"
  - "**/src/**/rules.ts"
---
# Authorization (RBAC)

มาตรฐานเดียวของทุกโปรเจกต์ Next.js ทั้งแบบ `src/domains/` (Clean Architecture) และแบบ feature folder โปรเจกต์ที่มี addon supabase ทำตาม `supabase/rbac.md` เพิ่ม (ฝั่ง SQL และ RLS) ไฟล์นี้ชนะเมื่อขัดกัน

## ที่อยู่ของสิทธิ์
- permission ประกาศในโค้ดที่เดียว: รายการ `PERMISSIONS` (`src/domains/identity/domain/` หรือ feature accounts) รหัสรูปแบบ `<domain>:<action>`
- role และ grant (role → permission) เป็นแถวในฐานข้อมูล grant เก็บครบชุด ไม่ใช่ override map role → permission ในโค้ดใช้เป็น seed, demo หรือ test เท่านั้น
- role ใหม่ไม่ต้องแก้โค้ดหรือ deploy: super admin สร้างในหน้าจัดการ role ถ้างานสั่งให้เพิ่ม role ในโค้ด ให้หยุดและอ้างข้อนี้ ห้ามเก็บรายชื่อ role ใน enum หรือ check constraint
- permission ใหม่ = เพิ่มใน `PERMISSIONS`, ใช้ใน `can()`/gate, seed grant แบบ idempotent, อัปเดต test matrix และเอกสาร permission matrix ใน commit เดียวกัน และระบุใน plan
- super-admin-only permission (เช่น จัดการ user, มอบ super admin) มาจากโค้ดเสมอ ไม่อ่านจากแถว grant และห้ามมีแถว grant ของ permission เหล่านี้
- role key ไม่เปลี่ยน (label เปลี่ยนได้) role ที่มีคนหรือคำเชิญใช้อยู่ให้ปิด ไม่ลบ role ที่ปิดแล้วไม่ให้สิทธิ์ใดๆ (deny) role super admin ปิดหรือแก้ grant ไม่ได้ เพราะสิทธิ์มาจากโค้ด
- permission ที่อ่อนไหวเป็นแถว grant ปกติ หน้าจัดการ role เตือนก่อนให้
- ไม่บังคับ role admin ทุกระบบ: super admin (จากโค้ด) จัดการ role และ user ส่วน role อื่นกำหนดตามระบบ
- Better Auth ใช้ยืนยันตัวตนเท่านั้น (ดู `nextjs.md`) แบบ `src/domains/` config อยู่ที่ `src/domains/identity/infrastructure/auth/better-auth.ts` route อยู่ที่ `src/app/api/auth/[...all]/route.ts`
- ห้ามใช้ `user.role` หรือ access control ของ plugin `admin`/`organization` ของ Better Auth เป็นระบบสิทธิ์ที่สอง ไม่เปิด plugin `admin` เพื่อ ban หรือ revoke session เพราะ endpoint ของมันตรวจ `user.role`/`adminUserIds` ของผู้เรียก (วิธี revoke ดูหัวข้อ Session, audit, SoD)

## ตรวจที่ไหน
- ตรวจ `can(actor, "<domain>:<action>")` ฝั่ง server ใน use-case หรือ data access layer (DAL) ไม่ใช่ UI หรือ proxy (ASVS 8.3.1, Next.js authentication guide) ไม่มีสิทธิ์คืน `err("FORBIDDEN")` แบบ feature folder ใช้ gate ใน `src/lib/auth/gates.ts` และ guard ใน `src/lib/auth/guard.ts` บรรทัดแรก
- server action (ทุก export ของ `'use server'`) และทุก route handler คือ public API endpoint เรียกได้ตรงโดยไม่ผ่านหน้าเว็บ ต้องผ่านการตรวจใน use-case/DAL หรือ gate เสมอ
- proxy (middleware) ทำแค่ refresh session และ redirect ไม่นับเป็นการป้องกัน (CVE-2025-29927 ข้าม middleware ได้ด้วย header `x-middleware-subrequest`)
- UI ใช้ `can()` ซ่อนปุ่มได้ layout ของ `(admin)/` กันการเข้าหน้าได้ แต่ไม่แทนการตรวจใน use-case/gate
- โปรเจกต์ supabase: RLS + `public.authorize()` เป็นอีกชั้นของตารางที่เข้าผ่าน supabase-js (ดู `supabase/rbac.md`) ไม่แทนการตรวจในโค้ด

## กติกาการตัดสิน
- deny by default: permission ที่ไม่มี grant = ไม่มีสิทธิ์, อ่านสิทธิ์ไม่สำเร็จ = ปฏิเสธ, รหัส permission ที่ไม่รู้จักจาก DB ให้ข้าม (ASVS 8.2.1)
- ตรวจ permission ไม่ใช่ชื่อ role: ห้าม `role === "…"`, `roles.includes(…)` หรือ `role in (…)` ใน TS และ SQL ยกเว้น helper super admin (`isSuperAdmin` ในโค้ด, `public.account_is_super_admin()` ใน SQL) gate และ guard รับ permission ที่ต้องการ ไม่ใช่รายชื่อ role
- super admin ผ่าน `can()` ทุก permission แต่ไม่ข้าม policy ระดับ record และ maker ≠ checker
- อ่าน grant และ `status` ของ account จาก DB ทุก request cache ได้แค่ภายใน request เดียว (React `cache()`) ห้าม cache ข้าม request (`'use cache'`, `unstable_cache`, ตัวแปรระดับ module) เพื่อให้การเปลี่ยนสิทธิ์มีผลทันที (ASVS 8.3.2)
- ห้ามตัดสินสิทธิ์จาก role ใน JWT, claim ของ session หรือ `user_metadata`

## Scope
- ระบบที่มีมากกว่าหนึ่งหน่วยงาน (หน่วยงาน, unit, org) ที่เห็นข้อมูลต่างกัน: grant หรือ role assignment มีคอลัมน์ scope แบบ `NOT NULL` ไม่มีค่า default ทั้งองค์กรใช้ค่าที่ระบุชัด (เช่น `all`) ไม่ใช่ `null` เพื่อให้แถวที่ลืมใส่ scope ถูกปฏิเสธ `can()` คืนหรือรับ scope และทุก query กรองตาม scope (ASVS 8.4.1)
- ระบบหน่วยเดียวเขียน "ไม่มี scope" ใน plan การเพิ่มหน่วยงานทีหลังต้องเพิ่ม scope ก่อน

## กันการยกสิทธิ์
- ใครแก้ grant หรือมอบ role ได้กำหนดด้วย permission (ปกติ super admin เท่านั้น) ผู้ให้ให้ได้เฉพาะ permission ที่ตัวเองมี (หลักเดียวกับ Better Auth dynamic access control) และเฉพาะ scope ภายใน scope ของตัวเอง
- ห้ามแก้ role, grant, assignment หรือ status ของตัวเอง super admin คนสุดท้ายถูกถอด ปิด หรือลบไม่ได้

## ข้อมูลระดับ record
- สิทธิ์ระดับเจ้าของข้อมูลหรือ record (เช่น แก้ได้เฉพาะร่างของตัวเอง) เป็น policy ใน `domain/policies/` (หรือ `rules.ts` ของ feature) ตรวจหลัง `can()` (ASVS 8.2.2)
- ข้อมูลที่ผู้ใช้ไม่มีสิทธิ์เห็นคืน `NOT_FOUND` ไม่ใช่ `FORBIDDEN`

## Session, audit, SoD
- ปิด user = ตั้ง `status` ใน DB ซึ่งทุก request ตรวจ (ด่านหลัก) แล้ว revoke session ของ user นั้น: Better Auth ลบแถว `session` ของ user ใน transaction เดียวกับการตั้ง `status` (ถ้าใช้ `secondaryStorage` ลบที่นั่นด้วย, ถ้าเปิด `session.cookieCache` session ที่ revoke แล้วยังใช้ได้จน `maxAge` หมด จึงต้องพึ่ง status ที่อ่านจาก DB: DAL เรียก `getSession` ด้วย `disableCookieCache: true` ไม่ใช่ `status` จาก cookie) และ hook `databaseHooks.session.create.before` ไม่สร้าง session ให้ user ที่ปิดแล้ว, Supabase ดู `supabase/rbac.md` การเปลี่ยน role ไม่ต้องตัด session เพราะอ่าน grant ใหม่ทุก request
- การเปลี่ยน role, grant และ assignment ลง audit table (ใคร, อะไร, ค่าเดิม, ค่าใหม่, เมื่อไร) ใน transaction เดียวกับการเปลี่ยน
- ทุก `FORBIDDEN` และ `NOT_FOUND` ที่เกิดจากสิทธิ์หรือ scope ลง log แบบมีโครงสร้าง (actor, permission, resource, เวลา) ไม่มีข้อมูลส่วนบุคคลเกินจำเป็น จะลง audit table ด้วยก็ได้
- ระบบที่มี flow อนุมัติ: maker ≠ checker คนที่สร้างหรือแก้รายการอนุมัติรายการนั้นเองไม่ได้ ตรวจใน use-case และมี test (NIST RBAC separation of duty)

## Test และเอกสาร
- test matrix: snapshot ของ role → permission ตั้งต้น และทุก use-case/gate ที่มี permission มี test ทั้งกรณีมีสิทธิ์และไม่มีสิทธิ์ (ได้ `FORBIDDEN` หรือ `NOT_FOUND`)
- test ของ scope (นอก scope ไม่เห็น), กันยกสิทธิ์ (ให้เกินที่มีหรือนอก scope ไม่ได้, แก้ของตัวเองไม่ได้), role ที่ปิดแล้ว, ปิด user และ maker ≠ checker ถ้าระบบมี
- เอกสาร permission matrix ตารางเดียวใน `docs/` (permission, คำอธิบาย, super-admin-only, role ตั้งต้น) อัปเดตพร้อม permission ใหม่

Review: แก้ permission, การตรวจสิทธิ์, gate/guard หรือไฟล์ใน identity/accounts = เรียก `/security-review` ตอน review
บังคับด้วย: test ใน pnpm test (ยังไม่มี check ที่ตรวจว่าทุก use-case เรียก can())
