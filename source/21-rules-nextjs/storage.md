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

## ตาราง file
ตามกฎ `data-design.md` (ชื่อเอกพจน์, FK จริง, `created_at`/`updated_at`, `created_by_id`)

| คอลัมน์ | ความหมาย |
| --- | --- |
| `id` | uuid สร้างในแอปก่อนเขียนไฟล์ ใช้เป็น `<fileId>` ใน key |
| `key` | key ใน storage รูปแบบตามหัวข้อ key, unique |
| `original_name` | ชื่อไฟล์ที่ผู้ใช้ตั้ง ระดับส่วนบุคคล (มักมีชื่อคน) ห้ามลง log ห้ามใช้เป็น path หรือใส่ใน URL |
| `mime` | ชนิดที่ตรวจจาก magic bytes ไม่ใช่ค่าที่ browser ส่งมา |
| `size` | byte (bigint) |
| `sha256` | hash ของเนื้อไฟล์ต้นฉบับ ใช้ตรวจความครบ |
| `data_level` | ระดับข้อมูล 4 ระดับตาม `data-protection.md` ใช้ระดับสูงสุดที่ไฟล์อาจมี |
| `created_by_id`, `created_at`, `updated_at` | ผู้อัปและเวลา |
| `deleted_at` | soft delete |

ผูกกับ entity ด้วย FK จริง ไม่ใช้คู่ `entity_type`/`entity_id`: ไฟล์เดียวเป็นคอลัมน์ของ entity (`user.avatar_file_id`) หลายไฟล์เป็นตาราง `<entity>_file` (`project_id`, `file_id` unique) ไฟล์ที่ไม่มี entity อ้างคือ "ยังไม่ผูก"

## key
- service สร้าง key เป็น `<domain>/<entity>/<entityId>/<fileId>` (`project/projects/<projectId>/<fileId>`) ไม่มีชื่อไฟล์, นามสกุล หรือข้อความใดจากผู้ใช้
- `<domain>` = ชื่อโฟลเดอร์ `src/domains/<domain>` ของ use-case ที่อัป (โปรเจกต์แบบ feature folder ใช้ชื่อ feature folder ที่เป็นเจ้าของ use-case นั้น) use-case ส่งเป็นค่าคงที่ในโค้ด ไม่รับจากผู้ใช้
- ไฟล์ที่อัปก่อนมี entity ใช้ `<domain>/_pending/<userId>/<fileId>` และไม่ย้าย object เมื่อผูก key จึงยังอยู่ใต้ `_pending` สถานะผูกดูจาก FK ไม่ดูจาก key
- service ตรวจรูปแบบ key ด้วย regex ของตัวเอง (เช่น `^[a-z][a-z0-9-]*/([a-z][a-z-]*|_pending)/[0-9a-f-]{36}/[0-9a-f-]{36}$`) ก่อนส่งให้ driver ทุกครั้ง
- โปรเจกต์ที่มีไฟล์ key รูปแบบเก่าอยู่แล้ว (`<entity>/<entityId>/<fileId>`, `uploads/<userId>/<fileId>`) ไม่ต้องย้ายไฟล์ ให้ service รับ regex เก่า `^[a-z-]+/[0-9a-f-]{36}/[0-9a-f-]{36}$` เพิ่มเฉพาะตอน `get` และ `delete` (ไฟล์ใหม่ใช้รูปแบบใหม่เท่านั้น) โปรเจกต์ใหม่ไม่ต้องรับรูปแบบเก่า

