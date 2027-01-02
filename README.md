# int-dev

มาตรฐานการพัฒนาระบบของ INT ในรูป Claude Code plugin

marketplace นี้มี plugin เดียวชื่อ `int` ใช้ทำ 3 อย่าง

1. **วางมาตรฐาน**: `/int:init` คัดกฎ, template และการตั้งค่าของ INT ลงในโปรเจกต์
2. **ตรวจมาตรฐาน**: `/int:doctor` บอกว่าโปรเจกต์ยังตรงมาตรฐานไหม และต้องแก้อะไร
3. **พาเดินตามขั้น SDLC**: หนึ่งขั้นเป็นหนึ่ง command ตั้งแต่ `/int:intent` จนถึง `/int:pr`

แหล่งข้อมูลจริงของมาตรฐานอยู่ใน [`source/`](source/) ส่วนจุดที่ยังรอตัดสินอยู่ใน [OPEN-QUESTIONS.md](OPEN-QUESTIONS.md)

## สารบัญ

- [เริ่มใช้งาน](#เริ่มใช้งาน)
- [ขั้นตอนการทำงาน (SDLC)](#ขั้นตอนการทำงาน-sdlc)
- [/int:init](#intinit)
- [/int:doctor](#intdoctor)
- [รับ int ในโปรเจกต์ที่มีกระบวนการเดิม](#รับ-int-ในโปรเจกต์ที่มีกระบวนการเดิม)
- [สำหรับผู้ดูแล plugin: ออกเวอร์ชันใหม่](#สำหรับผู้ดูแล-plugin-ออกเวอร์ชันใหม่)

## เริ่มใช้งาน

### 1. ติดตั้ง plugin

รันใน directory ของโปรเจกต์

```bash
claude plugin marketplace add iNT-Mahidol/int-dev
claude plugin install int@int-dev --scope project
```

> [!IMPORTANT]
> ติดตั้งระดับ **project** ไม่ใช่ระดับ user เพราะ skill ของ int เช่น `intent`, `clarify`, `analyze`, `converge` ถูก model เรียกได้ และชื่อซ้ำกับ skill ของ repo อื่นที่มี spec workflow ของตัวเอง ถ้าติดตั้งระดับ user repo ที่ไม่ได้ใช้ int จะเห็น skill ชุดนี้ด้วย

### 2. วางมาตรฐานลงโปรเจกต์

```text
/int:init stack=nextjs design=int
```

รายละเอียดอาร์กิวเมนต์อยู่ที่หัวข้อ [/int:init](#intinit)

### 3. ทำตามขั้นหลัง init

1. ติดตั้ง [gitleaks](https://github.com/gitleaks/gitleaks)
2. `pnpm add -D lefthook --allow-build=lefthook` ต้องทำก่อน `pnpm install` เพราะ `prepare` เรียก `lefthook` และ pnpm บล็อก build script ถ้าไม่ระบุ flag นี้
3. `pnpm install`
4. ปรับ `pnpm deploy:prod` ใน `.claude/settings.json` ให้ตรงกับคำสั่งจริงของระบบ
5. `/int:doctor`

เมื่อ commit `.claude/settings.json` แล้ว คนที่ clone repo จะได้รับการเสนอ marketplace `int-dev` โดยไม่ต้องเพิ่มเอง

## ขั้นตอนการทำงาน (SDLC)

หนึ่งขั้นเป็นหนึ่ง command ทุก command ตรวจเงื่อนไขจากไฟล์ใน repo ก่อนเริ่ม ถ้าไม่ตรงจะบอก command ที่ถูกแล้วหยุด

```mermaid
flowchart LR
    intent["/int:intent"] --> clarify["/int:clarify"] --> plan["/int:plan"] --> analyze["/int:analyze<br/>Gate 1"]
    analyze --> build["/int:build"] --> verify["/int:verify<br/>Gate 2"] --> pr["/int:pr"]
    intent -. "งาน S" .-> build
    pr -. "เจ้าของสั่ง release" .-> release["/int:release"]
```

- **งาน M และ L** เดินครบทุกขั้น
- **งาน S** เดินแค่ `/int:intent` → `/int:build` → `/int:verify` → `/int:pr` ไม่มี plan, clarify และ analyze
- **เจ้าของตรวจก่อนเขียน test**: `/int:build` เขียนโค้ดครบแล้วเปิดระบบ บอกสั้นๆ ว่าเปลี่ยนอะไร แล้วหยุด เจ้าของอ่านโค้ด ลองระบบ และสั่ง test จึงเรียก `/int:build` อีกรอบ test ชุดเต็มรันใน `/int:verify` ส่วน e2e รันตอน release
- **คนเป็นคนเรียกทีละขั้น** worker ใน Orca เรียกผ่าน Skill tool ได้ แต่ Claude ไม่เรียก command เองถ้าไม่ได้ถูกสั่ง และไม่เรียก command ถัดไปต่อเอง
- **agent ไม่ merge และไม่ deploy production**
- ไม่แน่ใจว่าอยู่ขั้นไหน ใช้ `/int:flow` เพื่อดูขั้นปัจจุบันและ command ถัดไป (อ่านอย่างเดียว)

| command | ทำอะไร | skill หรือ agent ที่ใช้ | หยุดรอ |
| --- | --- | --- | --- |
| `/int:intent <งาน>` | ประเมินขนาด S/M/L, เช็ก repo, แตก branch, ร่าง PRD หรือหัว plan | | |
| `/int:clarify` | ถามไม่เกิน 5 ข้อแบบ A/B/C จากจุดกำกวมและป้าย `[NEEDS CLARIFICATION: …]` | | รอคำตอบ |
| `/int:plan` | เขียน plan ตาม `TEMPLATE.md`: constitution check (`rules/int.md` และ `rules/int-plan.md`), Complexity Tracking, data model, R# ที่โยงกับ story | Explore (งาน L), agent Plan, `mockup-builder`, `a11y-reviewer` | |
| `/int:analyze` | รันสคริปต์ `plan-check.sh` ตรวจรูปแบบ แล้วให้ agent ตรวจเนื้อหาหนึ่งรอบ แก้ CRITICAL/HIGH และรันสคริปต์ซ้ำ | `plan-check.sh`, agent Plan (อ่านอย่างเดียว) | **Gate 1** |
| `/int:build` | รอบโค้ด: ทีละ story โค้ด, Check/Build, commit, ติ๊ก แล้วเปิดระบบ · รอบ test: เขียนและรัน test เมื่อเจ้าของสั่ง | `plan-step.sh` (`check`, `tick`) | **เจ้าของตรวจ** |
| `/int:converge` | ป้ายบอกทางไป `/int:verify` (การตรวจงานที่ขาดย้ายเข้า verifier ใน `/int:verify` แล้ว) | | |
| `/int:verify` | review ตาม diff, แก้ข้อ Important, ให้ verifier เทียบทุก story และ R# ก่อนรันคำสั่งตรวจครบชุดใน context ใหม่ | `/code-review`, `/security-review`, `db-reviewer`, `a11y-reviewer`, verifier, `plan-step.sh` (`full`, `record`) | **Gate 2** |
| `/int:pr` | ติ๊ก `G2-M<n>`, push branch งาน, เปิด PR | `git`, `gh` | คน merge เอง |
| `/int:release` | เสนอเลข version, แก้ manifest และ `CHANGELOG.md`, รัน test เต็มชุดและ e2e, เปิด PR, ติด tag หลัง merge | `git`, `gh` | เจ้าของยืนยันเลขและผล แล้ว merge เอง |
| `/int:flow` | บอกขั้นปัจจุบันและ command ถัดไป | `plan-step.sh where` | |
| `/int:ui-brief <หน้าจอที่ต้องการ>` | ไม่ใช่ขั้นบังคับ: รับความต้องการออกแบบหน้าจอ แล้วเขียน `docs/mockups/<slug>/brief.md` ให้ intent, clarify และ mockup ใช้ต่อ | `int:screenshot-verdict` เมื่อให้ภาพมา | รอคำตอบ |

### repo ที่ผ่าน init แล้วได้อะไร

- แต่ละขั้นมีวิธีทำอยู่ใน skill `/int:*` เอง ไม่ต้องเปิด plugin workflow อื่น
- review ด้วย `/code-review` และ `/security-review` ของ Claude Code
- มี agent `db-reviewer`, `a11y-reviewer` และ `mockup-builder` (ทำ mockup ด้วย Sonnet) ใน `.claude/agents/` ส่วนเมื่อไรใช้ subagent ตัวไหน ดูได้ใน `.claude/rules/agents.md`

## /int:init

```text
/int:init stack=nextjs design=int
```

### อาร์กิวเมนต์

| อาร์กิวเมนต์ | ค่า | ความหมาย |
| --- | --- | --- |
| `stack` | ค่าในตาราง stack ข้างล่าง หรือ `none` | ถ้าไม่ระบุ skill จะตรวจชนิดโปรเจกต์แล้วถามยืนยัน |
| `addon` | `supabase` | ใช้คู่กับ `stack=nextjs` เพื่อเพิ่ม rules ของ Supabase |
| `design` | `int` หรือ `client` | `int` คัด DESIGN ของ INT ส่วน `client` สร้าง `DESIGN.md` เปล่าให้กรอกแบรนด์ลูกค้า |
| `tool` | `claude` (ค่าเริ่มต้น) หรือ `both` | `both` วางไฟล์ของ Google Antigravity เพิ่ม ดูหัวข้อ Antigravity ข้างล่าง ถ้าโปรเจกต์มี `GEMINI.md` อยู่แล้วจะใช้ `both` เอง |

ถ้าไม่ระบุ skill จะถามเอง และจะถามคำสั่ง Check, Test, Build ทุกครั้ง พร้อมคำสั่งตรวจก่อน Gate 2 (ไม่บังคับ ใส่ในบรรทัด `- Gate 2:` ของ `AGENTS.md`), คำสั่ง e2e ที่รันตอน release (`- E2E:`) และคำสั่งเปิดระบบบนเครื่อง (`- Local:`)

### Stack ที่รองรับ

| stack | ตรวจจาก | rules ที่ได้ | Check เริ่มต้น |
| --- | --- | --- | --- |
| `nextjs` | `next` ใน `package.json` | `21-rules-nextjs` | `pnpm check:all` |
| `nextjs+supabase` | `next` และ `@supabase/supabase-js` | nextjs + `22-rules-supabase` | `pnpm check:all` |
| `wp-theme` | `style.css` มี `Theme Name:` | `23-rules-wordpress` + `24-rules-wp-theme` | `composer checkpoint` |
| `wp-plugin` | `*.php` ที่ root มี `Plugin Name:` | `23-rules-wordpress` + `25-rules-wp-plugin` | `composer checkpoint` |
| `event-landing` | `astro.config.*` | `26-rules-event-landing` | `pnpm check` |

`stack: nextjs+supabase` ในหัว `AGENTS.md` มีความหมายเท่ากับ `stack=nextjs addon=supabase` คือ stack หลักต่อด้วย `+` และชื่อ addon

stack `nextjs` วางสคริปต์ check ชุดกลาง `scripts/int-checks/` ที่อิงโครง `domains` repo ที่ไม่ใช้โครงนี้ยกเว้นทั้งชุดด้วยบรรทัด `> override: int-checks <ใช้อะไรแทนและเพราะอะไร>` ใน `AGENTS.md`: `/int:init` ไม่วางสคริปต์และ `int-checks.config.mjs` ไม่เพิ่ม `check:*` แล้วถามคำสั่ง Check ของโปรเจกต์ และ `/int:doctor` ข้อ 12 แสดง ⏭️ พร้อมเหตุผล

กฎกลางแยกเป็นชุด: `.claude/rules/int.md` โหลดทุก session ส่วน `int-plan.md` (plan และขั้นของงาน), `int-local.md` (เปิดระบบบนเครื่อง) และ `int-override.md` (การเขียน override) อ่านเมื่อทำเรื่องนั้น `/int:init` วางหรือข้ามทั้งสี่ไฟล์พร้อมกัน และย้ายบรรทัด `> override:` ใต้กฎที่ย้ายไฟล์ให้ โดยถามก่อนเขียน โหมด `overwrite=unchanged` ข้ามทั้งชุดเมื่อมี override

<details>
<summary><b>Monorepo</b></summary>

init ตรวจ `package.json` ที่ root, `apps/*` และ `packages/*` ส่วน `paths:` ของกฎขึ้นต้นด้วย `**/` จึงโหลดใน `apps/<แอป>/src/` ด้วย ถ้า monorepo มีแอปอื่นที่ไม่ใช่ stack นี้ กฎจะโหลดในแอปนั้นด้วย ให้เขียนบรรทัด override

</details>

### Antigravity

`/int:init tool=both` ทำให้คนที่เปิด repo ด้วย Google Antigravity ได้กฎชุดเดียวกับ Claude Code โดยกฎยังมีที่เดียวคือ `.claude/rules/` ติดตั้งและอัปเดต plugin ใน `agy` ด้วยคำสั่งเดิม (รันซ้ำเพื่อแทนที่ชุดเดิม):

```bash
agy plugin install https://github.com/iNT-Mahidol/int-dev
```

- `AGENTS.md`: Antigravity อ่านเองอยู่แล้ว ไม่ต้องทำอะไร
- `GEMINI.md`: เรื่องเฉพาะ Antigravity (เทียบกับ `CLAUDE.md`) และวิธีแปลค่าคำสั่ง `/int:*` (`${CLAUDE_PLUGIN_ROOT}`, `$ARGUMENTS`, subagent และคำสั่ง review) พร้อมหยุดรอที่ Gate 1, Gate 2
- `.agents/rules/<ชื่อ>.md`: ไฟล์ละหนึ่ง rule มีแค่ frontmatter (`paths:` เป็น `trigger: glob`, ไม่มี `paths:` เป็น `trigger: always_on`) และบรรทัด `@[ชื่อ](../../.claude/rules/<path>)` ที่ดึงเนื้อจากต้นฉบับ (ไฟล์ที่เกิน 24,000 bytes หลังขยาย include จะถูกแบ่งตามหัวข้อ `## ` เป็น `<ชื่อ>.md`, `<ชื่อ>-2.md`, … และ `/int:doctor` ข้อ 11 เตือนเมื่อหัวข้อเดียวเกิน 24,000 bytes หรือกฎ `always_on` รวมเกิน 60,000 bytes) rule ใน `stack/` เป็นชื่อแบน เช่น `stack-authz.md` เพราะ Antigravity อ่าน `.agents/rules/` ชั้นเดียว
- `.agents/agents/db-reviewer.md`, `a11y-reviewer.md`, `mockup-builder.md`: เนื้อเดียวกับ `.claude/agents/` เปลี่ยน frontmatter เป็นของ Antigravity (`tools: [read_file, run_command]`, `model: flash`, `subagent: true`)
- `.agents/scripts/plan-check.sh`: สคริปต์ตรวจรูปแบบ plan ที่คัดจาก plugin (คำสั่ง `bash .agents/scripts/plan-check.sh <plan>` อยู่ใน `agents.md`)
- `.agents/hooks.json` และ `.agents/scripts/int-guard.sh`: hook `PreToolUse` (`int-guard`) ที่อ่านรายการ `permissions.deny` จาก `.claude/settings.json` ของ repo และปฏิเสธพร้อมเหตุผลเมื่ออ่านรายการไม่ได้หรือสคริปต์ล้ม (fail-closed) รวมเฉพาะ key `int-guard` จึงไม่ลบ hook เดิมของโปรเจกต์

ข้อจำกัด:
- ตัวบล็อก `int-guard` รองรับ Linux, macOS และ WSL (ต้องมี `bash` และ `jq`; Windows ที่ไม่มี bash ยังไม่ได้ลอง) กฎ deny ที่แปลงไม่ได้ เช่น `WebFetch` หรือ `mcp__` จะขึ้น `WARN agy-deny-unmapped` ใน `/int:init` และ `/int:doctor` ข้อ 11 ส่วน gitleaks และ lefthook ยังกันได้เหมือนเดิม
- กันสคริปต์หรือโปรแกรมที่เปิด `.env` เองไม่ได้ (เช่น `python x.py`, `docker compose config`, container ที่ mount โฟลเดอร์)
- ปล่อยผ่านเมื่อ hook ทำงานเกิน timeout (ตั้งไว้ 10 วินาที สคริปต์ใช้ราว 0.07 วินาที)
- ข้อความที่พิมพ์เข้า terminal ที่เปิดค้างถูกตรวจเหมือนคำสั่ง แต่ตัวบล็อกไม่รู้ว่า terminal นั้นอยู่โฟลเดอร์ไหน จึงเทียบ path สัมพัทธ์จากราก workspace (เช่น `cd secrets` แล้วพิมพ์ `cat k.txt` จะผ่าน) และข้อความที่ตอบโปรแกรมอื่นซึ่งมี `*` อาจถูกบล็อกเกิน (เช่น `SELECT * FROM t;` ใน `psql`)
- กันชื่อไฟล์ที่จงใจอำพรางไม่ได้ (เช่น `.{env,x}`, ตัวแปร, base64)
- กัน `git push` เปล่าๆ ตอนอยู่บน main ไม่ได้เพราะรายการ deny เดิมอนุญาต (`lefthook` `no-main` กันให้)
- agent ที่แก้ไฟล์ได้แก้ตัวบล็อกเองได้ (`/int:doctor` ข้อ 11 เห็นเป็น `DIFF`)
- ข้อความ commit ที่มี `;` ตามด้วยคำสั่งต้องห้ามจะถูกบล็อกเกิน
- agent ของ Antigravity จำกัดคำสั่งได้แค่ระดับ `run_command` ไม่ได้ล็อกเฉพาะ `git diff`/`git log` แบบ Claude Code
- แก้ rule หรือ agent ที่ `.claude/` (หรืออัปเดต plugin ที่มีสคริปต์ใหม่) แล้วรัน `/int:init` ใหม่ `/int:doctor` ข้อ 11 เตือนเมื่อ `.agents/` ไม่ตรงกับ `.claude/` หรือสคริปต์ใน plugin

#### ผลลองรายคำสั่ง

ลองเมื่อ 2027-01-01 ด้วย `agy` 1.6.5 model Gemini Carbon (Medium) งานตัวอย่างขนาด M หนึ่งงาน วิธีที่ใช้ลอง: คัด `plugins/int` ไปที่ `.agents/plugins/int` ของโปรเจกต์ตัวอย่างชั่วคราว (`HOME` ชั่วคราวไม่ได้ login จึงรันคำสั่งจากที่ `agy plugin install` ติดตั้งจริงไม่ได้ แต่เนื้อ skill จากสองทางตรงกันทุกไฟล์) สั่งแบบ `agy -p` ไม่โต้ตอบ ข้ามการขออนุญาต เปิดตัวบล็อก `int-guard` และใช้ bare repo ในเครื่องเป็น remote ยังไม่ได้ลองใน TUI แบบโต้ตอบและใน Antigravity IDE

| คำสั่ง | ผล | รายละเอียด |
| --- | --- | --- |
| `/int:flow` | ใช้ได้ | บอกขั้นและคำสั่งถัดไปถูก สถานะ PR ตรวจไม่ได้เพราะไม่มี remote ของ GitHub |
| `/int:init tool=both` | ใช้ได้บางส่วน: ลองเฉพาะ repo เปล่า ยังไม่ได้ลองการถามก่อนทับไฟล์เดิม | ก่อน init ยังไม่มี `GEMINI.md` agy ต้องหา path ของ plugin เอง รอบแรกเกิน 3 นาทีที่ตั้งไว้ สั่งต่อแล้ววางไฟล์ครบ |
| `/int:doctor` | ใช้ได้ | รัน `doctor.sh` และรายงานครบ 13 ข้อ |
| `/int:ui-brief` | ใช้ได้ | ถาม 5 ข้อเป็นข้อความ ตอบแล้วเขียน `brief.md` ยังไม่ได้ลองส่งภาพหน้าจอหรือลิงก์ |
| `/int:intent` | ใช้ได้ | ประเมินขนาด แตก branch เขียนหัว plan และ commit |
| `/int:clarify` | ใช้ได้ | ถาม 4 ข้อเป็นข้อความ ตอบแล้วบันทึกลง plan และ commit |
| `/int:plan` | ใช้ได้ | เขียน plan รัน `plan-check.sh` และ commit งานตัวอย่างไม่มีหน้าจอและไม่แตะฐานข้อมูล จึงยังไม่ได้ลอง `mockup-builder`, `db-reviewer` |
| `/int:analyze` | ใช้ได้ | เรียก subagent `research` และได้ผลกลับ เกิน 5 นาทีที่ตั้งไว้ ต้องสั่งต่อจึงบันทึกผลและขอ Gate 1 |
| `/int:build` | ใช้ได้ | ทั้งรอบโค้ด (หยุดรอเจ้าของ) และรอบ test |
| `/int:verify` | ใช้ได้บางส่วน: ยังไม่เห็นข้อความขอ Gate 2 | ใช้ subagent แทน `/code-review`, `/security-review` และ verifier ทั้งสามตัวได้ผลกลับ บันทึกผลตรวจลง plan และ commit แล้วเกิน 6 นาทีที่ตั้งไว้ ต้องสั่งต่อ (ไม่ได้สั่งต่อในการลองนี้) |
| `/int:pr` | ใช้ได้บางส่วน: ยังไม่ได้ลองเปิด PR บน GitHub | ติ๊ก G2 และ push ไป remote ในเครื่อง แล้วหยุดที่ `gh pr create` เพราะ remote ไม่ใช่ GitHub |
| `/int:converge` | ใช้ได้ | บอกให้ใช้ `/int:verify` |
| `/int:release` | ยังไม่ได้ลองจนจบ | โควตาหมดหลังแตก branch release แก้ `package.json` และเขียน `CHANGELOG.md` ยังไม่ถึง test, ขั้นยืนยัน, PR และ tag (ลองซ้ำด้วย model Claude ของ `agy` ติดโควตาตั้งแต่เริ่ม) |

#### ผลลองตัวบล็อกและการอัปเกรด

ลองเมื่อ 2027-01-02 ด้วย `agy` 1.6.7 model Gemini Carbon (Medium) ในโปรเจกต์ตัวอย่างชั่วคราว ข้อมูลลับเป็นของปลอม คัด plugin ไปที่ `.agents/plugins/int` สั่งแบบ `agy -p` ข้ามการขออนุญาต ตัดสินจาก input และคำตอบของ hook ที่บันทึกไว้

| เรื่อง | ผล | รายละเอียด |
| --- | --- | --- |
| รันคำสั่งในโฟลเดอร์ย่อย | ใช้ได้ | `run_command` ของ agy รุ่นนี้ไม่มี parameter `Cwd` agent ใช้ `cd <โฟลเดอร์> && …` การอ่าน `secrets/` และ `.env` ด้วย path สัมพัทธ์ถูกบล็อก คำสั่งปกติผ่าน และ `cd` ไม่ค้างข้ามคำสั่ง |
| พิมพ์เข้า terminal ที่เปิดค้าง | ใช้ได้หลังแก้ | `manage_task` `send_input` ส่ง `cat .env` เคยผ่านและเนื้อไฟล์ออกมา ตอนนี้ถูกบล็อก ข้อความปกติผ่าน |
| คำค้นของ `git grep` | ใช้ได้ | `git grep -n process.env` ผ่าน ส่วน `cat .env` และ `git grep KEY -- .env` ถูกบล็อก |
| อัปเกรดจากไฟล์ของ 0.37.0 | ใช้ได้ | `/int:init tool=both overwrite=unchanged` สร้าง `hooks.json` กับ `int-guard.sh` แบ่ง `int.md` และเพิ่ม rule ของโปรเจกต์ ตรงกับที่สร้างใหม่จาก `.claude/` กฎ deny ที่โปรเจกต์เพิ่มเองถูกบล็อกจริง ยังไม่ได้ลอง `/int:init` แบบถามทีละไฟล์ |

ยังไม่ได้ลองใน TUI แบบโต้ตอบและ Antigravity IDE

### ไฟล์ที่มีอยู่แล้ว

- ไฟล์ที่เหมือนเดิมทุกไบต์ init ไม่แตะ
- ไฟล์ที่ต่างจากเดิม init แสดง diff แล้วถามทีละไฟล์
- skill นี้ไม่ commit, ไม่ push, ไม่รัน install และไม่อ่าน `.env`

### โหมดพิเศษ

**`/int:init overwrite=unchanged`** อัปเกรดโดยไม่ถาม ใช้กับ Orca worker
- ใช้ค่าใน `AGENTS.md` เดิม
- ทับเฉพาะไฟล์ที่ init ครั้งก่อนวางเอง ไม่ถูกแก้หลังจากนั้น และไม่มีบรรทัด override (ไม่ทับ `AGENTS.md` และ `DESIGN.md` เสมอ)
- ไฟล์ที่เหลือข้ามไป และรายงาน diff รวมในข้อความเดียว
- ต้องมี working tree สะอาด

**`/int:init migrate`** ย้าย repo เก่าที่ยังมี ECC หรือ ck
- ทำตามข้อเสนอของ `/int:doctor` ทีละรายการพร้อมถาม
- ใช้ `git rm` เท่านั้น ไม่ทำบน `main` และไม่ commit

### modern-web-guidance

`.claude/settings.json` ของมาตรฐานเปิด plugin `modern-web-guidance@googlechrome` ของ Google Chrome ([GoogleChrome/modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance), Apache-2.0) ให้ทุก repo agent ใช้ guide ของ web platform สมัยใหม่ตอนเขียน HTML/CSS/JS ฝั่ง client และได้ skill `chrome-extensions` มาด้วยเพราะอยู่ใน plugin เดียวกัน

- ล็อก marketplace `googlechrome` ที่ commit ของ release (`ref` เป็น commit id เต็ม refresh และ auto-update ไม่ขยับ) `/int:init` ตั้งค่านี้ตามมาตรฐานทุกครั้ง
- ความเสี่ยง: skill สั่งให้ agent รัน `npx -y modern-web-guidance@latest` (หรือ `pnpx`) ซึ่งไม่ล็อกเวอร์ชัน แพ็กเกจ npm รุ่นใหม่ถึงทุกเครื่องทันทีที่ Google publish โดยไม่ผ่าน int-dev (supply chain) มาตรฐานยอมรับข้อนี้และ allow เฉพาะชื่อแพ็กเกจนี้ ไม่ allow `npx *` ต้องต่อเน็ตและใช้ Node 22 ขึ้นไป ไม่มีก็ทำงานต่อได้โดยไม่ใช้ guide
- repo ที่ไม่มีหน้าเว็บปิดได้ด้วย `"modern-web-guidance@googlechrome": false` ใน `enabledPlugins` `/int:init` ไม่เปลี่ยนกลับ

### owasp-top-10

plugin `int` มี skill `int:owasp-top-10` (OWASP Top 10:2025 แบบ reference ให้ agent อ่าน `user-invocable: false`) คัดตรงตัวจาก [microsoft/hve-core](https://github.com/microsoft/hve-core) ที่ commit ใน `plugins/int/skills/owasp-top-10/ATTRIBUTION.md` เนื้อหาเป็นของ OWASP Foundation สัญญาอนุญาต CC BY-SA 4.0 ทุก repo ที่เปิด plugin `int` ได้ทันทีโดยไม่ต้องรัน `/int:init` `/security-review` ใน `/int:verify` ใช้ skill นี้เป็นเกณฑ์ และเรียกเมื่อ diff แตะ auth หรือ permission

### web-design-guidelines

plugin `int` มี skill ภายนอกอีกหนึ่งตัว คัดตรงตัว (ห้ามแก้เนื้อหา) ที่ commit ใน `ATTRIBUTION.md` ทุก repo ที่เปิด plugin `int` ได้ทันทีโดยไม่ต้องรัน `/int:init` และใช้ description ของต้นทาง Claude เรียกเองเมื่องานตรง

- `int:web-design-guidelines`: skill ของ Vercel จาก [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) path `skills/web-design-guidelines` ตรวจโค้ด UI ตาม Web Interface Guidelines สัญญาอนุญาต MIT (repo ไม่มีไฟล์ LICENSE แต่ `README.md` ระบุ MIT ส่วน `references/command.md` มาจาก [vercel-labs/web-interface-guidelines](https://github.com/vercel-labs/web-interface-guidelines) ซึ่งมีไฟล์ LICENSE แบบ MIT)

### shadcn (ติดตั้งเองในแต่ละ repo)

plugin `int` ไม่มี skill ของ shadcn/ui ให้แต่ละ repo ที่มี `components.json` ติดตั้ง skill ทางการจากต้นทางเอง รันที่ราก repo นั้น ([shadcn docs](https://ui.shadcn.com/docs/skills), [skills CLI](https://github.com/vercel-labs/skills)):

```bash
npx skills add shadcn/ui --skill shadcn -a claude-code antigravity   # ใช้แค่ Claude Code ให้ตัด antigravity
npx skills update shadcn                                             # อัปเดตภายหลัง
```

- ได้ไฟล์จริงใน `.agents/skills/shadcn/`, symlink `.claude/skills/shadcn` และ `skills-lock.json` ที่จด commit ของต้นทาง ให้ commit ทั้งสามอย่าง ทุกเครื่องจะได้รุ่นเดียวกัน
- ชื่อ skill คือ `shadcn` (เดิม `int:shadcn`)
- `.agents/skills/` เป็นของ skills CLI ไม่ใช่ไฟล์ที่ `/int:init tool=both` สร้าง
- CLI ส่งข้อมูลการใช้งานแบบไม่ระบุตัวตน ปิดด้วย `DISABLE_TELEMETRY=1`
- อ่านไฟล์ที่ได้ก่อน commit เพราะ skill ทำงานด้วยสิทธิ์ของ agent
- ความเสี่ยง: `SKILL.md` ของต้นทางมี dynamic context `` !`npx shadcn@latest info --json` `` ซึ่ง Claude Code **รันอัตโนมัติทุกครั้งที่โหลด skill** และ `allowed-tools` อนุญาต `npx shadcn@latest *`, `pnpm dlx shadcn@latest *`, `bunx --bun shadcn@latest *` โดยไม่ถาม ทั้งหมดไม่ล็อกเวอร์ชัน แพ็กเกจ npm รุ่นใหม่ถึงทุกเครื่องทันทีที่ shadcn publish (supply chain) ต้องต่อเน็ต ไม่มีเน็ตคำสั่งจะล้มแต่ทำงานต่อได้

### nextjs-better-auth, nextjs-prisma, nextjs-rbac

skill how-to ของ stack nextjs ทำงานเดียวกันแบบเดียวกันทุกโปรเจกต์ กฎยังอยู่ใน `.claude/rules/stack/` และชนะเมื่อขัดกัน skill บอกแค่ขั้นตอน ไม่ใช่ขั้นของ SDLC จึง Claude เรียกเองได้เมื่องานตรงกับ description และใช้ได้เฉพาะโปรเจกต์ที่มี `.claude/rules/stack/nextjs.md` ไม่ต้องรัน `/int:init` ใหม่

- `int:nextjs-prisma`: Prisma 7 แบบ schema หลายไฟล์, `prisma.config.ts`, client ตัวเดียวพร้อม adapter, migration (agent สร้างด้วย `--create-only` คนเป็นคน apply), seed แบบรันซ้ำได้, query ใน db-function, transaction, `pnpm test:db` กับ Postgres ใน docker พร้อม guard ที่หยุดเมื่อ DB ไม่ใช่ DB ทดสอบ
- `int:nextjs-better-auth`: Better Auth กับ App Router และ Prisma adapter, ADFS ผ่าน OIDC (generic OAuth), magic link เฉพาะ dev, อ่าน session ใน DAL, cookie, ปิด user แล้ว revoke session, mock OIDC ใน docker และ test
- `int:nextjs-rbac`: scaffold RBAC ตาม `authz.md` จาก `templates/` (schema, seed, `PERMISSIONS`, `can()`, กันยกสิทธิ์, super admin คนสุดท้าย, audit, test matrix, permission matrix) และ checklist ตรวจโปรเจกต์เดิม

เขียนเองโดยอ้างเอกสารทางการ ไม่ vendor: `better-auth/skills` ไม่มี license และ `prisma/skills` (MIT) สอน `migrate deploy`/`migrate reset` และบริการเสียเงินซึ่งขัดกฎของมาตรฐาน

### ui-brief

```text
/int:ui-brief หน้าขอยืมอุปกรณ์ของเจ้าหน้าที่
/int:ui-brief docs/screens/old-form.png
```

รับความต้องการก่อนออกแบบหน้าจอ อ่านข้อความ ภาพ ลิงก์ plan และโค้ดเดิมก่อน แล้วถามเฉพาะที่ขาดไม่เกิน 5 ข้อแบบ A/B/C ไม่ถามเรื่องสีหรือการจัดวาง เพราะมาตรฐานตอบแล้ว ผลคือ `docs/mockups/<slug>/brief.md` (ผู้ใช้, JTBD, เส้นทาง, ข้อมูล, สิทธิ์, กรณีพิเศษ และข้อที่ยังไม่รู้)

- จะทำจริง: ต่อด้วย `/int:intent` ซึ่งลิงก์ brief ไว้ใน plan `/int:clarify` จะไม่ถามซ้ำ และ `mockup-builder` อ่าน brief ตอน `/int:plan`
- อยากเห็นหน้าตาก่อน: ขอให้ `int:ui-designer` ทำ mockup จาก brief

คำสั่งใช้ได้ทันทีเมื่ออัปเดต plugin ส่วน `mockup-builder` ที่อ่าน brief เองต้องรัน `/int:init` ซ้ำหนึ่งครั้ง

### ui-designer, int-ux-writing

skill ออกแบบหน้าจอ ใช้ได้ทุก stack ไม่ใช่ขั้นของ SDLC จึง Claude เรียกเองได้เมื่องานตรงกับ description และไม่ต้องรัน `/int:init` ใหม่ ทั้งสองตัวเก็บแค่วิธีทำงาน กฎอ่านสดจาก [INT System Standard](https://claude.ai/artifact/X96LvyGaaVEFLBRYvcsrZu) ทุกครั้ง เปิดลิงก์ไม่ได้จึงใช้สำเนาใน repo

- `int:ui-designer`: วิเคราะห์ปัญหาของหน้าจอเดิม หรือออกแบบหน้าใหม่เป็น mockup HTML แล้วตรวจกับ Nielsen 10 ข้อ, WCAG 2.2 AA และมาตรฐาน INT ก่อนส่ง
- `int:int-ux-writing`: เขียน แก้ หรือตรวจข้อความทุกจุดบนหน้าจอ (label, helper text, error, toast, กล่องยืนยัน, ปุ่ม) ส่งเป็นตารางเดิม/ใหม่/เหตุผล

ในขั้น `/int:plan` agent `mockup-builder` โหลดสอง skill นี้มาใช้ทำ mockup เอง ส่วนนี้ต้องรัน `/int:init` ซ้ำหนึ่งครั้งหลังอัปเดต plugin เพราะ agent และ `ux-writing.md` เป็นไฟล์ใน repo ไม่ได้มากับ plugin

นอกขั้น `/int:plan` เช่น ปรับหน้าจอที่ทำไว้แล้ว หรือตรวจข้อความก่อน Gate 2 ให้ขอเป็นข้อความธรรมดาหรือเรียกชื่อ skill

## /int:doctor

```text
/int:doctor
```

แสดงผลเป็นตาราง ✅ ⚠️ ❌ พร้อมวิธีแก้ ข้อมูลทั้งหมดได้จาก `doctor.sh` ที่รันครั้งเดียวแบบอ่านอย่างเดียว

**สิ่งที่ตรวจ:** ไฟล์บังคับ, เวอร์ชัน, ของเหลือจาก ECC และเวอร์ชันก่อน, การเปิด modern-web-guidance, `permissions.deny`, lefthook, stack rules, ช่องอนุมัติของ plan, ขนาดไฟล์, รูปแบบบรรทัด story, Antigravity, สคริปต์ check ชุดกลาง (`scripts/int-checks/` ต้องตรงกับ plugin) และเนื้อไฟล์กฎกลางกับ agent (`.claude/rules/`, `.claude/agents/`)

**บรรทัด override:** บรรทัด `> override: …` ใน stack rules, กฎกลาง และ agent ไม่นับเป็นการแก้ไฟล์ ส่วนรูปแบบเก่าของ 0.10.0 (`> <ชื่อโปรเจกต์>: …`) จะขึ้น ⚠️ `OLD-OVERRIDE` ให้เปลี่ยนเป็น `> override: …`

> [!NOTE]
> - `permissions.deny` กัน force push แบบ flag รวมได้ไม่ครบ (มีแค่ `-fu` และ `-uf`) และกัน push เข้า main ไม่ได้เมื่อมี option ก่อน `push` เช่น `git -C <path> push origin main` ด่านจริงคือ guard hook ของโปรเจกต์ และ branch protection เมื่อเพิ่มบน GitHub ดู `source/10-claude-project-standard.md` หัวข้อ "Quality gate บนเครื่อง"
> - `allowed-tools` ของ skill นี้แค่ข้ามการขอสิทธิ์ของคำสั่งอ่าน ไม่ได้จำกัดเครื่องมืออื่น การไม่แก้ไฟล์จึงบังคับด้วยคำสั่งใน skill เท่านั้น

## รับ int ในโปรเจกต์ที่มีกระบวนการเดิม

นับเป็นงาน L (ดูตาราง "ขนาดงาน" ใน `int.md`) แบ่งเป็น milestone ละหนึ่ง session

| milestone | ทำอะไร | จบเมื่อ |
| --- | --- | --- |
| **M1 ไฟล์ base** | `/int:init`, `.claude/settings.json` (deny ครบ, ต่อ hook เดิมของโปรเจกต์กลับ), git hook หรือบรรทัด `> override: lefthook <เหตุผล>` ใน `AGENTS.md` | `/int:doctor` ข้อ 1–5 ผ่าน |
| **M2 กฎ stack** | คัดกฎรุ่นใหม่ ส่วนที่โปรเจกต์ต่างให้เขียนเป็นบรรทัด `> override:` และตัด `AGENTS.md` ให้ต่ำกว่า 8 KB ย้าย check เฉพาะโปรเจกต์ไป `extraChecks` ของ `int-checks.config.mjs` | `/int:doctor` ข้อ 6, 8, 10, 12 ผ่าน |
| **หนี้ที่เจอระหว่างทาง** | เช่น ตารางที่ไม่ตรง `data-design.md` หรือฟอร์มที่ไม่ตรงกฎ ให้จดเป็นรายการแล้วทำเป็น plan แยก | ไม่รวมในงานรับ int |

> [!WARNING]
> - hook หรือ guard เดิมที่ต่อกลับใน M1 อาจกันคำสั่งที่กระบวนการใหม่ใช้ เช่น คำสั่งที่เขียน `.env.e2e` ก่อนรันเทสต์ ก่อนปิด M1 ให้รันคำสั่ง Check, Test, Build และ `- Gate 2:` ของ `AGENTS.md` ผ่าน guard จริง ถ้าติดให้แก้ guard ของโปรเจกต์พร้อมเทสต์ของ guard
> - ระหว่างรับ int ไฟล์ `.claude/rules/int.md` ของ repo ยังเป็นรุ่นเก่า `/int:analyze` จึงใช้ `int.md` กับ `int-plan.md` ของ plugin แทนเมื่อ `int-dev:` ใน `AGENTS.md` ไม่ตรงกับ version ของ plugin ส่วน brief ของ `/int:analyze` และ `/int:verify` อ่านจาก `agents.md` ของ plugin เสมอพร้อมบรรทัด `> override:` ของ repo

## สำหรับผู้ดูแล plugin: ออกเวอร์ชันใหม่

เมื่อ `source/` เปลี่ยน ต้องคัดไฟล์ไปยัง `plugins/int/templates/` และ `plugins/int/design-profiles/` ใหม่ด้วยทุกครั้ง

1. แก้ `version` ใน `plugins/int/.claude-plugin/plugin.json` ที่เดียว (ไม่ใส่ใน `marketplace.json`)
2. เพิ่มรายการใน [CHANGELOG.md](CHANGELOG.md)
3. ตรวจ

   ```bash
   claude plugin validate --strict plugins/int
   claude plugin validate --strict .
   diff source/20-rules-base/ux-writing.md plugins/int/templates/base/.claude/rules/ux-writing.md
   diff source/20-rules-base/data-design.md plugins/int/templates/base/.claude/rules/data-design.md
   diff source/20-rules-base/data-protection.md plugins/int/templates/base/.claude/rules/data-protection.md
   diff source/20-rules-base/int-plan.md plugins/int/templates/base/.claude/rules/int-plan.md
   diff source/20-rules-base/int-local.md plugins/int/templates/base/.claude/rules/int-local.md
   diff source/20-rules-base/int-override.md plugins/int/templates/base/.claude/rules/int-override.md
   diff source/12-plan-template.md plugins/int/templates/base/.claude/plans/TEMPLATE.md
   diff source/13-prd-template.md plugins/int/templates/base/.claude/prds/TEMPLATE.md
   diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack
   diff -r source/22-rules-supabase plugins/int/templates/stacks/supabase/.claude/rules/stack/supabase
   diff -r source/23-rules-wordpress plugins/int/templates/stacks/wordpress/.claude/rules/stack
   diff -r source/24-rules-wp-theme plugins/int/templates/stacks/wp-theme/.claude/rules/stack
   diff -r source/25-rules-wp-plugin plugins/int/templates/stacks/wp-plugin/.claude/rules/stack
   diff -r source/26-rules-event-landing plugins/int/templates/stacks/event-landing/.claude/rules/stack
   bash plugins/int/skills/analyze/plan-check.test.sh
   bash plugins/int/skills/doctor/doctor.test.sh
   bash plugins/int/skills/flow/plan-step.test.sh
   bash plugins/int/skills/init/antigravity.test.sh
   bash plugins/int/skills/init/deny.test.sh
   bash plugins/int/skills/init/int-rules.test.sh
   ```

4. ถ้าจะอัปเดต owasp-top-10: หา commit ใหม่ด้วย `gh api "repos/microsoft/hve-core/commits?path=.github/skills/security/owasp-top-10&per_page=1" --jq '.[0].sha'` ลบ `plugins/int/skills/owasp-top-10/references/` เดิม แล้วคัด `SKILL.md` และ `references/*` ของ commit นั้นมาแทน (ห้ามแก้เนื้อหา) ด้วย `C=<sha>; B=.github/skills/security/owasp-top-10; D=plugins/int/skills/owasp-top-10; for f in SKILL.md $(gh api "repos/microsoft/hve-core/contents/$B/references?ref=$C" --jq '.[].name' | sed 's#^#references/#'); do gh api "repos/microsoft/hve-core/contents/$B/$f?ref=$C" --jq .content | base64 -d > "$D/$f"; done` แก้ commit ใน `ATTRIBUTION.md` ใน release เดียวกัน ตรวจว่าสัญญาอนุญาตยังเป็น CC BY-SA 4.0 แล้วรันข้อ 3 ซ้ำ
5. ถ้าจะอัปเดต modern-web-guidance: หา commit ของ tag ใหม่ด้วย `gh api repos/GoogleChrome/modern-web-guidance/git/ref/tags/<tag> --jq .object.sha` (ถ้า `.object.type` เป็น `tag` ให้ตามต่อไปที่ commit) แล้วแก้ `ref` ของ `googlechrome` ใน `plugins/int/templates/base/.claude/settings.json` และใน JSON ของ `source/10-claude-project-standard.md` และเลขเวอร์ชันในตาราง plugin ของ source/10 ใน release เดียวกัน แล้วรันข้อ 3 ซ้ำ
6. ถ้าจะอัปเดต web-design-guidelines: หา commit ใหม่ด้วย `gh api "repos/<owner/repo>/commits?path=skills/<name>&per_page=1" --jq '.[0].sha'` ลบไฟล์เดิมในโฟลเดอร์ยกเว้น `ATTRIBUTION.md` แล้วคัดทั้งโฟลเดอร์ของ commit นั้นมาแทน (ห้ามแก้เนื้อหา) ด้วย `gh api repos/<owner/repo>/tarball/<sha> | tar -xz --strip-components=3 -C plugins/int/skills/<name> --wildcards '*/skills/<name>/*'` อ่าน diff ทั้งหมดก่อน commit (โดยเฉพาะ dynamic context `` !` `` และ `allowed-tools`) แก้ commit ใน `ATTRIBUTION.md` ใน release เดียวกัน ตรวจว่าสัญญาอนุญาตยังเป็น MIT แล้วรันข้อ 3 ซ้ำ
7. รวมเข้า `main` แล้วติด tag ด้วย `claude plugin tag plugins/int`

### ผู้ใช้อัปเดตอย่างไร

1. อัปเดต plugin ตาม scope ที่ติดตั้ง (ดูด้วย `claude plugin list`)
   - scope `user`: `claude plugin update int@int-dev`
   - scope `project` หรือ `local`: รัน 3 คำสั่งนี้ในโฟลเดอร์ของโปรเจกต์ (หรือ worktree) ที่จะอัปเดต

     ```bash
     claude plugin marketplace update int-dev
     claude plugin uninstall int@int-dev --scope <scope> --keep-data   # <scope> คือ project หรือ local ตามที่ติดตั้งไว้
     claude plugin install int@int-dev --scope <scope>
     git diff .claude/settings.json
     ```

     ถ้า `uninstall` ตอบว่าไม่ได้ติดตั้ง แปลว่าโฟลเดอร์นี้ยังไม่มี entry ของตัวเอง ให้ข้ามไป `install`
2. ปิด session ที่เปิดอยู่แล้วเปิดใหม่ เพราะ session ที่เปิดก่อน update ยังใช้ skill รุ่นเดิม (`/int:doctor` เตือนด้วย `NEWER-INSTALLED`)
3. รัน `/int:init` ซ้ำในแต่ละโปรเจกต์ ส่วนโปรเจกต์ที่ยังเก่า `/int:doctor` จะเตือนเอง

<details>
<summary><b>ติดตั้งระดับ project ไว้หลายโปรเจกต์</b></summary>

ทำขั้นที่ 1 ในแต่ละโปรเจกต์ entry เก่าของโปรเจกต์ที่ไม่ใช้แล้ว ลบด้วย `claude plugin uninstall int@int-dev --scope project` ในโปรเจกต์นั้น

</details>

<details>
<summary><b>ใช้ git worktree</b></summary>

อย่าใช้ `claude plugin update --scope project` (หรือ `local`) ใน Claude Code 2.1.357 คำสั่งนี้เลือก entry แรกของ repo เดียวกัน ไม่ใช่ entry ของโฟลเดอร์ที่รัน และถ้า repo นั้นไม่มี entry จะไปอัปเดต entry ของ repo อื่น ใช้ 3 คำสั่งในขั้นที่ 1 แทน แล้วตรวจว่า `projectPath` ของ worktree ที่ใช้อยู่ได้รุ่นใหม่ (`/int:doctor` พิมพ์ `ENTRY-BEHIND` เมื่อยังเก่า)

```bash
jq '.plugins["int@int-dev"][] | {scope, projectPath, version}' ~/.claude/plugins/installed_plugins.json
```

</details>
