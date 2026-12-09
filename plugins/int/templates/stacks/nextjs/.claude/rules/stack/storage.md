---
paths:
  - "**/src/shared/storage/**"
  - "**/src/lib/storage/**"
  - "**/src/**/*upload*"
  - "**/src/**/files/**"
  - "**/src/app/**/route.ts"
  - "**/prisma/**"
---
# การเก็บไฟล์

ใช้กับไฟล์ที่ผู้ใช้อัปและไฟล์ที่ระบบสร้าง (รายงาน, export) ระดับข้อมูล, อายุ signed URL และการเข้ารหัสทำตาม `.claude/rules/data-protection.md` (หัวข้อ ระดับข้อมูล, เมื่อเก็บ และ ไฟล์, export และ backup) สิทธิ์ทำตาม `authz.md` ไฟล์นี้บอกวิธีใน Next.js เท่านั้น

## storage service
- ตัวเดียวต่อโปรเจกต์: `src/shared/storage/` (แบบ `src/domains/`) หรือ `src/lib/storage/` (feature folder) ขึ้นต้นด้วย `import "server-only"`
- เลือก driver จาก `STORAGE_DRIVER` (`localfs` | `s3` | `seaweedfs`) ค่าอื่นหรือไม่ได้ตั้งให้ throw ตอน start ทุก driver มีสัญญาเดียวกัน: `put`, `get` (stream), `delete` และ signed URL (เฉพาะ s3, seaweedfs)
- ห้ามเรียก `node:fs`, S3 SDK หรือ client ของ storage ตรงจากที่อื่น use-case เรียก service เท่านั้น

## ตาราง files
แถวละไฟล์ ตั้งชื่อตาม `data-design.md` entity อ้าง `files.id` ไม่เก็บ key เอง

| คอลัมน์ | ความหมาย |
| --- | --- |
| `id` | uuid สร้างในแอปก่อนเขียนไฟล์ ใช้เป็น `<fileId>` ใน key |
| `key` | key ใน storage, unique |
| `original_name` | ชื่อไฟล์ที่ผู้ใช้ตั้ง ระดับส่วนบุคคล (มักมีชื่อคน) ห้ามลง log ห้ามใช้เป็น path |
| `mime` | ชนิดที่ตรวจจาก magic bytes ไม่ใช่ค่าที่ browser ส่งมา |
| `size` | byte (bigint) |
| `sha256` | hash ของเนื้อไฟล์ต้นฉบับ ใช้ตรวจความครบ |
| `entity_type`, `entity_id` | entity ที่ไฟล์เป็นของ (`projects`, `<projectId>`) null = อัปแล้วยังไม่ผูก |
| `data_level` | ระดับข้อมูล 4 ระดับตาม `data-protection.md` ใช้ระดับสูงสุดที่ไฟล์อาจมี |
| `created_by`, `created_at` | ผู้อัปและเวลา |
| `deleted_at` | soft delete |

## key
- service สร้าง key เป็น `<entity>/<entityId>/<fileId>` (`projects/<projectId>/<fileId>`) ไม่มีชื่อไฟล์, นามสกุล หรือข้อความใดจากผู้ใช้
- ชื่อเดิมใช้แค่ใน `Content-Disposition` ตอนดาวน์โหลด (`filename*=UTF-8''<encodeURIComponent(original_name)>`)

## อัปโหลด
- allowlist ชนิดและขนาดสูงสุดต่อการใช้งาน (เช่น รูปโปรไฟล์: jpeg, png, webp ไม่เกิน 2 MB) ประกาศไว้ที่เดียวกับ use-case ตั้ง body size limit ของ Server Action ใน `next.config` ให้ไม่ต่ำกว่าค่าสูงสุดที่ใช้จริง
- ตรวจขนาดก่อนเขียน และตรวจชนิดจาก magic bytes ด้วย `file-type` (`fileTypeFromBuffer` หรือ `fileTypeFromStream`) เทียบกับ allowlist ห้ามเชื่อ `Content-Type` หรือนามสกุลจากผู้ใช้ ไฟล์ข้อความ (CSV, TXT) ที่ `file-type` ไม่รู้จักต้องอยู่ใน allowlist และ decode เป็น UTF-8 ได้ แล้วตั้ง `mime` จาก allowlist
- คำนวณ `sha256` ระหว่างเขียน
- ไฟล์ใหญ่กว่า limit ของ Server Action อัปตรงไป s3/seaweedfs ด้วย presigned URL ที่ออกหลังตรวจสิทธิ์ ผูกกับ key ที่ service สร้างและอายุสั้น สร้างแถว `files` ก่อน (ยังไม่ผูก entity) อัปเสร็จแล้ว server อ่านหัวไฟล์ตรวจ magic bytes, ขนาด และคำนวณ `sha256` ก่อนผูก entity ไม่ผ่านให้ลบ object และแถว
- ไฟล์ระดับอ่อนไหวขึ้นไปอัปผ่าน server เท่านั้น ไม่ใช้ presigned URL เพราะ storage service เข้ารหัสเนื้อไฟล์ก่อนเขียนด้วย helper กลางของ `.claude/rules/stack/data-protection.md` และ key ชุดเดียวกัน (เพิ่มฟังก์ชันแบบ Buffer ใน helper เดิม) AAD = `files.<fileId>` ตามหัวข้อ เมื่อเก็บ ของ `data-protection.md` ถอดฝั่ง server ตอนดาวน์โหลดเท่านั้น · key และ secret ของระบบ (private key, certificate) ไม่เก็บใน storage อยู่ใน secret store