## อัปโหลด
- allowlist ชนิดและขนาดสูงสุดต่อการใช้งาน (เช่น รูปโปรไฟล์: jpeg, png, webp ไม่เกิน 2 MB) ประกาศไว้ที่เดียวกับ use-case ตั้ง body size limit ของ Server Action ใน `next.config` ให้ไม่ต่ำกว่าค่าสูงสุดที่ใช้จริง จำกัดจำนวนหรือขนาดรวมที่อัปได้ต่อผู้ใช้ต่อช่วงเวลา
- ตรวจขนาดก่อนเขียน (ตัดเมื่อ stream เกิน) และตรวจชนิดจาก magic bytes ด้วย `file-type` (`fileTypeFromBuffer` หรือ `fileTypeFromStream`) เทียบกับ allowlist ห้ามเชื่อ `Content-Type` หรือนามสกุลจากผู้ใช้ ไฟล์ข้อความ (CSV, TXT) ที่ `file-type` ไม่รู้จักต้องอยู่ใน allowlist และ decode เป็น UTF-8 ได้ แล้วตั้ง `mime` จาก allowlist
- รูปที่คนอื่นเห็นได้ ลบ metadata (EXIF, GPS) ก่อนเก็บ เช่น re-encode ด้วย `sharp` พร้อม `limitInputPixels` กัน decompression bomb
- คำนวณ `sha256` ระหว่างเขียน
- ผูกไฟล์กับ entity ได้เมื่อ `created_by_id` เป็นผู้เรียก, ไฟล์ยังไม่ผูก และผู้เรียกมีสิทธิ์แก้ entity นั้นตาม `authz.md` ตรวจใน use-case เดียวกับที่ผูก
- ไฟล์ใหญ่กว่า limit ของ Server Action อัปตรงไป s3/seaweedfs ด้วย presigned POST (`createPresignedPost`) ที่มีเงื่อนไข `content-length-range` และ `Content-Type` ตายตัว ออกหลังตรวจสิทธิ์ ผูกกับ key ที่ service สร้าง อายุไม่เกินที่ `data-protection.md` กำหนดให้ signed URL และห้าม log URL หรือ field ของ policy ห้ามใช้ presigned PUT เพราะจำกัดขนาดไม่ได้ สร้างแถว `file` ก่อน อัปเสร็จแล้ว server อ่านหัวไฟล์ตรวจ magic bytes, ขนาด และคำนวณ `sha256` ก่อนผูก entity ไม่ผ่านให้ลบ object และแถว
- ไฟล์ระดับอ่อนไหวขึ้นไปอัปผ่าน server เท่านั้น ไม่ใช้ presigned (ไฟล์ที่ใหญ่กว่า limit ของ Server Action ใช้ route handler ใต้ `src/app/api/files/` ที่ stream และตัดเมื่อเกินขนาด) storage service นับเป็น infrastructure ตาม `.claude/rules/stack/data-protection.md` และเข้ารหัสเนื้อไฟล์ก่อนเขียนด้วย helper กลางและ key ชุดเดียวกัน: เพิ่มคู่ฟังก์ชันแบบ Buffer ใน helper (รูปแบบค่าและ AAD เดิม ไม่แปลงเป็น UTF-8) เรียกด้วย column `"file.content"` และ rowId = `file.id` ถอดฝั่ง server ตอนดาวน์โหลดเท่านั้น · key และ secret ของระบบ (private key, certificate) ไม่เก็บใน storage อยู่ใน secret store

## ดาวน์โหลด
- ผ่าน route handler ใต้ `src/app/api/files/[fileId]/` ที่ตรวจสิทธิ์ตาม `authz.md` ต่อ entity ที่ไฟล์ผูก (login อย่างเดียวไม่พอ) ไฟล์ที่ยังไม่ผูกโหลดได้เฉพาะ `created_by_id` ไม่มีสิทธิ์, ไม่พบ หรือลบแล้ว (`deleted_at` ไม่ว่าง) ตอบ 404 เหมือนกัน ตาม NOT_FOUND ของ `actions.md` route นี้ส่ง stream ตอนสำเร็จ ส่วน error ยังใช้ `toResponse(result)`
- header ของ stream: `Content-Type` จาก `file.mime`, `Content-Disposition: attachment; filename="<ชื่อ ASCII สำรอง>"; filename*=UTF-8''<ชื่อเดิม encode แบบ RFC 5987>` (`encodeURIComponent` แล้ว encode `'()*` เพิ่ม), `X-Content-Type-Options: nosniff`, `Content-Security-Policy: default-src 'none'; sandbox` และ `Cache-Control: no-store` เมื่อระดับอ่อนไหวขึ้นไป
- `attachment` เสมอ ยกเว้นรูป jpeg, png, webp, gif ที่ผ่าน magic bytes แล้วใช้ `inline` ได้ ห้าม serve HTML, SVG, XML หรือ JavaScript ที่ผู้ใช้อัปแบบ inline (XSS ผ่านไฟล์)
- signed URL ใช้กับไฟล์ระดับทั่วไปที่ s3/seaweedfs เท่านั้น ระดับส่วนบุคคลขึ้นไป stream (ชื่อเดิมเป็นข้อมูลส่วนบุคคลจึงห้ามอยู่ใน query string) ตั้ง `ResponseContentDisposition` ด้วยชื่อกลาง `<fileId>.<นามสกุล>`, `ResponseContentType` และ `ResponseCacheControl` ได้ แต่ตั้ง `nosniff` ไม่ได้ จึงใช้กับชนิดใน allowlist ที่ไม่ใช่ข้อความหรือ markup เท่านั้น response redirect ไป signed URL มี `Cache-Control: no-store` และ `Referrer-Policy: no-referrer` และห้าม log `Location`
- URL และ HTML มีแค่ `fileId` ไม่มี key หรือ path ของ storage

