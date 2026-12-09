# int-dev: นโยบายเข้ารหัสและปกป้องข้อมูล (PRD)

สถานะ: draft · plan: `.claude/plans/2026-12-09-int-dev-data-protection.plan.md`

## ปัญหา

มาตรฐาน INT มีกฎปกป้องข้อมูลกระจายอยู่หลายที่แต่ไม่มีกฎเข้ารหัส: ห้าม PII ใน log (wp-plugin), secret อยู่ใน Supabase Vault (supabase-auth), hash IP ด้วย `wp_salt` (wp-plugin), `/security-review` เมื่อแตะ PII ไม่มีข้อไหนบอกว่าข้อมูลระดับไหนต้องเข้ารหัส ใช้อัลกอริทึมอะไร เก็บ key ที่ไหน หรือ plan ต้องระบุอะไร agent จึงเลือกเองต่อโปรเจกต์ (pgcrypto บ้าง เก็บ plaintext บ้าง) ซึ่งเป็นช่องโหว่ OWASP Top 10:2025 A04 Cryptographic Failures และเสี่ยงต่อหน้าที่ตาม PDPA ม.37 (มาตรการรักษาความมั่นคงปลอดภัยที่เหมาะสม)

## ผู้ใช้

- agent และนักพัฒนาในโปรเจกต์ INT: ต้องรู้ว่าคอลัมน์ใหม่อยู่ระดับไหน ต้องทำอะไรกับมัน และทดสอบอย่างไร
- reviewer (`/int:verify`, `/security-review`): ต้องรู้ว่าเมื่อไหร่ต้องตรวจ A04 และตรวจอะไร
- ผู้ดูแลมาตรฐาน (หม่อน): รู้ว่า repo ที่ใช้อยู่ต้องทำอะไรเมื่ออัปเดต int-dev รุ่นนี้

## User stories

- US1: ในฐานะ agent ฉันต้องการตารางระดับข้อมูล 4 ระดับพร้อมสิ่งที่ต้องทำต่อระดับ เพื่อจัดระดับคอลัมน์ใหม่ได้โดยไม่ต้องเดา
- US2: ในฐานะ agent ในโปรเจกต์ nextjs ฉันต้องการ helper เข้ารหัสกลางตัวเดียวพร้อม test และวิธีค้นข้อมูลที่เข้ารหัส เพื่อไม่เขียน crypto เองหลายที่
- US3: ในฐานะ agent ในโปรเจกต์ supabase หรือ WordPress ฉันต้องการรู้ว่าใช้เครื่องมือของแพลตฟอร์มตัวไหน (Vault, TLS, storage, openssl, `hash_hmac`) เพื่อทำตามกฎด้วยของที่มีอยู่
- US4: ในฐานะผู้เขียน plan ฉันต้องการหัวข้อ "ระดับข้อมูล" ใน TEMPLATE เพื่อให้ analyze และ review ตรวจได้ว่าทุกคอลัมน์ใหม่ถูกจัดระดับ
- US5: ในฐานะ reviewer ฉันต้องการกฎว่าคอลัมน์ระดับอ่อนไหวหรือความลับต้อง `/security-review` ตาม skill `int:owasp-top-10` หมวด A04 เพื่อไม่พลาดการตรวจ

## Acceptance criteria

- AC1 (US1): `source/20-rules-base/data-protection.md` มีตาราง 4 ระดับ (ทั่วไป / ส่วนบุคคล / อ่อนไหว / ความลับ) พร้อมตัวอย่างและข้อบังคับต่อระดับ และครอบ transit, at rest, รหัสผ่าน/token, กุญแจ, storage/export/backup ตามข้อ 1–6 ใน Design (ข้อที่ clarify ตัดหรือปรับ บันทึกเหตุผลใน plan)
- AC2 (US2): stack nextjs บอกตำแหน่ง helper กลาง, รูปแบบ ciphertext (key id + IV + tag), blind index แบบ HMAC และ test ที่ต้องมี (round-trip, ciphertext ต่างกันทุกครั้ง, แก้ ciphertext แล้วถอดไม่ได้, ถอดด้วย key id เก่าได้หลัง rotate)
- AC3 (US3): stack supabase บอก Vault, TLS ของ connection และ storage private + signed URL · stack wp-plugin บอกการใช้ openssl (AES-256-GCM) ด้วย key จาก constant เฉพาะของ plugin และ `hash_hmac` สำหรับ blind index โดยไม่ขัดกับ `security-pii.md` เดิม (`wp_salt` ใช้กับ hash IP ตามเดิมเท่านั้น ไม่ใช้เป็น key เข้ารหัส เพราะถ้าไม่มี constant ใน `wp-config.php` WordPress สุ่มแล้วเก็บใน DB เดียวกับข้อมูล) · stack wordpress ไม่มีส่วนเพิ่ม เพราะข้อมูลที่ผู้ใช้กรอกเก็บผ่าน plugin
- AC4 (US4): `source/12-plan-template.md` มีหัวข้อ "ระดับข้อมูล" และ template ใน plugin ตรงกับ source (`diff` ใน CLAUDE.md ว่าง)
- AC5 (US5): กฎ review (`int.md` หัวข้อข้อตรวจตอน review และ/หรือ skill verify) บอกว่าคอลัมน์ระดับอ่อนไหวหรือความลับ → `/security-review` + `int:owasp-top-10` A04
- AC6: ทุกข้อที่อ้าง OWASP A04:2025, ASVS 5.0 (V11 Cryptography, V14 Data Protection, V12 Secure Communication ถ้าเกี่ยว), OWASP Cryptographic Storage / Password Storage Cheat Sheet และ PDPA ม.37 ตรวจกับต้นทางแล้ว บันทึกใน plan หัวข้อ "แหล่งอ้างอิงที่ตรวจแล้ว"
- AC7: `claude plugin validate --strict` ผ่านทั้งสองตัว, diff source/templates ว่าง, version 0.17.0 + CHANGELOG, `/int:init` วางไฟล์ใหม่ลงโปรเจกต์ได้ (กฎ base ใหม่อยู่ในรายการที่ init คัด)

