# int-dev: ให้โปรเจกต์ที่ใช้มาตรฐาน INT ได้ skill modern-web-guidance ของ Google Chrome

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2026-12-09 · ผู้ขอยืนยัน: หม่อน · Task: task_93a32d8ef847

เพิ่ม dependency ภายนอกให้ทุกโปรเจกต์ และต้องตัดสินเรื่อง process (ติดตั้งแบบไหน, อัปเดตยังไง, ยอมให้ agent รัน `npx @latest` ไหม) ตรงกับแถว M "อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process" ไม่ข้ามโดเมนและไม่มี migration effort ของ session: high (บังคับตาม `agents.md` เพราะเป็น integration ภายนอกและมีประเด็น security ของ supply chain)

## Intent

ปัญหา: agent ในโปรเจกต์ INT เขียน HTML/CSS/JS ฝั่ง client ตามความรู้ใน training ที่อาจล้าสมัย Google Chrome ออก skill `modern-web-guidance` (Apache-2.0, v1.0.4, 7 ธ.ค. 2026) ที่รวม guide ของ web platform สมัยใหม่ไว้ 240 ไฟล์ แต่ตอนนี้ไม่มีโปรเจกต์ INT ไหนได้ skill นี้

ข้อเท็จจริงที่ตรวจแล้ว:
- ต้นทาง `GoogleChrome/modern-web-guidance` เป็น Claude Code marketplace อยู่แล้ว (`.claude-plugin/marketplace.json` ชื่อ `googlechrome`, plugin `modern-web-guidance` source `./`) plugin เดียวได้ทั้ง skill `modern-web-guidance` และ `chrome-extensions`
- `SKILL.md` สั่งให้ agent รัน `npx -y modern-web-guidance@latest search|retrieve` ทุกครั้งที่ทำงานหน้าเว็บ ต้องต่อเน็ต ต้องมี Node 22 ขึ้นไป และไม่ล็อกเวอร์ชัน แพ็กเกจ npm `modern-web-guidance@1.0.4` build จาก repo `-src` และมี `modern-web.mjs` เป็น bin (ใน repo นี้เป็น markdown ล้วน ตัว script อยู่ใน npm เท่านั้น)
- License Apache-2.0 ไม่มีไฟล์ NOTICE vendor ได้ถ้าคัด LICENSE ไปด้วยและเขียนกำกับไฟล์ที่เราแก้ (มาตรา 4)
- มาตรฐานมีแบบอย่างอยู่แล้ว: `templates/base/.claude/settings.json` เปิด `superpowers@claude-plugins-official` และ `int@int-dev` ผ่าน `enabledPlugins` + `extraKnownMarketplaces` และ `merge-settings.sh` ของ init รวมให้

ผลที่ต้องการ: โปรเจกต์ที่รัน `/int:init` (ครั้งแรกหรือรันซ้ำ) ได้ skill modern-web-guidance ตามขอบเขตที่หม่อนเลือก วิธีอัปเดตเวอร์ชันชัดเจน และความเสี่ยงของ `npx @latest` ถูกจัดการตามที่หม่อนตัดสิน

ขอบเขต: `plugins/int/templates/` (settings.json ของ base หรือ stack), `plugins/int/skills/init` (merge-settings.sh และ SKILL.md ถ้าต้องบังคับ key ใหม่), `plugins/int/skills/doctor` ถ้าต้องตรวจ, `source/` ที่เกี่ยว, README, version + CHANGELOG ไม่รวม: แก้ต้นทางของ Google, repo `-src`, การติดตั้งในโปรเจกต์จริง (ทำเองเมื่อแต่ละโปรเจกต์รัน `/int:init`)

## Clarify

Q1 หม่อนตอบผ่าน coordinator ส่วน Q2–Q4 หม่อนตอบหลัง Gate 1 รอบแรก (task_033698f97e7b)

