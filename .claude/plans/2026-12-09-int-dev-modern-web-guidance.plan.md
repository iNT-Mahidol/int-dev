# int-dev: ให้โปรเจกต์ที่ใช้มาตรฐาน INT ได้ skill modern-web-guidance ของ Google Chrome

สถานะ: draft · ขนาด: M · อนุมัติโดย: <PO> <วันที่> · ผู้ขอยืนยัน: หม่อน · Task: task_93a32d8ef847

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

Q1 หม่อนตอบผ่าน coordinator ข้อที่เหลือถามทีละข้อ ข้อที่ยังเขียนว่า "รอยืนยัน" คือคำตอบที่แนะนำ จนกว่าจะได้คำตอบจริง

- Q1: ติดตั้งแบบไหน → A: เปิด plugin ของ Google ผ่าน `extraKnownMarketplaces` + `enabledPlugins` ใน `templates/base/.claude/settings.json` แบบเดียวกับ superpowers ไม่ vendor ไฟล์ (B vendor ทำให้ repo โต 2.6 MB ต่อรอบและต้องคัดเอง, C `npx skills add` ทำให้แต่ละโปรเจกต์ได้คนละเวอร์ชัน) (หม่อน 2026-12-09 ผ่าน coordinator)
- Q2: ทุก repo หรือเฉพาะ repo ที่มีหน้าเว็บ → A: ทุก repo (อยู่ใน base) เพราะ description ของ skill บอกเองว่าไม่เรียกกับงาน backend, infra และ tooling และ stack ไม่มี settings.json ของตัวเอง repo ที่ไม่มีหน้าเว็บตั้ง `false` ได้และ init เคารพค่านั้น (worker ตามที่แนะนำ 2026-12-09 รอยืนยัน)
- Q3: เอา chrome-extensions ด้วยไหม → A: ได้มาด้วยและไม่ต้องทำอะไร เพราะเป็น plugin เดียวกัน แยกเปิดทีละ skill ไม่ได้ (ตามแบบที่ใช้กับ superpowers) และเรียกเฉพาะงานสร้าง Chrome extension (worker ตามที่แนะนำ 2026-12-09 รอยืนยัน)
- Q4: อัปเดตเวอร์ชันอย่างไร และยอม `npx @latest` ไหม → A: ล็อกทั้งสองที่ marketplace ใช้ `ref: v1.0.4` และกฎใน `int.md` สั่งให้รัน `npx -y modern-web-guidance@1.0.4` แทน `@latest` โดย allow เฉพาะคำสั่งที่ล็อกเวอร์ชัน (`@latest` ไม่อยู่ใน allow จึงต้องขออนุญาตทุกครั้ง) อัปเดตโดยเปลี่ยนเลขทั้งสามที่ใน int-dev release เดียว แล้วโปรเจกต์รัน `/int:init` (worker ตามที่แนะนำ 2026-12-09 รอยืนยัน)
- License: ตรวจแล้ว Apache-2.0 (`gh api repos/GoogleChrome/modern-web-guidance` และ `npm view modern-web-guidance license`) ไม่มี NOTICE vendor ได้ถ้าคัด LICENSE ไปด้วยและเขียนกำกับไฟล์ที่แก้ แต่ตาม Q1=A ไม่ได้ vendor จึงไม่มีภาระเรื่อง license ใน int-dev

## Constitution check

