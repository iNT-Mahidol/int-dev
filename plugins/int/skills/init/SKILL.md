---
description: วางไฟล์มาตรฐาน INT ลงในโปรเจกต์ปัจจุบัน ถามก่อนทับไฟล์ที่ต่างจากเดิมทุกไฟล์ เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:init เท่านั้น
argument-hint: "[migrate | overwrite=unchanged] [stack=nextjs|wp-theme|wp-plugin|event-landing|none] [addon=supabase] [design=int|client] [tool=claude|both]"
---

# /int:init

อาร์กิวเมนต์: $ARGUMENTS

## ข้อห้าม

- ห้าม commit, push หรือรัน install ใดๆ
- ห้ามอ่านหรือแก้ `.env` และไฟล์ secret
- ห้ามทับไฟล์เงียบ ไฟล์ที่ต่างจากเดิมต้องแสดง diff และถามทีละไฟล์ (ชุดกฎ int ถามครั้งเดียวทั้งชุด) ถ้าถามไม่ได้ให้ข้ามและรายงาน (ยกเว้นโหมด `overwrite=unchanged` ตามหัวข้อนั้น)
- ค่าใน Bash ไม่ข้ามระหว่าง tool call ให้จำ path ของ `ROOT` และ `STAGE` แล้วเขียนเต็มทุกครั้ง ทุก block ที่ใช้ `$STAGE` (ยกเว้น block ที่สร้าง `STAGE`) ต้องขึ้นต้นด้วยการกำหนดค่าเป็น path จริง ถ้าไม่ทราบค่าให้หยุด เพราะค่าว่างจะทำให้ path ชี้ไปที่ `/`

## โหมด overwrite=unchanged (อัปเกรดโดยไม่ถาม สำหรับ Orca worker)

ทำเมื่ออาร์กิวเมนต์มี `overwrite=unchanged` ใช้กับโปรเจกต์ที่เคย init แล้วเท่านั้น ไม่ถามคนเลย (ไม่ใช้ AskUserQuestion) ทำข้อ 1–7 ตามปกติ ยกเว้นที่ต่างข้างล่าง

- ก่อนเริ่ม: `git status --porcelain` ต้องว่าง และ `AGENTS.md` ต้องมีบรรทัด `int-dev:`, `stack:`, `design:`, `- Check:`, `- Test:`, `- Build:` ที่ไม่ใช่ `{{...}}` ไม่ผ่านให้บอกเหตุผลแล้วหยุด
- ข้อ 2 และ 3: ใช้ค่า `stack`, `design` และคำสั่ง Check/Test/Build จาก `AGENTS.md` (ตัดหมายเหตุในวงเล็บท้ายบรรทัดออก) บรรทัด `- E2E:` และ `- Local:` ใช้จาก `AGENTS.md` ถ้ามี ไม่มีใช้ค่าเริ่มต้นของข้อ 3 ไม่ตรวจชนิดโปรเจกต์ ไม่ถาม `tool` เป็น `both` เมื่อโปรเจกต์มี `GEMINI.md` นอกนั้นเป็น `claude`
- หา `BASE` = commit ล่าสุดที่เปลี่ยนบรรทัด `int-dev:` ด้วย `git log -1 --format=%H -G '^int-dev:' -- AGENTS.md` ไม่เจอให้หยุด
- ไฟล์ `DIFF` (ยกเว้น `.claude/settings.json`, `.agents/hooks.json`, `AGENTS.md`, `.claude/design/DESIGN.md`) ทับด้วย `cp` เมื่อผ่านทั้งสามข้อ ลงตารางเป็นทับ นอกนั้นไม่แตะ ลงตารางเป็น "ข้าม (<ข้อที่ไม่ผ่าน>)" ไฟล์ใน `.agents/` ที่ `antigravity.sh` สร้าง (`.agents/agents/`, `.agents/scripts/` และ rule ที่ของเดิมมีข้อความ `สร้างจาก .claude/rules/`) ไม่ใช้สามข้อนี้ ทับได้เลย เพราะเป็นสำเนาจาก `.claude/` ของโปรเจกต์ ถ้าข้ามจะได้กฎครึ่งเก่าครึ่งใหม่
  1. commit `BASE` วางไฟล์นี้เอง: `git diff-tree --root -r --name-only BASE -- <ไฟล์>` พิมพ์ชื่อไฟล์ (ไฟล์ที่ init ครั้งก่อนข้ามไว้จะไม่อยู่ใน BASE จึงไม่ถูกทับ)
  2. โปรเจกต์ไม่ได้แก้หลังจากนั้น: `git diff --quiet BASE -- <ไฟล์>` คืน 0
  3. ไม่มีบรรทัด override: `grep -qE '^> [^:]+:' <ไฟล์>` ไม่เจอ (จับทั้ง `> override:` และรูปแบบเก่า `> <ชื่อโปรเจกต์>:` เพื่อไม่ทับ override ที่ยังไม่ได้แปลง)