## ดาวน์โหลด
- ผ่าน route handler ใต้ `src/app/api/files/[fileId]/` ที่ตรวจสิทธิ์ตาม `authz.md` ต่อ entity ที่ไฟล์ผูก (login อย่างเดียวไม่พอ) แล้ว stream จาก service หรือ redirect ไป signed URL อายุตาม `data-protection.md` ไฟล์ระดับอ่อนไหวขึ้นไป stream เท่านั้น
- header: `Content-Type` จาก `files.mime`, `Content-Disposition: attachment`, `X-Content-Type-Options: nosniff` และ `Cache-Control: no-store` เมื่อระดับอ่อนไหวขึ้นไป signed URL ตั้งค่าเดียวกันด้วย `ResponseContentDisposition` และ `ResponseContentType`
- ห้าม serve HTML, SVG, XML หรือ JavaScript ที่ผู้ใช้อัปแบบ inline (XSS ผ่านไฟล์) รูป jpeg, png, webp, gif ที่ผ่าน magic bytes แล้วแสดงแบบ `inline` ได้
- URL และ HTML มีแค่ `fileId` ไม่มี key หรือ path ของ storage แถวที่ `deleted_at` ไม่ว่างตอบ 404

## localfs
- root จาก env `STORAGE_LOCAL_ROOT` เป็น absolute path อยู่นอก `public/` และนอก repo ตรวจตอน start ว่าไม่อยู่ใต้โฟลเดอร์โปรเจกต์
- resolve path จาก key แล้วตรวจว่ายังอยู่ใต้ root (กัน path traversal)
- root อยู่ใน backup ของ server รอบเดียวกับ DB และจดวิธีกู้ใน README ของโปรเจกต์
- production ที่มีหลาย instance ใช้ s3 หรือ seaweedfs เพราะ localfs ไม่แชร์ข้ามเครื่อง

## ลบ
- ลบไฟล์ = ตั้ง `deleted_at` ดาวน์โหลดไม่ได้ทันที ลบ entity ให้ตั้ง `deleted_at` ของไฟล์ที่ผูกใน transaction เดียวกัน
- job ตามรอบลบ object จริงและแถวที่ `deleted_at` เกินรอบเก็บที่โปรเจกต์กำหนด
- job เดียวกันล้างไฟล์กำพร้า: แถวที่ไม่ผูก entity เกิน 24 ชั่วโมง และ object ใน storage ที่ไม่มีแถว `files`

## test
- test สัญญา driver ชุดเดียว (`put`/`get`/`delete`, key ที่ไม่มี) รันกับ localfs บน temp dir จริง ไม่ mock `fs` driver s3 รันชุดเดียวกันเมื่อมี S3 ที่ใช้ test ได้ (MinIO, seaweedfs)
- อัป: ไฟล์นามสกุลถูกแต่ magic bytes ผิด (`.png` ที่เป็น HTML) และไฟล์เกินขนาดถูกปฏิเสธ, key ไม่มีชื่อเดิม, key ที่มี `../` ใน localfs throw
- ดาวน์โหลด: ผู้ใช้ที่ไม่มีสิทธิ์ใน entity ไม่ได้ไฟล์, header `attachment` และ `nosniff` ครบ, ไฟล์ที่ลบแล้วได้ 404
- ไฟล์ระดับอ่อนไหว: เนื้อใน storage ไม่ตรงกับต้นฉบับ และถอดกลับได้ `sha256` เดิม