## นอกขอบเขต

- แก้โค้ดใน INT-Flow, INT-Gateway หรือ repo อื่น (ผลกระทบเขียนเป็นข้อสรุปเท่านั้น ไม่มี file:line, branch หรือ commit ของ repo อื่น)
- เขียนโค้ด helper จริงหรือ package ให้ติดตั้ง (กฎบอกรูปแบบและ test ที่ต้องมี โปรเจกต์เขียนเอง)
- check อัตโนมัติว่าทุกคอลัมน์ถูกจัดระดับ
- stack event-landing (ไม่มีฟอร์มและไม่เก็บข้อมูลผู้ใช้ตาม `no-forms.md`) (ตัดสินเอง: กฎ base ครอบอยู่แล้ว HSTS เป็นหน้าที่ของ host)

## Design

ข้อเสนอที่หม่อนเห็นด้วย (ต้องยืนยันต้นทางก่อนเขียนลงกฎ):

1. ระดับข้อมูล: ทั่วไป / ส่วนบุคคล (mask, ไม่ log) / อ่อนไหว: หมวด PDPA ม.26 + เลขบัตรประชาชน, passport, บัญชีธนาคาร, บัตรเครดิต (Clarify Q1) (เข้ารหัสรายคอลัมน์) / ความลับ: รหัสผ่าน, token, key (hash หรือ Vault) · plan ต้องระบุระดับทุกคอลัมน์ใหม่ (Clarify Q4: ทุกคอลัมน์ใหม่ คอลัมน์ทั่วไปของตารางเดียวกันรวมบรรทัดเดียวได้)
2. transit: TLS 1.2+, HSTS, DB `sslmode=verify-full` (Clarify Q5: staging/production, local ยกเว้นได้)
3. at rest: พึ่ง disk/backup encryption ของแพลตฟอร์ม · ระดับอ่อนไหว = AES-256-GCM ในแอป (`node:crypto`, ไม่ใช้ pgcrypto), เก็บ key id คู่ ciphertext, ค้นด้วย blind index HMAC, helper กลางตัวเดียว
4. รหัสผ่าน: Argon2id เมื่อแอป hash เอง, token ที่ระบบออกให้ hash ก่อนเก็บ (Clarify Q2: แอป hash เองใช้ Argon2id, ใช้ library/แพลตฟอร์มให้ใช้ค่าเริ่มของมัน)
5. กุญแจ (Clarify Q3): Vault/env ที่ host inject ไม่อยู่ใน repo หรือ DB เดียวกับข้อมูล, แยกต่อ env, มีขั้นตอน rotate, ระบุผู้เข้าถึง
6. bucket private + signed URL อายุสั้น, export/backup ข้อมูลอ่อนไหวเข้ารหัสหรือ mask

วิธีใส่: `base/.claude/rules/data-protection.md` + ส่วน stack (nextjs helper + test, supabase Vault/TLS/storage, wp-plugin openssl/`hash_hmac`), TEMPLATE plan หัวข้อ "ระดับข้อมูล", review: คอลัมน์อ่อนไหว/ความลับ → `/security-review` + `int:owasp-top-10` A04 · ฐาน branch: แตกจาก PR #14 ซึ่ง merge เข้า main แล้ว 2026-12-09 (merge `origin/main` เข้ามาแล้ว) รุ่นถัดไป 0.17.0