- ชุดกฎ int (`int.md`, `int-plan.md`, `int-local.md`, `int-override.md`) วางหรือข้ามพร้อมกัน: เมื่อมีไฟล์ `DIFF` ในชุด ทับได้เมื่อไฟล์ `DIFF` ทุกไฟล์ของชุดผ่านสามข้อ และ `override-check.sh list` (หัวข้อ "ย้าย override ของชุดกฎ int" ข้อ 6) ไม่พิมพ์อะไร นอกนั้นข้ามทั้งชุดรวมไฟล์ `NEW` ลงตารางเป็น "ข้าม (ชุดกฎ int)" และใส่ผลของ `list` ในสรุป โหมดนี้ไม่ย้าย override
- `AGENTS.md` และ `.claude/design/DESIGN.md` ไม่ทับในโหมดนี้เสมอ (มีเนื้อหาของโปรเจกต์ เช่น บรรทัด `- Gate 2:` และแบรนด์ลูกค้า) ลงตารางเป็นข้าม และเขียนในสรุปว่า `AGENTS.md` ต้องรวมเองรวมถึงบรรทัด `int-dev:` และถ้ายังไม่มีบรรทัด `- E2E:` กับ `- Local:` ให้พิมพ์สองบรรทัดที่ต้องเติมพร้อมค่าที่เสนอ
- `.claude/settings.json` และ `.agents/hooks.json` (เมื่อ `tool=both`): รวมโดยไม่ถามเมื่อ `rc` เป็น 0 และไม่ถูกห้ามเขียน (การรวมไม่ลบของโปรเจกต์; `.agents/hooks.json` อัปเดตเฉพาะ key `int-guard`) บรรทัด `WARN` ไปอยู่ในสรุป
- `package.json` ที่ `prepare` เป็นค่าอื่น หรือ diff เปลี่ยนบรรทัดอื่นด้วย: ข้าม
- สรุป: ตารางข้อ 7 และ `diff -u` ของทุกไฟล์ที่ข้าม (ไฟล์ละไม่เกิน 40 บรรทัด บอกจำนวนบรรทัดทั้งหมด) ในข้อความเดียว ใน Orca ส่งผ่าน `orca orchestration send` ถึง coordinator ให้ตัดสินไฟล์ที่ข้ามครั้งเดียว

## 1. ตรวจ git repo

รัน `git rev-parse --show-toplevel` ถ้าไม่สำเร็จให้แจ้งว่า "ต้องรันใน git repo" แล้วหยุด ผลลัพธ์คือ `ROOT`

## โหมด migrate (ย้ายออกจาก ECC)

ทำเมื่ออาร์กิวเมนต์มี `migrate` แล้วจบที่หัวข้อนี้ ไม่ทำข้อ 2–7

1. รัน `git rev-parse --abbrev-ref HEAD` ถ้าเป็น `main` หรือ `master` ให้แจ้งว่า "สร้าง branch ก่อน: `git switch -c chore/int-no-ecc`" แล้วหยุด ห้ามสร้าง branch เอง
2. เก็บผล `git status --porcelain` ไว้เทียบตอนจบ และสร้าง `STAGE="$(mktemp -d)"`
3. อ่าน `${CLAUDE_PLUGIN_ROOT}/skills/doctor/SKILL.md` แล้วทำข้อ 3 กับ "ข้อเสนอการย้าย" ตามนั้นเพื่อได้รายการ action ถ้าคำสั่งถูกบล็อกให้อ่านไฟล์แทนตามที่ doctor บอก ไม่มี action ให้แจ้งว่า "ไม่มีของเหลือจาก ECC" แล้วหยุด
4. ทำทีละ action ตามลำดับ ก่อนทำแต่ละ action แสดงสิ่งที่จะเปลี่ยนแล้วถาม "ทำ" หรือ "ข้าม" ตามกติกาการถามไฟล์ `DIFF` ในข้อ 6

| action | preview | วิธีทำ |
| --- | --- | --- |
| ลบ (ข้อเสนอข้อ 1, 2, 4, 5) | รายชื่อไฟล์จาก `git ls-files <path>` | `git rm -q -- "<path>"` เท่านั้น ห้ามใช้ `rm` ห้ามลบ path ที่ไม่อยู่ในข้อเสนอ |
| `agents.md` (ข้อ 2) | ไฟล์ใหม่ | `cp "${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/agents.md" .claude/rules/agents.md` เมื่อยังไม่มีไฟล์ |
| settings (ข้อ 3) | `diff -u .claude/settings.json "$STAGE/settings.json"` | เขียนผล `jq` ลง `$STAGE/settings.json` ผ่าน `jq -e .` แล้วจึง `cp` ทับ ถ้า `jq` ถูกบล็อก ห้ามแก้ไฟล์ด้วยวิธีอื่น ให้ข้ามและบอก key ที่ต้องลบให้ผู้ใช้แก้เอง |
| บรรทัดใน CLAUDE.md, AGENTS.md (ข้อ 6) | `diff -u <ไฟล์> "$STAGE/<ไฟล์>"` | หนึ่งไฟล์ถามครั้งเดียว คัดไฟล์ไป `$STAGE` ลบบรรทัดที่เจอจากล่างขึ้นบน (`sed -i '<n>d'`) แล้วจึง `cp` กลับ ถ้าลบแล้วประโยคขาดความหมาย ให้เสนอข้อความใหม่ที่ไม่อ้าง ECC แทนการลบ |
| ไฟล์ของ repo ที่อ้าง ECC (ข้อ 7) | รายชื่อไฟล์ | แสดงเท่านั้น ไม่แก้ |

5. ห้าม commit และห้ามแก้ไฟล์นอกตารางข้างบน
6. จบด้วยการทำ `/int:doctor` ทุกข้อตามไฟล์ doctor แล้วแสดงตารางของ doctor, `git status --porcelain` ก่อนและหลัง และขั้นต่อไปของผู้ใช้: ตรวจ `git diff`, รัน `/int:init` เพื่ออัปเดตไฟล์มาตรฐานที่ยังต่าง, commit เอง

## 2. รับ stack และ design

ค่าที่รับ: `stack` คือ `nextjs`, `wp-theme`, `wp-plugin`, `event-landing` หรือ `none`, `addon=supabase` (ใช้กับ `nextjs` เท่านั้น) และ `design` คือ `int` หรือ `client`

ตรวจชนิดโปรเจกต์ที่ `ROOT` รันทีละคำสั่ง คำสั่งที่ไม่เจอไฟล์ถือว่าไม่ตรง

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

ไม่ตรงข้อใดคือ `none` แล้วถามยืนยันด้วย AskUserQuestion ครั้งเดียว ตัวเลือกแรกคือค่าที่ตรวจพบ (ใส่ "(แนะนำ)") ถ้าตรงหลายข้อให้ทุกค่าที่ตรงเป็นตัวเลือก ถ้าอาร์กิวเมนต์ระบุ `stack=` (รวม `addon=` เช่น `stack=nextjs addon=supabase` คือ `nextjs+supabase`) และตรงกับที่ตรวจพบไม่ต้องถาม ถ้าไม่ตรงให้ถามโดยแสดงทั้งสองค่า ถ้าไม่ระบุ `design=` ให้ถามในการเรียกเดียวกัน

