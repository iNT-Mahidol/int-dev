# int-dev: กฎ route path และการเก็บไฟล์ ใน stack nextjs

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2026-12-09 · ผู้ขอยืนยัน: หม่อน · Task: task_a6cf12f6cd5a

แตะ stack เดียว (nextjs) เพิ่มหัวข้อใน `app-router.md` และ rule ใหม่ `storage.md` (source + template) พร้อม version และ CHANGELOG ไม่มี migration หรือโค้ดของระบบจริง จึงเป็น M (milestone เดียว, 1 PR) effort ของ session: high เพราะกฎเก็บไฟล์เป็นเรื่อง security (สิทธิ์ดาวน์โหลด, ตรวจไฟล์ที่อัป) ตาม `agents.md`

## Intent

ปัญหา: `app-router.md` บอกแค่ว่า `src/app/` มีไฟล์ route อะไรได้บ้าง และ route group ทั้ง 4 แบบ ไม่มีกฎตั้งชื่อ URL (ภาษา, ตัวพิมพ์, พหูพจน์, dynamic segment, searchParams) โปรเจกต์จึงตั้งชื่อ route ไม่เหมือนกัน `nextjs.md` มีแค่ `STORAGE_DRIVER = localfs | s3 | seaweedfs` ไม่มีหลักการเก็บไฟล์ (key, metadata, ตรวจชนิดไฟล์, สิทธิ์ดาวน์โหลด, ลบ) แต่ละโปรเจกต์จึงเขียนเองและเสี่ยงช่องโหว่ เช่น serve ไฟล์ที่ผู้ใช้อัปแบบ inline หรือเปิด path ตรงโดยไม่ตรวจสิทธิ์

ผลที่ต้องการ: `app-router.md` มีหัวข้อ Route path และมี rule ใหม่ `stack/storage.md` ตามข้อเสนอที่หม่อนเห็นชอบในหลักการ เรื่องไฟล์ระดับอ่อนไหวหรือความลับอ้างกฎ data-protection (`stack/data-protection.md`) ไม่เขียนซ้ำ