## localfs
- ไฟล์อยู่ที่ `STORAGE_LOCAL_ROOT/<key>` (s3 และ seaweedfs ใช้ key รูปแบบเดียวกัน) เช่น
  ```text
  STORAGE_LOCAL_ROOT/
  ├── project/
  │   ├── projects/<projectId>/<fileId>
  │   └── _pending/<userId>/<fileId>
  └── identity/
      └── users/<userId>/<fileId>
  ```
- root จาก env `STORAGE_LOCAL_ROOT` เป็น absolute path อยู่นอก `public/` และนอก repo ตรวจตอน start ว่าไม่อยู่ใต้โฟลเดอร์โปรเจกต์
- resolve path จาก key แล้วตรวจด้วย `path.relative(root, p)` (ห้ามขึ้นต้นด้วย `..` หรือเป็น absolute) และ `realpath` (กัน symlink) ว่ายังอยู่ใต้ root (กัน path traversal)
- root อยู่ใน backup ของ server รอบเดียวกับ DB และจดวิธีกู้ใน README ของโปรเจกต์
- production ที่มีหลาย instance ใช้ s3 หรือ seaweedfs เพราะ localfs ไม่แชร์ข้ามเครื่อง

## ลบ
- ลบไฟล์ = ตั้ง `deleted_at` ดาวน์โหลดไม่ได้ทันที ลบ entity ให้ตั้ง `deleted_at` ของไฟล์ที่ผูกใน transaction เดียวกัน
- job ตามรอบลบ object จริงและแถวที่ `deleted_at` เกินรอบเก็บที่โปรเจกต์กำหนด
- job เดียวกันล้างไฟล์กำพร้า: แถวที่ยังไม่ผูก entity เกิน 24 ชั่วโมง และ object ใน storage ที่ไม่มีแถว `file`

## test
- test สัญญา driver ชุดเดียว (`put`/`get`/`delete`, key ที่ไม่มี) รันกับ localfs บน temp dir จริง ไม่ mock `fs` driver s3 รันชุดเดียวกันเมื่อมี S3 ที่ใช้ test ได้ (MinIO, seaweedfs)
- อัป: ไฟล์นามสกุลถูกแต่ magic bytes ผิด (`.png` ที่เป็น HTML) และไฟล์เกินขนาดถูกปฏิเสธ, key ไม่มีชื่อเดิม, key เป็น `<domain>/<entity>/<entityId>/<fileId>` หรือ `<domain>/_pending/<userId>/<fileId>`, key ที่มี `../` หรือไม่ตรงรูปแบบ throw (โปรเจกต์ที่รับรูปแบบเก่า: ไฟล์เก่ายัง `get` และ `delete` ได้ แต่ `put` ด้วยรูปแบบเก่า throw), ผูกไฟล์ของคนอื่นหรือไฟล์ที่ผูกแล้วไม่ได้
- ดาวน์โหลด: ผู้ใช้ที่ไม่มีสิทธิ์ใน entity และไฟล์ที่ลบแล้วได้ 404, header `attachment`, `nosniff` และ CSP ครบ
- ไฟล์ระดับอ่อนไหว: เนื้อใน storage ไม่ตรงกับต้นฉบับ และถอดกลับได้ `sha256` เดิม