เมื่อมี addon ค่า `STACK` ที่ใส่ใน AGENTS.md คือ `nextjs+supabase` ส่วน `STACK_DIR` คือ stack หลัก (เช่น `nextjs`)

`tool` คือ `claude` (ค่าเริ่มต้น) หรือ `both` (`both` วางไฟล์ของ Google Antigravity เพิ่ม: `GEMINI.md`, `.agents/rules/`, `.agents/agents/`, `.agents/scripts/`) ถ้าไม่ระบุ `tool=` และโปรเจกต์มี `GEMINI.md` อยู่แล้วให้ใช้ `both` ไม่ต้องถาม

`design=client` คือโปรเจกต์ลูกค้า จะไม่คัด DESIGN ของ INT แต่สร้าง `.claude/design/DESIGN.md` เปล่าให้กรอกแบรนด์ลูกค้า

## 3. ถามคำสั่ง Check, Test, Build, Gate 2, E2E, Local

ถามผู้ใช้ทั้งสามคำสั่ง ค่าเริ่มต้นที่เสนอคือ `.check`, `.test`, `.build` ใน `${CLAUDE_PLUGIN_ROOT}/templates/stacks/<STACK_DIR>/stack.json` (`stack=none` ไม่มีค่าเริ่มต้น) และถามในการเรียกเดียวกันว่ามีคำสั่งตรวจก่อน Gate 2 เพิ่มไหม (เช่น `pnpm ci:local`) ค่าเริ่มต้นคือ `ไม่มี` ค่านี้เป็น `GATE2_CMD`

ถ้า `AGENTS.md` ของโปรเจกต์มีบรรทัด `> override: int-checks` อย่าเสนอ `.check` ของ stack (เช่น `pnpm check:all` ซึ่งมาจากชุด check กลาง) ให้ถามคำสั่ง Check ของโปรเจกต์ โดยใช้ค่าใน `AGENTS.md` เป็นค่าเริ่มต้นถ้ามี

ถามอีกสองคำสั่งในรอบเดียวกัน: E2E (`E2E_CMD`, ค่าเริ่มต้นคือ `.e2e` ใน stack.json เดียวกัน `stack=none` คือ `ไม่มี` รันเฉพาะใน `/int:release`) และ Local (`LOCAL_CMD`, คำสั่งเปิดระบบให้เจ้าของลอง ค่าเริ่มต้นคือ `docker compose up -d --build --wait --remove-orphans` งานที่ไม่มีระบบให้เปิดตอบ `ไม่มี`) Test และ Gate 2 ต้องไม่มี e2e

แต่ละค่าต้องไม่ว่าง เป็นบรรทัดเดียว ไม่มี `'`, `: ` หรือ ` #` และไม่ขึ้นต้นด้วยอักขระพิเศษของ YAML (`{ [ & * ! | > " % @` และ backtick) เพราะค่าจะถูกใส่ในคำสั่ง shell แบบ single quote และวางลงใน `lefthook.yml` ถ้าไม่ผ่านให้ขอให้ห่อเป็น script ใน `package.json` แล้วถามใหม่

## 4. เตรียมไฟล์ใน staging

ทุกไฟล์เตรียมในโฟลเดอร์ชั่วคราวก่อน เพื่อเทียบกับโปรเจกต์หลังแทนค่าแล้ว

```bash
STAGE="$(mktemp -d)"
cp -R "${CLAUDE_PLUGIN_ROOT}/templates/base/." "$STAGE/"
mkdir -p "$STAGE/docs"
cp -R "${CLAUDE_PLUGIN_ROOT}/templates/docs/." "$STAGE/docs/"
echo "$STAGE"
```

ถ้า `stack` ไม่ใช่ `none` ให้คัด rule ทุกชั้นใน `.layers` ของ stack.json (เช่น `wp-theme` คือ `wordpress` แล้ว `wp-theme`) และรวม `.allow` เข้า `permissions.allow` แทน `<STACK_DIR>` ด้วยค่าจริง

```bash
SJ="${CLAUDE_PLUGIN_ROOT}/templates/stacks/<STACK_DIR>/stack.json"
for l in $(jq -r '.layers[]' "$SJ"); do cp -R "${CLAUDE_PLUGIN_ROOT}/templates/stacks/$l/.claude" "$STAGE/"; done
bash "${CLAUDE_PLUGIN_ROOT}/skills/init/stack-allow.sh" "$STAGE/.claude/settings.json" "$SJ" "ROOT/package.json" > "$STAGE/settings.json.new"
jq -e . "$STAGE/settings.json.new" > /dev/null && mv "$STAGE/settings.json.new" "$STAGE/.claude/settings.json"
```

script ไม่เพิ่ม allow ของ e2e เมื่อ `ROOT/package.json` ไม่มี script นั้น (หรือไม่มีไฟล์) allow ที่โปรเจกต์มีอยู่แล้วไม่ถูกลบ ถ้า `jq -e` ไม่ผ่านให้หยุดและรายงาน

ชั้นที่มีโฟลเดอร์ `files/` (ตอนนี้มีแค่ `nextjs`: script ตรวจ `scripts/int-checks/` และ `int-checks.config.mjs`) ให้คัดเข้าราก staging ด้วย ไฟล์เหล่านี้เทียบและวางตามข้อ 6 เหมือนไฟล์อื่น

```bash
STAGE='...' && SJ="${CLAUDE_PLUGIN_ROOT}/templates/stacks/<STACK_DIR>/stack.json" && for l in $(jq -r '.layers[]' "$SJ"); do d="${CLAUDE_PLUGIN_ROOT}/templates/stacks/$l/files"; [ -d "$d" ] && cp -R "$d/." "$STAGE/"; done; true
```

