---
description: ตรวจว่าโปรเจกต์ยังตรงมาตรฐาน INT แล้วรายงานเป็นตารางพร้อมวิธีแก้ ไม่แก้ไฟล์ใดๆ เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:doctor เท่านั้น
allowed-tools:
  - Bash(bash ${CLAUDE_PLUGIN_ROOT}/skills/doctor/doctor.sh *)
  - Read
  - Grep
  - Glob
  - Bash(git rev-parse *)
  - Bash(jq *)
  - Bash(diff *)
  - Bash(ls *)
  - Bash(test *)
  - Bash(wc *)
  - Bash(grep *)
---

# /int:doctor

**ห้ามแก้ไฟล์ใดๆ** ห้ามใช้ Write หรือ Edit ห้ามรันคำสั่งที่เปลี่ยนสถานะ และห้ามอ่าน `.env`

เริ่มด้วยการรัน `bash "${CLAUDE_PLUGIN_ROOT}/skills/doctor/doctor.sh" "${CLAUDE_PLUGIN_ROOT}"` ครั้งเดียว สคริปต์อ่านอย่างเดียวและพิมพ์ข้อมูลดิบของข้อ 0–13 แยกหัวข้อ `== <ข้อ>` ให้ตัดสินผลจากข้อมูลนั้นตามเกณฑ์ของแต่ละข้อด้านล่าง (ไม่ต้องรันคำสั่งในข้อนั้นซ้ำ) เปิดไฟล์เพิ่มเฉพาะที่สคริปต์ไม่ได้พิมพ์ เช่น diff เต็มของไฟล์ที่ต้องดู ถ้าสคริปต์ถูกบล็อกหรือไม่มี ให้รันคำสั่งในแต่ละข้อทีละคำสั่ง ไม่ใช้ pipe หรือ `&&`

ถ้าคำสั่ง Bash ถูก hook หรือ permission บล็อก ห้ามลองซ้ำ ให้ใช้ Read, Grep หรือ Glob อ่านไฟล์แทน (เช่นอ่าน `.claude/settings.json` แล้วดูค่าเอง ห้ามอ่าน `.env` และ `secrets/`) และเขียนในช่องรายละเอียดว่า "ตรวจด้วยการอ่านไฟล์ เพราะคำสั่งถูกบล็อก"

รัน `git rev-parse --show-toplevel` ถ้าไม่สำเร็จให้แจ้งว่า "ต้องรันใน git repo" แล้วหยุด ทุก path ด้านล่างนับจากรากของ repo

อ่าน `AGENTS.md` เอาค่า `int-dev:`, `stack:` และ `design:` จากส่วนบนของไฟล์ ถ้าไม่มี AGENTS.md ให้ถือว่าไม่ทราบค่า และแสดงข้อที่ต้องใช้ค่านั้นเป็น ⚠️

## รายการตรวจ

### 1. ไฟล์บังคับ

`CLAUDE.md`, `AGENTS.md`, `lefthook.yml`, `.claude/settings.json`, `.claude/plans/TEMPLATE.md`, `.claude/prds/TEMPLATE.md`, `.claude/rules/int.md`, `.claude/rules/int-plan.md`, `.claude/rules/int-local.md`, `.claude/rules/int-override.md`, `.claude/rules/agents.md`, `.claude/rules/ux-writing.md`, `.claude/rules/data-design.md`, `.claude/rules/data-protection.md`, `.claude/agents/db-reviewer.md`, `.claude/agents/a11y-reviewer.md`, `.claude/agents/mockup-builder.md`, `.claude/design/DESIGN.md`

แต่ละไฟล์ที่ขาดเป็น ❌ วิธีแก้: รัน `/int:init` (`lefthook.yml` ไม่บังคับเมื่อ `AGENTS.md` มีบรรทัด `> override: lefthook <เหตุผล>` ดูข้อ 5)

### 2. เวอร์ชัน

เทียบ `int-dev:` กับ `version` ใน `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json` แบบ semver

| กรณี | ผล | วิธีแก้ |
| --- | --- | --- |
| เท่ากัน | ✅ | |
| ใน AGENTS.md เก่ากว่า | ⚠️ | รัน `/int:init` ซ้ำ |
| ใน AGENTS.md ใหม่กว่า | ⚠️ | อัปเดต plugin: scope `user` ใช้ `claude plugin update int@int-dev`, scope `project` หรือ `local` ใช้ขั้นของ `ENTRY-BEHIND` ด้านล่าง |
| ไม่มี หรือยังเป็น `{{VERSION}}` | ❌ | รัน `/int:init` |

