#!/usr/bin/env bash
# Self-check for the int rule set (int.md, int-*.md) and override-check.sh.
# Run: bash plugins/int/skills/init/int-rules.test.sh
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
plugin=$(cd "$here/../.." && pwd)
rules="$plugin/templates/base/.claude/rules"
ovc="$here/override-check.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fail=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }

# --- size: Antigravity cuts a rule file over 24,000 bytes
check "int.md within 24,000 bytes" '[ "$(wc -c < "$rules/int.md")" -le 24000 ]'

# --- prohibitions that must be in int.md itself, not in a file read only when needed
while IFS= read -r t; do
  check "int.md keeps: $t" 'grep -qF -- "$t" "$rules/int.md"'
done <<'EOF'
ห้ามแก้ test ให้ผ่าน
ห้าม push เข้า main
ห้าม force push
--no-verify
ห้ามอ่านหรือแก้ `.env` และ secret
ห้ามลดความเข้มของ lint, tsconfig, coverage threshold หรือ check
แล้วหยุด ห้ามลองซ้ำ
ห้ามใส่ `-v`
ห้ามรัน `docker compose config`
ไม่ใส่ secret จริงใน compose
ใช้ข้อมูลสมมติ
port ผูก `127.0.0.1`
ต้องเป็นบริการในชุดเดียวกัน
ไม่มี secret หรือข้อมูลส่วนบุคคลใน log
ต้องผ่าน `/security-review`
เข้า main เมื่อ PO พูดว่า "merge" เท่านั้น
คนอนุมัติและกดเอง
ยังไม่ merge ต้อง `/int:verify` และขอ Gate 2 ใหม่ก่อน push
`/int:pr` ทำ `git push -u`
EOF

# --- every file named in the table at the top of int.md exists
named=$(sed -n '/^| ก่อนทำ | อ่าน |/,/^$/p' "$rules/int.md" | grep -o '\.claude/rules/[a-z-]*\.md')
check "table at the top names three files" '[ "$(printf "%s\n" "$named" | wc -l)" -eq 3 ]'
for f in $named; do
  check "exists: $f" '[ -f "$plugin/templates/base/$f" ]'
done

# --- every heading the plugin names together with an int*.md file exists in that file
node - "$plugin" <<'EOF' || fail=1
const fs = require('fs'), path = require('path')
const plugin = process.argv[2], dir = path.join(plugin, 'templates/base/.claude/rules')
const heads = {}
for (const f of fs.readdirSync(dir).filter(f => /^int(-[a-z]+)?\.md$/.test(f)))
  heads[f] = fs.readFileSync(path.join(dir, f), 'utf8').split('\n').filter(l => l.startsWith('#')).join('\n')