ถ้า `addon=supabase`:

```bash
cp -R "${CLAUDE_PLUGIN_ROOT}/templates/stacks/supabase/.claude" "$STAGE/"
```

ถ้า `stack=none` หรือ `.lint` ใน stack.json เป็น `false` ให้ตัดงาน `lint` ออกจาก lefthook เพราะผูกกับ pnpm และ eslint:

```bash
perl -0pi -e 's/^    lint:\n(      .*\n)+//m' "$STAGE/lefthook.yml"
```

ถ้า `tool=both` คัดเฉพาะ `GEMINI.md` เข้า staging ตอนนี้ ส่วน `.agents/` สร้างในข้อ 6 หัวข้อ "สร้างไฟล์ Antigravity" หลังวาง `.claude/` แล้ว:

```bash
STAGE='...' && cp -R "${CLAUDE_PLUGIN_ROOT}/templates/antigravity/." "$STAGE/"
```

script แปลงทุกไฟล์ใน `.claude/rules/` (รวม `stack/` และ `stack/supabase/`) เป็น `.agents/rules/<path ที่ / เป็น ->.md` ที่มีแค่ frontmatter (`paths:` เป็น `trigger: glob` + `globs:`, ไม่มี `paths:` เป็น `trigger: always_on`) และบรรทัด `@[ชื่อ](../../.claude/rules/<path>)` ที่ดึงเนื้อจากไฟล์ต้นฉบับ กฎจึงมีที่เดียว (ไฟล์ที่เกิน 24,000 bytes หลังขยาย include จะแบ่งตามหัวข้อ `## ` เป็น `<ชื่อ>.md`, `<ชื่อ>-2.md`, … ใช้ frontmatter เดียวกัน และเตือนเมื่อหัวข้อเดียวเกิน 24,000 bytes หรือกฎ `always_on` รวมเกิน 60,000 bytes), แปลง `.claude/agents/*.md` เป็น `.agents/agents/` เนื้อเดิม frontmatter ของ Antigravity, คัด `plan-check.sh` และ `int-guard.sh` จาก plugin ไปที่ `.agents/scripts/` และรวม key `int-guard` เข้า `.agents/hooks.json` (กฎ deny ที่แปลงไม่ได้พิมพ์ `WARN agy-deny-unmapped`) ไฟล์ทั้งหมดเทียบและวางตามข้อ 6 เหมือนไฟล์อื่น (`.agents/hooks.json` รวมเหมือน `settings.json` ไม่ทับ) `antigravity.test.sh` ข้าง script เป็น self-check ตอนแก้ script ใน int-dev ไม่ต้องรันตอน init

## 5. Design

ถ้า `design=int`:

```bash
mkdir -p "$STAGE/.claude/design"
cp -R "${CLAUDE_PLUGIN_ROOT}/design-profiles/int/." "$STAGE/.claude/design/"
```

ถ้า `design=client` ให้สร้าง `$STAGE/.claude/design/DESIGN.md` ด้วยเนื้อหานี้:

```markdown
# Design Profile: <ชื่อแบรนด์ลูกค้า>

Component library:
Fonts:
Themes:
Source:

## หลักการ
## สี
## ธีมสว่างและมืด
## ตัวอักษร
## ระยะและ layout
## โครงสร้างหน้าจอ
## ข้อความ (UX writing)
## ไอคอน
## สถานะและการตอบสนอง
## ห้าม
```

## 6. แทนค่า เทียบ และวางไฟล์

### แทน placeholder

ใส่ค่าที่ได้ผ่านตัวแปรแวดล้อม เพื่อให้อักขระพิเศษในคำสั่งไม่ถูกตีความ `VERSION` อ่านจาก `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`

```bash
VERSION='...' STACK='...' DESIGN='...' CHECK_CMD='...' TEST_CMD='...' BUILD_CMD='...' GATE2_CMD='...' E2E_CMD='...' LOCAL_CMD='...' \
  perl -pi -e 's/\{\{(?<k>VERSION|STACK|DESIGN|CHECK_CMD|TEST_CMD|BUILD_CMD|GATE2_CMD|E2E_CMD|LOCAL_CMD)\}\}/$ENV{$+{k}}/g' "$STAGE/AGENTS.md" "$STAGE/lefthook.yml"
grep -rn '{{' "$STAGE" --include='AGENTS.md' --include='lefthook.yml'
```

ถ้า `grep` ยังเจอ `{{` ให้หยุดและรายงาน

ถ้า `AGENTS.md` ของโปรเจกต์มีบรรทัด `> override: lefthook` (โปรเจกต์ตัดสินแล้วว่าไม่ใช้ lefthook ตาม `doctor` ข้อ 5) ให้เอา `lefthook.yml` ออกจาก staging ก่อนเทียบ ลงตาราง `lefthook.yml` เป็น "ข้าม (override: lefthook)" และข้ามหัวข้อ "เพิ่ม prepare ใน package.json" กับขั้นตอนที่ 2 ในสรุป เพราะไม่อย่างนั้น init รันซ้ำจะคัด `lefthook.yml` กลับมาเป็น `NEW`

```bash
STAGE='...' && cd "ROOT" && grep -qm1 '^> override: lefthook' AGENTS.md 2>/dev/null && rm -f "$STAGE/lefthook.yml" && echo "LEFTHOOK-OVERRIDE" || true
```

`int-checks.config.mjs` เป็นไฟล์ของโปรเจกต์ (ทิศข้ามโดเมน หนี้ที่รู้แล้ว ไฟล์ยกเว้น) init วางให้ครั้งแรกเท่านั้น ถ้าโปรเจกต์มีอยู่แล้วให้เอาออกจาก staging ก่อนเทียบ ลงตารางเป็น "ข้าม (ไฟล์ของโปรเจกต์)"

```bash
STAGE='...' && cd "ROOT" && [ -f int-checks.config.mjs ] && rm -f "$STAGE/int-checks.config.mjs" && echo "KEEP-CHECKS-CONFIG" || true
```

