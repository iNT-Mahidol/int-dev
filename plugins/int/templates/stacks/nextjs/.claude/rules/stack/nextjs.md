# Stack: Next.js (ที่มา: Profile: Next.js)

สถาปัตยกรรม Domain-oriented Modular Monolith with per-domain Clean Architecture ใช้กับทุกระบบ ไม่มีระดับ Lite ของระบบ แต่จำนวนชั้นในแต่ละโดเมนขึ้นกับงานของโดเมน: โดเมนที่มีกฎธุรกิจมี domain/, application/, infrastructure/ ส่วนโดเมน CRUD มีแค่ application/ กับ infrastructure/ (เกณฑ์ใน `domains.md`) และ src/app/ เป็นทางเข้าที่เรียก use-case เท่านั้น (`app-router.md`)

## Stack (ห้ามเปลี่ยนโดยไม่มี ADR)
- Next.js App Router, React 19, TypeScript strict; Next.js 16+ ใช้ proxy.ts ไม่ใช่ middleware.ts
- ฐานข้อมูล (Prisma) อยู่ใน `data-model.md` โหลดเมื่อแตะไฟล์ที่เกี่ยว ห้ามเปลี่ยนโดยไม่มี ADR
- Better Auth (ห้าม NextAuth): production ใช้ ADFS OAuth, local ใช้ DEV_AUTH_ENABLED + DEV_AUTH_ALLOW_EMAILS
- Better Auth ใช้ยืนยันตัวตนเท่านั้น ไม่ใช้เก็บหรือตรวจสิทธิ์ (ตรวจสิทธิ์ตาม `authz.md` ทุกโปรเจกต์)
- shadcn/ui + Tailwind v4, @tanstack/react-table v8, Recharts ผ่าน shadcn charts, Zustand, Lexical
- Zod สำหรับ validation, React Hook Form + @hookform/resolvers สำหรับฟอร์มที่เข้าเงื่อนไขใน react-hook-form.md
- STORAGE_DRIVER = localfs | s3 | seaweedfs ผ่าน storage service ตัวเดียว ตรวจชนิดไฟล์ด้วย `file-type` ตาม `storage.md`
- pnpm เท่านั้น (ห้าม npm/yarn), Node 20+

## โค้ด
- secret อยู่ฝั่ง server เท่านั้น ห้ามตั้งชื่อ `NEXT_PUBLIC_*` ไฟล์ที่อ่าน secret ใส่ `import "server-only"`
- ห้าม `any` และ `@ts-ignore` ใช้ `unknown` แล้วตรวจด้วย Zod ห้ามทิ้ง `console.log` ใน `src/`

## ลำดับ phase ใน plan
domain → use-case → db-functions → route → UI (ลบ phase ที่ไม่มีงาน โดเมน CRUD ไม่มี phase domain)

## Commands
- Check: pnpm check:all (ห้ามปิดหรือข้ามตัวใด ผ่านพิมพ์บรรทัดเดียว ไม่ผ่านพิมพ์เฉพาะตัวที่ตก ดูทั้งหมดด้วย `--verbose`)
- Test: pnpm test, coverage 80% ขึ้นไป
- Build: pnpm build

## ยังไม่ได้ตัดสิน: ถาม Product Owner ก่อน ห้ามเลือกเอง
env schema, cache, naming, timezone/พ.ศ., logging/PDPA, git workflow, deployment/migration, lint/format
