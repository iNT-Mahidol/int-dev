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
- page เรียกข้อมูลผ่าน use-case ของโดเมน หรือ composition/queries ห้ามมี business logic (รายละเอียดในหัวข้อ app/ บาง)

## app/ บาง
ไฟล์ใน src/app/ (page, layout, route และ Server Component อื่นใน app/) เป็นทางเข้าเท่านั้น งานของมันมีแค่:
- เรียก `requireActor()` เป็น gate (หรือให้ use-case เรียกเอง)
- อ่าน `params` และ `searchParams` แล้ว parse ด้วย schema จาก application/validation/
- เรียก use-case หรือ composition/queries หนึ่งครั้งหรือหลายตัวพร้อมกัน
- แปลง Result เป็น `redirect()`, `notFound()` หรือ `toResponse()` แล้วส่งค่าให้ component ใน ui/ หรือ composition/ui/

ห้ามในไฟล์ของ src/app/:
- ตัดสินสิทธิ์เอง (`can()`, `scopesFor()`, ตรวจ role) ค่าที่ใช้ซ่อนปุ่มหรือเมนูให้ use-case คืนมา (เช่น `adminMenu(actor)` ใน `int:nextjs-rbac`)
- เงื่อนไขหรือการคำนวณจากข้อมูลธุรกิจ (สถานะ, ยอดเงิน, วันที่ครบกำหนด) และการแปลงข้อมูลเกินการส่งต่อ ถ้าหน้าต้องการค่าที่คำนวณแล้ว ให้ use-case คืนค่านั้น
- เรียก db-function, Prisma หรือ storage ตรง
- `"use server"` (Server Action อยู่ใน application/actions/ ตาม `actions.md`)

import ที่ไฟล์ใน src/app/ ใช้ได้ (นอกจาก `next/*`, `react` และ library ของ UI):
- `@/domains/<x>` (index.ts) และ `@/domains/<x>/application/**`, `@/domains/<x>/ui/**`
- `@/composition/queries/**`, `@/composition/ui/**`
- `@/shared/**` ยกเว้นไฟล์ที่เข้า DB หรือ storage (`shared/db/`, `shared/storage/`)
- component ตามที่ `components.md` และ `.claude/design/DESIGN.md` กำหนด
- ข้อยกเว้นของ identity: `require-actor` ใน `@/domains/identity/infrastructure/auth/` ทุกไฟล์ และ config ของ Better Auth เฉพาะ `src/app/api/auth/[...all]/route.ts` (`authz.md`)
- ห้าม import `@/domains/*/domain/**` และ `@/domains/*/infrastructure/**` นอกข้อยกเว้น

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

บังคับด้วย: pnpm check:app-purity (script อยู่ในแต่ละโปรเจกต์ ต้องตรวจทั้งชื่อไฟล์ใน src/app/ และรายการ import ของหัวข้อ app/ บาง เงื่อนไขธุรกิจในไฟล์และหัวข้อ Route path ตรวจตอน review)