`doctor.sh` พิมพ์ `NEWER-INSTALLED <v>` เมื่อ cache ของ plugin มี version ใหม่กว่าที่ session นี้โหลด เป็น ⚠️ เพราะ session ที่เปิดอยู่ใช้ skill รุ่นเก่าจนกว่าจะเปิดใหม่ วิธีแก้: ปิด session แล้วเปิดใหม่ แล้วรัน `/int:doctor` ซ้ำ

`doctor.sh` พิมพ์ `ENTRY-BEHIND <scope> <version>` เมื่อ entry ของโฟลเดอร์นี้ใน `installed_plugins.json` เก่ากว่ารุ่นใหม่สุดที่ติดตั้งในเครื่อง เป็น ⚠️ ห้ามแนะนำ `claude plugin update --scope <scope>` เพราะอาจไปอัปเดต entry ของโฟลเดอร์อื่น วิธีแก้ (ให้ผู้ใช้รันในโฟลเดอร์นี้ doctor ไม่รันเอง):

```bash
claude plugin marketplace update int-dev
claude plugin uninstall int@int-dev --scope <scope> --keep-data
claude plugin install int@int-dev --scope <scope>
```

จากนั้นตรวจ `git diff .claude/settings.json` แล้วเปิด session ใหม่

### 3. ของเหลือจาก ECC และเวอร์ชันก่อน

รันทีละคำสั่ง (ไฟล์ settings ไม่มีให้ข้ามคำสั่ง `jq` และระบุว่าดูข้อ 1)

```bash
test -d .claude/rules/ecc
test -f .claude/rules/ecc-agents.md
test -d .claude/ecc
test -d .claude/ck
jq '.enabledPlugins // {} | has("ecc@ecc")' .claude/settings.json
jq '.extraKnownMarketplaces // {} | has("ecc")' .claude/settings.json
jq '.env // {} | has("ECC_HOOK_PROFILE")' .claude/settings.json
jq '[.hooks // {} | .. | .command? // empty | select(test("\\bck-|\\becc\\b|/ck\\b"; "i"))]' .claude/settings.json
grep -niE '\becc\b|/ck\b' CLAUDE.md AGENTS.md
jq '.enabledPlugins["int@int-dev"]' .claude/settings.json
jq '.enabledPlugins["modern-web-guidance@googlechrome"]' .claude/settings.json
jq -c '.extraKnownMarketplaces.googlechrome' .claude/settings.json "${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/settings.json"   # สองบรรทัดไม่เท่ากัน = differs
grep -rnE 'int:(reviewer|security-reviewer)' .claude/rules .claude/agents CLAUDE.md AGENTS.md
```

แล้วใช้ Glob หา `.claude/hooks/ck-*` และ `.claude/hooks/ecc-*` และ `.claude/hooks/*-ecc.*`