| กฎ (`int.md`) | ผล |
| --- | --- |
| Gate: ไม่เขียนโค้ดก่อน Gate 1 | ✅ หยุดที่ Gate 1 |
| Gate: Requirements เปลี่ยนหลัง Gate 1 ต้องขอใหม่ | ✅ ถ้าหม่อนตอบ Q2–Q4 ต่างจากที่แนะนำ แก้ R# แล้ว analyze ใหม่ก่อนอนุมัติ |
| Gate: PO ผ่าน Gate 2, คนเป็นผู้ merge, ไม่ deploy production | ✅ PR ให้หม่อน merge, repo นี้ไม่มี deploy |
| ขนาดงาน: ไม่แน่ใจเลือกใหญ่กว่า | ✅ M (dependency + process) ไม่ใช่ S เพราะต้องตัดสินหลายเรื่อง |
| Plan: Clarify ถามก่อนเขียน plan | ✅ Q1 หม่อนตอบ, Q2–Q4 ถามแล้ว coordinator ไม่ตอบ ใช้ที่แนะนำและขอยืนยันที่ Gate 1 |
| Plan: มีผลกระทบต่อ data model | ✅ "ไม่มี" |
| Plan: ไม่มีป้าย NEEDS CLARIFICATION ค้าง | ✅ |
| Plan: ทุก R# มี story, story มีทดสอบแยก, ท้าย milestone มี G2 | ✅ |
| Plan: รูปแบบบรรทัด story, ติ๊กหลัง commit, Converge ต่อท้ายเท่านั้น | ✅ |
| Plan: marker ภาษาไทยคัดตรงตัว | ✅ |
| Plan: ขอ Gate 1 ได้เมื่อ analyze สะอาด | ✅ ขอหลัง `Analyze: สะอาด` |
| คนเขียนทีละคน | ✅ worker เดียว branch เดียว |
| ข้อตรวจตอน review | ✅ review ครั้งเดียวตอนจบ (M) |
| ข้อตรวจ: coverage | ไม่ได้วัด: repo เป็น Markdown/JSON + shell script ไม่มีเครื่องมือวัด coverage ทดสอบด้วย integration test ของ script ทุกกรณีใน R2, R4 แทน |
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
| R1 | `plugins/int/templates/base/.claude/settings.json` | เพิ่ม `extraKnownMarketplaces.googlechrome` = `{"source":{"source":"github","repo":"GoogleChrome/modern-web-guidance","ref":"v1.0.4"}}` (ถ้า S1 พบว่า Claude Code รับ `sha` ให้ล็อก `583b65a74d801452949eee62242c1e432b804b1e` ซึ่งเป็น commit ของ tag v1.0.4 ด้วย), `enabledPlugins["modern-web-guidance@googlechrome"]: true` และ `permissions.allow` `Bash(npx -y modern-web-guidance@1.0.4 *)` |
| R2 | `plugins/int/skills/init/merge-settings.sh`, `merge-settings.test.sh`, `init/SKILL.md` | รวม settings แล้ว `extraKnownMarketplaces.googlechrome` เป็นค่าของ template เสมอ (ref ใหม่ถึงโปรเจกต์ตอนรัน init ซ้ำ) ถ้าค่าเดิมต่างให้พิมพ์ `WARN modern-web ...` ส่วน `enabledPlugins["modern-web-guidance@googlechrome"]` ใช้ค่าของโปรเจกต์ถ้ามี (`false` คงไว้) ไม่มีจึงเป็น `true` SKILL.md บอกกติกานี้และ kind `modern-web` ในรายการ WARN |
| R3 | `plugins/int/templates/base/.claude/rules/int.md`, `source/10-claude-project-standard.md` | แถว Build ของ "เครื่องมือตามเฟส" เพิ่ม `modern-web-guidance` (HTML/CSS/JS ฝั่ง client) และ bullet: รัน `npx -y modern-web-guidance@1.0.4` แทน `@latest` ที่ skill เขียน, ไม่มีเน็ตหรือ Node < 22 ให้ทำต่อโดยไม่ใช้ guide และบอกในสรุป, repo ที่ไม่มีหน้าเว็บตั้ง `false` ได้ source/10 เพิ่มแถวในตาราง plugin (บรรทัด ~336) และแถว Build ให้ตรงกัน |
| R4 | `plugins/int/skills/doctor/doctor.sh`, `doctor.test.sh`, `doctor/SKILL.md` | doctor พิมพ์ค่า `enabledPlugins["modern-web-guidance@googlechrome"]` และ `extraKnownMarketplaces.googlechrome.source.ref` SKILL.md: ไม่มี key → ⚠️ รัน `/int:init`, `false` → ✅ ปิดเอง, ref ไม่ตรงกับ `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/settings.json` (doctor.sh อ่านไฟล์นั้นด้วย `jq` แล้วพิมพ์ทั้งสองค่า) → ⚠️ รัน `/int:init` |
| R5 | `README.md`, `plugins/int/.claude-plugin/plugin.json`, `CHANGELOG.md` | README บอกว่าได้ modern-web-guidance, วิธีปิด และขั้นอัปเดตเวอร์ชันในหัวข้อ "ออกเวอร์ชันใหม่" (เปลี่ยน ref, เลข npx ใน `int.md` + source/10 และ allow ใน release เดียว) bump 0.15.0 พร้อม entry |

## Milestone M1: modern-web-guidance ใน base

- [ ] **S1 settings ของ template** (S) (R1) ทดสอบแยก: (1) `jq -e '.extraKnownMarketplaces.googlechrome.source.ref == "v1.0.4" and .enabledPlugins["modern-web-guidance@googlechrome"] == true' plugins/int/templates/base/.claude/settings.json` (2) ตรวจด้วยมือ ต้องต่อเน็ต: สร้าง git repo ชั่วคราวใน scratchpad คัด settings.json นี้ไปเป็น `.claude/settings.json` แล้วรัน `claude plugin install modern-web-guidance@googlechrome --scope local` ในนั้น และ `claude plugin list --json` เห็น `modern-web-guidance@googlechrome` version 1.0.4 แล้ว uninstall และ `claude plugin marketplace remove googlechrome` เพื่อคืนเครื่อง Done: jq ผ่านและ (2) ได้ 1.0.4 (ถ้า Claude Code ไม่รับ `ref` ให้หยุดถาม)
- [ ] **S2 init รวม settings** (S) (R2) ทดสอบแยก: `bash plugins/int/skills/init/merge-settings.test.sh` มี case ใหม่: ไม่มี key → ได้ marketplace + `true`; มี `false` → คง `false`; ref เก่า → ได้ ref ใหม่และมี `WARN modern-web` Done: ไม่มี FAIL
- [ ] **S3 กฎใน int.md และ source/10** (S) (R3) ทดสอบแยก: `grep -n 'modern-web-guidance@1.0.4' plugins/int/templates/base/.claude/rules/int.md source/10-claude-project-standard.md` เจอทั้งสองไฟล์, `grep -c 'modern-web-guidance' source/10-claude-project-standard.md` ≥ 3 (แถว Build, bullet, ตาราง plugin) และ `grep -n '@latest'` ใน `int.md` เจอเฉพาะบรรทัดที่บอกให้ใช้แทน Done: ตามที่คาด
- [ ] **S4 doctor** (S) (R4) ทดสอบแยก: `bash plugins/int/skills/doctor/doctor.test.sh` มี case: ไม่มี key → `modern-web=null`, `false` → `modern-web=false`, ref เก่า → พิมพ์ ref ของโปรเจกต์และของ template ที่ต่างกัน Done: ไม่มี FAIL
- [ ] **S5 README, bump 0.15.0** (S) (R5) ทดสอบแยก: `claude plugin validate --strict plugins/int` และ `.` ผ่าน, diff ทุกคู่ใน CLAUDE.md ว่าง, `grep -c '1.0.4'` เจอใน README หัวข้ออัปเดต, CHANGELOG มี 0.15.0 Done: ผ่านทั้งหมด
- [ ] **G2-M1** Gate 2: `/int:verify` แล้ว PO อ่าน findings และผลรันจริง