const F = '`(?:\\.claude/rules/)?(int(?:-[a-z]+)?\\.md)`'
const walk = d => fs.readdirSync(d, { withFileTypes: true }).flatMap(e => e.isDirectory() ? walk(path.join(d, e.name)) : [path.join(d, e.name)])
let refs = 0
const bad = []
for (const file of walk(plugin).filter(f => /\.(md|sh)$/.test(f) && !/\.test\.sh$/.test(f))) {
  fs.readFileSync(file, 'utf8').split('\n').forEach((line, i) => {
    const found = []
    for (const m of line.matchAll(new RegExp('"([^"\\n]{2,40})" ใน ' + F, 'g'))) found.push([m[1], m[2]])
    for (const m of line.matchAll(new RegExp(F + ' หัวข้อ "([^"\\n]{2,40})"', 'g'))) found.push([m[2], m[1]])
    for (const m of line.matchAll(new RegExp(F + '[^(\\n]{0,40}\\(หัวข้อ ([^)\\n]+)\\)', 'g')))
      for (const h of m[2].split(',')) found.push([h.trim(), m[1]])
    // a quoted list: "a", "b", "c" ใน `file` (backticks left out in TEMPLATE.md)
    for (const m of line.matchAll(/((?:"[^"\n]{2,40}", )+"[^"\n]{2,40}") ใน `?(?:\.claude\/rules\/)?(int(?:-[a-z]+)?\.md)/g))
      for (const h of m[1].matchAll(/"([^"]+)"/g)) found.push([h[1], m[2]])
    for (const [h, f] of found) {
      refs++
      if (!(heads[f] || '').includes(h)) bad.push(`${path.relative(plugin, file)}:${i + 1} "${h}" not in ${f}`)
    }
  })
}
// a pattern that stops matching would pass silently
if (refs < 20) bad.push(`only ${refs} heading references found`)
console.log(bad.length ? `FAIL heading references\n${bad.join('\n')}` : `ok   ${refs} heading references resolve`)
process.exit(bad.length ? 1 : 0)
EOF

# --- override-check.sh: a project file from before the split, with each kind of override
root="$tmp/root/.claude/rules"; mkdir -p "$root"
cat > "$root/int.md" <<'EOF'
# กฎของ INT

## Plan
- บรรทัดหัว
> override: moved rule
- กฎที่ถูกตัด
> override: cut rule
> iNT: old 0.10.0 form

## ห้าม
- กฎที่คงไว้
> override: kept rule
- กฎใต้ bullet
  > override: indented

## Corporate Identity
- สองบรรทัด
> override: first of two
> second line
EOF
# staged set = the template with the same lines put back
stage() { # stage <name>
  local d="$tmp/$1/.claude/rules"
  mkdir -p "$d"; cp "$rules"/int.md "$rules"/int-*.md "$d/"
  sed -i '/^- บรรทัดหัว/a > override: moved rule' "$d/int-plan.md"
  sed -i '/^- Production:/a > override: cut rule\n> iNT: old 0.10.0 form' "$d/int.md"
  sed -i '/^- อ้าง commit จากผล/a > override: kept rule' "$d/int.md"
  sed -i '/^- ห้ามอ่านหรือแก้ `.env`/a \  > override: indented' "$d/int.md"
  sed -i '/^- UI ใช้ token/a > override: first of two\n> second line' "$d/int.md"
}
run() { set +e; out=$(bash "$ovc" "$1" "$tmp/$2" "$tmp/$3" 2>&1); rc=$?; set -e; }

stage full
run list root full
check "list: every override line, one per line" '[ "$rc" -eq 0 ] && [ "$(printf "%s\n" "$out" | wc -l)" -eq 7 ]'
check "list: file, line, heading, rule above, text" 'printf "%s\n" "$out" | grep -qxF "int.md:5	## Plan	- บรรทัดหัว	> override: moved rule"'
check "list: indented line under a bullet" 'printf "%s\n" "$out" | grep -qF "	- กฎใต้ bullet	> override: indented"'
run verify root full
check "verify: all lines put back passes" '[ "$rc" -eq 0 ] && [ -z "$out" ]'

stage missing; sed -i '/^> second line$/d' "$tmp/missing/.claude/rules/int.md"
run verify root missing
check "verify: one missing line" '[ "$rc" -eq 1 ] && [ "$out" = "LOST > second line" ]'

cp -R "$tmp/root" "$tmp/twice"; printf '> override: kept rule\n' >> "$tmp/twice/.claude/rules/int.md"
run verify twice full
check "verify: a repeated text put back once" '[ "$rc" -eq 1 ] && [ "$out" = "LOST > override: kept rule" ]'

stage edited; sed -i 's/^- Supabase .*/- changed rule/' "$tmp/edited/.claude/rules/int-local.md"
run verify root edited
check "verify: changed rule text" '[ "$rc" -eq 1 ] && [ "$out" = "EDITED int-local.md" ]'

stage extra; echo '> override: kept rule' >> "$tmp/extra/.claude/rules/int.md"
run verify root extra
check "verify: one extra copy" '[ "$rc" -eq 1 ] && [ "$out" = "EDITED int.md" ]'

stage gone; rm "$tmp/gone/.claude/rules/int-override.md"
run verify root gone
check "verify: missing staged file" '[ "$rc" -eq 1 ] && [ "$out" = "EDITED int-override.md" ]'

mkdir -p "$tmp/clean/.claude/rules"; cp "$rules"/int.md "$rules"/int-*.md "$tmp/clean/.claude/rules/"
run list clean clean
check "list: a fresh copy of the template has none" '[ "$rc" -eq 0 ] && [ -z "$out" ]'
mkdir -p "$tmp/none"
run list none clean
check "list: project without int.md" '[ "$rc" -eq 0 ] && [ -z "$out" ]'
run bogus root full
check "usage error" '[ "$rc" -eq 2 ]'

[ "$fail" -eq 0 ] && echo "all passed" || { echo "some failed"; exit 1; }