| ตรวจ | ไม่ผ่านเมื่อ | ผล |
| --- | --- | --- |
| โฟลเดอร์ `.claude/rules/ecc/` | `test -d` สำเร็จ | ❌ |
| ไฟล์ `.claude/rules/ecc-agents.md` (จาก 0.3.0) | `test -f` สำเร็จ | ❌ วิธีแก้: ลบไฟล์ แทนด้วย `.claude/rules/agents.md` |
| โฟลเดอร์ `.claude/ecc/` (install state) หรือ `.claude/ck/` | `test -d` สำเร็จ | ❌ ทีละโฟลเดอร์ |
| ไฟล์ hook ของ ck หรือ ECC ใน `.claude/hooks/` | Glob เจอไฟล์ | ❌ แสดงชื่อไฟล์ |
| `enabledPlugins["ecc@ecc"]`, `extraKnownMarketplaces.ecc`, `env.ECC_HOOK_PROFILE` | `jq` ตอบ `true` | ❌ ทีละรายการ |
| hook ที่มีคำ `ck-`, `/ck` หรือ `ecc` (ไม่นับ `check-` เป็นต้น) | `jq` ไม่ใช่ `[]` | ❌ แสดงคำสั่งที่เจอ |
| บรรทัด `ecc` หรือ `/ck` ใน CLAUDE.md, AGENTS.md | `grep` เจอบรรทัด | ❌ แสดง `file:line` ไม่เกิน 10 บรรทัด |
| `int@int-dev` | เป็น `false` (❌) หรือไม่มี key (⚠️) | วิธีแก้: ตั้ง `"int@int-dev": true` |
| modern-web-guidance (`modern-web=`) | ไม่มี key (`null`) | ⚠️ วิธีแก้: รัน `/int:init` (รวม settings) ถ้าเป็น `false` ✅ โปรเจกต์ปิดเอง (repo ที่ไม่มีหน้าเว็บ) |
| ล็อก marketplace `googlechrome` (`modern-web-pin=`) | `differs` (ไม่มี หรือต่างจาก template ของ plugin ที่รันอยู่) | ⚠️ แสดงค่า project และ template วิธีแก้: รัน `/int:init` (init ใช้ค่าของ template เสมอ) |
| อ้าง skill ภายนอกที่ `int.md` ห้ามใช้ (`finishing-a-development-branch`, `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review`, `using-git-worktrees`) ใน `CLAUDE.md`, `AGENTS.md`, `.claude/rules`, `.claude/agents` (ไม่นับ `int.md` ที่เขียนข้อห้ามเอง) | `grep -rnE '<ชื่อ skill คั่นด้วย \|>'` เจอบรรทัด | ⚠️ แสดง `file:line` ไม่เกิน 10 บรรทัด วิธีแก้: แก้ข้อความให้ใช้ขั้นตาม "Slash command ตามขั้น" ใน `int.md` (เช่น `/int:pr` แทน `finishing-a-development-branch`) เอกสารประวัติใน `docs/` ไม่ตรวจ |
| อ้าง `int:reviewer` หรือ `int:security-reviewer` (ลบใน 0.6.0) | `grep` เจอบรรทัด | ⚠️ แสดง `file:line` ไม่เกิน 10 บรรทัด วิธีแก้: รัน `/int:init` ซ้ำ ให้ rules ใช้ `/code-review`, `/security-review`, `db-reviewer`, `a11y-reviewer` |

วิธีแก้ของแถว ECC และ ck ทุกแถว: ดู "ข้อเสนอการย้าย" ท้ายรายงาน แล้วรัน `/int:init migrate` บน branch ที่สร้างเอง

### ข้อเสนอการย้าย

ทำเมื่อข้อ 3 มี ❌ ของ ECC หรือ ck อย่างน้อยหนึ่งแถว เขียนเป็นรายการคำสั่งจริงที่ `/int:init migrate` จะทำ ห้ามทำเอง ใส่เฉพาะข้อที่เจอ

ข้อ 1, 2, 4 และ 5: ถ้า `git ls-files -- "<path>"` ไม่มีไฟล์ (ไม่ได้ track) ให้เขียนว่า "ลบเองถ้าไม่ใช้แล้ว" แทนคำสั่ง `git rm` ใส่ `--` และครอบ path ด้วย `"` ทุกครั้ง

1. `git rm -r -q -- .claude/rules/ecc`
2. `git rm -q -- .claude/rules/ecc-agents.md` แล้ววาง `.claude/rules/agents.md` จาก template (ถ้ายังไม่มี)
3. `.claude/settings.json`: ลบ key ที่เจอ ลบ hook entry ที่ `command` ตรง `\bck-|\becc\b|/ck\b` และตั้ง `int@int-dev` เป็น `true` ด้วยคำสั่งนี้ (ลบ `env` ที่ว่าง และกลุ่ม hook ที่ว่างด้วย)

```bash
jq 'del(.enabledPlugins["ecc@ecc"], .extraKnownMarketplaces.ecc, .env.ECC_HOOK_PROFILE) | if .env == {} then del(.env) else . end | .enabledPlugins["int@int-dev"] = true | if .hooks then .hooks |= (with_entries(.value |= (map(.hooks |= map(select((.command // "") | test("\\bck-|\\becc\\b|/ck\\b"; "i") | not))) | map(select(.hooks | length > 0)))) | with_entries(select(.value | length > 0))) else . end' .claude/settings.json
```

4. ไฟล์ hook ของ ck หรือ ECC ที่ Glob เจอ: `git rm -q -- "<ไฟล์>"` ทีละไฟล์
5. `.claude/ecc/`, `.claude/ck/`: `git rm -r -q -- "<โฟลเดอร์>"`
6. บรรทัดใน CLAUDE.md และ AGENTS.md ที่ grep เจอ: `file:line` พร้อมข้อความเดิม เสนอให้ลบบรรทัดหรือเขียนใหม่โดยไม่อ้าง ECC หรือ ck
7. ไฟล์ของ repo ที่ยังอ้าง ECC หรือ ck: ใช้ Grep หา `\becc\b|/ck\b` (ไม่สนตัวพิมพ์) ใน `.claude/` ยกเว้น `.claude/rules/ecc/`, `.claude/plans/`, `.claude/prds/`, `.claude/ck/` และไฟล์ที่อยู่ในข้อ 1–6 แล้ว แสดงเป็นรายชื่อไฟล์เท่านั้น ไม่แก้อัตโนมัติ

