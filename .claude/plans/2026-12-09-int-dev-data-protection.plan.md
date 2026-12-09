# int-dev: นโยบายเข้ารหัสและปกป้องข้อมูล

สถานะ: draft · ขนาด: L · อนุมัติโดย: <PO> <วันที่> · ผู้ขอยืนยัน: หม่อน · Task: task_57251c40cbcb

เป็นกฎ security (crypto, key, PII) ที่ข้ามหลาย stack (base, nextjs, supabase, wordpress, wp-plugin) และแก้ TEMPLATE plan กับกฎ review ตรงกับแถว L "auth" และ "ข้ามโดเมน" effort ของ session: high (บังคับตาม `agents.md` เพราะเป็น security)

## Intent

ดู `.claude/prds/int-dev-data-protection.prd.md`

ฐาน branch: แตกจาก `pcbimon/unify-rbac-standard-nextjs` (PR #14, 0.16.0 ยังไม่ merge) เพราะงานนี้อ้าง skill `int:owasp-top-10` ที่ #14 เพิ่ม และแก้ไฟล์ชุดเดียวกัน (`plugin.json`, `CHANGELOG.md`, `int.md`, skill verify) แตกจาก main จะ conflict ทุกไฟล์นั้น รุ่นถัดไป 0.17.0 · ถ้า #14 merge ระหว่างทาง: merge `origin/main` เข้า branch นี้ (ไม่ force push) และแก้หัว plan `2026-12-09-int-dev-unified-rbac.plan.md` เป็น `สถานะ: done`
