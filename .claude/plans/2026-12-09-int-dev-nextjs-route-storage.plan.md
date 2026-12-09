# int-dev: กฎ route path และการเก็บไฟล์ ใน stack nextjs

สถานะ: draft · ขนาด: M · อนุมัติโดย: - · ผู้ขอยืนยัน: หม่อน · Task: task_a6cf12f6cd5a

แตะ stack เดียว (nextjs) เพิ่มหัวข้อใน `app-router.md` และ rule ใหม่ `storage.md` (source + template) พร้อม version และ CHANGELOG ไม่มี migration หรือโค้ดของระบบจริง จึงเป็น M (milestone เดียว, 1 PR) effort ของ session: high เพราะกฎเก็บไฟล์เป็นเรื่อง security (สิทธิ์ดาวน์โหลด, ตรวจไฟล์ที่อัป) ตาม `agents.md`

## Intent

ปัญหา: `app-router.md` บอกแค่ว่า `src/app/` มีไฟล์ route อะไรได้บ้าง และ route group ทั้ง 4 แบบ ไม่มีกฎตั้งชื่อ URL (ภาษา, ตัวพิมพ์, พหูพจน์, dynamic segment, searchParams) โปรเจกต์จึงตั้งชื่อ route ไม่เหมือนกัน `nextjs.md` มีแค่ `STORAGE_DRIVER = localfs | s3 | seaweedfs` ไม่มีหลักการเก็บไฟล์ (key, metadata, ตรวจชนิดไฟล์, สิทธิ์ดาวน์โหลด, ลบ) แต่ละโปรเจกต์จึงเขียนเองและเสี่ยงช่องโหว่ เช่น serve ไฟล์ที่ผู้ใช้อัปแบบ inline หรือเปิด path ตรงโดยไม่ตรวจสิทธิ์

ผลที่ต้องการ: `app-router.md` มีหัวข้อ Route path และมี rule ใหม่ `stack/storage.md` ตามข้อเสนอที่หม่อนเห็นชอบในหลักการ เรื่องไฟล์ระดับอ่อนไหวหรือความลับอ้างกฎ data-protection (`stack/data-protection.md`) ไม่เขียนซ้ำ

ขอบเขต: `source/21-rules-nextjs/` และ `plugins/int/templates/stacks/nextjs/.claude/rules/stack/` (คัดตรงตัว), `nextjs.md` บรรทัด STORAGE_DRIVER ชี้ไป `storage.md`, version + CHANGELOG ไม่รวม: แก้โปรเจกต์อื่น, script ตรวจอัตโนมัติ (เช่น lint route), stack supabase, wordpress

## Clarify

- ไม่มีคำถามเรื่อง scope หรือ data model: หม่อนเห็นชอบเนื้อหาในหลักการแล้ว (ข้อเสนอใน task) คำถาม design ที่เกิดตอนเขียน plan รวมไว้ใน Gate 1 questions เงื่อนไข PR #15 (int 0.17.0) ถามก่อน build