### 4. permissions.deny

```bash
jq -n --slurpfile tpl "${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/settings.json" --slurpfile cur .claude/settings.json '$tpl[0].permissions.deny - ($cur[0].permissions.deny // [])'
```

ผลเป็น `[]` คือ ✅ ถ้ามีรายการเป็น ❌ และแสดงรายการที่ขาดทั้งหมด วิธีแก้: เพิ่มรายการเหล่านั้นใน `permissions.deny` ถ้า `jq` error เป็น ❌ พร้อมข้อความ error (ไฟล์หายให้ระบุว่าดูข้อ 1)

ถ้า `permissions.deny` ยังมีรายการแบบเดิมที่ครอบทุกไฟล์ `.env.*` เช่น `Read(./.env.*)` หรือ `Edit(./.env.*)` ให้เป็น ⚠️ เพราะ deny ชนะ allow ทำให้อ่าน `.env.example` ไม่ได้ วิธีแก้: ลบรายการนั้น รายการแยกชื่อของ template กันไฟล์ secret ไว้แล้ว

`doctor.sh` พิมพ์ `HOOK-UNWIRED <ไฟล์>` เมื่อไฟล์ใน `.claude/hooks/` (ไม่นับ `lib*`, `*.test.*` และไฟล์ที่ hook ที่ต่อแล้วอ้างถึงด้วย `/<ชื่อไม่มีนามสกุล>` ตามด้วย `.`, quote หรือ backtick เช่น `import './util.mjs'` นับระดับเดียว helper ที่ helper อีกตัว import หรือ script ที่ lefthook เรียกอาจติดมาด้วย ให้ผู้ใช้ตัดสิน) ไม่มี `command` ใดใน `hooks` ของ `.claude/settings.json` หรือ `.claude/settings.local.json` อ้างชื่อไฟล์นั้น เป็น ⚠️ พร้อมรายชื่อไฟล์ เพราะ init 0.2.0 เคยลบ `hooks` ของโปรเจกต์ วิธีแก้: ต่อ hook นั้นกลับใน `hooks` ของ `.claude/settings.json` (ดู commit เก่าของไฟล์ด้วย `git log -p -- .claude/settings.json`) หรือลบไฟล์ถ้าไม่ใช้แล้ว

รายการ `Bash(pnpm deploy:prod *)` เปลี่ยนชื่อได้ตามคำสั่ง deploy จริงของระบบ ถ้าขาดแต่รายการนี้และมีรายการ deny ที่ขึ้นต้น `Bash(` และมีคำว่า `deploy` ให้เป็น ⚠️ และให้ผู้ใช้ยืนยันว่าเป็นคำสั่งจริง

### 5. lefthook

`AGENTS.md` มีบรรทัด `> override: lefthook <เหตุผล>` (`doctor.sh` พิมพ์ `lefthook=override <เหตุผล>`) คือโปรเจกต์ตัดสินแล้วว่าไม่ใช้ lefthook แสดง ⏭️ พร้อมเหตุผล ไม่ตรวจ hook และข้อ 1 ไม่ขอ `lefthook.yml` ถ้าบรรทัดไม่มีเหตุผล (`LEFTHOOK-OVERRIDE-NO-REASON`) เป็น ⚠️ ให้เขียนว่าใช้อะไรแทนและเพราะอะไร ไม่มีบรรทัดนี้ให้ตรวจตามนี้

รัน `git rev-parse --git-path hooks/pre-commit` และ `git rev-parse --git-path hooks/pre-push` แล้วอ่านทั้งสองไฟล์ ทั้งคู่มีคำว่า `lefthook` คือ ✅ ถ้าไฟล์ใดไม่มีหรือไม่มีคำนี้เป็น ❌ พร้อมชื่อ hook วิธีแก้: `pnpm add -D -E lefthook --allow-build=lefthook` แล้ว `pnpm pkg set scripts.prepare="lefthook install"` ถ้ามี lefthook อยู่แล้วใช้ `pnpm exec lefthook install`

### 6. stack rules

