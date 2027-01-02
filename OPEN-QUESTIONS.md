# Open Questions

จุดที่ข้อมูลขัดกันหรือไม่พอ พร้อมทางที่เลือกไว้ก่อน ให้ Product Owner ปิดทีละข้อ

| # | เรื่อง | ที่มา | ทางที่เลือกไว้ก่อน |
| --- | --- | --- | --- |
| 3 | lefthook ตัวอย่างใช้ `pnpm test:coverage` แต่ AGENTS.md ใช้ `pnpm test` ทั้งที่บอกว่าเป็นคำสั่งชุดเดียวกัน | `source/10` Quality gate, `21-rules-nextjs/testing.md` | ใช้ `{{TEST_CMD}}` ค่าเริ่มต้น `pnpm test` เพราะ `testing.md` ระบุว่า coverage threshold อยู่ใน c8 |
| 4 | `actions.md` อ้าง "Golden reference ใน AGENTS.md" แต่ source ไม่มีเนื้อหานี้ | `21-rules-nextjs/actions.md` | ไม่แต่งเพิ่ม ต้องเติมใน AGENTS.md ของแต่ละระบบ หรือแก้ rule |
| 5 | `DESIGN.md` อ้าง `tokens.css`, `components/src/*` และ `bundle.js` ซึ่งไม่อยู่ใน source | `30-design-int/DESIGN.md` | คัดเฉพาะ DESIGN.md และ design-tokens.json ตามคำขอ ต้องหาแหล่งของไฟล์เหล่านี้ |
| 15 | grep หาคำว่า ECC ทั้ง repo เจอไฟล์ที่ต้องมีคำนี้จริง | คำขอ | grep โดยยกเว้นส่วน migrate ของ skill doctor และ init, ประวัติใน `source/10`, `CHANGELOG.md` และ `int-dev-source-2026-11-09/` |
| 16 | ชื่อ deploy ใน deny คือ `pnpm deploy:prod` แต่ source ให้เปลี่ยนตามระบบ | `source/10` | init เตือนในสรุปให้ปรับ `.claude/settings.json` ตามคำสั่งจริง |
| 17 | `nextjs.md` มีหัวข้อ "ยังไม่ได้ตัดสิน" (env schema, cache, naming, timezone/พ.ศ., logging/PDPA, git workflow, deployment/migration, lint/format) | `21-rules-nextjs/nextjs.md` | ไม่ตัดสินแทน คัด verbatim |
| 19 | `/code-review` และ `/security-review` เป็นคำสั่งที่มากับ Claude Code พฤติกรรมเปลี่ยนตามเวอร์ชัน CLI | 0.6.0 | ข้อตรวจอยู่ใน `rules/int.md` ที่โหลดทุก session ถ้าเครื่องไหนไม่มีคำสั่ง ให้ general-purpose ใน context ใหม่รีวิวตามหัวข้อ "ข้อตรวจตอน review" แทน |
| 20 | `22-rules-supabase/data-access.md` ใช้ path `src/**/queries.ts`, `mutations.ts` ไม่ใช่ `src/domains/**/infrastructure` ของ nextjs | S10 | คงไว้ตามที่มา แก้ `paths:` เมื่อมีโปรเจกต์ nextjs+supabase ตัวแรกที่ใช้ layout ของ nextjs |
| 21 | deny `.env` แบบแยกชื่อไม่ครอบชื่อที่ไม่รู้จัก (เช่น `.env.mymode`) และไม่ครอบ secret นอกรูป `.env` (`wp-config.php`, `.dev.vars`, `auth.json`) ส่วน `.env-*` `.env_*` กัน template ชื่อ `.env-example` `.env_sample` ไปด้วย | S21 security review | คงรายการไว้ (ถ้า deny `.env*` ทั้งหมดจะอ่าน `.env.example` ไม่ได้) ใช้ sandbox และ hook เป็นด่านหลัง เพิ่ม deny `wp-config.php` ใน stack wordpress เมื่อ PO ตกลง และให้ตั้งชื่อ template ว่า `.env.example` เท่านั้น |
| 22 | INT-Flow ขอให้ `nextjs.md` เขียน `STORAGE_DRIVER` เป็น "อย่างน้อยหนึ่งใน" localfs, s3, seaweedfs | INT-Flow alignment plan C3b | ยังไม่แก้ ให้ PO ตัดสิน INT-Flow ใช้ localfs อย่างเดียวไปก่อน |
| 23 | INT-Flow ขอให้ "เอง" ใน `data.md` (ห้ามรัน migrate deploy เอง) หมายถึงฐานข้อมูลที่ใช้ร่วมกัน และยอมให้ agent migrate ฐานข้อมูลแยกที่ทิ้งได้ | INT-Flow alignment plan C4 | คงกฎเดิม agent ห้ามรัน migrate deploy ทุกกรณี จนกว่า PO ตัดสิน |
| 25 | `components.md` ให้ shadcn อยู่ `shared/ui/primitives/` ห้ามแก้ไฟล์ที่ generate และให้แก้ใน wrapper แต่ `DESIGN.md` (INT System Standard) ให้คัดไป `components/ui/`, `components/int/`, `components/lib/` ซึ่งเป็น shadcn ที่แก้แล้ว | 0.19.0 `nextjs-rbac` | skill ทำตาม `DESIGN.md` เพราะ INT System Standard อยู่เหนือ `DESIGN.md` ของโปรเจกต์ใน Corporate Identity ให้ PO ตัดสินว่าจะแก้ `components.md` ให้ตรงหรือให้มาตรฐานย้าย path |
| 26 | INT System Standard รุ่นปัจจุบัน: focus ring ไม่แสดงกับ Tailwind v4 (`outline-none` คู่ `focus-visible:outline-2`), type ไม่ผ่าน React 19 (`form-dialog`, `dropdown-menu`, `select`, `tabs`), ไม่มี RadioGroup, Alert, date picker, `ConfirmDialog` ปิดทันทีที่กดยืนยัน (ไม่มี pending และเหตุผลที่กรอกหายเมื่อ server ตอบ error) | 0.19.0 `nextjs-rbac` | skill บอกวิธีแก้ในโปรเจกต์ไปก่อน ต้องส่งกลับเจ้าของมาตรฐาน |
| 24 | เงินใน `data-design.md` เป็น `decimal(14,2)` แต่ handbook ของ INT Database Hub (v0.2) ล็อก `numeric(15,2)` | 0.14.0 | ใช้ `decimal(14,2)` ตามมาตรฐาน (รับยอดได้ถึงราว 9.9 แสนล้านบาท เกินยอดของ INT มาก) ให้ PO ยืนยัน แล้วแก้ handbook ของ Hub ให้ตรง |
| 29 | `components.md` อ้าง `check:datetime-format` และ `data-model.md` เสนอ `check:prisma-naming` แต่สคริปต์ชุดกลางยังไม่มีสองตัวนี้ | 0.26.0 | โปรเจกต์ที่มีใส่ใน `extraChecks` ของ `int-checks.config.mjs` ไปก่อน เพิ่มเข้าชุดกลางเมื่อมีสเปกที่ตรวจได้ |
| 30 | สำเนา `DESIGN.md` คัดมาเมื่อ 6 พ.ย. 2026 ยังไม่มีส่วนเว็บภายในและน้ำเสียงใหม่ของ INT System Standard repo ที่เปิดลิงก์มาตรฐานไม่ได้จะเห็นรุ่นเก่า | `source/30-design-int/DESIGN.md`, 0.33.0 | `ux-writing.md` มีหมวดน้ำเสียงแล้ว ส่วน `DESIGN.md` ยังคงเดิม ต้องคัดรุ่นใหม่ใน release ของตัวเอง เพราะกระทบทุกหน้าจอ |
| 31 | `claude plugin update --scope project` (และ `local`) เลือก entry แรกของ repo เดียวกันใน `installed_plugins.json` ไม่ใช่ entry ของโฟลเดอร์ที่รัน ถ้า repo นั้นไม่มี entry จะไปอัปเดต entry ของ repo อื่น | Claude Code 2.1.357 | README ให้ `uninstall --keep-data` แล้ว `install` ในโฟลเดอร์นั้น และ doctor ข้อ 2 พิมพ์ `ENTRY-BEHIND` ตรวจซ้ำเมื่อ Claude Code ออกรุ่นใหม่ |

