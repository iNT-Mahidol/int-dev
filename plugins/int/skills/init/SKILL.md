---
description: วางไฟล์มาตรฐาน INT ลงในโปรเจกต์ปัจจุบัน ถามก่อนทับไฟล์ที่ต่างจากเดิมทุกไฟล์
disable-model-invocation: true
argument-hint: "[stack=nextjs|wp-theme|wp-plugin|event-landing|none] [addon=supabase] [design=int|client]"
---

# /int:init

อาร์กิวเมนต์: $ARGUMENTS

## ข้อห้าม

- ห้าม commit, push หรือรัน install ใดๆ
- ห้ามอ่านหรือแก้ `.env` และไฟล์ secret
- ห้ามทับไฟล์เงียบ ไฟล์ที่ต่างจากเดิมต้องแสดง diff และถามทีละไฟล์ ถ้าถามไม่ได้ให้ข้ามและรายงาน
- ค่าใน Bash ไม่ข้ามระหว่าง tool call ให้จำ path ของ `ROOT` และ `STAGE` แล้วเขียนเต็มทุกครั้ง ทุก block ที่ใช้ `$STAGE` (ยกเว้น block ที่สร้าง `STAGE`) ต้องขึ้นต้นด้วยการกำหนดค่าเป็น path จริง ถ้าไม่ทราบค่าให้หยุด เพราะค่าว่างจะทำให้ path ชี้ไปที่ `/`

## 1. ตรวจ git repo

รัน `git rev-parse --show-toplevel` ถ้าไม่สำเร็จให้แจ้งว่า "ต้องรันใน git repo" แล้วหยุด ผลลัพธ์คือ `ROOT`

## 2. รับ stack และ design

ค่าที่รับ: `stack` คือ `nextjs`, `wp-theme`, `wp-plugin`, `event-landing` หรือ `none`, `addon=supabase` (ใช้กับ `nextjs` เท่านั้น) และ `design` คือ `int` หรือ `client`

ตรวจชนิดโปรเจกต์ที่ `ROOT` รันทีละคำสั่ง คำสั่งที่ไม่เจอไฟล์ถือว่าไม่ตรง

```bash
jq -r '((.dependencies // {}) + (.devDependencies // {})) | [has("next"), has("@supabase/supabase-js")] | @tsv' package.json
grep -lE '^[[:space:]*#/]*Theme Name:' style.css
grep -lE '^[[:space:]*#/]*Plugin Name:' *.php
ls astro.config.*
```

| ผลที่ได้ | stack |
| --- | --- |
| `jq` ช่องแรกเป็น `true` (มี `next`) | `nextjs` ถ้าช่องที่สองเป็น `true` ด้วยคือ `nextjs+supabase` |
| `grep` พิมพ์ `style.css` | `wp-theme` |
| `grep` พิมพ์ชื่อไฟล์ `.php` | `wp-plugin` |
| `ls` พบ `astro.config.*` | `event-landing` |

ไม่ตรงข้อใดคือ `none` แล้วถามยืนยันด้วย AskUserQuestion ครั้งเดียว ตัวเลือกแรกคือค่าที่ตรวจพบ (ใส่ "(แนะนำ)") ถ้าตรงหลายข้อให้ทุกค่าที่ตรงเป็นตัวเลือก ถ้าอาร์กิวเมนต์ระบุ `stack=` และตรงกับที่ตรวจพบไม่ต้องถาม ถ้าไม่ตรงให้ถามโดยแสดงทั้งสองค่า ถ้าไม่ระบุ `design=` ให้ถามในการเรียกเดียวกัน

เมื่อมี addon ค่า `STACK` ที่ใส่ใน AGENTS.md คือ `nextjs+supabase` ส่วน `STACK_DIR` คือ stack หลัก (เช่น `nextjs`)

`design=client` คือโปรเจกต์ลูกค้า จะไม่คัด DESIGN ของ INT แต่สร้าง `.claude/design/DESIGN.md` เปล่าให้กรอกแบรนด์ลูกค้า

## 3. ถามคำสั่ง Check, Test, Build