แยก `stack:` ด้วย `+` ค่าแรกคือ `STACK_DIR` ค่าที่เหลือคือ addon ชั้นที่ต้องเทียบคือ `.layers` ใน `${CLAUDE_PLUGIN_ROOT}/templates/stacks/<STACK_DIR>/stack.json` ต่อด้วย addon (เช่น `supabase`)

มีโฟลเดอร์ `.claude/rules/stack/<x>/` ที่ `<x>` เป็นชั้นใน `${CLAUDE_PLUGIN_ROOT}/templates/stacks/` แต่ไม่อยู่ในชั้นที่ต้องเทียบ (`doctor.sh` พิมพ์ `ADDON-NOT-IN-HEADER <x>`) เป็น ⚠️ เพราะไฟล์ของ addon นั้นไม่ถูกเทียบเลย วิธีแก้: เพิ่ม `+<x>` ในบรรทัด `stack:` ของ `AGENTS.md`

ใช้ Glob หา `${CLAUDE_PLUGIN_ROOT}/templates/stacks/<ชั้น>/.claude/rules/stack/**/*.md` ของแต่ละชั้น แล้วเทียบทุกไฟล์ที่ได้กับ path เดียวกันใต้ `.claude/rules/stack/`

```bash
diff -u -I '^> override:' "${CLAUDE_PLUGIN_ROOT}/templates/stacks/<ชั้น>/.claude/rules/stack/<ไฟล์>" ".claude/rules/stack/<ไฟล์>"
```

`-I` ข้ามบรรทัด override ของโปรเจกต์ (`> override: …` ตามหัวข้อ "Override กฎ" ใน `int.md` และ `int-override.md`) ไฟล์ที่มีบรรทัดรูปแบบเก่าของ 0.10.0 (`> <ชื่อโปรเจกต์>: …`, `doctor.sh` พิมพ์ `OLD-OVERRIDE` นับเฉพาะบรรทัด `> คำ:` ที่ไม่มีใน template จึงอาจเป็น blockquote ที่โปรเจกต์เพิ่มเอง) เป็น ⚠️ วิธีแก้: ถ้าเป็น override ให้เปลี่ยนเป็น `> override: …` (เนื้อความเดิม) ถ้าไม่ใช่ถือเป็นการแก้ไฟล์ตาม CHANGED ไฟล์ที่ต่างแค่บรรทัด override เป็น ✅ เขียนว่า "override N บรรทัด" ไฟล์ขาดหรือถูกแก้นอกเหนือจาก override เป็น ⚠️ แสดง diff ไม่เกิน 10 บรรทัดต่อไฟล์ วิธีแก้: รัน `/int:init` ซ้ำแล้วเลือกทับ ถ้าไฟล์มีบรรทัด override ให้เตือนว่าการทับจะลบ override และให้คัดบรรทัดเหล่านั้นกลับหลังทับ ไม่มี stack.json ของ `STACK_DIR` เป็น ❌ กรณี `stack: none` แสดง ✅ พร้อมหมายเหตุว่าไม่เกี่ยว

### 7. plan ที่อนุมัติแล้ว

หา `.claude/plans/*.plan.md` (ไม่รวม `completed/`) แล้วอ่านบรรทัดแรกที่ขึ้นต้น `สถานะ:` ของแต่ละไฟล์ แยกช่องด้วย `·`

- ไฟล์ที่ไม่มีบรรทัด `สถานะ:` (เช่น ใช้ `**Status**:`) เป็น ⚠️ พร้อมรายชื่อไฟล์ทั้งหมด วิธีแก้: ใส่บรรทัดหัวตามหัวข้อ "รูปแบบไฟล์ plan" ใน `.claude/rules/int-plan.md`
- ค่าสถานะที่ไม่ใช่ `draft`, `approved`, `done` หรือ `อนุมัติ` (เท่ากับ `approved`) เป็น ⚠️ พร้อมชื่อไฟล์และค่าที่พบ

เมื่อสถานะเป็น `approved` หรือ `อนุมัติ` ช่อง `อนุมัติโดย:` และ `ผู้ขอยืนยัน:` ต้องมีค่าจริง ไม่ว่าง และไม่ใช่ข้อความ template เช่น `<PO>` หรือ `<ชื่อ>` ถ้าขาดเป็น ❌ พร้อมชื่อไฟล์และช่องที่ขาด วิธีแก้: กรอกช่องนั้นก่อนเริ่มงานต่อ

ไม่มี plan หรือทุก plan มีบรรทัดหัวถูกต้องและไม่มี plan ที่อนุมัติแล้วขาดช่อง แสดง ✅