ถ้า `AGENTS.md` ของโปรเจกต์มีบรรทัด `> override: int-checks` (โปรเจกต์ตัดสินแล้วว่าไม่ใช้ชุด check กลาง ตาม `doctor` ข้อ 12) ให้เอา `scripts/int-checks/` และ `int-checks.config.mjs` ออกจาก staging ก่อนเทียบ ลงตารางเป็น "ข้าม (override: int-checks)" และข้ามหัวข้อ "เพิ่ม check:* ใน package.json" ไฟล์ที่โปรเจกต์มีอยู่แล้วไม่ลบ

```bash
STAGE='...' && cd "ROOT" && grep -qm1 -E '^> override: int-checks([[:space:]]|$)' AGENTS.md 2>/dev/null && rm -rf "$STAGE/scripts/int-checks" "$STAGE/int-checks.config.mjs" && echo "INT-CHECKS-OVERRIDE" || true
```

### ย้าย override ของชุดกฎ int

`int.md`, `int-plan.md`, `int-local.md`, `int-override.md` เป็นชุดเดียว บรรทัด `> override:` ใน `int.md` เดิมของโปรเจกต์อาจอยู่ใต้กฎที่ย้ายไปไฟล์อื่นแล้ว ทำก่อนเทียบ:

```bash
STAGE='...' && bash "${CLAUDE_PLUGIN_ROOT}/skills/init/override-check.sh" list "ROOT" "$STAGE"
```

ไม่พิมพ์อะไร: ข้ามหัวข้อนี้ พิมพ์: บรรทัดละ override คั่นด้วย tab คือ `ไฟล์:บรรทัด`, หัวข้อ, กฎข้อที่อยู่ข้างบน, ข้อความ

1. เติมแต่ละบรรทัดด้วย Edit ลงไฟล์ใน `$STAGE/.claude/rules/` ใต้กฎข้อเดียวกันตามตารางข้างล่าง คัดข้อความตรงตัว (รูปแบบเก่า `> <ชื่อโปรเจกต์>:` ก็ไม่แปลง) กฎที่ถูกตัดหรือหาไม่เจอให้วางท้ายหัวข้อเดิมใน `int.md` แล้วบอกในคำถาม ห้ามแก้หรือเพิ่มบรรทัดอื่น รวมบรรทัดว่าง
2. ตรวจ:

```bash
STAGE='...' && bash "${CLAUDE_PLUGIN_ROOT}/skills/init/override-check.sh" verify "ROOT" "$STAGE"; echo "rc=$?"
```

3. `LOST <ข้อความ>` หรือ `EDITED <ไฟล์>` (`rc=1`): แก้ staging แล้วตรวจใหม่ ยังไม่ผ่านห้ามวางไฟล์ของชุดนี้ และลงตารางเป็น "ข้าม (ชุดกฎ int)"

| หัวข้อเดิมใน `int.md` | ไปอยู่ |
| --- | --- |
| 5 ขั้น, รูปแบบการถาม, คนเขียนทีละคน, ข้อตรวจตอน review, Corporate Identity, ผิดซ้ำสองครั้ง, ห้าม | `int.md` หัวข้อเดิม |
| เครื่องมือตามเฟส, ผลจาก subagent | `int.md` หัวข้อ "เครื่องมือตามเฟส" |
| Slash command ตามขั้น | `int.md` · รายการ "รู้ขั้นจากไฟล์" ไป `int-plan.md` หัวข้อ "รู้ขั้นจากไฟล์" |
| Gate | `int.md` · รูปแบบบันทึก (`Analyze:`, `PR ของ L:`, `ผลตรวจ:` ของ Gate 2) ไป `int-plan.md` หัวข้อ "บันทึก Gate" |
| ขนาดงาน | `int.md` · บรรทัดบันทึกหลัง clarify และตอนเปิด PR ไป `int-plan.md` หัวข้อ "บันทึกขนาดงาน" |
| Plan | `int.md` · รูปแบบบรรทัดและไฟล์ plan ไป `int-plan.md` หัวข้อ "รูปแบบไฟล์ plan" |
| Override กฎ | `int.md` · วิธีเขียนและกรณีพิเศษไป `int-override.md` |
| เปิดระบบบนเครื่อง | `int.md` (ข้อห้าม) · ขั้นตอนไป `int-local.md` |

4. วางหรือข้ามทั้งชุดพร้อมกัน ตัดสิน `int.md` ก่อน `int-*.md` เมื่อ `int.md` เป็น `DIFF` ให้ถามครั้งเดียวสำหรับทั้งชุดตามกติกาการถามไฟล์ `DIFF` (`preview` คือ diff ของทุกไฟล์ในชุดที่เป็น `DIFF`) มี override ให้ใส่ตาราง "override | เดิมอยู่ใต้ | ไปอยู่ที่" ในคำถาม ตัวเลือกคือ "ทับและย้าย override N บรรทัด (แนะนำ)" กับ "ข้าม"
5. `int.md` ของโปรเจกต์ต่างจาก staging แต่ไม่ถูกทับไม่ว่าเพราะอะไร (ผู้ใช้เลือกข้าม, ตรวจไม่ผ่าน, มี override หรือโปรเจกต์แก้เนื้อไฟล์เอง): เอา `int-*.md` ออกจาก staging ด้วย ไม่สร้างและไม่ทับ เพื่อไม่ให้กฎสองรุ่นอยู่ด้วยกัน ลงตารางเป็น "ข้าม (ชุดกฎ int)" `int.md` เป็น `NEW`, `SAME` หรือ `OVERRIDE`: ไฟล์ `int-*.md` ทำตามตารางปกติ
6. โหมด `overwrite=unchanged`: รันแค่ `list` ไม่แก้ staging และทำตามข้อชุดกฎ int ของโหมดนั้น

### เทียบกับโปรเจกต์