- Q1: ติดตั้งแบบไหน → A: เปิด plugin ของ Google ผ่าน `extraKnownMarketplaces` + `enabledPlugins` ใน `templates/base/.claude/settings.json` แบบเดียวกับ superpowers ไม่ vendor ไฟล์ (B vendor ทำให้ repo โต 2.6 MB ต่อรอบและต้องคัดเอง, C `npx skills add` ทำให้แต่ละโปรเจกต์ได้คนละเวอร์ชัน) (หม่อน 2026-12-09 ผ่าน coordinator)
- Q2: ทุก repo หรือเฉพาะ repo ที่มีหน้าเว็บ → A: ทุก repo (อยู่ใน base) เพราะ description ของ skill บอกเองว่าไม่เรียกกับงาน backend, infra และ tooling และ stack ไม่มี settings.json ของตัวเอง repo ที่ไม่มีหน้าเว็บตั้ง `false` ได้และ init เคารพค่านั้น (หม่อน 2026-12-09 ผ่าน coordinator)
- Q3: เอา chrome-extensions ด้วยไหม → A: ได้มาด้วยและไม่ต้องทำอะไร เพราะเป็น plugin เดียวกัน แยกเปิดทีละ skill ไม่ได้ (ตามแบบที่ใช้กับ superpowers) และเรียกเฉพาะงานสร้าง Chrome extension (หม่อน 2026-12-09 ผ่าน coordinator)
- Q4: อัปเดตเวอร์ชันอย่างไร และยอม `npx @latest` ไหม → C: ล็อกเฉพาะ marketplace `googlechrome` (tag `v1.0.4` หรือ sha ถ้า Claude Code รับ) ส่วนคำสั่ง npx ใช้ `modern-web-guidance@latest` ตามต้นทาง ไม่มีกฎบังคับเลขเวอร์ชัน และ allow ใน settings ตรงกับ `@latest` อัปเดตโดยเปลี่ยน ref ใน template ใน int-dev release เดียวแล้วโปรเจกต์รัน `/int:init` (หม่อน 2026-12-09 ผ่าน coordinator)
- License: ตรวจแล้ว Apache-2.0 (`gh api repos/GoogleChrome/modern-web-guidance` และ `npm view modern-web-guidance license`) ไม่มี NOTICE vendor ได้ถ้าคัด LICENSE ไปด้วยและเขียนกำกับไฟล์ที่แก้ แต่ตาม Q1=A ไม่ได้ vendor จึงไม่มีภาระเรื่อง license ใน int-dev

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate: ไม่เขียนโค้ดก่อน Gate 1 | ✅ หยุดที่ Gate 1 |
| Gate: Requirements เปลี่ยนหลัง Gate 1 ต้องขอใหม่ | ✅ Q4 ได้ C ต่างจากที่แนะนำ แก้ R1, R3, R5 แล้ว analyze ใหม่ก่อนขอ Gate 1 อีกครั้ง |
| Gate: PO ผ่าน Gate 2 | ✅ หยุดที่ G2-M1 |
| Gate: คนเป็นผู้ merge | ✅ PR ให้หม่อน merge |
| Gate: ไม่ deploy production | ✅ repo นี้ไม่มี deploy |
| ขนาดงาน: ไม่แน่ใจเลือกใหญ่กว่า | ✅ M (dependency + process) ไม่ใช่ S เพราะต้องตัดสินหลายเรื่อง |
| Plan: ที่เก็บ `.claude/plans/<date>-<slug>.plan.md` ครบทุกหัวข้อของ TEMPLATE | ✅ |
| Plan: บรรทัดหัว `สถานะ:` ตรงตัว | ✅ |
| Plan: Constitution check และ Complexity Tracking | ✅ ข้อ ❌ มีแถวใน Complexity Tracking |
| Plan: ไม่เกิน 40 KB | ✅ ราว 20 KB |
| Plan: Clarify ถามก่อนเขียน plan | ✅ Q1–Q4 หม่อนตอบแล้ว |
| Plan: มีผลกระทบต่อ data model | ✅ "ไม่มี" |
| Plan: ไม่มีป้าย NEEDS CLARIFICATION ค้าง | ✅ |
| Plan: ทุก R# มี story, story มีทดสอบแยก, ท้าย milestone มี G2 | ✅ |
| Plan: รูปแบบบรรทัด story, ติ๊กหลัง commit, Converge ต่อท้ายเท่านั้น | ✅ |
| Plan: marker ภาษาไทยคัดตรงตัว | ✅ |
| Plan: ขอ Gate 1 ได้เมื่อ analyze สะอาด | ✅ ขอหลัง `Analyze: สะอาด` |
| คนเขียนทีละคน | ✅ worker เดียว branch เดียว |
| ข้อตรวจตอน review | ✅ review ครั้งเดียวตอนจบ (M) |
| ข้อตรวจ: coverage | ✅ ไม่ได้วัด: repo เป็น Markdown/JSON + shell script ไม่มีเครื่องมือวัด coverage ทดสอบด้วย integration test ของ script ทุกกรณีใน R2, R4 แทน |
| Corporate Identity | ✅ ไม่เกี่ยว (ไม่มี UI) |
| ห้าม: push main, force push, `--no-verify`, แตะ secret, deploy | ✅ |
| ห้าม: ลดหรือปิด lint/check | ✅ เพิ่ม case ใน test ไม่ลบ |
| ห้าม: อ้าง commit หรือผลรันโดยไม่ได้ดูจริง | ✅ อ้าง tag/SHA จาก `gh api` ที่รันแล้ว |
| ห้าม: ทำต่อเมื่อ BLOCKED | ✅ S1 หยุดถามถ้า Claude Code ไม่รับการล็อกเวอร์ชัน |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น | ❌ เพิ่ม dependency ภายนอก 1 ตัว (ตามที่หม่อนสั่ง) ดู Complexity Tracking |
| ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` | ✅ ไม่มีตาราง |
| ทดสอบแบบ integration ก่อน | ✅ `merge-settings.test.sh` และ `doctor.test.sh` รัน script จริงบนไฟล์ชั่วคราว |

### Complexity Tracking

| ข้อที่ไม่ผ่าน | เหตุผล | ทางที่ง่ายกว่าและเหตุที่ไม่เลือก |
| --- | --- | --- |
| dependency ใหม่ `modern-web-guidance@googlechrome` | หม่อนสั่งให้ทุก repo INT ได้ skill นี้ | ไม่เพิ่ม: ขัดกับคำสั่ง; vendor: ดู Q1 |

## ผลกระทบต่อ data model

ไม่มี

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `plugins/int/templates/base/.claude/settings.json` | เพิ่ม `extraKnownMarketplaces.googlechrome` = `{"source":{"source":"github","repo":"GoogleChrome/modern-web-guidance", <ล็อก>}}` โดย `<ล็อก>` = `"ref":"583b65a74d801452949eee62242c1e432b804b1e"` (commit ของ tag v1.0.4) S1 พบว่า marketplace source ของ Claude Code ไม่มี key `sha` แต่ `ref` รับ commit id เต็ม 40 ตัวและ "holds the marketplace at that commit: refreshes and auto-updates do not move it" (schema ใน Claude Code 2.1.336) จึงได้ผลเท่ากับล็อก sha, `enabledPlugins["modern-web-guidance@googlechrome"]: true` และ `permissions.allow` `Bash(npx -y modern-web-guidance@latest *)`, `Bash(pnpx modern-web-guidance@latest *)` (ตามที่ SKILL.md ของต้นทางแนะนำให้ allowlist เฉพาะคำสั่งนี้ ไม่ใช่ `npx *`) |
| R2 | `plugins/int/skills/init/merge-settings.sh`, `merge-settings.test.sh`, `init/SKILL.md` | รวม settings แล้ว `extraKnownMarketplaces.googlechrome` เป็นค่าของ template เสมอ (ref ใหม่ถึงโปรเจกต์ตอนรัน init ซ้ำ) ถ้าค่าเดิมต่างให้พิมพ์ `WARN modern-web ...` ส่วน `enabledPlugins["modern-web-guidance@googlechrome"]` ใช้ค่าของโปรเจกต์ถ้ามี (`false` คงไว้) ไม่มีจึงเป็น `true` SKILL.md บอกกติกานี้และ kind `modern-web` ในรายการ WARN |
| R3 | `plugins/int/templates/base/.claude/rules/int.md`, `source/10-claude-project-standard.md` | แถว Build ของ "เครื่องมือตามเฟส" เพิ่ม `modern-web-guidance` (HTML/CSS/JS ฝั่ง client) และ bullet: ทำตาม SKILL.md ของ skill (รัน `modern-web-guidance@latest` ผ่าน npx/pnpx), ไม่มีเน็ตหรือ Node < 22 ให้ทำต่อโดยไม่ใช้ guide และบอกในสรุป, repo ที่ไม่มีหน้าเว็บตั้ง `false` ได้ source/10 เพิ่มแถวในตาราง plugin (บรรทัด ~336) และแถว Build ให้ตรงกัน |
| R4 | `plugins/int/skills/doctor/doctor.sh`, `doctor.test.sh`, `doctor/SKILL.md` | doctor พิมพ์ค่า `enabledPlugins["modern-web-guidance@googlechrome"]` และ `extraKnownMarketplaces.googlechrome` ทั้ง object (ครอบทั้ง `sha` และ `ref`) SKILL.md: ไม่มี key → ⚠️ รัน `/int:init`, `false` → ✅ ปิดเอง, object ไม่ตรงกับ `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/settings.json` (doctor.sh อ่านไฟล์นั้นด้วย `jq` แล้วพิมพ์ทั้งสองค่า) → ⚠️ รัน `/int:init` |
| R5 | `README.md`, `plugins/int/.claude-plugin/plugin.json`, `CHANGELOG.md` | README บอกว่าได้ modern-web-guidance, วิธีปิด (`false`), ความเสี่ยงของ `@latest` (ล็อก marketplace ด้วย commit id จึงไม่มีข้อจำกัดเรื่อง tag ย้าย) และขั้นอัปเดตเวอร์ชันในหัวข้อ "ออกเวอร์ชันใหม่" (เปลี่ยน `ref` ใน template เป็น commit id ของ tag ใหม่ ใน release เดียว ส่วนแพ็กเกจ npm ตามล่าสุดเองเพราะใช้ `@latest`) bump 0.15.0 พร้อม entry |

## Milestone M1: modern-web-guidance ใน base

- [x] **S1 settings ของ template** (S) (R1) ทดสอบแยก: (1) `jq -e '(.extraKnownMarketplaces.googlechrome.source.ref == "583b65a74d801452949eee62242c1e432b804b1e") and .enabledPlugins["modern-web-guidance@googlechrome"] == true and (.permissions.allow | index("Bash(npx -y modern-web-guidance@latest *)") and index("Bash(pnpx modern-web-guidance@latest *)"))' plugins/int/templates/base/.claude/settings.json` (2) ตรวจด้วยมือ ต้องต่อเน็ต: สร้าง git repo ชั่วคราวใน scratchpad คัด settings.json นี้ไปเป็น `.claude/settings.json` แล้วรัน `claude plugin install modern-web-guidance@googlechrome --scope local` ในนั้น และ `claude plugin list --json` เห็น `modern-web-guidance@googlechrome` version 1.0.4 แล้ว uninstall และ `claude plugin marketplace remove googlechrome` เพื่อคืนเครื่อง Done: jq ผ่านและ (2) ได้ 1.0.4 (ไม่รับ `sha` ให้เปลี่ยนเป็น `ref` แล้วตรวจซ้ำ ไม่รับทั้งคู่ ติดหน้าถามความเชื่อถือ หรือ install ไม่ได้ด้วยเหตุอื่น ให้เขียน `BLOCKED:` แล้วหยุดถาม)
- [x] **S2 init รวม settings** (S) (R2) ทดสอบแยก: `bash plugins/int/skills/init/merge-settings.test.sh` มี case ใหม่: ไม่มี key → ได้ marketplace + `true`; มี `false` → คง `false`; ref เก่า → ได้ ref ใหม่และมี `WARN modern-web` Done: ไม่มี FAIL
- [x] **S3 กฎใน int.md และ source/10** (S) (R3) ทดสอบแยก: `grep -n 'modern-web-guidance' plugins/int/templates/base/.claude/rules/int.md` เจอแถว Build และ bullet, `grep -c 'modern-web-guidance' source/10-claude-project-standard.md` ≥ 3 (แถว Build, bullet, ตาราง plugin) และ `grep -n '1\.0\.4' plugins/int/templates/base/.claude/rules/int.md` ไม่เจอ (ไม่มีกฎล็อกเลข npx) Done: ตามที่คาด
- [x] **S4 doctor** (S) (R4) ทดสอบแยก: `bash plugins/int/skills/doctor/doctor.test.sh` มี case: ไม่มี key → `modern-web=null`, `false` → `modern-web=false`, ล็อกเก่า (`sha` หรือ `ref` ต่าง) → พิมพ์ค่าของโปรเจกต์และของ template ที่ต่างกัน Done: ไม่มี FAIL
- [x] **S5 README, bump 0.15.0** (S) (R5) ทดสอบแยก: `claude plugin validate --strict plugins/int` และ `.` ผ่าน, diff ทุกคู่ใน CLAUDE.md ว่าง, README หัวข้อ "ออกเวอร์ชันใหม่" มีขั้นเปลี่ยนล็อกของ `googlechrome`, `grep -n 'modern-web-guidance@googlechrome": false' README.md` เจอ (วิธีปิด), `grep -n '@latest' README.md` เจอในบรรทัดความเสี่ยง supply chain, `jq -r .version plugins/int/.claude-plugin/plugin.json` = 0.15.0, CHANGELOG มี 0.15.0 Done: ผ่านทั้งหมด
- [x] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง (ผ่าน หม่อน 2026-12-09 ที่ 3ab592f)

## Risks

- npm package `modern-web-guidance` ถูกเปลี่ยนหรือถูกยึด (supply chain) → หม่อนเลือกยอมรับ (Q4=C) เพราะ agent รัน `@latest` ตามต้นทาง ทุกเครื่องได้โค้ดใหม่ทันทีที่ publish โดยไม่ผ่าน int-dev ข้อที่ช่วยได้: allow เฉพาะชื่อแพ็กเกจนี้ (ไม่ใช่ `npx *`) และ README บอกความเสี่ยงนี้ตรงๆ
- Claude Code ไม่รับ `ref` ใน marketplace source → S1 ตรวจจริงก่อน ถ้าไม่ได้ให้หยุดถาม (ทางเลือก: ไม่ล็อก ref และล็อกเฉพาะ npx)
- tag `v1.0.4` ที่ต้นทางย้ายได้ → ปิดแล้วใน S1: ล็อกด้วย commit id `583b65a` ใน `ref` ซึ่ง refresh และ auto-update ไม่ขยับ
- ต้นทางเปลี่ยนชื่อ marketplace หรือ plugin → doctor เตือน ref/key หาย และ CHANGELOG ของ int-dev เป็นจุดอัปเดต
- เครื่องที่ไม่มีเน็ตหรือ Node < 22 → กฎบอกให้ทำต่อโดยไม่ใช้ guide

## ตัดสินใจเอง (technical, decided)

- version 0.15.0 (เพิ่ม dependency ให้ทุกโปรเจกต์) ตามแบบที่ bump minor ทุกรอบ
- ชื่อ key `googlechrome` ตาม `name` ใน `.claude-plugin/marketplace.json` ของต้นทาง (ต้องตรง ไม่งั้น `modern-web-guidance@googlechrome` หาไม่เจอ)
- allow ทั้ง `npx -y …@latest *` และ `pnpx …@latest *` เพราะ SKILL.md บอกให้ใช้ `pnpx` เมื่อมี pnpm (โปรเจกต์ INT ส่วนใหญ่ใช้ pnpm)
- ไม่บังคับ `enabledPlugins` เป็น `true` แบบ superpowers เพราะ repo ที่ไม่มีหน้าเว็บมีเหตุผลที่จะปิด
- บังคับ marketplace entry เป็นค่าของ template เพื่อให้ ref ใหม่ถึงโปรเจกต์ ($t * $p เดิมให้ค่าของโปรเจกต์ชนะ ref จะค้างที่เดิม)

## Gate 1 questions

ไม่มีคำถาม design ใหม่ ขออนุมัติ plan ที่แก้ตามคำตอบ Q2–Q4

Analyze: สะอาด 2026-12-09 (รอบ 2 หลังแก้ Q4=C: MEDIUM/LOW 8 ข้อแก้แล้ว: A1 แยกแถว constitution, A2 jq ของ S1 ครอบ allow และ sha, A3 grep README ของ S5, A4 ล็อกอย่างเดียว sha หรือ ref, A5 doctor เทียบทั้ง object, A6 ✅ แถว coverage, A7 บันทึก Gate 1 รอบ 1, A8 BLOCKED ใน S1)


### คำตอบ Gate 1

- รอบ 1: ตีกลับ ให้ตอบ Q2–Q4 แล้วแก้ plan (Q4=C) และ analyze ใหม่ (หม่อน 2026-12-09 ผ่าน coordinator)
- รอบ 2: อนุมัติ ตามที่แก้ใน eca5168 (หม่อน 2026-12-09 ผ่าน coordinator)

## Converge 1 (M1)

ครบ 2026-12-09