ขอบเขต: `source/21-rules-nextjs/` และ `plugins/int/templates/stacks/nextjs/.claude/rules/stack/` (คัดตรงตัว), `nextjs.md` บรรทัด STORAGE_DRIVER ชี้ไป `storage.md`, version + CHANGELOG, ปิดหัว plan data-protection เป็น `done` (task สั่ง เมื่อ PR #15 merge แล้ว) ไม่รวม: แก้โปรเจกต์อื่น, script ตรวจอัตโนมัติ (เช่น lint route), stack supabase, wordpress

## Clarify

- ไม่มีคำถามเรื่อง scope หรือ data model: หม่อนเห็นชอบเนื้อหาในหลักการแล้ว (ข้อเสนอใน task) คำถาม design ที่เกิดตอนเขียน plan รวมไว้ใน Gate 1 questions เงื่อนไข PR #15 (int 0.17.0) ถามก่อน build

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate: ไม่เขียนโค้ดหรือแก้กฎก่อน Gate 1 | ✅ หยุดที่ Gate 1 |
| Gate: Requirements เปลี่ยนหลัง Gate 1 ต้องขอใหม่ | ✅ |
| Gate: PO ผ่าน Gate 2, คนเป็นผู้ merge, ไม่ deploy | ✅ G2-M1, PR ให้หม่อน merge, repo ไม่มี deploy |
| ขนาดงาน: ไม่แน่ใจเลือกใหญ่กว่า | ✅ M: stack เดียว ไม่มี migration หรือ auth ของระบบจริง effort high เพราะเป็นกฎ security |
| Plan: หัวข้อครบตาม TEMPLATE, บรรทัดหัวและ marker ตรงตัว | ✅ |
| Plan: Clarify ก่อน plan, ไม่มีป้าย NEEDS CLARIFICATION | ✅ |
| Plan: ทุก R# มี story, story มีทดสอบแยก, ท้าย milestone มี G2 | ✅ |
| Plan: ไม่เกิน 40 KB | ✅ |
| Plan: ติ๊ก story หลัง commit, Converge ต่อท้ายเท่านั้น | ✅ |
| คนเขียนทีละคน, ไม่สร้าง worktree เอง | ✅ worker เดียวใน worktree ที่ Orca สร้าง |
| ข้อตรวจตอน review: M review ครั้งเดียวตอนจบ | ✅ `/int:verify` ท้าย M1 รวม `/security-review` (กฎ upload/download) |
| ข้อตรวจ: ตรงกับ Requirements, ไม่มีงานนอกขอบเขต | ✅ ไม่เพิ่ม script ตรวจ route |
| ข้อตรวจ: ทำตาม rule ใน `stack/` | ✅ ทำตาม `CLAUDE.md`: แก้ source ก่อน แล้วคัด template |
| ข้อตรวจ: coverage | ✅ ไม่เกี่ยว repo เป็น Markdown/JSON ตรวจด้วย grep/diff/validate |
| Corporate Identity | ✅ ไม่เกี่ยว ไม่มี UI |
| ห้าม: push main, force push, `--no-verify`, แตะ secret | ✅ |
| ห้าม: ลดเกณฑ์ lint/coverage | ✅ ไม่แตะเกณฑ์ |
| ห้าม: อ้าง commit หรือผลรันโดยไม่ได้ดูจริง | ✅ อ้างจาก `git log`/ผลรันจริงเท่านั้น |
| ห้าม: ทำต่อเมื่อ BLOCKED | ✅ #15 ยังไม่ merge = ถาม coordinator ก่อน build |
| repo public: ไม่มี file:line, branch, commit ของ repo อื่น | ✅ กฎเขียนเป็นหลักการทั่วไป |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ❌ ถ้า Gate 1 Q1 = A จะเพิ่ม `file-type` ในโปรเจกต์ปลายทาง ดู Complexity Tracking (storage service เดียวตาม `STORAGE_DRIVER` ที่มีอยู่แล้ว) |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ตาราง metadata ไฟล์ตารางเดียว ผูก entity ด้วยคอลัมน์ ไม่ใช่ตารางต่อ entity |
| ทดสอบแบบ integration ก่อน | ✅ กฎให้ test สัญญา driver บน localfs (ของจริง ไม่ mock) |

### Complexity Tracking

| ข้อที่ไม่ผ่าน | เหตุผล | ทางที่ง่ายกว่าและเหตุที่ไม่เลือก |
| --- | --- | --- |
| `file-type` ในโปรเจกต์ปลายทาง (เฉพาะถ้า Q1 = A ถ้า B/C แถวนี้และ ❌ เป็น ✅) | ตรวจ magic bytes ของ Office/zip/PDF/รูปให้ถูกต้องต้องรู้โครงไฟล์มาก | เขียน signature เอง (Q1 B): ไม่มี dependency แต่พลาดง่ายและแต่ละโปรเจกต์เขียนต่างกัน |

## ผลกระทบต่อ data model

ไม่มี (repo นี้เป็น Markdown/JSON) กฎใหม่กำหนดตาราง metadata ไฟล์ในโปรเจกต์ปลายทาง: `files` (id, key, original_name, mime, size, sha256, entity_type, entity_id, data_level, created_by, created_at, deleted_at) ตาม `data-design.md`

## ระดับข้อมูล

ไม่มี (repo นี้ไม่มีคอลัมน์ใหม่) `files.original_name` ในโปรเจกต์ปลายทางเป็นระดับส่วนบุคคลได้ (ชื่อไฟล์มักมีชื่อคน) กฎเขียนไว้

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `source/21-rules-nextjs/app-router.md` → template | หัวข้อ `## Route path`: อังกฤษ lowercase kebab-case · collection พหูพจน์ (`/projects`, `/projects/[projectId]`, `/projects/new`, `/projects/[projectId]/edit`) · ซ้อนไม่เกิน 3 ชั้นและเฉพาะลูกที่เป็นของแม่ · ไม่มี route คำกริยาอื่นนอกจาก `new`/`edit` (ลบ, อนุมัติเป็น Server Action) · dynamic segment `[<entity>Id]` ใช้ id สุ่ม (uuid/cuid) ไม่ใช่เลขรัน · route group ไม่อยู่ใน URL จึงให้ `(admin)` มีโฟลเดอร์ `admin/` · filter/page/tab อยู่ใน searchParams ตรวจด้วย Zod · ห้ามข้อมูลส่วนบุคคลใน URL (อ้าง `data-protection.md`) · เปิด `typedRoutes` ใน `next.config` แทน href string · เปลี่ยน URL ต้องมี redirect · `api/v1/` เฉพาะผู้เรียกภายนอกและ webhook |
| R2 | `source/21-rules-nextjs/storage.md` (ใหม่) → template | frontmatter `paths` ครอบไฟล์ storage, upload และ `route.ts` · เรียกผ่าน storage service ตัวเดียว (driver ตาม `STORAGE_DRIVER`) ห้ามเรียก `fs`/S3 SDK ตรง · ตาราง `files` (หัวข้อผลกระทบต่อ data model) · key `<entity>/<entityId>/<fileId>` สร้างเอง ไม่ใช้ชื่อไฟล์ผู้ใช้ · ตรวจขนาดและชนิดจาก magic bytes ตาม allowlist (วิธีตาม Gate 1 Q1) · ไฟล์ใหญ่อัปผ่าน presigned URL แล้วตรวจหลังอัปก่อนผูก entity · ดาวน์โหลดผ่าน route ที่ตรวจสิทธิ์ (`authz.md`) แล้ว stream หรือ signed URL ≤ 5 นาที · `Content-Disposition: attachment` + `X-Content-Type-Options: nosniff` ไม่ serve HTML/SVG inline · localfs อยู่นอก `public/` และนอก repo มี backup · ลบ = soft delete + job ล้าง + ล้างไฟล์กำพร้า · ไฟล์ระดับอ่อนไหว/ความลับอ้าง `data-protection.md` (วิธีตาม Gate 1 Q2) ไม่เขียนซ้ำ · test สัญญา driver บน localfs |
| R3 | `source/21-rules-nextjs/nextjs.md` → template | บรรทัด `STORAGE_DRIVER` ชี้ไป `storage.md` · ถ้า Gate 1 Q1 = A เพิ่ม `file-type` ในรายการ Stack (การอนุมัติ Gate 1 ของมาตรฐานคือการตัดสินที่หัวข้อ Stack ต้องการ ADR ในโปรเจกต์ปลายทางไม่ต้องเขียน ADR เพิ่ม) |
| R4 | `.claude/plans/2026-12-09-int-dev-data-protection.plan.md` | บรรทัดหัวเป็น `สถานะ: done` (ทำเมื่อ PR #15 merge แล้วเท่านั้น) |
| R5 | `plugins/int/.claude-plugin/plugin.json`, `CHANGELOG.md` | bump 0.18.0 (#15 คือ 0.17.0 งานนี้ build หลัง #15 merge เท่านั้น จึงมี version เดียว) · CHANGELOG บอกกฎใหม่และจุดที่โปรเจกต์เดิมควรตรวจ (route ภาษาไทย/เลขรันใน URL, ไฟล์ใน `public/`, ไฟล์ serve inline) |

## Milestone M1: Route path และ storage

- [x] **S1 Route path ใน app-router.md** (S) (R1) ทดสอบแยก: `diff source/21-rules-nextjs/app-router.md plugins/int/templates/stacks/nextjs/.claude/rules/stack/app-router.md` ว่าง และ `for k in kebab-case '\[projectId\]' searchParams typedRoutes redirect 'api/v1' '(admin)'; do grep -c -- "$k" source/21-rules-nextjs/app-router.md; done` ทุกตัว ≥ 1 Done: diff ว่าง, ทุกคำ ≥ 1
- [x] **S2 rule storage.md** (M) (R2) ทดสอบแยก: `diff source/21-rules-nextjs/storage.md plugins/int/templates/stacks/nextjs/.claude/rules/stack/storage.md` ว่าง, `head -1 source/21-rules-nextjs/storage.md` = `---`, `for k in STORAGE_DRIVER sha256 deleted_at 'magic bytes' presigned nosniff attachment 'public/' 'data-protection.md' 'authz.md' localfs; do grep -c -- "$k" source/21-rules-nextjs/storage.md; done` ทุกตัว ≥ 1 และ `grep -c 'DATA_KEYS\|300 วินาที' source/21-rules-nextjs/storage.md` = 0 (ไม่คัดค่าของ data-protection มาซ้ำ) Done: ตามนั้น
- [x] **S3 nextjs.md ชี้ storage.md** (S) (R3) ทดสอบแยก: `grep -n 'STORAGE_DRIVER.*storage.md' source/21-rules-nextjs/nextjs.md` เจอ 1 บรรทัด และ `diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack` ว่าง Done: ตามนั้น
- [x] **S4 ปิด plan data-protection** (S) (R4) ทดสอบแยก (หลัง rebase บน main ที่มี #15): `sed -n 3p .claude/plans/2026-12-09-int-dev-data-protection.plan.md | grep -c '^สถานะ: done'` = 1 Done: 1
- [x] **S5 bump 0.18.0 และ CHANGELOG** (S) (R5) ทดสอบแยก: `claude plugin validate --strict plugins/int` และ `claude plugin validate --strict .` ผ่าน, diff ทุกคู่ในหัวข้อ Verify ของ `CLAUDE.md` (10 คำสั่ง) ว่าง, `jq -r .version plugins/int/.claude-plugin/plugin.json` = 0.18.0, `grep -c '^## 0.18.0' CHANGELOG.md` = 1 Done: ตามนั้น
- [x] **G2-M1** Gate 2: `/int:verify` (รวม `/security-review`) แล้ว PO อ่าน findings และผลรันจริง (ผ่าน หม่อน 2026-12-09 ที่ 5e5b549 รวมจุดที่ต่างจาก plan: ตาราง `file` ผูกด้วย FK จริงแทน `files` + entity_type/entity_id)

## Risks

- `typedRoutes` ต้องใช้ Next.js 15.5 ขึ้นไป (stable) โปรเจกต์เก่ากว่าเปิดไม่ได้ → กฎเขียนว่าเปิดเมื่อ Next.js ≥ 15.5 (stack กำหนด 16+ อยู่แล้วสำหรับ proxy.ts)
- โปรเจกต์ที่ route เดิมไม่ตรงกฎ (ภาษาไทย, เลขรัน) → กฎใช้กับ route ใหม่ ของเดิมเปลี่ยนเมื่อแตะพร้อม redirect, CHANGELOG บอก
- กฎ storage ซ้ำหรือขัดกับ data-protection (signed URL 300 วินาที) → storage.md อ้างหัวข้อ "ไฟล์, export และ backup" ของ `data-protection.md` ไม่คัดค่ามา S2 ตรวจด้วย grep
- presigned upload ข้ามการตรวจของ server → กฎให้ตรวจ magic bytes และขนาดหลังอัปก่อนผูก entity ไฟล์ที่ไม่ผ่านลบทิ้ง
- PR #15 ยังไม่ merge ตอน build → ไม่ build ถาม coordinator ก่อน (เงื่อนไขของ task) เพราะ R2, R4, R5 อ้าง `data-protection.md`, plan data-protection และ 0.17.0 ที่มีหลัง #15 เท่านั้น ก่อน build fetch main แล้ว rebase และตรวจว่าหัวข้อที่ storage.md อ้าง ("ไฟล์, export และ backup", At rest) ยังมีอยู่

## ตัดสินใจเอง (technical, decided)

- ตำแหน่ง storage service: `src/shared/storage/` (แบบ `src/domains/`) หรือ `src/lib/storage/` (feature folder) ขึ้นต้นด้วย `import "server-only"` แบบเดียวกับ helper crypto
- ชื่อตาราง `files` คอลัมน์ snake_case ตาม `data-design.md`, `data_level` ใช้ 4 ระดับของ `data-protection.md`
- ไม่มี script ตรวจ route อัตโนมัติในรอบนี้ (ไม่ได้ขอ) กฎอยู่ในหัวข้อเดิมของ `app-router.md` ที่บังคับด้วย `pnpm check:app-purity` เฉพาะส่วนไฟล์ route
- route คำกริยาที่ยอมรับ: `new`, `edit` เท่านั้น
- ภาษาของกฎ: ไทย ตามไฟล์ nextjs อื่น
- version: 0.18.0 ถ้า #15 merge แล้ว (#15 คือ 0.17.0)

## Gate 1 questions

1. ตรวจชนิดไฟล์จาก magic bytes ในโปรเจกต์ปลายทางใช้อะไร
   - A (แนะนำ): package `file-type` (เพิ่มในรายการ Stack ของ `nextjs.md`) รู้จักชนิดไฟล์มาก ดูแลต่อเนื่อง ไม่ต้องเขียน signature เอง
   - B: เขียนตาราง signature เองใน storage service เฉพาะชนิดใน allowlist (ไม่มี dependency แต่ต้องดูแลเองและพลาดง่ายกับ Office/zip)
   - C: ไม่กำหนดวิธี กฎบอกแค่ว่าต้องตรวจ magic bytes
2. ไฟล์ระดับอ่อนไหว/ความลับเข้ารหัสอย่างไร (`data-protection.md` ของ #15 มีเข้ารหัสรายคอลัมน์ แต่ไม่มีวิธีสำหรับเนื้อไฟล์)
   - A (แนะนำ): storage.md เขียนบรรทัดเดียวว่าเนื้อไฟล์ระดับอ่อนไหวขึ้นไปเข้ารหัสใน storage service ด้วย helper กลางและ key ชุดเดียวกัน (AAD = file id) ตามหัวข้อ At rest ของ `data-protection.md` ไฟล์ระดับนี้อัปผ่าน server เท่านั้น (ไม่ใช้ presigned) ไม่คัดตัวอย่างโค้ด
   - B: พึ่ง server-side encryption ของ bucket/disk + bucket ส่วนตัว (ง่ายแต่คนที่เข้า storage ได้อ่านไฟล์ได้ ไม่ตรงระดับ "อ่อนไหว" ของ data-protection)
   - C: ห้ามเก็บไฟล์ระดับอ่อนไหวจนกว่าจะมี ADR ของโปรเจกต์
Analyze: สะอาด 2026-12-09 (รอบ 2: HIGH รอบ 1 แก้แล้ว, MEDIUM รอบ 2 ข้อ 1 แก้, ข้อ 2 เป็นแถว constitution ที่ไม่เกี่ยว repo นี้ (Production, PRD) ไม่เพิ่ม)

### คำตอบ Gate 1

- อนุมัติ, Q1 = A (`file-type` ในรายการ Stack), Q2 = A (เข้ารหัสเนื้อไฟล์ใน storage service, ไฟล์ระดับนี้อัปผ่าน server เท่านั้น) (หม่อน 2026-12-09 ผ่าน coordinator)

## Converge 1 (M1)

ครบ 2026-12-09