### 8. ขนาดไฟล์

รัน `wc -c` กับ `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` (ถ้ามี) และทุกไฟล์ `.claude/plans/*.plan.md`

| ไฟล์ | เกิน | ผล | วิธีแก้ |
| --- | --- | --- | --- |
| `CLAUDE.md` | 2048 ไบต์ | ⚠️ | ตัดบรรทัดที่ Claude ไม่ทำผิดถ้าลบออก |
| `GEMINI.md` | 2048 ไบต์ | ⚠️ | ตัดบรรทัดที่ Antigravity ไม่ทำผิดถ้าลบออก |
| `AGENTS.md` | 8192 ไบต์ | ⚠️ | ตัดให้สั้น กฎที่ต้องเป็นจริงเสมอย้ายไป lefthook หรือ permission |
| plan แต่ละไฟล์ | 40960 ไบต์ | ⚠️ | ย้ายเนื้อ story ที่เสร็จไป `.claude/plans/completed/<plan>-history.md` เหลือ `- [x] **<ID> <ชื่อ>** → history` |

### 9. รูปแบบบรรทัด story

ในทุกไฟล์ `.claude/plans/*.plan.md` รัน `grep -nE '^\s*- \[[xX]\] *(\*\*[A-Za-z0-9]|[A-Z][A-Za-z0-9]*-?[A-Za-z0-9]*[0-9]\b|PLAN\b)' <ไฟล์>` เพื่อหาบรรทัด story ที่ติ๊กแล้ว (ตัวหนาที่ไม่ได้ขึ้นต้นด้วยอักษรอังกฤษหรือตัวเลข เช่น `**ต่างจากแผน: …**` ไม่นับเป็น story) บรรทัดที่ไม่ตรง `^\s*- \[x\] \*\*[A-Za-z0-9-]+\b` เป็น ⚠️ แสดง `file:line` ไม่เกิน 10 บรรทัด วิธีแก้: เขียนเป็น `- [x] **<ID> <ชื่อ>**` เพราะตัว sync จับเฉพาะรูปแบบนี้

ไม่มี plan หรือทุกบรรทัดตรงรูปแบบแสดง ✅

### 10. stack ตรงกับโปรเจกต์

รันทีละคำสั่ง คำสั่งที่ไม่เจอไฟล์ถือว่าไม่ตรง

```bash
for pj in package.json apps/*/package.json packages/*/package.json; do [ -f "$pj" ] && echo "$(jq -r '((.dependencies // {}) + (.devDependencies // {})) | [has("next"), has("@supabase/supabase-js")] | @tsv' "$pj") $pj"; done
grep -lE '^[[:space:]*#/]*Theme Name:' style.css
grep -lE '^[[:space:]*#/]*Plugin Name:' *.php
ls astro.config.*
```

| ผลที่ได้ | stack |
| --- | --- |
| `jq` ช่องแรกเป็น `true` (มี `next`) ในไฟล์ใดไฟล์หนึ่ง (root, `apps/*`, `packages/*` ของ monorepo) | `nextjs` ถ้าช่องที่สองเป็น `true` ในไฟล์ใดไฟล์หนึ่งด้วยคือ `nextjs+supabase` |
| `grep` พิมพ์ `style.css` | `wp-theme` |
| `grep` พิมพ์ชื่อไฟล์ `.php` | `wp-plugin` |
| `ls` พบ `astro.config.*` | `event-landing` |

ไม่ตรงข้อใดคือ `none` ค่าที่ตรวจพบตรงกับ `stack:` เป็น ✅ ถ้าไม่ตรงเป็น ⚠️ แสดงทั้งสองค่า วิธีแก้: ถ้าค่าที่ตรวจพบถูก รัน `/int:init stack=<ค่าที่ตรวจพบ>` (ถ้าเป็น `nextjs+supabase` ใช้ `stack=nextjs addon=supabase`) ถ้าตรงหลายข้อให้แสดงทุกค่า

### 11. Antigravity

ตรวจเมื่อโปรเจกต์มี `GEMINI.md`, `.agents/rules/`, `.agents/agents/`, `.agents/scripts/` หรือ `.agents/hooks.json` เท่านั้น สคริปต์พิมพ์ `not used` ให้แสดง ✅ พร้อมรายละเอียด "ไม่ได้ใช้ Antigravity"

