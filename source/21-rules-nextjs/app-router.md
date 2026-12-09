---
paths:
  - "**/src/app/**"
  - "**/next.config.*"
---
# App Router (ที่มา: Profile: Next.js → โครงสร้างโฟลเดอร์)

- src/app/ มีไฟล์ route เท่านั้น: page, layout, loading, error, not-found, template, default, route, sitemap, robots, icon
- ห้าม _components/ หรือ utils ใน src/app/ ย้าย component ไปตามกฎใน components.md
- route group: (public) ไม่ต้อง login, (app) ผู้ใช้ที่ login, (admin) ผู้ดูแลระบบ, (dev) เครื่องมือ dev เท่านั้น
- api/ ใช้เฉพาะเมื่อ Server Action ทำไม่ได้
- page เรียกข้อมูลผ่าน index.ts ของโดเมน หรือ composition/queries ห้ามมี business logic

## Route path
ใช้กับ route ใหม่ route เดิมที่ไม่ตรงแก้เมื่อแตะ พร้อม redirect
- ชื่อ segment ที่ไม่ใช่ dynamic เป็นภาษาอังกฤษ lowercase kebab-case (`/leave-requests`) ห้ามภาษาไทย, ตัวพิมพ์ใหญ่, `_`
- collection เป็นพหูพจน์: `/projects` (รายการ), `/projects/new` (สร้าง), `/projects/[projectId]` (รายละเอียด), `/projects/[projectId]/edit` (แก้)
- ซ้อนไม่เกิน 3 ชั้นของ collection และซ้อนเฉพาะลูกที่เป็นของแม่ (`/projects/[projectId]/tasks`) ลูกที่อยู่เองได้ขึ้นเป็น collection บนสุด
- คำกริยาใน path มีแค่ `new` และ `edit` การกระทำอื่น (ลบ, อนุมัติ, ส่ง) เป็น Server Action ไม่มี route ของตัวเอง และ action ตรวจสิทธิ์เองตาม `authz.md` เพราะเรียก POST ตรงได้
- dynamic segment ชื่อ `[<entity>Id]` (`[projectId]` ไม่ใช่ `[id]`) ค่าเป็น id สุ่ม (uuid หรือ cuid2) ห้ามเลขรันหรือ id ที่มีเวลาและตัวนับ (cuid รุ่นแรก) ซึ่งเดาลำดับได้ ทุก route ยังตรวจสิทธิ์ตาม `authz.md`
- route group ไม่อยู่ใน URL: หน้าใน `(admin)` อยู่ใต้โฟลเดอร์ `admin/` (`src/app/(admin)/admin/users/page.tsx` → `/admin/users`) ห้ามมี path ซ้ำกันข้าม group
- filter, การค้น, หน้า, การเรียง และ tab อยู่ใน `searchParams` (`?status=open&page=2`) ไม่ใช่ segment ตรวจด้วย Zod schema ก่อนใช้ ค่าที่ไม่ผ่านใช้ค่าตั้งต้น
- ห้ามข้อมูลส่วนบุคคลขึ้นไปใน path หรือ query string (อีเมล, เลขบัตร, ชื่อ) ตาม `.claude/rules/data-protection.md`
- เปิด `typedRoutes: true` ใน `next.config` (Next.js 15.5 ขึ้นไป) แล้วใช้ href ที่ type ตรวจได้ (string ตรงตัวหรือ template literal ที่ตรงกับ route) ห้าม cast เป็น `Route` หรือ `as any` เพื่อข้ามการตรวจ
- เปลี่ยนหรือลบ URL ที่เคยใช้จริงต้องมี redirect ถาวร (`redirects()` ใน `next.config` หรือ `permanentRedirect()`) ในงานเดียวกัน
- `src/app/api/v1/` ใช้เฉพาะผู้เรียกจากภายนอกและ webhook มี version ใน path เปลี่ยนแบบไม่เข้ากันขึ้น `v2` route handler ที่แอปเรียกเองเพราะ Server Action ทำไม่ได้ (เช่น ดาวน์โหลดไฟล์ตาม `storage.md`) อยู่ใต้ `api/` ไม่มี version

บังคับด้วย: pnpm check:app-purity (เฉพาะไฟล์ใน src/app/ หัวข้อ Route path ตรวจตอน review)
