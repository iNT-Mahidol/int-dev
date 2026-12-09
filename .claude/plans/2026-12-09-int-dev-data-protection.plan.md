# int-dev: นโยบายเข้ารหัสและปกป้องข้อมูล

สถานะ: approved · ขนาด: L · อนุมัติโดย: หม่อน 2026-12-09 · ผู้ขอยืนยัน: หม่อน · Task: task_57251c40cbcb

เป็นกฎ security (crypto, key, PII) ที่ข้ามหลาย stack (base, nextjs, supabase, wordpress, wp-plugin) และแก้ TEMPLATE plan กับกฎ review ตรงกับแถว L "auth" และ "ข้ามโดเมน" effort ของ session: high (บังคับตาม `agents.md` เพราะเป็น security)

## Intent

ดู `.claude/prds/int-dev-data-protection.prd.md`

ฐาน branch: แตกจาก `pcbimon/unify-rbac-standard-nextjs` (PR #14, 0.16.0 ตอนนั้นยังไม่ merge; merge แล้ว 2026-12-09 จึง merge `origin/main` เข้ามาและแก้หัว plan unified-rbac เป็น done) เพราะงานนี้อ้าง skill `int:owasp-top-10` ที่ #14 เพิ่ม และแก้ไฟล์ชุดเดียวกัน (`plugin.json`, `CHANGELOG.md`, `int.md`, skill verify) แตกจาก main จะ conflict ทุกไฟล์นั้น รุ่นถัดไป 0.17.0 · ถ้า #14 merge ระหว่างทาง: merge `origin/main` เข้า branch นี้ (ไม่ force push) และแก้หัว plan `2026-12-09-int-dev-unified-rbac.plan.md` เป็น `สถานะ: done`

## Clarify

ถามผ่าน coordinator (msg_1ed7c3a26b19) หม่อนตอบ A ทุกข้อ และไม่ค้านเรื่องที่ตัดสินเอง (ไม่ใช้ pgcrypto, blind index HMAC + hash token, ไม่เพิ่มส่วน event-landing) ข้อเท็จจริงที่ใช้ตั้งคำถามอยู่ใน "แหล่งอ้างอิงที่ตรวจแล้ว"

- Q1: ระดับ "อ่อนไหว" กับ PDPA ม.26 (ม.26 ไม่มีเลขบัตร/passport/บัญชี) → A: ระดับ 3 รวมหมวด ม.26 ทั้งหมด + เลขบัตรประชาชน, passport, บัญชีธนาคาร, บัตรเครดิต กฎเขียนว่า "กว้างกว่า ม.26" (หม่อน 2026-12-09 ผ่าน coordinator)
- Q2: อัลกอริทึมรหัสผ่าน → A: แอปที่ hash เองใช้ Argon2id (ขั้นต่ำ m=19 MiB, t=2, p=1 ตาม OWASP Password Storage) · ใช้ auth library/แพลตฟอร์ม (Better Auth scrypt, Supabase Auth bcrypt, WordPress 6.8+ bcrypt) ให้ใช้ค่าเริ่มของมัน ห้ามเขียน hash เอง (หม่อน 2026-12-09 ผ่าน coordinator)
- Q3: ที่เก็บ key → A: ยอม env ที่ host inject จาก secret store ตอน runtime ห้ามอยู่ใน repo, ไฟล์ `.env` ที่ commit หรือ DB เดียวกับข้อมูล แยก key ต่อ env กฎบอกว่า OWASP แนะนำ KMS/Vault ให้ย้ายเมื่อแพลตฟอร์มมีให้ (หม่อน 2026-12-09 ผ่าน coordinator)
- Q4: plan ระบุระดับข้อมูล → A: ทุกคอลัมน์ใหม่หรือที่เปลี่ยนความหมายอยู่ในตาราง "ระดับข้อมูล" คอลัมน์ "ทั่วไป" ของตารางเดียวกันรวมบรรทัดเดียวได้ ไม่มีคอลัมน์ใหม่เขียน "ไม่มี" (หม่อน 2026-12-09 ผ่าน coordinator)
- Q5: DB `sslmode=verify-full` → A: บังคับใน staging/production, DB local (docker, `supabase start`) ยกเว้นได้ (หม่อน 2026-12-09 ผ่าน coordinator)

## แหล่งอ้างอิงที่ตรวจแล้ว

ตรวจกับต้นทางจริง 2026-12-09 (อ่านหน้าเว็บ/ไฟล์ต้นทาง) กฎอ้างรหัสเหล่านี้เท่านั้น ข้อที่ไม่มีต้นทางตรงเขียนในกฎว่าเป็นมาตรฐาน INT

- OWASP Top 10:2025 A04 Cryptographic Failures (top10.owasp.org): "Classify and label data", "Don't store sensitive data unnecessarily", "Encrypt all data in transit with protocols >= TLS 1.2 only", HSTS, "Always use authenticated encryption", password: "Argon2, yescrypt, scrypt or PBKDF2-HMAC-SHA-512" (bcrypt เฉพาะ legacy), "proper key management" · skill `int:owasp-top-10` `references/04-cryptographic-failures.md` ตรงกับหน้านี้
- OWASP ASVS 5.0 (`OWASP/ASVS` 5.0/en): V14 14.1.1 จัดระดับข้อมูล (L2), 14.1.2 ข้อกำหนดต่อระดับ (L2), 14.2.1 ไม่มีข้อมูลอ่อนไหวใน URL (L1), 14.2.4 log ตามระดับ (L2), 14.3.2 `Cache-Control: no-store` (L2) · V11 11.1.1 นโยบาย key ตาม NIST SP 800-57 (L2), 11.1.2 crypto inventory (L2), 11.2.2 เปลี่ยน key และเข้ารหัสใหม่ได้ (L2), 11.3.2 "AES with GCM" (L1), 11.3.3 authenticated encryption (L2), 11.3.4 IV ไม่ซ้ำต่อ key (L3), 11.4.2 รหัสผ่านใช้ KDF ที่ approved (L2) — ใน 5.0 รหัสผ่านอยู่ V11 ไม่ใช่ V6 · V12 12.1.1 TLS 1.2/1.3 (L1), 12.3.1 TLS ทุก connection รวม backend (L2), 12.3.2 client ตรวจ certificate (L2) · V6 6.5.2 lookup secret เก็บแบบ hash (L2) · ไม่มี HSTS และไม่มีข้อ backup ใน V11/V12/V14
- ASVS 5.0 V14 เพิ่ม (ตรวจรอบเดียวกัน, เพิ่มตอน converge 1): 14.2.2 ไม่ cache ข้อมูลอ่อนไหวใน server component (L2), 14.2.7 ลบข้อมูลอ่อนไหวที่หมดอายุตามรอบ (L3)
- OWASP Cryptographic Storage Cheat Sheet: AES ≥128 (ideally 256), GCM/CCM เป็นตัวแรก, ระดับ application หรือ database เลือกตาม threat model (ไม่พูดถึง pgcrypto), key ห้ามอยู่ใน code/version control, "stored in a separate location from encrypted data", ไม่แนะนำ env var, rotate โดย "Marking each item with the ID of the key", IV ไม่ซ้ำ · ไม่มีเรื่อง blind index
- OWASP Password Storage Cheat Sheet: Argon2id (m=19 MiB, t=2, p=1) > scrypt (N=2^17, r=8, p=1) > bcrypt legacy (cost ≥10, 72 bytes) > PBKDF2 (FIPS, 600,000 HMAC-SHA-256)
- OWASP TLS Cheat Sheet: default TLS 1.3 รองรับ 1.2, ปิด 1.0/1.1 · HSTS Cheat Sheet: `max-age=63072000; includeSubDomains` (preload มีผลถาวร)
- OWASP Forgot Password Cheat Sheet: token "Stored in a secure manner" อ้าง Password Storage ไม่มีข้อ hash token ตรงตัว (กฎ hash token อ้าง ASVS 6.5.2 + มาตรฐาน INT)
- PDPA พ.ร.บ. คุ้มครองข้อมูลส่วนบุคคล 2562 (คำแปลของ สคส.): ม.37(1) "appropriate security measures … in accordance with the minimum standard … announced by the Committee" ไม่ได้สั่งเข้ารหัสตรงตัว · ม.26 ข้อมูลอ่อนไหว: เชื้อชาติ, ความคิดเห็นทางการเมือง, ความเชื่อ/ศาสนา, พฤติกรรมทางเพศ, ประวัติอาชญากรรม, สุขภาพ, ความพิการ, สหภาพแรงงาน, พันธุกรรม, ชีวภาพ (ไม่มีเลขบัตร/บัญชี) · ประกาศ สคส. มาตรการรักษาความมั่นคงปลอดภัย 2565: confidentiality/integrity/availability, access control ไม่ได้สั่งอัลกอริทึม
- Better Auth email-password docs: ค่าเริ่ม scrypt, override ผ่าน `emailAndPassword.password: { hash, verify }`
- Supabase: ssl-enforcement "The strongest mode offered by Postgres is `verify-full`" CA ดาวน์โหลดจาก Database Settings · Vault "the encryption key is never stored in the database alongside the encrypted data" · Storage private bucket + `createSignedUrl(path, expiresIn)` (วินาที)
- WordPress: `wp_hash_password` ใช้ bcrypt ตั้งแต่ 6.8.0 · `wp_salt()` คืน key+salt จาก constant ใน `wp-config.php` ถ้าไม่มี constant จะสุ่มแล้วเก็บใน DB (จึงไม่ใช้ `wp_salt` เป็น key เข้ารหัส ใช้ได้กับ hash IP ตามกฎเดิม)
- Node.js `node:crypto`: authenticated mode (GCM) ใช้ `cipher.getAuthTag()` หลัง `final()` (ตัวอย่าง `aes-256-gcm` + `setAAD` ใน S5 รันจริงด้วย `node --test` บน Node 24 ผ่าน 6/6 และ test AAD fail เมื่อลบ `setAAD`)

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate 1: PO อนุมัติ plan ก่อนลงมือ | ✅ หยุดรอ ไม่แก้กฎก่อน Gate 1 (R9 เป็นหัว plan ที่หม่อนสั่งตรง ไม่ใช่กฎ) |
| Gate 2: PO อ่าน findings และผลรันจริงก่อน PR | ✅ G2-M1, G2-M2 |
| Merge: PO merge เอง agent ไม่ merge | ✅ worker เปิด PR และเฝ้า checks เท่านั้น |
| Production: agent เตรียม release ได้ คนอนุมัติและกดเอง | ✅ repo ไม่มี release/deploy |
| Requirements เปลี่ยนหลัง Gate 1 ต้องขอ Gate 1 ใหม่ | ✅ จะทำตาม |
| ขนาดงาน: ไม่แน่ใจเลือกใหญ่กว่า, เหตุผลหนึ่งบรรทัด | ✅ L (security ข้ามหลาย stack) |
| Plan: ที่เดียว `.claude/plans/`, โครง TEMPLATE ทุกหัวข้อ | ✅ |
| Plan: Clarify ไม่เกิน 5 ข้อก่อนเขียน plan | ✅ 5 ข้อ หม่อนตอบ |
| Plan: ป้าย NEEDS CLARIFICATION ไม่ค้าง | ✅ |
| Plan: R#, story โยง R# และมีทดสอบแยก, PRD เฉพาะ L | ✅ `.claude/prds/int-dev-data-protection.prd.md` |
| Plan: บรรทัดหัว `สถานะ:` ตรงตัว | ✅ |
| Plan: ผลกระทบต่อ data model มีทุก plan | ✅ |
| Plan: ติ๊ก story หลัง commit, G2 ท้าย milestone | ✅ |
| Plan: Converge ต่อท้ายอย่างเดียว | ✅ จะทำตามตอน `/int:converge` |
| Plan: plan เกิน 40 KB ย้ายไป history | ✅ ตอนนี้ต่ำกว่า 40 KB |
| คนเขียนทีละคน | ✅ worker คนเดียวบน branch นี้ |
| ข้อตรวจตอน review: ตรง Requirements, ไม่มีงานนอกขอบเขต, ไม่มี secret/PII ใน log | ✅ เอกสารล้วน ตัวอย่างไม่มี key จริง |
| ข้อตรวจตอน review: ทำตาม rule ของ stack ที่ `paths:` ตรง | ✅ ไฟล์ที่แก้เป็นกฎเอง ตรวจด้วย diff source/templates |
| ข้อตรวจตอน review: test ครอบ 80% | ✅ ไม่ได้วัด: เอกสารล้วน (มี `doctor.test.sh` ครอบการแก้ `doctor.sh`) |
| ข้อตรวจตอน review: Important = ระบบพัง ข้อมูลรั่ว ผิดนโยบาย | ✅ verify แก้ Important ก่อน Gate 2 |
| ห้ามลดความเข้มของ lint/check | ✅ ไม่แตะ check |
| อ้าง commit จาก `git log` ที่รันจริง | ✅ R9 อ้าง 99565b3, 8d3130f จาก `git log` |
| Corporate Identity | ✅ ไม่มีหน้าจอ |
| ห้าม push main/force push/--no-verify, ห้ามแตะ .env/secrets | ✅ |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ✅ ใช้ `node:crypto`, Vault, openssl ที่มีอยู่ ไม่เพิ่ม package (Argon2id เฉพาะเมื่อแอป hash เอง) |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่บังคับตารางใหม่ (blind index เป็นคอลัมน์คู่) |
| ทดสอบแบบ integration ก่อน | ✅ repo เป็น Markdown ตรวจด้วย validate, diff และ `doctor.test.sh` · กฎ nextjs บังคับ test ของ helper |

### Complexity Tracking

ไม่มี

## ผลกระทบต่อ data model

ไม่มีใน int-dev (เอกสารล้วน) · กฎใหม่มีผลกับโปรเจกต์: คอลัมน์ระดับอ่อนไหวเก็บเป็น ciphertext (text/bytea ที่มี key id) + คอลัมน์ blind index (`<col>_bidx`) เมื่อต้องค้นแบบตรงตัว ระบุใน `data-protection.md` และอ้างจาก `data-design.md` ไม่ได้ เพราะ data-design ไม่แก้ในงานนี้ ใช้ TEMPLATE หัวข้อ "ระดับข้อมูล" แทน

## ระดับข้อมูล

ไม่มี (int-dev ไม่มีตารางหรือคอลัมน์)

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `source/20-rules-base/data-protection.md` (ใหม่) → `plugins/int/templates/base/.claude/rules/data-protection.md` | (AC1, AC6) ตาราง 4 ระดับ (ทั่วไป / ส่วนบุคคล / อ่อนไหว กว้างกว่า ม.26 / ความลับ) + ข้อบังคับต่อระดับ, transit (TLS 1.2+, HSTS, DB `verify-full` ใน staging/prod), at rest (disk/backup ของแพลตฟอร์ม, อ่อนไหว = AES-256-GCM ในแอป ไม่ใช้ pgcrypto, key id คู่ ciphertext, blind index HMAC, helper กลางตัวเดียว), รหัสผ่าน (Argon2id เมื่อ hash เอง, ค่าเริ่มของ library/แพลตฟอร์ม), token ที่ระบบออก hash ก่อนเก็บ, key (secret store/Vault, ไม่อยู่ใน repo หรือ DB เดียวกัน, แยก env, rotate, ผู้เข้าถึง), storage private + signed URL สั้น, export/backup อ่อนไหวเข้ารหัสหรือ mask, ข้อมูลอ่อนไหวไม่อยู่ใน URL/log/cache · อ้าง `int:owasp-top-10` A04 และเฉพาะรหัส ASVS/OWASP/PDPA ที่อยู่ในหัวข้อ "แหล่งอ้างอิงที่ตรวจแล้ว" ของ plan นี้ (AC6) ข้อที่ไม่มีต้นทางตรงเขียนว่าเป็นมาตรฐาน INT · `paths:` ครอบ schema, migration, SQL, ADR, plan, ไฟล์ crypto |
| R2 | `source/12-plan-template.md` → `plugins/int/templates/base/.claude/plans/TEMPLATE.md` | (AC4) หัวข้อ `## ระดับข้อมูล` ใต้ "ผลกระทบต่อ data model": ตาราง ตาราง.คอลัมน์ / ระดับ / วิธีป้องกัน, คอลัมน์ทั่วไปของตารางเดียวกันรวมบรรทัดเดียว, ไม่มีคอลัมน์ใหม่เขียน "ไม่มี" |
| R3 | `int.md` (ข้อตรวจตอน review) + source/10 บรรทัดเดียวกัน, `agents.md` แถว `/security-review`, `db-reviewer.md` | (AC5) review: plan มี "ระดับข้อมูล" ครบทุกคอลัมน์ใหม่ (db-reviewer) · คอลัมน์ระดับอ่อนไหว/ความลับ, crypto หรือ key → `/security-review` ใช้ `int:owasp-top-10` A04 |
| R4 | `/int:init` และ `/int:doctor` | (AC7) init คัดไฟล์ใหม่ได้ (คัดทั้ง `templates/base` อยู่แล้ว ตรวจด้วย ls) · doctor ข้อ 1 นับ `.claude/rules/data-protection.md` (`doctor.sh`, `SKILL.md`) · source/10 tree, README และ `CLAUDE.md` Verify มี diff ของไฟล์ใหม่ |
| R5 | `source/21-rules-nextjs/data-protection.md` (ใหม่) → templates nextjs | (AC2) snippet ประกอบกฎ ไม่ใช่ helper หรือ package ที่ส่งให้ติดตั้ง: ที่อยู่ helper กลาง, `encrypt`/`decrypt`/`blindIndex` ด้วย `node:crypto` AES-256-GCM IV 12 byte สุ่มต่อครั้ง รูปแบบ `v1:<keyId>:<iv>:<tag>:<ciphertext>` base64url, keyring จาก env ต่อ key id, blind index HMAC-SHA-256 ด้วย key แยก, ถอดเฉพาะใน infrastructure/DAL ไม่ส่ง ciphertext ไป client, test ที่ต้องมี (round-trip, ciphertext ต่างกันทุกครั้ง, แก้ ciphertext/tag แล้ว throw, ถอด key id เก่าได้หลัง rotate, blind index คงที่) · รหัสผ่านผ่าน Better Auth ค่าเริ่ม · token ที่ระบบออก (API key, invite, reset ที่เขียนเอง) เก็บ SHA-256 ของ token สุ่ม ≥128 bit |
| R6 | `source/22-rules-supabase/data-access.md` (+`supabase-auth.md` ถ้าเกี่ยว) → templates supabase | (AC3) connection string ฝั่ง server `sslmode=verify-full` + CA ของโปรเจกต์ใน staging/prod, Supabase Vault (อยู่ใน DB เดียวกัน) ใช้เฉพาะ secret ที่ SQL ใช้เอง ไม่ใช่ที่เก็บ key เข้ารหัสของแอป (แก้ตาม review M1 หม่อนอนุมัติที่ G2-M1), ห้าม pgcrypto กับข้อมูลอ่อนไหว (เข้ารหัสในแอปตาม nextjs), bucket ที่มีข้อมูลส่วนบุคคลขึ้นไปเป็น private + `createSignedUrl` อายุสั้น (กำหนดค่าเริ่มใน "ตัดสินใจเอง") + RLS ของ `storage.objects` |
| R7 | `source/25-rules-wp-plugin/security-pii.md` → templates wp-plugin | (AC3) รหัสผ่านผ่าน `wp_hash_password` เท่านั้น, ข้อมูลอ่อนไหวเข้ารหัสด้วย `openssl_encrypt('aes-256-gcm')` key จาก constant เฉพาะของ plugin ใน `wp-config.php` (ไม่ใช่ `wp_salt` เพราะอาจอยู่ใน DB), blind index `hash_hmac('sha256', …)` key แยก, export ของ plugin mask/เข้ารหัสข้อมูลอ่อนไหว, คงกฎ hash IP เดิม |
| R8 | `plugin.json`, `CHANGELOG.md`, source/10 ประวัติ, README (ถ้ามีรายชื่อกฎ) | (AC7) 0.17.0 + CHANGELOG (สิ่งที่ repo ที่ init แล้วต้องตรวจ เป็นข้อสรุปทั่วไป ไม่มี file:line/branch/commit ของ repo อื่น) |
| R9 | `.claude/plans/2026-12-09-int-dev-unified-rbac.plan.md` | PR #14 merge แล้ว: merge `origin/main` (ไม่ force push) และแก้หัวเป็น `สถานะ: done` (งานดูแลจาก Intent ไม่มี AC ใน prd ทำแล้วก่อน Gate 1 ใน 99565b3 และ 8d3130f ตามคำสั่งหม่อนผ่าน coordinator, S8 ตรวจซ้ำ) |
| R10 | `source/21-rules-nextjs/data-protection.md` → templates nextjs (+ หนึ่งบรรทัดใน `source/20-rules-base/data-protection.md`) | (หม่อนขอเพิ่มหลัง G2-M1 ผ่าน coordinator msg_ac6ed881e0cd) ตาราง "ค้นหาข้อมูลที่เข้ารหัส" ตามแบบการค้น: 1 ตรงตัว → blind index HMAC, 2 บางส่วน (เช่น 4 ตัวท้าย) → คอลัมน์ masked ระดับส่วนบุคคล หรือ blind index ของส่วนนั้น, 3 ช่วง/เรียง (วันเกิด) → เก็บค่าหยาบแยก (ปีเกิด/ช่วงอายุ), 4 ค่าที่มีไม่กี่แบบ (ศาสนา, กรุ๊ปเลือด) → ห้าม blind index กรองด้วยเงื่อนไขอื่นก่อนแล้วถอดกรองในแอป, 5 ข้อความอิสระ/full-text → ทำไม่ได้ ต้องทบทวนระดับข้อมูลหรือ ADR · ห้าม deterministic/order-preserving encryption |

## Milestone M1: กฎ base, TEMPLATE และ review

- [x] **S1 กฎ base data-protection.md** (M) (R1) ทดสอบแยก: `diff source/20-rules-base/data-protection.md plugins/int/templates/base/.claude/rules/data-protection.md` ว่าง, `grep -c "A04\|owasp-top-10" source/20-rules-base/data-protection.md plugins/int/templates/base/.claude/rules/data-protection.md` ≥1 ทั้งสองไฟล์, ทุกรหัส ASVS/มาตราในไฟล์อยู่ในหัวข้อ "แหล่งอ้างอิงที่ตรวจแล้ว" (AC6, เทียบด้วย `grep -o '1[1-4]\.[0-9]\.[0-9]\|6\.5\.2\|ม\.[0-9]*'`) Done: ไฟล์ครอบข้อ 1–6 ตาม Clarify Q1–Q5
- [x] **S2 TEMPLATE หัวข้อระดับข้อมูล** (S) (R2) ทดสอบแยก: `diff source/12-plan-template.md plugins/int/templates/base/.claude/plans/TEMPLATE.md` ว่าง, `grep -n "## ระดับข้อมูล"` เจอทั้งสองไฟล์ Done: หัวข้ออยู่ใต้ "ผลกระทบต่อ data model" และ plan นี้เองมีหัวข้อนั้น
- [x] **S3 review เรียก A04** (S) (R3) ทดสอบแยก: `grep -n "A04" plugins/int/templates/base/.claude/rules/{int,agents}.md plugins/int/templates/base/.claude/agents/db-reviewer.md` และ source/10 บรรทัดข้อตรวจตอน review ตรงกับ `int.md` Done: ทุกจุดอ้าง `int:owasp-top-10` A04 และ "ระดับข้อมูล"
- [x] **S4 init/doctor/Verify รู้จักไฟล์ใหม่** (S) (R4) ทดสอบแยก: `bash plugins/int/skills/doctor/doctor.test.sh` ผ่าน, `ls plugins/int/templates/base/.claude/rules/data-protection.md` และ `grep -n 'templates/base/\.' plugins/int/skills/init/SKILL.md` (init คัดทั้ง base, AC7), `grep -n data-protection plugins/int/skills/doctor/doctor.sh plugins/int/skills/doctor/SKILL.md CLAUDE.md README.md source/10-claude-project-standard.md` เจอทุกไฟล์, `claude plugin validate --strict plugins/int` และ `.` ผ่าน Done: repo ที่ไม่มีไฟล์ใหม่ doctor รายงาน MISSING
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง

## Milestone M2: ส่วน stack และ release

- [x] **S5 nextjs helper + test** (M) (R5) ทดสอบแยก: `diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack` ว่าง, ตัวอย่างโค้ด encrypt/decrypt ในกฎรันได้จริงกับ `node -e` (round-trip, tamper throw) Done: กฎมีที่อยู่ helper, รูปแบบ ciphertext และรายการ test
- [x] **S6 supabase Vault/TLS/storage** (S) (R6) ทดสอบแยก: `diff -r source/22-rules-supabase plugins/int/templates/stacks/supabase/.claude/rules/stack/supabase` ว่าง, `grep -n "verify-full\|createSignedUrl\|Vault\|pgcrypto"` เจอ Done: ไม่ขัดกับบรรทัด Vault เดิมใน `supabase-auth.md`
- [x] **S7 wp-plugin openssl/wp_salt** (S) (R7) ทดสอบแยก: `diff -r source/25-rules-wp-plugin plugins/int/templates/stacks/wp-plugin/.claude/rules/stack` ว่าง, `php -r` ตัวอย่าง `openssl_encrypt` aes-256-gcm round-trip (ถ้ามี php ในเครื่อง ไม่มีให้เขียนว่าไม่ได้รัน) Done: กฎ hash IP เดิมยังอยู่
- [x] **S8 0.17.0 + CHANGELOG** (S) (R8, R9) ทดสอบแยก: `jq -r .version plugins/int/.claude-plugin/plugin.json` = 0.17.0, `grep -n "## 0.17.0" CHANGELOG.md`, `grep -c '"version"' .claude-plugin/marketplace.json` = 0, validate ทั้งสองผ่าน, ทุก diff ใน `CLAUDE.md` Verify ว่าง Done: CHANGELOG ไม่มี file:line/branch/commit ของ repo อื่น · `grep -m1 '^สถานะ:' .claude/plans/2026-12-09-int-dev-unified-rbac.plan.md` ขึ้นต้น `สถานะ: done`
- [x] **S9 ตารางค้นหาข้อมูลที่เข้ารหัส** (S) (R10) ทดสอบแยก: `diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack` ว่าง, `grep -n "ค้นหาข้อมูลที่เข้ารหัส\|order-preserving" source/21-rules-nextjs/data-protection.md` เจอ, ตารางมี 5 แถว, `diff` base ว่าง Done: ทั้ง 5 แบบมีวิธีและข้อห้าม
- [x] **G2-M2** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง

## Risks

- กฎ base โหลดทุก session ถ้าไม่มี `paths:` → เปลือง context → ใส่ `paths:` แบบ data-design + ไฟล์ crypto/plan และให้ TEMPLATE ชี้ไปที่กฎ
- ระดับ "อ่อนไหว" ของ INT กว้างกว่า ม.26 คนอ่านสับสนกับคำในกฎหมาย → เขียนชัดในตารางว่ากว้างกว่า ม.26 และระบุรายการ ม.26
- โปรเจกต์เดิมมีข้อมูลอ่อนไหวเป็น plaintext อยู่แล้ว → กฎบอกว่าใช้กับคอลัมน์ใหม่และที่แก้ ของเดิมจดเป็นหนี้ทำ plan แยก (แบบ "โปรเจกต์ที่มี schema เดิม" ใน data-design)
- ตัวอย่างโค้ด crypto ในกฎผิด (IV ซ้ำ, ไม่ตรวจ tag) → S5 รันตัวอย่างจริงด้วย node และ security-review ตอน verify

## ตัดสินใจเอง (technical, decided)

- ไม่ใช้ pgcrypto กับข้อมูลอ่อนไหว: key ต้องส่งเป็น parameter ใน SQL จึงอาจตกใน log หรือ `pg_stat_statements` และ DB admin ถอดได้ (OWASP ไม่ห้ามตรง เป็นมาตรฐาน INT)
- blind index HMAC-SHA-256 ด้วย key แยกจาก key เข้ารหัส และใช้เฉพาะค้นแบบตรงตัว (เป็นมาตรฐาน INT ไม่มีใน OWASP)
- token ที่ระบบออกเก็บ SHA-256 ได้ (ไม่ต้อง KDF) เพราะ token สุ่ม ≥128 bit ไม่ใช่รหัสผ่านที่คนเลือก (ASVS 6.5.2 ไม่บังคับ KDF สำหรับ secret สุ่ม)
- signed URL ค่าเริ่ม ≤ 300 วินาที เว้นแต่ plan ให้เหตุผล
- HSTS ค่า `max-age=63072000; includeSubDomains` ตาม HSTS Cheat Sheet ไม่บังคับ `preload` เพราะถอนยาก
- ชื่อไฟล์ `data-protection.md` ทั้ง base และ nextjs (คนละ path: `rules/` กับ `rules/stack/`)
- stack event-landing และ wp-theme ไม่มีส่วนเพิ่ม: static/ไม่เก็บข้อมูลผู้ใช้ กฎ base ครอบอยู่แล้ว · stack wordpress ไม่แยกไฟล์ เพราะข้อมูลอ่อนไหวเก็บผ่าน plugin
- ผลกระทบต่อ INT-Flow/INT-Gateway: ไม่อ่านโค้ด repo อื่นในงานนี้ CHANGELOG เขียนเป็นรายการตรวจทั่วไปสำหรับ repo ที่ init แล้ว (ไม่มี file:line/branch/commit)
- ฐาน branch PR #14 (ดู Intent) #14 merge แล้ว ตอนนี้ฐานคือ main

## Gate 1 questions

- G1-Q1: ส่วน nextjs เป็นไฟล์ใหม่ `stack/data-protection.md` หรือรวมใน `data.md` · A (แนะนำ) ไฟล์ใหม่ เพราะ `paths:` ต่างกัน (ไฟล์ helper + test) และ `data.md` ใช้เฉพาะ `src/domains` ผลคือโปรเจกต์ feature folder ได้กฎด้วย · B รวมใน `data.md` ผลคือโปรเจกต์ feature folder ไม่ได้กฎ

Analyze: สะอาด 2026-12-09 (รอบ 2, MEDIUM/LOW แก้แล้ว)

### คำตอบ Gate 1

- อนุมัติโดย หม่อน 2026-12-09 ผ่าน coordinator (msg_75f72ed45939) · G1-Q1 → A: ไฟล์ใหม่ `stack/data-protection.md` ใน nextjs
- PR ของ L: ตอนจบ (หม่อนสั่งผ่าน coordinator ให้ push หลังผ่าน G2-M2)

## Converge 1 (M1)

- [x] **C1 รหัส ASVS 14.2.2 และ 14.2.7 ในกฎ base อยู่ในแหล่งอ้างอิงที่ตรวจแล้ว** (R1) ทดสอบแยก: ทุกรหัสจาก `grep -o '1[1-4]\.[0-9]\.[0-9]\|6\.5\.2' source/20-rules-base/data-protection.md` อยู่ในหัวข้อ "แหล่งอ้างอิงที่ตรวจแล้ว" ของ plan และ `diff` source กับ template ว่าง

## Converge 2 (M1)

ครบ 2026-12-09

## Converge 3 (M2)

ครบ 2026-12-09

## Converge 4 (M2)

ครบ 2026-12-09