สคริปต์สร้าง `.agents/` ใหม่จาก `.claude/rules/`, `.claude/agents/`, `.agents/hooks.json` (เฉพาะรวม key `int-guard`) ของโปรเจกต์ และสคริปต์ใน plugin (`plan-check.sh`, `int-guard.sh`) ลงโฟลเดอร์ชั่วคราวด้วย `${CLAUDE_PLUGIN_ROOT}/skills/init/antigravity.sh` แล้วเทียบกับของโปรเจกต์ (`DIFF .agents/hooks.json` ขึ้นเฉพาะเมื่อ key `int-guard` ต่างหรือ JSON เสีย ไม่เตือน hook อื่นของโปรเจกต์)

| บรรทัด | ผล | วิธีแก้ |
| --- | --- | --- |
| `MISSING GEMINI.md` หรือ `MISSING .agents/...` | ⚠️ | รัน `/int:init tool=both` (rule ใหม่ใน `.claude/rules/` หรือสคริปต์จาก plugin ยังไม่ถูกวาง) |
| `DIFF .agents/...` | ⚠️ | ห้ามแก้ไฟล์ใน `.agents/` ตรง แก้ที่ `.claude/` (หรืออัปเดต plugin สำหรับ `.agents/scripts/`) แล้วรัน `/int:init tool=both` |
| `EXTRA .agents/... (generated)` | ⚠️ | ไฟล์แบ่งที่สคริปต์สร้างไว้ (มีคำว่า `สร้างจาก .claude/rules/` ใน description) เช่น หลังไฟล์ต้นฉบับสั้นลง ลบได้เอง |
| `EXTRA .agents/...` | ⚠️ | ไฟล์ที่ไม่มีต้นฉบับใน `.claude/` หรือ plugin แจ้งให้ผู้ใช้ย้ายกฎไป `.claude/rules/` หรือลบเอง |
| `WARN agy-rule-too-large .agents/rules/...` | ⚠️ | หัวข้อ `## ` เดียวในไฟล์กฎใหญ่เกิน 24,000 bytes (นับรวม frontmatter) ให้แบ่งหัวข้อ `## ` ในไฟล์ต้นฉบับ `.claude/rules/` |
| `WARN agy-rules-total (...)` | ⚠️ | กฎ `always_on` รวมกันเกิน 60,000 bytes ให้ย่อกฎหรือเพิ่ม `paths:` ในไฟล์ต้นฉบับ `.claude/rules/` |
| `WARN agy-deny-unmapped <กฎ>` | ⚠️ | กฎ deny ใน `.claude/settings.json` แปลงเป็น hook ของ Antigravity ไม่ได้ (เช่น `WebFetch`, `mcp__`, `Agent`, `Skill`) ให้ป้องกันด้วยวิธีอื่นหรือรับรู้เป็นข้อจำกัด |

ไม่มีบรรทัดข้างบนแสดง ✅

### 12. สคริปต์ check ชุดกลาง

`AGENTS.md` มีบรรทัด `> override: int-checks <เหตุผล>` (`doctor.sh` พิมพ์ `int-checks=override <เหตุผล>`) คือโปรเจกต์ตัดสินแล้วว่าไม่ใช้ชุดนี้ทั้งชุด แสดง ⏭️ พร้อมเหตุผล ถ้าบรรทัดไม่มีเหตุผล (`INT-CHECKS-OVERRIDE-NO-REASON`) เป็น ⚠️ ให้เขียนว่าใช้อะไรแทนและเพราะอะไร ไม่มีบรรทัดนี้ให้ตรวจตามนี้

ตรวจเมื่อ stack ของโปรเจกต์มีสคริปต์ check ใน `${CLAUDE_PLUGIN_ROOT}/templates/stacks/<layer>/files/scripts/int-checks/` เท่านั้น สคริปต์พิมพ์ `not used` ให้แสดง ✅ พร้อมรายละเอียด "stack นี้ไม่มีสคริปต์ check ชุดกลาง"

ไฟล์ใน `scripts/int-checks/` เป็นของ plugin ทุกโปรเจกต์ต้องเหมือนกัน ค่าที่ต่างกันตามโปรเจกต์อยู่ใน `int-checks.config.mjs` ซึ่งเป็นของโปรเจกต์