```bash
cd "$STAGE" && find . -type f ! -path ./gitignore.append | sort | while IFS= read -r f; do
  t="ROOT/${f#./}"
  if [ ! -e "$t" ]; then echo "NEW $f"; elif cmp -s "$f" "$t"; then echo "SAME $f"; elif diff -q -I '^> override:' "$f" "$t" >/dev/null; then echo "OVERRIDE $f"; else echo "DIFF $f"; fi
done
```

| ผล | ทำอย่างไร | ลงตารางเป็น |
| --- | --- | --- |
| `NEW` | `mkdir -p` โฟลเดอร์ปลายทาง แล้ว `cp` จาก staging | สร้าง |
| `SAME` | ไม่แตะ | ข้าม (เหมือนเดิม) |
| `OVERRIDE` (ต่างแค่บรรทัด override ตามหัวข้อ "Override กฎ" ใน `int.md`) | ไม่แตะ | ข้าม (เหมือนเดิม + override) |
| `DIFF` ของ `.claude/settings.json` | รวมตามหัวข้อ "รวม settings.json" ห้ามทับ | รวม หรือ ข้าม (ผู้ใช้เลือก) |
| `DIFF` ของ `.agents/hooks.json` | `antigravity.sh` รวมเฉพาะ key `int-guard` แล้ว เทียบ `diff -u <(jq . .agents/hooks.json) <(jq . "$STAGE/.agents/hooks.json")` diff ว่างคือข้าม (มีครบแล้ว) ต่างให้ถาม "รวม (แนะนำ)" หรือ "ข้าม" ห้ามทับ hook อื่นของโปรเจกต์ | รวม หรือ ข้าม (ผู้ใช้เลือก) |
| `DIFF` ไฟล์อื่น | รัน `diff -u <ไฟล์เดิม> <ไฟล์ใหม่>` แล้วถาม "ทับ" หรือ "ข้าม" ตามกติกาด้านล่าง | ทับ หรือ ข้าม (ผู้ใช้เลือก) |

กติกาการถามไฟล์ `DIFF` (ผู้ใช้ไม่เห็นผลของ tool และไม่เห็นข้อความก่อนหน้าขณะ dialog เปิด):

- ใช้ AskUserQuestion หนึ่งครั้งต่อหนึ่งไฟล์ รอคำตอบก่อนไปไฟล์ถัดไป ห้ามรวมหลายไฟล์ในการเรียกเดียว
- ไฟล์เดิมมีบรรทัด override และไม่ใช่ชุดกฎ int (`grep -nE '^> [^:]+:' <ไฟล์เดิม>` เจอ ตามหัวข้อ "Override กฎ" ใน `int.md` รวมรูปแบบเก่า `> <ชื่อโปรเจกต์>:`): ใส่ในคำถามว่า "ทับแล้ว override N บรรทัดจะหาย" พร้อมบรรทัดนั้น ตัวเลือกแรกคือ "ข้าม (แนะนำ)" ถ้าเลือกทับ ให้แสดงบรรทัด override ที่หายในสรุปเพื่อให้ผู้ใช้คัดกลับ
- ตัวเลือก "ทับ" และ "ข้าม" ต้องมีฟิลด์ `preview` ที่เป็นผล `diff -u` จริงแบบไม่สรุป ยาวเกิน 80 บรรทัดให้ตัดและบอกจำนวนบรรทัดทั้งหมด
- ถ้าไม่มี AskUserQuestion ให้พิมพ์ diff เป็น code block แล้วถามในข้อความ
- ไฟล์ใน `scripts/int-checks/` เป็นของ plugin ค่าของโปรเจกต์อยู่ใน `int-checks.config.mjs` ตัวเลือกแรกคือ "ทับ (แนะนำ)" ถ้าโปรเจกต์แก้ script เอง ให้บอกในคำถามว่าย้ายค่านั้นไป config (เช่น `baseline`, `prismaAllow`) หรือเสนอแก้ที่ int-dev

วางไฟล์ด้วย `cp` เท่านั้น ห้ามพิมพ์เนื้อหาใหม่ เพื่อให้ไฟล์ตรงกับ template ทุกไบต์

### รวม settings.json

โปรเจกต์มี `.claude/settings.json` อยู่แล้ว ทับจะลบ hook และ allow ของโปรเจกต์ ข้ามจะทำให้ allow ของ stack ไม่เข้า จึงรวมด้วย script เดียวนี้ ห้ามเขียน `jq` รวมเอง

ไฟล์ที่สามเป็นต้นไปคือ settings อื่นที่ script อ่านเฉพาะ `deny` เพื่อดูว่าห้าม Claude เขียนไฟล์นี้หรือไม่ ไฟล์ที่ไม่มีจะข้ามไป script ยังอ่าน `.claude/hooks/*` หา hook ที่อ้าง `settings.json` นอกคอมเมนต์ แล้วพิมพ์ `WARN write-denied` พร้อมชื่อไฟล์ ไม่ต้อง grep เอง

```bash
STAGE='...' && cd "ROOT" && bash "${CLAUDE_PLUGIN_ROOT}/skills/init/merge-settings.sh" .claude/settings.json "$STAGE/.claude/settings.json" \
  .claude/settings.local.json "$HOME/.claude/settings.json" /etc/claude-code/managed-settings.json \
  > "$STAGE/settings.merged.json" 2> "$STAGE/settings.warn"; echo "rc=$?"
cat "$STAGE/settings.warn"
```

ถ้า `rc` เป็น 0 จึงดู diff:

```bash
STAGE='...' && cd "ROOT" && diff -u <(jq . .claude/settings.json) "$STAGE/settings.merged.json"
```