ถามผู้ใช้ทั้งสามคำสั่ง ค่าเริ่มต้นที่เสนอคือ `.check`, `.test`, `.build` ใน `${CLAUDE_PLUGIN_ROOT}/templates/stacks/<STACK_DIR>/stack.json` (`stack=none` ไม่มีค่าเริ่มต้น)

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
jq --slurpfile s "$SJ" '.permissions.allow += ($s[0].allow - .permissions.allow)' "$STAGE/.claude/settings.json" > "$STAGE/settings.json.new"
jq -e . "$STAGE/settings.json.new" > /dev/null && mv "$STAGE/settings.json.new" "$STAGE/.claude/settings.json"
```

ถ้า `jq -e` ไม่ผ่านให้หยุดและรายงาน

ถ้า `addon=supabase`:

```bash
cp -R "${CLAUDE_PLUGIN_ROOT}/templates/stacks/supabase/.claude" "$STAGE/"
```

ถ้า `stack=none` หรือ `.lint` ใน stack.json เป็น `false` ให้ตัดงาน `lint` ออกจาก lefthook เพราะผูกกับ pnpm และ eslint:

```bash
perl -0pi -e 's/^    lint:\n(      .*\n)+//m' "$STAGE/lefthook.yml"
```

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
VERSION='...' STACK='...' DESIGN='...' CHECK_CMD='...' TEST_CMD='...' BUILD_CMD='...' \
  perl -pi -e 's/\{\{(?<k>VERSION|STACK|DESIGN|CHECK_CMD|TEST_CMD|BUILD_CMD)\}\}/$ENV{$+{k}}/g' "$STAGE/AGENTS.md" "$STAGE/lefthook.yml"
grep -rn '{{' "$STAGE" --include='AGENTS.md' --include='lefthook.yml'
```

ถ้า `grep` ยังเจอ `{{` ให้หยุดและรายงาน

### เทียบกับโปรเจกต์

```bash
cd "$STAGE" && find . -type f ! -path ./gitignore.append | sort | while IFS= read -r f; do
  t="ROOT/${f#./}"
  if [ ! -e "$t" ]; then echo "NEW $f"; elif cmp -s "$f" "$t"; then echo "SAME $f"; else echo "DIFF $f"; fi
done
```

| ผล | ทำอย่างไร | ลงตารางเป็น |
| --- | --- | --- |
| `NEW` | `mkdir -p` โฟลเดอร์ปลายทาง แล้ว `cp` จาก staging | สร้าง |
| `SAME` | ไม่แตะ | ข้าม (เหมือนเดิม) |
| `DIFF` | รัน `diff -u <ไฟล์เดิม> <ไฟล์ใหม่>` แล้วถาม "ทับ" หรือ "ข้าม" ตามกติกาด้านล่าง | ทับ หรือ ข้าม (ผู้ใช้เลือก) |

กติกาการถามไฟล์ `DIFF` (ผู้ใช้ไม่เห็นผลของ tool และไม่เห็นข้อความก่อนหน้าขณะ dialog เปิด):

- ใช้ AskUserQuestion หนึ่งครั้งต่อหนึ่งไฟล์ รอคำตอบก่อนไปไฟล์ถัดไป ห้ามรวมหลายไฟล์ในการเรียกเดียว
- ตัวเลือก "ทับ" และ "ข้าม" ต้องมีฟิลด์ `preview` ที่เป็นผล `diff -u` จริงแบบไม่สรุป ยาวเกิน 80 บรรทัดให้ตัดและบอกจำนวนบรรทัดทั้งหมด
- ถ้าไม่มี AskUserQuestion ให้พิมพ์ diff เป็น code block แล้วถามในข้อความ

วางไฟล์ด้วย `cp` เท่านั้น ห้ามพิมพ์เนื้อหาใหม่ เพื่อให้ไฟล์ตรงกับ template ทุกไบต์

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

ทำเมื่อมี `ROOT/package.json` เท่านั้น ตรวจก่อนด้วย `jq -e 'type == "object"' package.json` ถ้าไม่ผ่านให้ข้ามและรายงาน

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

## 7. สรุป

แสดงตาราง `ไฟล์ | ผล` โดยผลเป็น สร้าง, ทับ, แก้ไข หรือ ข้าม พร้อมจำนวนรวมแต่ละแบบ แล้วบอกขั้นตอนที่ผู้ใช้ต้องทำเองตามลำดับนี้:

1. ติดตั้ง `gitleaks` ให้เรียกได้จาก PATH (https://github.com/gitleaks/gitleaks)
2. `pnpm add -D lefthook --allow-build=lefthook` ต้องทำก่อน `pnpm install` เพราะ script `prepare` เรียก `lefthook` และ pnpm บล็อก build script ถ้าไม่ระบุ flag นี้
3. `pnpm install`
4. ปรับ `pnpm deploy:prod` ใน `.claude/settings.json` ให้ตรงคำสั่ง deploy จริงของระบบ
5. `/int:doctor`