## Risks

- npm package `modern-web-guidance` ถูกเปลี่ยนหรือถูกยึด (supply chain) → ล็อกเวอร์ชัน 1.0.4 ใน allow และกฎ `@latest` ต้องขออนุญาต; ข้อจำกัด: Orca worker ที่รันแบบ bypass permissions จะรันได้โดยไม่ถาม จึงพึ่งกฎใน `int.md` และ npm ไม่ให้เขียนทับเวอร์ชันที่ publish แล้ว
- agent ทำตาม SKILL.md (`@latest`) แทนกฎ → กฎอยู่ใน `int.md` ซึ่งโหลดทุก session และ `@latest` ไม่อยู่ใน allow คนเห็นตอนถูกถาม
- Claude Code ไม่รับ `ref` ใน marketplace source → S1 ตรวจจริงก่อน ถ้าไม่ได้ให้หยุดถาม (ทางเลือก: ไม่ล็อก ref และล็อกเฉพาะ npx)
- tag `v1.0.4` ที่ต้นทางย้ายได้ (git tag ไม่ตายตัวเหมือนเวอร์ชันบน npm) SKILL.md ที่ agent โหลดจึงเปลี่ยนเงียบๆ ได้ → S1 ลองล็อกด้วย `sha` ถ้า Claude Code ไม่รับให้ใช้ `ref` และเขียนข้อจำกัดใน README (ความเสี่ยงต่ำ: ไฟล์ใน repo เป็น markdown ล้วน สิ่งที่รันจริงคือแพ็กเกจ npm ที่ล็อกเวอร์ชันแล้ว)
- ต้นทางเปลี่ยนชื่อ marketplace หรือ plugin → doctor เตือน ref/key หาย และ CHANGELOG ของ int-dev เป็นจุดอัปเดต
- เครื่องที่ไม่มีเน็ตหรือ Node < 22 → กฎบอกให้ทำต่อโดยไม่ใช้ guide

## ตัดสินใจเอง (technical, decided)

- version 0.15.0 (เพิ่ม dependency ให้ทุกโปรเจกต์) ตามแบบที่ bump minor ทุกรอบ
- ชื่อ key `googlechrome` ตาม `name` ใน `.claude-plugin/marketplace.json` ของต้นทาง (ต้องตรง ไม่งั้น `modern-web-guidance@googlechrome` หาไม่เจอ)
- ไม่เพิ่ม allow ของ `pnpx` เพราะ allow ชุดเดียวพอและกฎสั่งให้ใช้ `npx`
- ไม่บังคับ `enabledPlugins` เป็น `true` แบบ superpowers เพราะ repo ที่ไม่มีหน้าเว็บมีเหตุผลที่จะปิด
- บังคับ marketplace entry เป็นค่าของ template เพื่อให้ ref ใหม่ถึงโปรเจกต์ ($t * $p เดิมให้ค่าของโปรเจกต์ชนะ ref จะค้างที่เดิม)

## Gate 1 questions

ไม่มีคำถาม design ใหม่ ขอให้หม่อนยืนยัน Q2–Q4 ใน `## Clarify` (worker ตัดสินแทนตามที่แนะนำเพราะ coordinator ไม่ตอบ) ตอบต่างจากที่แนะนำ: แก้ R# แล้ว analyze ใหม่

Analyze: สะอาด 2026-12-09 (MEDIUM/LOW 7 ข้อแก้แล้ว: A1 แยกแถว constitution, A2 ถาม Q2–Q4 ที่ Gate 1, A3 ขั้นทดสอบ S1, A4 ล็อก sha + risk ของ tag, A5 case doctor, A6 แหล่ง ref ของ doctor, A7 grep source/10)

### คำตอบ Gate 1

(รอ PO)