script รวมแบบนี้: `permissions.allow` และ `deny` เอาของโปรเจกต์ขึ้นก่อนตามลำดับเดิม ต่อด้วยกฎของ template ที่ยังไม่มี ไม่ลบกฎของโปรเจกต์, `enabledPlugins["int@int-dev"]` เป็น `true`, `extraKnownMarketplaces.googlechrome` เป็นค่าของ template เสมอ (ล็อก commit ของ modern-web-guidance ให้ตามมาตรฐาน) ส่วน `enabledPlugins["modern-web-guidance@googlechrome"]` ใช้ค่าของโปรเจกต์ถ้ามี (repo ที่ไม่มีหน้าเว็บตั้ง `false` ได้) ไม่มีจึงเป็น `true`, key อื่นทุกตัว (`hooks`, `env`, `enabledPlugins` ตัวอื่น ฯลฯ) ใช้ค่าของโปรเจกต์ เพิ่มเฉพาะ key ที่โปรเจกต์ยังไม่มี diff เทียบกับ `jq .` ของไฟล์เดิมเพื่อให้เห็นเฉพาะสิ่งที่เปลี่ยน ไม่ใช่การจัดรูปแบบ

ตรวจตามลำดับ ข้อแรกที่ตรงคือผล:

| ผล | ทำอย่างไร |
| --- | --- |
| `rc` ไม่ใช่ 0 | หยุดและรายงานข้อความ error (ไฟล์ settings ไม่ใช่ JSON object หรือ `allow`/`deny` ไม่ใช่ array) ไม่ดู diff |
| diff ว่าง | ไม่แตะ ลงตารางเป็นข้าม (มีครบแล้ว) |
| ถูกห้ามเขียน: `settings.warn` มี `WARN write-denied` (จาก deny หรือ hook), หรือรู้ว่ามี deny หรือ guard ใดกันไฟล์นี้ | ไม่เขียน ไม่ถาม และห้ามหาทางเขียนด้วยวิธีอื่น (`cp`, `tee`, `jq`, Edit, Write ฯลฯ) แสดง `$STAGE/settings.merged.json` ทั้งไฟล์ใน code block พร้อม diff และ `WARN` ทุกบรรทัด บอกให้ผู้ใช้วางเอง ลงตารางเป็นข้าม (ผู้ใช้วางเอง) |
| อื่นๆ | ถามตามกติกาการถามไฟล์ `DIFF` ตัวเลือกแรกคือ "รวม (แนะนำ)" preview เป็นบรรทัด `WARN` แล้วตามด้วย diff ข้างบน ตัวเลือกที่สองคือ "ข้าม" (ไม่มี "ทับ" เพราะจะลบ hook และกฎของโปรเจกต์) |

ถ้าผู้ใช้เลือก "รวม" สำรองไฟล์เดิมก่อนแล้วจึงวาง ถ้า `cp` ถูกปฏิเสธให้ทำตามแถว "ถูกห้ามเขียน" แทน:

```bash
STAGE='...' && cd "ROOT" && cp .claude/settings.json .claude/settings.json.bak-int && cp "$STAGE/settings.merged.json" .claude/settings.json
```

ลงตารางเป็นรวม ทุกบรรทัด `WARN` ต้องอยู่ในสรุป: `conflict` คือกฎอยู่ทั้ง allow และ deny (deny ชนะ) ให้ผู้ใช้เลือกเอาออกเอง, `ecc` คือของ ECC ที่ไม่ลบให้ ให้รัน `/int:init migrate`, `int` คือ `int@int-dev` เดิมเป็น `false`, `modern-web` คือ marketplace `googlechrome` เดิมล็อกคนละ commit รวมแล้วเป็นค่าของมาตรฐาน, `env-example` คือ deny แบบเดิมเช่น `Read(./.env.*)` ที่กัน `.env.example` ด้วย ให้ผู้ใช้เลือกลบเอง

`merge-settings.test.sh` ข้าง script เป็น self-check ตอนแก้ script ใน int-dev ไม่ต้องรันตอน init

### สร้างไฟล์ Antigravity

ทำเมื่อ `tool=both` หลังวาง `.claude/` และรวม `settings.json` แล้ว script อ่าน `.claude/` ของโปรเจกต์ (ไม่ใช่ของ staging) เพราะไฟล์ที่ถูกแบ่งและ `.agents/agents/` เป็นสำเนาเนื้อหา ถ้าสร้างจาก staging บรรทัด override และ rule ของโปรเจกต์จะไม่ไปถึง agy `.agents/hooks.json` เดิมของโปรเจกต์ถูกรวมเฉพาะ key `int-guard`

```bash
STAGE='...' && bash "${CLAUDE_PLUGIN_ROOT}/skills/init/antigravity.sh" "ROOT" "$STAGE" && cd "$STAGE" && find .agents -type f | sort | while IFS= read -r f; do t="ROOT/$f"; if [ ! -e "$t" ]; then echo "NEW $f"; elif cmp -s "$f" "$t"; then echo "SAME $f"; else echo "DIFF $f"; fi; done
```

วางตามตารางข้างบน

### ต่อท้าย .gitignore

```bash
cd "ROOT" && touch .gitignore
[ -n "$(tail -c1 .gitignore)" ] && echo >> .gitignore
while IFS= read -r line; do
  grep -qxF -- "$line" .gitignore || { printf '%s\n' "$line" >> .gitignore; echo "ADDED $line"; }
done < "${CLAUDE_PLUGIN_ROOT}/templates/base/gitignore.append"
```

ถ้ามีบรรทัด `ADDED` ลงตารางเป็นแก้ไข ถ้าไม่มีลงตารางเป็นข้าม

### เพิ่ม prepare ใน package.json

ทำเมื่อมี `ROOT/package.json` และขั้นก่อนหน้าไม่พิมพ์ `LEFTHOOK-OVERRIDE` เท่านั้น (พิมพ์: ลงตารางเป็น "ข้าม (override: lefthook)") ตรวจก่อนด้วย `jq -e 'type == "object"' package.json` ถ้าไม่ผ่านให้ข้ามและรายงาน

