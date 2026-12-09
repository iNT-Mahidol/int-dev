# int-dev: นโยบายเข้ารหัสและปกป้องข้อมูล

สถานะ: draft · ขนาด: L · อนุมัติโดย: <PO> <วันที่> · ผู้ขอยืนยัน: หม่อน · Task: task_57251c40cbcb

เป็นกฎ security (crypto, key, PII) ที่ข้ามหลาย stack (base, nextjs, supabase, wordpress, wp-plugin) และแก้ TEMPLATE plan กับกฎ review ตรงกับแถว L "auth" และ "ข้ามโดเมน" effort ของ session: high (บังคับตาม `agents.md` เพราะเป็น security)

## Intent

ดู `.claude/prds/int-dev-data-protection.prd.md`

ฐาน branch: แตกจาก `pcbimon/unify-rbac-standard-nextjs` (PR #14, 0.16.0 ยังไม่ merge) เพราะงานนี้อ้าง skill `int:owasp-top-10` ที่ #14 เพิ่ม และแก้ไฟล์ชุดเดียวกัน (`plugin.json`, `CHANGELOG.md`, `int.md`, skill verify) แตกจาก main จะ conflict ทุกไฟล์นั้น รุ่นถัดไป 0.17.0 · ถ้า #14 merge ระหว่างทาง: merge `origin/main` เข้า branch นี้ (ไม่ force push) และแก้หัว plan `2026-12-09-int-dev-unified-rbac.plan.md` เป็น `สถานะ: done`

## Clarify

ถามผ่าน coordinator (msg_1ed7c3a26b19) coordinator หยุดโดยไม่ตอบ worker เลือกข้อที่แนะนำทุกข้อ หม่อนแก้ได้ที่ Gate 1 ข้อเท็จจริงที่ใช้ตั้งคำถามอยู่ใน "แหล่งอ้างอิงที่ตรวจแล้ว"

- Q1: ระดับ "อ่อนไหว" กับ PDPA ม.26 (ม.26 ไม่มีเลขบัตร/passport/บัญชี) → A: ระดับ 3 รวมหมวด ม.26 ทั้งหมด + เลขบัตรประชาชน, passport, บัญชีธนาคาร, บัตรเครดิต กฎเขียนว่า "กว้างกว่า ม.26" (worker ตัดสินตามที่แนะนำ 2026-12-09, รอหม่อนยืนยันที่ Gate 1)
- Q2: อัลกอริทึมรหัสผ่าน → A: แอปที่ hash เองใช้ Argon2id (ขั้นต่ำ m=19 MiB, t=2, p=1 ตาม OWASP Password Storage) · ใช้ auth library/แพลตฟอร์ม (Better Auth scrypt, Supabase Auth bcrypt, WordPress 6.8+ bcrypt) ให้ใช้ค่าเริ่มของมัน ห้ามเขียน hash เอง (worker ตัดสินตามที่แนะนำ 2026-12-09, รอหม่อนยืนยันที่ Gate 1)
- Q3: ที่เก็บ key → A: ยอม env ที่ host inject จาก secret store ตอน runtime ห้ามอยู่ใน repo, ไฟล์ `.env` ที่ commit หรือ DB เดียวกับข้อมูล แยก key ต่อ env กฎบอกว่า OWASP แนะนำ KMS/Vault ให้ย้ายเมื่อแพลตฟอร์มมีให้ (worker ตัดสินตามที่แนะนำ 2026-12-09, รอหม่อนยืนยันที่ Gate 1)
- Q4: plan ระบุระดับข้อมูล → A: ทุกคอลัมน์ใหม่หรือที่เปลี่ยนความหมายอยู่ในตาราง "ระดับข้อมูล" คอลัมน์ "ทั่วไป" ของตารางเดียวกันรวมบรรทัดเดียวได้ ไม่มีคอลัมน์ใหม่เขียน "ไม่มี" (worker ตัดสินตามที่แนะนำ 2026-12-09, รอหม่อนยืนยันที่ Gate 1)
- Q5: DB `sslmode=verify-full` → A: บังคับใน staging/production, DB local (docker, `supabase start`) ยกเว้นได้ (worker ตัดสินตามที่แนะนำ 2026-12-09, รอหม่อนยืนยันที่ Gate 1)