| บรรทัด | ผล | วิธีแก้ |
| --- | --- | --- |
| `MISSING scripts/int-checks/...` หรือ `MISSING int-checks.config.mjs` | ⚠️ | รัน `/int:init` ซ้ำ |
| `DIFF scripts/int-checks/...` | ⚠️ | มีคนแก้สคริปต์ในโปรเจกต์ หรือ plugin ใหม่กว่า รัน `/int:init` แล้วเลือก "ทับ" ถ้าแก้เพื่อให้เข้ากับโปรเจกต์ ให้ย้ายค่านั้นไป `int-checks.config.mjs` (`doors`, `prismaAllow`, `baseline`, `extraChecks`) |
| `EXTRA scripts/int-checks/...` | ⚠️ | สคริปต์ของโปรเจกต์อยู่ในโฟลเดอร์ของ plugin ให้ย้ายออกไป `scripts/` แล้วใส่ใน `extraChecks` ของ `int-checks.config.mjs` |
| `SCRIPT-MISSING <ชื่อ>` | ⚠️ | `package.json` ไม่มี script นี้ รัน `/int:init` ซ้ำ |
| `SCRIPT-OTHER <ชื่อ>=<คำสั่ง>` | ⚠️ | script ชื่อเดียวกันชี้ไปที่อื่น แสดงคำสั่งเดิม ให้ผู้ใช้ย้าย check ของโปรเจกต์ไป `extraChecks` แล้วเปลี่ยน script ให้ตรง template |

ไม่มีบรรทัดข้างบนแสดง ✅

### 13. กฎกลางและ agent

เทียบเนื้อไฟล์ `.claude/rules/*.md` และ `.claude/agents/*.md` ที่คัดจาก `${CLAUDE_PLUGIN_ROOT}/templates/base/` กับของโปรเจกต์ โดยข้ามบรรทัด `> override:` ไฟล์ที่ขาดดูที่ข้อ 1 ไฟล์ที่โปรเจกต์สร้างเองไม่ตรวจ

| บรรทัด | ผล | วิธีแก้ |
| --- | --- | --- |
| `SAME <ไฟล์>` | ✅ | ไม่ต้องทำอะไร |
| `OVERRIDE <ไฟล์> (N lines)` | ✅ | เขียนว่า "override N บรรทัด" |
| `CHANGED <ไฟล์> (...)` | ⚠️ | ไฟล์เป็นรุ่นเก่ากว่า plugin หรือมีคนแก้ในโปรเจกต์ รัน `/int:init` ซ้ำแล้วเลือกทับ ถ้าโปรเจกต์ตั้งใจให้ต่าง ให้ย้ายไปเป็นบรรทัด `> override: …` ใต้กฎข้อนั้น ไฟล์ที่มีบรรทัด override อยู่แล้วให้เตือนว่าการทับจะลบ และให้คัดกลับหลังทับ ชุดกฎ int (`int.md`, `int-*.md`) `/int:init` ย้าย override ให้เอง |
| `INT-RULES-MIXED` | ⚠️ | `int.md` ยังเป็นรุ่นเก่าแต่มี `int-plan.md` แล้ว กฎสองรุ่นอยู่ด้วยกัน รัน `/int:init` แล้วทับและย้าย override ทั้งชุด |
| `OVERRIDE-LOST <ข้อความ>` | ⚠️ | override ที่เคยมีใน `int*.md` ตั้งแต่อัปเกรดรอบก่อนเหลือน้อยกว่าเดิม ดูของเดิมด้วย `git log -p -- .claude/rules` แล้วเติมกลับใต้กฎข้อนั้น ถ้าตั้งใจลบหรือแก้ข้อความไม่ต้องแก้ |

ข้อนี้จับกรณีที่บรรทัด `int-dev:` ใน `AGENTS.md` เป็นรุ่นใหม่แล้ว (ข้อ 2 ผ่าน) แต่ไฟล์กฎหรือ agent ยังเป็นรุ่นเดิม เช่น `mockup-builder.md` ที่ไม่มี `skills:` ทำให้ mockup ใน `/int:plan` ไม่ใช้ `int:ui-designer` และ `int:int-ux-writing`

ทุกไฟล์เป็น `SAME` หรือ `OVERRIDE` และไม่มี `INT-RULES-MIXED`, `OVERRIDE-LOST` แสดง ✅ บรรทัดเดียว ไม่ต้องไล่ชื่อไฟล์

## รายงาน

แสดงตารางเดียว เรียงตามข้อ 1 ถึง 13 แล้วปิดท้ายด้วยจำนวน ✅ / ⚠️ / ❌

```markdown
| รายการ | ผล | รายละเอียดและวิธีแก้ |
| --- | --- | --- |
```

ต่อด้วย diff จากข้อ 6 ถ้ามี และข้อเสนอการย้ายถ้ามี