แล้วตรวจว่า lefthook เป็น dependency แล้วหรือยังด้วย `jq -e '.devDependencies.lefthook // .dependencies.lefthook' package.json` ถ้ายังไม่มีให้ข้ามหัวข้อนี้ ลงตารางเป็นข้ามพร้อมเหตุผล "ยังไม่มี lefthook" แล้วใช้ขั้นตอนที่ 2 ในสรุป เพราะ `prepare` ที่เรียก `lefthook` ก่อนมี dependency ทำให้ `pnpm install --frozen-lockfile` (CI, Docker) พัง

| `.scripts.prepare` ปัจจุบัน | ทำอย่างไร |
| --- | --- |
| ไม่มี | เพิ่ม (คำสั่งด้านล่าง) |
| `lefthook install` | ข้าม |
| ค่าอื่น | แสดงค่าเดิม แล้วถาม "ทับ" หรือ "ข้าม" |

```bash
cd "ROOT" && jq '.scripts.prepare = "lefthook install"' package.json > "$STAGE/package.json.new"
diff -u package.json "$STAGE/package.json.new"
```

ถ้า diff เปลี่ยนเฉพาะส่วนของ `scripts` และ `prepare` ให้ `cp "$STAGE/package.json.new" package.json` ถ้ามีบรรทัดอื่นเปลี่ยนด้วย เช่น `jq` จัดรูปแบบไฟล์ใหม่ ให้ถามตามกติกาการถามไฟล์ `DIFF` ก่อน

### เพิ่ม check:* ใน package.json

ทำเมื่อมี `ROOT/package.json`, stack.json มี `.scripts` และขั้นก่อนหน้าไม่พิมพ์ `INT-CHECKS-OVERRIDE` เท่านั้น ตรวจ `jq -e 'type == "object"' package.json` ก่อนเหมือนหัวข้อบน เพิ่มเฉพาะชื่อที่โปรเจกต์ยังไม่มี ไม่ทับของเดิม:

```bash
STAGE='...' && cd "ROOT" && SJ="${CLAUDE_PLUGIN_ROOT}/templates/stacks/<STACK_DIR>/stack.json" && jq --slurpfile s "$SJ" '(.scripts // {}) as $p | .scripts = ($p + (($s[0].scripts // {}) | with_entries(select($p[.key] == null))))' package.json > "$STAGE/package.json.checks" && diff -u package.json "$STAGE/package.json.checks"
jq -r --slurpfile s "$SJ" '($s[0].scripts // {}) as $t | .scripts // {} | to_entries[] | select($t[.key] != null and $t[.key] != .value) | "OTHER \(.key)=\(.value)"' package.json
```

ถ้า diff เปลี่ยนเฉพาะบรรทัดใน `scripts` ให้ `cp "$STAGE/package.json.checks" package.json` ลงตารางเป็นแก้ไข (diff ว่างลงเป็นข้าม) ถ้ามีบรรทัดอื่นเปลี่ยนด้วยให้ถามตามกติกาการถามไฟล์ `DIFF` บรรทัด `OTHER` คือ script ชื่อเดียวกันที่โปรเจกต์ตั้งเป็นคำสั่งอื่น (เช่น `check:all` เดิมที่ต่อคำสั่งเอง) ไม่ทับให้ แสดงในสรุปพร้อมคำสั่งของมาตรฐาน check ของโปรเจกต์เองย้ายไปใส่ `extraChecks` ใน `int-checks.config.mjs` ได้ `check:all` จึงรันทุกตัวด้วยคำสั่งเดียว

## 7. สรุป

บอกในสรุปด้วยเมื่อเจอ (ไม่แก้ `package.json` หรือ `composer.json` เรื่อง script test และ e2e): โปรเจกต์ที่มีระบบให้เปิดแต่ไม่มีไฟล์ compose หรือ compose ไม่มี `name:` · stack WordPress ไม่มี script `composer test` · คำสั่ง E2E เรียก script ที่ไม่มีอยู่ · บรรทัด Test หรือ Gate 2 มี e2e

แสดงตาราง `ไฟล์ | ผล` โดยผลเป็น สร้าง, ทับ, รวม, แก้ไข หรือ ข้าม พร้อมจำนวนรวมแต่ละแบบ และบรรทัด `WARN` ของ settings.json ถ้าลงเป็นรวม ให้บอกว่าตรวจ `git diff .claude/settings.json` แล้วลบ `.claude/settings.json.bak-int` เอง จากนั้นบอกขั้นตอนที่ผู้ใช้ต้องทำเองตามลำดับนี้:

1. ติดตั้ง `gitleaks` ให้เรียกได้จาก PATH (https://github.com/gitleaks/gitleaks)
2. ถ้า init ข้าม `prepare` เพราะยังไม่มี lefthook: `pnpm add -D -E lefthook --allow-build=lefthook` แล้ว `pnpm pkg set scripts.prepare="lefthook install"` และ commit `package.json` กับ lockfile ด้วยกัน (pnpm บล็อก build script ถ้าไม่ระบุ `--allow-build`) build ที่ไม่มี `.git` เช่น Docker ให้ใช้ `pnpm install --frozen-lockfile --ignore-scripts` หรือกัน `prepare` ไว้
3. `pnpm install`
4. ปรับ `pnpm deploy:prod` ใน `.claude/settings.json` ให้ตรงคำสั่ง deploy จริงของระบบ
5. `/int:doctor`
6. ถ้า `tool=both`: ติดตั้งหรืออัปเดต plugin ใน Antigravity CLI ด้วย `agy plugin install https://github.com/iNT-Mahidol/int-dev` (รันซ้ำเพื่อแทนที่ชุดเดิม) `.agents/hooks.json` (`int-guard`) จะบังคับรายการ `permissions.deny` จาก `.claude/settings.json` ใน Antigravity ให้อัตโนมัติ (รองรับ Linux, macOS, WSL ต้องมี `bash` และ `jq` ตรวจบรรทัด `WARN agy-deny-unmapped` ถ้ามี) และเมื่อแก้ `.claude/rules/` หรือ `.claude/agents/` ให้รัน `/int:init` ใหม่เพื่อสร้าง `.agents/` ให้ตรง
