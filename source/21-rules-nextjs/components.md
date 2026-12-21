---
paths:
  - "**/src/**/*.tsx"
---
# UI component (ที่มา: Profile: Next.js → ตำแหน่งของ UI component)

## ตำแหน่ง: นับจำนวนโดเมนที่ component import type หรือ DTO
ใช้เฉพาะเมื่อโปรเจกต์วางโค้ดแบบ `src/domains/` โปรเจกต์แบบ feature folder ข้ามหัวข้อนี้ วางตามโครงของโปรเจกต์
- 0 → shared/ui/components/
- 1 → domains/<x>/ui/<aggregate>/ (จัดกลุ่มตาม aggregate ห้ามวางแบน)
- 2 ขึ้นไป → composition/ui/

## shadcn/ui
- shared/ui/primitives/ เป็นปลายทางของ shadcn CLI ห้ามแก้ไฟล์ที่ generate
- จะปรับธีมให้ใช้ CSS variables หรือห่อด้วย wrapper ใน shared/ui/components/

## หน้าตาและพฤติกรรม
- ใช้ token และ component ตาม .claude/design/DESIGN.md เท่านั้น ห้ามใส่สี ฟอนต์ หรือระยะตรงๆ
- ทุกหน้าที่แสดงข้อมูลมีสถานะ loading, empty และ error
- ฟอร์มทุกแบบ (ใช้หรือไม่ใช้ React Hook Form) ทำตาม .claude/rules/stack/react-hook-form.md: fieldErrors ใต้ช่องที่ผิด, message ด้านบนฟอร์ม, schema เดียวกับ use-case, component ฟอร์มที่ใช้ RHF ชื่อ *-form.tsx
- ตาราง: @tanstack/react-table v8, กราฟ: Recharts ผ่าน shadcn charts, rich text: Lexical ใน shared/rich-text/
- Zustand ใช้เมื่อ state ข้ามหลาย component จริงเท่านั้น
- ห้าม `dangerouslySetInnerHTML` กับข้อมูลที่ยังไม่ sanitize และห้ามใส่ URL จากผู้ใช้ใน `href`/`src` โดยไม่ตรวจว่าเป็น `http:` หรือ `https:` (กัน `javascript:`)

Review: หน้าจอใหม่หรือ component ที่มีการโต้ตอบ (ฟอร์ม, dialog, menu) = `a11y-reviewer` ตรวจ (label, ใช้ keyboard ได้, focus, contrast) งาน S ที่ไม่มี review ให้ session หลักตรวจเอง
บังคับด้วย: pnpm check:design-tokens (check:datetime-format ยังไม่อยู่ในชุดกลาง โปรเจกต์ที่มีให้ใส่ใน `extraChecks` ตำแหน่ง component ยังไม่มี check)
