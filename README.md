# int-dev

Claude Code plugin marketplace ของ INT มี plugin เดียวชื่อ `int` ซึ่งวางไฟล์มาตรฐาน INT ลงในโปรเจกต์ ตรวจว่าโปรเจกต์ยังตรงมาตรฐาน และพาเดินตามขั้น SDLC ของ INT ทีละ command

แหล่งข้อมูลของมาตรฐานอยู่ใน `source/` จุดที่ข้อมูลยังขัดกันอยู่ใน [OPEN-QUESTIONS.md](OPEN-QUESTIONS.md)

## ติดตั้ง

```bash
claude plugin marketplace add iNT-Mahidol/int-dev
claude plugin install int@int-dev --scope project
```

ติดตั้งระดับ project (รันใน directory ของโปรเจกต์) ไม่ใช่ระดับ user เพราะ skill ของ int เช่น `intent`, `clarify`, `analyze`, `converge` ถูก model เรียกได้ และชื่อซ้ำกับ skill ของ repo อื่นที่มี spec workflow ของตัวเอง ติดตั้งระดับ user จะทำให้ repo ที่ไม่ได้ใช้ int เห็น skill ชุดนี้ด้วย

หลังรัน `/int:init` และ commit `.claude/settings.json` แล้ว คนที่ clone repo จะได้รับการเสนอ marketplace `int-dev` โดยไม่ต้องเพิ่มเอง

## /int:init

```text
/int:init stack=nextjs design=int
```

| อาร์กิวเมนต์ | ค่า | ความหมาย |
| --- | --- | --- |
| `stack` | ดูตาราง stack ข้างล่าง หรือ `none` | ไม่ระบุ skill จะตรวจชนิดโปรเจกต์แล้วถามยืนยัน |
| `addon` | `supabase` | ใช้คู่กับ `stack=nextjs` เพิ่ม rules ของ Supabase |
| `design` | `int` หรือ `client` | `int` คัด DESIGN ของ INT, `client` สร้าง `DESIGN.md` เปล่าให้กรอกแบรนด์ลูกค้า |

ถ้าไม่ระบุ skill จะถาม และจะถามคำสั่ง Check, Test, Build เสมอ พร้อมคำสั่งตรวจก่อน Gate 2 (ไม่บังคับ ใส่ในบรรทัด `- Gate 2:` ของ `AGENTS.md`)

`stack: nextjs+supabase` ในหัว `AGENTS.md` คือ `stack=nextjs addon=supabase` (stack หลัก + addon ต่อด้วย `+`) monorepo ตรวจ `package.json` ที่ root, `apps/*` และ `packages/*` ส่วน `paths:` ของกฎขึ้นต้นด้วย `**/` จึงโหลดใน `apps/<แอป>/src/` ด้วย ถ้าใน monorepo มีแอปอื่นที่ไม่ใช่ stack นี้ กฎจะโหลดในแอปนั้นด้วย ให้เขียนบรรทัด override

| stack | ตรวจจาก | rules ที่ได้ | Check เริ่มต้น |
| --- | --- | --- | --- |
| `nextjs` | `next` ใน `package.json` | `21-rules-nextjs` | `pnpm check:all` |
| `nextjs+supabase` | `next` และ `@supabase/supabase-js` | nextjs + `22-rules-supabase` | `pnpm check:all` |
| `wp-theme` | `style.css` มี `Theme Name:` | `23-rules-wordpress` + `24-rules-wp-theme` | `composer checkpoint` |
| `wp-plugin` | `*.php` ที่ root มี `Plugin Name:` | `23-rules-wordpress` + `25-rules-wp-plugin` | `composer checkpoint` |
| `event-landing` | `astro.config.*` | `26-rules-event-landing` | `pnpm check` |

`/int:init overwrite=unchanged` อัปเกรดโดยไม่ถาม (สำหรับ Orca worker): ใช้ค่าใน `AGENTS.md` เดิม ทับเฉพาะไฟล์ที่ init ครั้งก่อนวางเอง ไม่ถูกแก้หลังจากนั้น และไม่มีบรรทัด override (ไม่ทับ `AGENTS.md` และ `DESIGN.md`) ไฟล์ที่เหลือข้ามและรายงาน diff ในข้อความเดียว ต้องมี working tree สะอาด

`/int:init migrate` ย้าย repo เก่าที่ยังมี ECC หรือ ck: ทำตามข้อเสนอของ `/int:doctor` ทีละรายการพร้อมถาม ใช้ `git rm` เท่านั้น ไม่ทำบน `main` และไม่ commit

