---
paths:
  - "**/src/domains/**"
  - "**/src/composition/**"
  - "**/src/shared/**"
---
# Domains (ที่มา: Profile: Next.js → กฎกำกับสถาปัตยกรรม)

ใช้เฉพาะเมื่อโปรเจกต์วางโค้ดแบบ `src/domains/` (Clean Architecture ตาม Profile: Next.js) โปรเจกต์แบบ feature folder ข้ามไฟล์นี้

## โครงของโดเมน
- src/domains/<domain>/: index.ts (ทางเข้าเดียว), domain/ (ตามชนิดโดเมนด้านล่าง), application/, infrastructure/, ui/<aggregate>/
- ห้ามสร้างโฟลเดอร์ว่างไว้เผื่อ

## ชนิดโดเมน: จำนวนชั้นตามงานของโดเมน
**โดเมนมีกฎธุรกิจ** (มี domain/ ครบสามชั้น) เมื่อเข้าข้อใดข้อหนึ่ง:
- มีกฎที่ Zod ตรวจไม่ได้เพราะต้องรู้สถานะหรือข้อมูลอื่น (เช่น อนุมัติได้เฉพาะคำขอที่ส่งแล้วและวงเงินไม่เกิน) ซึ่งคืน INVARIANT ตาม `actions.md`
- entity มีสถานะมากกว่า 2 หรือมีลำดับขั้น (flow อนุมัติ)
- มีการคำนวณที่ต้องทดสอบ (ยอดรวม, วันครบกำหนด, คะแนน)
- มีสิทธิ์ระดับ record (เช่น แก้ได้เฉพาะร่างของตัวเอง) ตาม `authz.md`
- identity เป็นชนิดนี้เสมอ (`PERMISSIONS` อยู่ใน domain/)

domain/types.ts บังคับ; <domain>-machine.ts เมื่อ entity มีสถานะมากกว่า 2; policies/ เมื่อมีกฎหรือการคำนวณ

**โดเมน CRUD** (ไม่มี domain/) เมื่อไม่เข้าข้อใดเลย คือเพิ่ม ดู แก้ เก็บเข้าคลังข้อมูล โดยตรวจแค่รูปแบบด้วย Zod และตรวจสิทธิ์ด้วย `can()`:
- มีแค่ application/ และ infrastructure/ (และ ui/ ถ้ามีหน้าจอ) ลำดับงานของ use-case ตาม `actions.md` เพียงไม่มีขั้นตรวจ invariant
- ไม่มีไฟล์ type กลาง: db-function รับ parameter เป็น type ในตัว (เช่น `input: { name: string }`) type ของ input มาจาก `z.infer` ใน application/validation/ และ type ที่ ui ใช้ export จากไฟล์ use-case ที่คืนค่านั้น (เช่น `export type ProjectList = Value<typeof listProjects>` แบบ template ของ `int:nextjs-rbac`)
- ห้ามเขียนกฎธุรกิจใน use-case แทนการสร้าง domain/ (เช่น `if (row.status !== "draft")`) ถ้าต้องเขียน แปลว่าโดเมนนี้เปลี่ยนชนิดแล้ว

**เปลี่ยนจาก CRUD เป็นมีกฎธุรกิจ** ในงานที่เพิ่มกฎข้อแรก: สร้าง domain/types.ts และ policies/ (หรือ machine) แล้วย้าย type ที่ใช้ร่วมกันเข้า domain/ ไม่ต้องมี ADR (ADR ใช้กับการเพิ่มหรือลบโดเมน) ห้ามลบ domain/ ทิ้งเมื่อยังมีกฎเหลือ

## ทิศทาง dependency
import ภายในโดเมนเดียวกันได้ตามตารางนี้เท่านั้น ใช้กับทั้งสองชนิด โดเมน CRUD ไม่มีแถว domain/ และไม่มีอะไร import domain/

| ไฟล์ใน | import ได้ |
| --- | --- |
| domain/ | domain/ |
| application/ | domain/, infrastructure/, application/ |
| infrastructure/ | domain/, infrastructure/, port ใน application/ |
| ui/ | application/ (actions, validation และ type ที่ use-case export), domain/, ui/ |

- domain/ ต้อง pure: ห้าม import framework, Prisma หรือ I/O
- infrastructure/ ห้าม import application/ และ ui/ ไม่ว่าโดเมนจะมี domain/ หรือไม่ ยกเว้นไฟล์ port (โดเมน CRUD จึงใช้ type ในตัวตามหัวข้อบน)
- port คือสัญญาที่ use-case ประกาศว่าต้องการอะไรจากข้างนอก (เช่น repository, ที่เก็บไฟล์) อยู่ที่ `application/use-cases/ports.ts` หรือโฟลเดอร์ `application/use-cases/ports/` infrastructure/ import ไฟล์นี้เพื่อ implement ได้ ไฟล์ port มีแค่ type ของสัญญาและ error class ที่สัญญากำหนดให้ throw ห้ามมี logic และห้าม import infrastructure/ หรือ ui/ ค่าอื่นที่ infrastructure/ ต้องใช้ (ค่าคงที่, type ของ input) ย้ายเข้า port หรือ domain/
- ui/ ห้าม import infrastructure/ และ Prisma
- domains/ ห้าม import composition/
- shared/ ห้าม import domains/
- identity ห้าม import โดเมนอื่น
- กราฟ dependency ระหว่างโดเมนห้ามมีวงวน

## ข้ามโดเมน
- อ่าน: ผ่าน @/domains/<x> (index.ts) เท่านั้น
- เขียน: ผ่าน use-case ของโดเมนเจ้าของเท่านั้น ห้ามเข้า infrastructure/ ของโดเมนอื่น
- แชร์ type ด้วย export type คู่กับ import 'server-only'
- composition/ ไม่มีตารางของตัวเอง: queries/ อ่านอย่างเดียว, flows/ เขียนผ่าน use-case ของเจ้าของ

## โดเมนใหม่
ต้องผ่านครบ 3 ข้อ: เป็นเจ้าของ aggregate root ผู้เดียว, มี lifecycle ของตัวเอง, ลบทิ้งแล้วส่วนที่เหลือยัง compile ผ่าน
ไม่ผ่าน → อยู่ในโดเมนเดิม (identity บังคับมีทุกระบบ ไม่ต้องทดสอบ)
การเพิ่มโดเมนต้องมี ADR ที่ระบุชนิดโดเมน (มีกฎธุรกิจ หรือ CRUD) พร้อมเหตุผล

## สิ่งที่ check ต้องตรวจ
สคริปต์ชุดกลางอยู่ใน `scripts/int-checks/` (/int:init วางให้ ห้ามแก้ในโปรเจกต์ ค่าของโปรเจกต์ใส่ใน `int-checks.config.mjs`) ตรวจ:
- `pnpm check:domain-boundary`: ตาราง import ด้านบน, import ข้ามโดเมนที่ไม่ผ่าน index.ts, วงวนระหว่างโดเมน, โฟลเดอร์ชั้นที่ว่าง และไฟล์ใน domain/ ที่ import framework หรือ Prisma โดเมนที่ไม่มี domain/ ไม่นับเป็นข้อผิด
- `pnpm check:shared-purity`: shared/ ที่ import domains/

บังคับด้วย: pnpm check:domain-boundary, pnpm check:shared-purity (Promotion Test และการเลือกชนิดโดเมนยังไม่มี check ตรวจตอน review)
