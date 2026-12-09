# int-dev: มาตรฐาน RBAC เดียวสำหรับ stack nextjs และ supabase (PRD)

สถานะ: draft · plan: `.claude/plans/2026-12-09-int-dev-unified-rbac.plan.md`

## ปัญหา

กฎสิทธิ์สองชุดขัดกัน (OPEN-QUESTIONS #19): `source/22-rules-supabase/rbac.md` ให้ role และ grant เป็นแถวใน DB ส่วน `source/21-rules-nextjs/authz.md` ให้ตาราง role→permission อยู่ใน `permissions.ts` และ DB เก็บแค่ user↔role โปรเจกต์ที่ติดตั้งทั้งสอง stack (เช่น INT-Gateway) ได้กฎที่ทำตามพร้อมกันไม่ได้ และทั้งสองชุดยังไม่ครอบเรื่อง scope ของ grant, การกันยกสิทธิ์, การตัด session, audit ของ FORBIDDEN และ SoD

## ผู้ใช้

- agent และนักพัฒนาในโปรเจกต์ INT ที่ใช้ stack nextjs, supabase หรือทั้งสอง: ต้องรู้ว่าสิทธิ์ประกาศที่ไหน ตรวจที่ไหน และทดสอบอย่างไร
- super admin ของระบบ: สร้าง role และกำหนด grant ได้โดยไม่ต้อง deploy
- ผู้ดูแลมาตรฐาน (หม่อน): รู้ว่า repo ที่ใช้อยู่ต้องย้ายอะไรเมื่ออัปเดต int-dev รุ่นนี้

## User stories

- US1: ในฐานะ agent ในโปรเจกต์ที่ติดตั้ง nextjs + supabase ฉันต้องการกฎ RBAC ชุดเดียวที่ไม่ขัดกัน เพื่อเขียนโค้ดสิทธิ์ได้โดยไม่ต้องเลือกว่าจะทำตามไฟล์ไหน
- US2: ในฐานะ super admin ฉันต้องการสร้าง role และ grant ใน DB ได้เอง เพื่อไม่ต้องรอ deploy
- US3: ในฐานะ agent ฉันต้องการรู้ว่าต้องตรวจสิทธิ์ชั้นไหน (use-case/DAL, server action, RLS) และชั้นไหนไม่นับ (middleware, UI) เพื่อไม่ให้มีทางเลี่ยงการตรวจ
- US4: ในฐานะ agent ฉันต้องการ checklist กับดัก RLS และ test matrix ที่ต้องมี เพื่อรู้ว่างานสิทธิ์เสร็จจริง
- US5: ในฐานะผู้ดูแลมาตรฐาน ฉันต้องการรายงานว่า INT-Flow และ INT-Gateway ทำ RBAC แบบไหนอยู่และจุดที่ไม่ตรงกฎใหม่ เป็นข้อมูลอ้างอิง
- US6: ในฐานะ agent ในโปรเจกต์ INT ฉันต้องการ skill OWASP Top 10:2025 ตอน review security เพื่อตรวจตามหมวดมาตรฐานโดยไม่ต้องติดตั้งเอง

## Acceptance criteria

- AC1 (US1): กฎ RBAC หลักอยู่ที่ `source/21-rules-nextjs/authz.md` ที่เดียว ไฟล์ของ supabase อ้างถึงกันโดยไม่มีประโยคที่ขัดกัน (ตรวจด้วยการอ่าน diff และ grep `permissions.ts` ว่าไม่บอกให้เก็บ role→permission ในโค้ด) และ templates ตรงกับ source (`diff -r` ใน CLAUDE.md ว่าง)
- AC2 (US2): กฎบอกว่า permission ประกาศในโค้ด (`PERMISSIONS`) ส่วน role และ grant เป็นแถวใน DB, super-admin-only มาจากโค้ด, role ใหม่ไม่ต้องแก้โค้ด
- AC3 (US3): กฎระบุชั้นที่ต้องตรวจ (can() ใน use-case/DAL, server action เป็น public API, RLS authorize() เมื่อใช้ supabase) และบอกว่า middleware/proxy และ UI ไม่นับเป็นการป้องกัน
- AC4 (US3): กฎครอบข้อ 3–10 ใน Design ตามที่หม่อนตอบใน clarify (ข้อที่ไม่บังคับเขียนเป็นข้อแนะนำหรือตัดออกพร้อมเหตุผลใน plan)
- AC5 (US4): มี checklist กับดัก RLS และ test matrix (allowed/forbidden ต่อ permission + RLS db test) และเอกสาร permission matrix และ `/security-review` เมื่อแก้ authz
- AC6 (US5): plan มีหัวข้อผลกระทบ (ข้อมูลอ้างอิงเท่านั้น ไม่สร้างงานให้ project ใด)ต่อ INT-Flow และ INT-Gateway ที่ได้จากการอ่านโค้ดจริง (ไม่แก้ไฟล์ใน repo เหล่านั้น)
- AC7: ทุกข้อในกฎที่อ้าง OWASP, ASVS v5, Next.js, Supabase หรือ NIST ตรวจกับเอกสารต้นทางแล้ว และ `claude plugin validate --strict` ผ่านทั้งสองตัว
- AC8: OPEN-QUESTIONS #19 ปิด, version bump + CHANGELOG
- AC9 (US6): `plugins/int/skills/owasp-top-10/` มีไฟล์ตรงกับต้นทางที่ commit ที่ล็อก (ตรวจด้วย diff กับ `gh api`), มี `ATTRIBUTION.md` ระบุชื่องาน ผู้สร้าง ต้นทาง commit และ CC BY-SA 4.0 พร้อมลิงก์ license (ข้อ 3(a)(1)(C) ของ CC BY-SA 4.0 ยอมให้อ้าง license ด้วย URI), README บอกวิธีอัปเดต, `validate --strict` ผ่าน และ skill verify กับกฎ review อ้าง skill นี้

## ขอบเขตเพิ่ม

- แก้บรรทัดหัว plan `2026-12-09-int-dev-modern-web-guidance.plan.md` เป็น `สถานะ: done` (PR #13 merged แล้ว หม่อนสั่งในคำขอเดียวกัน)

## นอกขอบเขต

- แก้โค้ดใน INT-Flow, INT-Gateway หรือ repo อื่น (งานย้ายเป็นงานแยก)
- เขียน check อัตโนมัติว่าทุก use-case เรียก can()
- stack wordpress, wp-plugin, wp-theme, event-landing

## Design

ข้อเสนอที่หม่อนเห็นด้วย (ที่มา: OWASP Authorization Cheat Sheet, OWASP ASVS v5 V8, Next.js authentication guide/DAL, CVE-2025-29927, Supabase custom-claims RBAC + RLS docs, Better Auth dynamicAccessControl, NIST RBAC SoD) ต้องยืนยันต้นทางก่อนเขียนลงกฎ:

1. permission ประกาศในโค้ด (`PERMISSIONS`), role + grant อยู่ใน DB, super admin สร้าง role ได้โดยไม่ deploy
2. ตรวจ can() ใน use-case/DAL, server action = public API, RLS authorize() อีกชั้น; middleware/UI ไม่นับเป็นการป้องกัน
3. deny by default, ตรวจ permission ไม่ใช่ชื่อ role, super-admin-only มาจากโค้ด
4. authorize()/can() อ่าน grant จาก DB ทุก request ไม่เชื่อ role ใน JWT (ASVS 8.3.2), cache แค่ต่อ request
5. grant มี scope (หน่วยงาน/unit/org), ทุก RLS policy กรอง scope (ASVS 8.4.1)
6. กันยกสิทธิ์: ให้ได้เฉพาะสิทธิ์ที่ผู้ให้มี, แก้ grant ตัวเองไม่ได้
7. record-level/ownership policy หลัง can() (ASVS 8.2.2)
8. ปิด user = revoke ทุก session + ตรวจ status ทุก request, เปลี่ยน role ไม่ต้องตัด session (แก้ตาม clarify Q4)
9. audit ทั้งการเปลี่ยนสิทธิ์และ FORBIDDEN
10. SoD: maker ≠ checker ในระบบที่มีอนุมัติ

เพิ่ม: checklist กับดัก RLS (view `security_invoker`, service role key, `user_metadata`, `to authenticated`, index คอลัมน์ที่ policy กรอง), test matrix + allowed/forbidden + RLS db test, เอกสาร permission matrix, `/security-review` เมื่อแก้ authz

คำตอบ clarify (รายละเอียดใน plan `## Clarify`): กฎกลางคือ `authz.md` ใน stack nextjs ไฟล์เดียว (คงชื่อเดิม), RLS บังคับเฉพาะตารางที่เข้าผ่าน supabase-js, scope บังคับเมื่อมีหลายหน่วยงาน, ปิด user = revoke session, audit การเปลี่ยนสิทธิ์ลงตาราง + FORBIDDEN ลง log, SoD บังคับเฉพาะระบบที่มี flow อนุมัติ

เพิ่มขอบเขต (หม่อนสั่งผ่าน coordinator 2026-12-09, US6/AC9): skill `owasp-top-10` จาก microsoft/hve-core ให้ทุก repo ที่ใช้ plugin int ได้ใช้ และให้ `/int:verify` กับ `/security-review` อ้าง