ไฟล์ที่มีอยู่แล้วและต่างจากเดิมจะแสดง diff แล้วถามทีละไฟล์ ไฟล์ที่เหมือนเดิมทุกไบต์จะไม่แตะ skill นี้ไม่ commit, push หรือรัน install และไม่อ่าน `.env`

หลังรันเสร็จ ให้ทำตามลำดับ:

1. ติดตั้ง [gitleaks](https://github.com/gitleaks/gitleaks)
2. `pnpm add -D lefthook --allow-build=lefthook` (ต้องทำก่อน `pnpm install` เพราะ `prepare` เรียก `lefthook` และ pnpm บล็อก build script ถ้าไม่ระบุ flag นี้)
3. `pnpm install`
4. ปรับ `pnpm deploy:prod` ใน `.claude/settings.json` ให้ตรงคำสั่งจริงของระบบ
5. `/int:doctor`

repo ที่ได้จะใช้ superpowers ตามเฟส (brainstorming → `.claude/prds/`, writing-plans → `.claude/plans/` ตาม `.claude/plans/TEMPLATE.md`, TDD, verification) ผ่าน command ตามขั้นข้างล่าง review ด้วย `/code-review` และ `/security-review` ของ Claude Code และมี agent `db-reviewer`, `a11y-reviewer` ใน `.claude/agents/` เมื่อไรใช้ subagent ตัวไหนอยู่ใน `.claude/rules/agents.md`

### รับ int ครั้งแรกในโปรเจกต์ที่มีกระบวนการเดิม

เป็นงาน L (ตาราง "ขนาดงาน" ใน `int.md`) แบ่ง milestone ละหนึ่ง session แนะนำแบบนี้

1. M1 ไฟล์ base: `/int:init`, `.claude/settings.json` (deny ครบ, ต่อ hook เดิมของโปรเจกต์กลับ), git hook หรือบรรทัด `> override: lefthook <เหตุผล>` ใน `AGENTS.md` จบเมื่อ `/int:doctor` ข้อ 1–5 ผ่าน
2. M2 กฎ stack: คัดกฎรุ่นใหม่ ส่วนที่โปรเจกต์ต่างเขียนเป็นบรรทัด `> override:` ตัด `AGENTS.md` ให้ต่ำกว่า 8 KB จบเมื่อ `/int:doctor` ข้อ 6, 8, 10 ผ่าน
3. หนี้ที่เจอระหว่างทาง (ตารางที่ไม่ตรง `data-design.md`, ฟอร์มที่ไม่ตรงกฎ) เขียนเป็นรายการแล้วทำเป็น plan แยก ไม่รวมในงานรับ int

ข้อควรระวัง:

- hook หรือ guard เดิมที่ต่อกลับใน M1 อาจกันคำสั่งที่กระบวนการใหม่ใช้ (เช่น คำสั่งที่เขียน `.env.e2e` ก่อนรันเทสต์) ก่อนปิด M1 ให้รันคำสั่ง Check, Test, Build และ `- Gate 2:` ของ `AGENTS.md` ผ่าน guard จริง ถ้าติดให้แก้ guard ของโปรเจกต์พร้อมเทสต์ของ guard
- ระหว่างรับ int `.claude/rules/int.md` ของ repo ยังเป็นรุ่นเก่า `/int:analyze` จึงใช้ `int.md` ของ plugin เมื่อ `int-dev:` ใน `AGENTS.md` ไม่ตรงกับ version ของ plugin

### modern-web-guidance

`.claude/settings.json` ของมาตรฐานเปิด plugin `modern-web-guidance@googlechrome` ของ Google Chrome ([GoogleChrome/modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance), Apache-2.0) ให้ทุก repo agent ใช้ guide ของ web platform สมัยใหม่ตอนเขียน HTML/CSS/JS ฝั่ง client และได้ skill `chrome-extensions` มาด้วยเพราะอยู่ใน plugin เดียวกัน

- ล็อก marketplace `googlechrome` ที่ commit ของ release (`ref` เป็น commit id เต็ม refresh และ auto-update ไม่ขยับ) `/int:init` ตั้งค่านี้ตามมาตรฐานทุกครั้ง
- ความเสี่ยง: skill สั่งให้ agent รัน `npx -y modern-web-guidance@latest` (หรือ `pnpx`) ซึ่งไม่ล็อกเวอร์ชัน แพ็กเกจ npm รุ่นใหม่ถึงทุกเครื่องทันทีที่ Google publish โดยไม่ผ่าน int-dev (supply chain) มาตรฐานยอมรับข้อนี้และ allow เฉพาะชื่อแพ็กเกจนี้ ไม่ allow `npx *` ต้องต่อเน็ตและใช้ Node 22 ขึ้นไป ไม่มีก็ทำงานต่อได้โดยไม่ใช้ guide
- repo ที่ไม่มีหน้าเว็บปิดได้ด้วย `"modern-web-guidance@googlechrome": false` ใน `enabledPlugins` `/int:init` ไม่เปลี่ยนกลับ

## เดินตามขั้น SDLC

หนึ่งขั้นเป็นหนึ่ง command คนเรียกทีละขั้น (worker ใน Orca เรียกผ่าน Skill tool ได้ แต่ Claude ไม่เรียกเองถ้าไม่ได้ถูกสั่ง และไม่เรียก command ถัดไปต่อเอง) ทุกตัวตรวจเงื่อนไขก่อนเริ่มจากไฟล์ใน repo ไม่ตรงจะบอก command ที่ถูกแล้วหยุด

| command | ทำอะไร | skill / agent ที่ใช้ | หยุด |
| --- | --- | --- | --- |
| `/int:intent <งาน>` | ประเมินขนาด S/M/L, เช็ก repo, แตก branch, PRD หรือหัว plan | `superpowers:brainstorming` (L หรือกำกวม) | |
| `/int:clarify` | ถามไม่เกิน 5 ข้อแบบ A/B/C จากจุดกำกวมและป้าย `[NEEDS CLARIFICATION: …]` | | รอคำตอบ |
| `/int:plan` | plan ตาม `TEMPLATE.md`: constitution check (`rules/int.md`), Complexity Tracking, data model, R# โยง story | `superpowers:writing-plans`, Explore (L), agent Plan, `a11y-reviewer` | |
| `/int:analyze` | ตรวจ prd, plan, story สอดคล้องกัน CRITICAL/HIGH ต้องแก้ก่อน | agent Plan (อ่านอย่างเดียว) | Gate 1 |
| `/int:build` | ทีละ story: test ก่อน, Check/Test/Build, commit, ติ๊ก | `superpowers:test-driven-development`, `superpowers:systematic-debugging` | |
| `/int:converge` | เทียบ diff กับ story ต่อท้าย story ที่ขาดใน plan | agent Plan (อ่านอย่างเดียว) | |
| `/int:verify` | review ตาม diff, แก้ Important, verifier ใน context ใหม่ | `/code-review`, `/security-review`, `db-reviewer`, `a11y-reviewer`, `superpowers:verification-before-completion` | Gate 2 |
| `/int:pr` | ติ๊ก `G2-M<n>`, push branch งาน, เปิด PR | `git`, `gh` | คน merge เอง |
| `/int:flow` | บอกขั้นปัจจุบันและ command ถัดไป (อ่านอย่างเดียว) | | |

งาน S: `/int:intent` → `/int:build` → `/int:verify` → `/int:pr` ไม่มี plan, clarify, analyze, converge agent ไม่ merge และไม่ deploy production

## /int:doctor

```text
/int:doctor
```

แสดงตาราง ✅ / ⚠️ / ❌ พร้อมวิธีแก้ ตรวจไฟล์บังคับ, เวอร์ชัน, ของเหลือจาก ECC และเวอร์ชันก่อน, การเปิด superpowers และ modern-web-guidance, `permissions.deny`, lefthook, stack rules, ช่องอนุมัติของ plan, ขนาดไฟล์ และรูปแบบบรรทัด story ข้อมูลทั้งหมดได้จาก `doctor.sh` ที่รันครั้งเดียว (อ่านอย่างเดียว) บรรทัด `> override: …` ใน stack rules ไม่นับเป็นการแก้ไฟล์ ส่วนรูปแบบเก่าของ 0.10.0 (`> <ชื่อโปรเจกต์>: …`) รายงานเป็น ⚠️ `OLD-OVERRIDE` ให้เปลี่ยนเป็น `> override: …`

`permissions.deny` กัน force push แบบ flag รวมได้ไม่ครบ (มีแค่ `-fu`/`-uf`) ด่านจริงคือ guard hook ของโปรเจกต์ (และ branch protection เมื่อเพิ่มบน GitHub) ดู `source/10-claude-project-standard.md` หัวข้อ "Quality gate บนเครื่อง"

`allowed-tools` ของ skill นี้แค่ข้ามการขอสิทธิ์ของคำสั่งอ่าน ไม่ได้จำกัดเครื่องมืออื่น การไม่แก้ไฟล์จึงบังคับด้วยคำสั่งใน skill เท่านั้น

## ออกเวอร์ชันใหม่

1. แก้ `version` ใน `plugins/int/.claude-plugin/plugin.json` (ไม่ระบุใน `marketplace.json` เพื่อให้มีที่เดียว)
2. เพิ่มรายการใน [CHANGELOG.md](CHANGELOG.md)
3. ตรวจ:

   ```bash
   claude plugin validate --strict plugins/int
   claude plugin validate --strict .
   diff source/20-rules-base/ux-writing.md plugins/int/templates/base/.claude/rules/ux-writing.md
   diff source/20-rules-base/data-design.md plugins/int/templates/base/.claude/rules/data-design.md
   diff source/12-plan-template.md plugins/int/templates/base/.claude/plans/TEMPLATE.md
   diff source/13-prd-template.md plugins/int/templates/base/.claude/prds/TEMPLATE.md
   diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack
   diff -r source/22-rules-supabase plugins/int/templates/stacks/supabase/.claude/rules/stack/supabase
   diff -r source/23-rules-wordpress plugins/int/templates/stacks/wordpress/.claude/rules/stack
   diff -r source/24-rules-wp-theme plugins/int/templates/stacks/wp-theme/.claude/rules/stack
   diff -r source/25-rules-wp-plugin plugins/int/templates/stacks/wp-plugin/.claude/rules/stack
   diff -r source/26-rules-event-landing plugins/int/templates/stacks/event-landing/.claude/rules/stack
   ```

4. ถ้าจะอัปเดต modern-web-guidance: หา commit ของ tag ใหม่ด้วย `gh api repos/GoogleChrome/modern-web-guidance/git/ref/tags/<tag> --jq .object.sha` (ถ้า `.object.type` เป็น `tag` ให้ตามต่อไปที่ commit) แล้วแก้ `ref` ของ `googlechrome` ใน `plugins/int/templates/base/.claude/settings.json` และใน JSON ของ `source/10-claude-project-standard.md` และเลขเวอร์ชันในตาราง plugin ของ source/10 ใน release เดียวกัน
5. รวมเข้า `main` แล้วติด tag ด้วย `claude plugin tag plugins/int`
6. ผู้ใช้อัปเดตด้วย `claude plugin update int@int-dev` แล้วรัน `/int:init` ซ้ำในแต่ละโปรเจกต์ `/int:doctor` จะเตือนโปรเจกต์ที่ยังเก่า session ที่เปิดอยู่ก่อน update ยังใช้ skill รุ่นเดิม ให้ปิดแล้วเปิด session ใหม่ก่อนรัน `/int:init` (`/int:doctor` เตือนด้วย `NEWER-INSTALLED`)

   `claude plugin update` อัปเดตทีละ scope ถ้าเคยติดตั้งระดับ project ไว้หลายโปรเจกต์ ดูด้วย `claude plugin list` แล้วเข้าไปในแต่ละโปรเจกต์ รัน `claude plugin update int@int-dev --scope project` (หรือ `--scope local`) entry เก่าของโปรเจกต์ที่ไม่ใช้แล้วลบด้วย `claude plugin uninstall int@int-dev --scope project` ในโปรเจกต์นั้น

   ใน git worktree `claude plugin update --scope project` อาจไปอัปเดต entry ของ worktree อื่น (เจอใน INT-Flow และ songnoi) หลัง update ให้ตรวจ `jq '.plugins["int@int-dev"][] | {scope, projectPath, version}' ~/.claude/plugins/installed_plugins.json` ว่า `projectPath` ของ worktree ที่ใช้อยู่ได้รุ่นใหม่ ถ้าไม่ได้ ให้รัน update จาก path หลักของ repo (ไม่ใช่ worktree) หรือติดตั้งใน worktree นั้นด้วย `claude plugin install int@int-dev --scope local` แล้วปิดและเปิด session ใหม่ เป็นพฤติกรรมของ Claude Code ไม่ใช่ของ int

เมื่อ `source/` เปลี่ยน ต้องคัดไฟล์ไปยัง `plugins/int/templates/` และ `plugins/int/design-profiles/` ใหม่ด้วย