## ปิดแล้ว

| # | เรื่อง | เหตุที่ปิด |
| --- | --- | --- |
| 28 | ตารางชั้นใน `domains.md` ห้าม infrastructure/ import application/ แต่ adapter ต้อง import port ที่ use-case ประกาศไว้เพื่อ implement | 0.27.0 PO เลือกให้ infrastructure/ import ไฟล์ port (`application/use-cases/ports`) ได้ ไฟล์ port เป็นสัญญาอย่างเดียว `check:domain-boundary` ตรวจทั้งสองข้อ |
| 27 | script ของ `pnpm check:*` อยู่ในแต่ละโปรเจกต์ int-dev มีแต่สเปกในกฎ แต่ละ repo ต้องแก้ script เองและอาจตรวจไม่เหมือนกัน | 0.26.0 plugin มีสคริปต์ชุดกลางใน `scripts/int-checks/` ที่ `/int:init` วางให้และ `/int:doctor` ตรวจว่าตรงกับ plugin ค่าของแต่ละโปรเจกต์อยู่ใน `int-checks.config.mjs` |
| 9 | `permissions.allow` ผูกกับ pnpm (`pnpm check:*`, `pnpm test *`, `pnpm build`) แต่บาง stack ไม่ใช้ pnpm | 0.5.0 ย้าย allow ของ pnpm ไปไว้ใน `stack.json` ของแต่ละ stack base เหลือแค่ git กับ `Read(./.env.example)` |
| 14 | lefthook ผูกกับ pnpm และต้องรัน `pnpm add -D lefthook --allow-build=lefthook` ก่อน `pnpm install` ไม่เช่นนั้น `prepare` fail | 0.5.0 ทุก stack ยังใช้ pnpm (wp-theme, wp-plugin ใช้กับ e2e และ build) ลำดับติดตั้งในสรุปของ init ใช้ได้ทุก stack ถ้ามี stack ที่ไม่มี pnpm ให้เปิดข้อใหม่ |
| 1 | `source/10` บอกว่า INT ไม่เขียน skill ของตัวเอง แต่ plugin มี 2 skill | 0.4.0 แก้หลักการข้อ 5 ใน `source/10` เป็น "แต่ละโปรเจกต์เก็บเฉพาะมาตรฐานของตัวเอง" |
| 2 | CLAUDE.md 6 หัวข้อ กับ AGENTS.md ตาม source | Product Owner เลือกตาม source: CLAUDE.md มี `@AGENTS.md` + Subagents + Session |
| 6 | `source/10` อ้าง "แท็บ Profile" ที่ไม่อยู่ใน source | ใช้ `21-rules-nextjs/nextjs.md` เป็น Profile ของ stack |
| 7 | marketplace ของ ECC ใน source ต่างจากที่เครื่องใช้ | 0.4.0 เอา ECC ออกทั้งหมด |
| 8 | deny กันแค่ `Read(.env)` ไม่กัน Edit/Write | 0.4.0 เพิ่ม `Edit` ของ `.env` และ `secrets/` ใน source และ template (กฎ `Edit` ครอบทุก tool ที่แก้ไฟล์ จึงไม่ต้องมี `Write`) |
| 10 | ขนาด S ไม่มี plan แต่หัว plan มีช่องขนาด S | 0.4.0 เขียนตารางขนาดใหม่ใน `source/10` และ `rules/int.md` |
| 11 | "บรรทัด Complexity" ไม่มีใน template ของ plan | ใช้ช่อง `ขนาด` ในบรรทัดหัว plan |
| 12 | สถานะ `approved` กับ "อนุมัติ" | doctor ตรวจทั้งสองคำ |
| 13 | ไฟล์ของ ck ใน gitignore | 0.4.0 เอา ck ออกทั้งหมด |
| 18 | deny `Read(./.env.*)` ชนะ allow `Read(./.env.example)` | S21: เปลี่ยนเป็นรายการ deny แยกชื่อ (`**/.env`, `**/.env.local*`, `**/.env.prod*` ฯลฯ) ทดสอบด้วย `claude -p` แล้ว อ่าน `.env.example` ได้ ไฟล์อื่นถูกกัน |
