#!/usr/bin/env bash
# Self-check for antigravity.sh. Run: bash plugins/int/skills/init/antigravity.test.sh
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
gen="$here/antigravity.sh"
tpl="$here/../../templates"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fail=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }

# staged project = base + nextjs + supabase, the way /int:init step 4 builds it
cp -R "$tpl/base/." "$tmp/"
cp -R "$tpl/stacks/nextjs/.claude" "$tmp/"
cp -R "$tpl/stacks/supabase/.claude" "$tmp/"
bash "$gen" "$tmp"
R="$tmp/.agents/rules"; A="$tmp/.agents/agents"

n_src=$(find "$tmp/.claude/rules" -type f -name '*.md' | wc -l)
# a rule over the size limit continues in <name>-2.md, -3.md (R1), so those do not count as wrappers of their own
n_out=$(find "$R" -type f ! -name '*-[0-9].md' | wc -l)
check "one wrapper per rule ($n_src)" '[ "$n_src" -eq "$n_out" ]'
check "rules are flat (one level)" '[ -z "$(find "$R" -mindepth 2)" ]'
check "int.md is always_on" 'grep -qx "trigger: always_on" "$R/int.md"'
check "nextjs.md (no paths) is always_on" 'grep -qx "trigger: always_on" "$R/stack-nextjs.md"'
check "data-design globs from paths" 'grep -qx "globs: \"\*\*/prisma/\*\*, \*\*/migrations/\*\*, \*\*/\*.sql, \*\*/\*schema\*.php, \*\*/docs/adr/\*\*\"" "$R/data-design.md"'
check "nested addon name" '[ -f "$R/stack-supabase-$(ls "$tmp/.claude/rules/stack/supabase" | head -1)" ]'
check "include points at the original" 'grep -qx "@\[stack-authz\](../../.claude/rules/stack/authz.md)" "$R/stack-authz.md"'
includes_resolve() { # every file is a wrapper whose include resolves, or a part of a split rule
  local w p base
  for w in "$R"/*.md; do
    p=$(sed -n "s/^@\[[^]]*\](\(.*\))$/\1/p" "$w")
    if [ -n "$p" ]; then [ -f "$R/$p" ] || return 1; continue; fi
    base=${w%.md}; base=${base%-[0-9]}
    [ -f "$base-2.md" ] || return 1
  done
}
check "every include resolves" 'includes_resolve'
check "every wrapper has a trigger" '! grep -L "^trigger: " "$R"/*.md | grep -q .'

for a in db-reviewer a11y-reviewer; do
  check "$a tools mapped" 'grep -qx "tools: \[read_file, run_command\]" "$A/$a.md"'
  check "$a model mapped" 'grep -qx "model: flash" "$A/$a.md"'
  check "$a is a subagent only" 'grep -qx "subagent: true" "$A/$a.md" && grep -qx "mainAgent: false" "$A/$a.md"'
  check "$a body unchanged" 'diff <(awk "c>=2; /^---\$/{c++}" "$tmp/.claude/agents/$a.md") <(awk "c>=2; /^---\$/{c++}" "$A/$a.md") >/dev/null'
done
check "mockup-builder can write" 'grep -qx "tools: \[read_file, write_file, edit_file\]" "$A/mockup-builder.md"'
check "mockup-builder model mapped" 'grep -qx "model: flash" "$A/mockup-builder.md"'
check "plan-check.sh copied to .agents/scripts" '[ -f "$tmp/.agents/scripts/plan-check.sh" ]'
check "plan-check.sh matches plugin copy" 'cmp -s "$here/../analyze/plan-check.sh" "$tmp/.agents/scripts/plan-check.sh"'

# deterministic: a second run into another dir gives the same files
bash "$gen" "$tmp" "$tmp/again"
check "deterministic" 'diff -r "$tmp/.agents" "$tmp/again/.agents" >/dev/null'

# --- R1: nothing Antigravity loads is over 24,000 bytes, and a split rule keeps every byte once
body() { awk 'f>=2; /^---$/ && f<2 {f++}' "$1"; } # a part without its frontmatter
loaded_bytes() { # file size, plus the included file for a wrapper
  local p; p=$(sed -n 's/^@\[[^]]*\](\(.*\))$/\1/p' "$1")
  if [ -n "$p" ]; then echo $(($(wc -c < "$1") + $(wc -c < "$R/$p"))); else wc -c < "$1"; fi
}
within_limit() { local w; for w in "$R"/*.md; do [ "$(loaded_bytes "$w")" -le 24000 ] || return 1; done; }
check "no rule loads more than 24,000 bytes" 'within_limit'
# int.md fits in one file now; the parts it used to point at reach agy as their own rules, loaded by path
check "int.md is not split" '[ ! -e "$R/int-2.md" ] && grep -qx "@\[int\](../../.claude/rules/int.md)" "$R/int.md"'
for f in int-plan int-local int-override; do
  check "$f loads by path" 'grep -qx "trigger: glob" "$R/$f.md" && grep -qx "@\[$f\](../../.claude/rules/$f.md)" "$R/$f.md"'
done

# splitting itself, on a sample rule over the limit (no paths, two sections)
long="$tmp/long"; mkdir -p "$long/.claude/rules"
{ printf '# t\n\n## one\n\n'; head -c 13000 /dev/zero | tr '\0' x; printf '\n\n## two\n\n'; head -c 13000 /dev/zero | tr '\0' y; printf '\n'; } > "$long/.claude/rules/long.md"
bash "$gen" "$long" > /dev/null 2>&1
L="$long/.agents/rules"
check "a rule over the limit is split" '[ -f "$L/long-2.md" ]'
check "split parts equal the original" 'cmp -s <(for f in "$L/long.md" "$L"/long-[0-9].md; do body "$f"; done) "$long/.claude/rules/long.md"'
check "parts keep the trigger" 'grep -qx "trigger: always_on" "$L/long-2.md"'

big="$tmp/big"; mkdir -p "$big/.claude/rules"
{ printf '# t\n\n## one\n\n'; head -c 25000 /dev/zero | tr '\0' x; printf '\n'; } > "$big/.claude/rules/huge.md"
bash "$gen" "$big" 2> "$tmp/big.err" > /dev/null
check "one section over the limit warns" 'grep -q "^WARN agy-rule-too-large" "$tmp/big.err"'
for i in 1 2 3; do { printf '# r\n\n'; head -c 21000 /dev/zero | tr '\0' x; printf '\n'; } > "$big/.claude/rules/r$i.md"; done
rm "$big/.claude/rules/huge.md"; rm -rf "$big/.agents"
bash "$gen" "$big" 2> "$tmp/big.err" > /dev/null
check "always_on rules over 60,000 bytes warn" 'grep -q "^WARN agy-rules-total" "$tmp/big.err"'
rm "$big/.claude/rules/r3.md"; rm -rf "$big/.agents"
bash "$gen" "$big" 2> "$tmp/big.err" > /dev/null
check "under both limits: no warning" '! grep -q "^WARN agy-rule" "$tmp/big.err"'
# a '## ' line inside a code fence is not a place to split
rm "$big/.claude/rules"/*; rm -rf "$big/.agents"
{ printf '# t\n\n## one\n\n'; head -c 13000 /dev/zero | tr '\0' x; printf '\n\n## two\n\n```\n## not a heading\n'; head -c 13000 /dev/zero | tr '\0' y; printf '\n```\n'; } > "$big/.claude/rules/fence.md"
bash "$gen" "$big" > /dev/null 2>&1
check "split only at real headings" 'body "$big/.agents/rules/fence-2.md" | head -1 | grep -qx "## two" && [ ! -e "$big/.agents/rules/fence-3.md" ]'

# /int:init builds .agents/ from the project's .claude/ into staging, so split parts keep what the project added
own="$tmp/own"; cp -R "$long/." "$own/"; rm -rf "$own/.agents"
echo '> override: project keeps this' >> "$own/.claude/rules/long.md"
bash "$gen" "$own" "$tmp/own-out" > /dev/null 2>&1
check "split parts carry the project's override" 'grep -qxF "> override: project keeps this" "$tmp/own-out/.agents/rules/long-2.md"'

# --- R3: the guard is wired without touching the project's own hooks
check "int-guard.sh matches plugin copy" 'cmp -s "$here/int-guard.sh" "$tmp/.agents/scripts/int-guard.sh"'
check "int-guard covers every tool" 'jq -e ".\"int-guard\".PreToolUse[0].matcher == \"*\"" "$tmp/.agents/hooks.json" >/dev/null'
check "a failing hook still answers deny" 'jq -r ".\"int-guard\".PreToolUse[0].hooks[0].command" "$tmp/.agents/hooks.json" | grep -qF "|| printf"'
hk="$tmp/hk"; mkdir -p "$hk/.claude" "$hk/.agents"
echo '{"permissions":{"deny":["Read(**/.env)","WebFetch(domain:x)","mcp__a__b","Agent(x)","Skill(y)"]}}' > "$hk/.claude/settings.json"
echo '{"mine":{"PreToolUse":[]},"int-guard":{"old":true}}' > "$hk/.agents/hooks.json"
bash "$gen" "$hk" "$hk/out" 2> "$tmp/hk.err" > /dev/null
check "project's own hook kept, int-guard replaced" 'jq -e ".mine == {\"PreToolUse\":[]} and (.\"int-guard\" | has(\"old\") | not)" "$hk/out/.agents/hooks.json" >/dev/null'
for r in 'WebFetch(domain:x)' 'mcp__a__b' 'Agent(x)' 'Skill(y)'; do
  check "unmapped deny warned: $r" "grep -qxF 'WARN agy-deny-unmapped $r' '$tmp/hk.err'"
done
check "mapped deny not warned" '! grep -qF "agy-deny-unmapped Read" "$tmp/hk.err"'
echo '[' > "$hk/.agents/hooks.json"
check "broken hooks.json rejected" '! bash "$gen" "$hk" "$hk/out2" >/dev/null 2>&1'

# --- R2: GEMINI.md stays small and no longer says the commands are missing
check "GEMINI.md within 2,048 bytes" '[ "$(wc -c < "$tpl/antigravity/GEMINI.md")" -le 2048 ]'
check "GEMINI.md has no missing-command wording" '! grep -q "ไม่มีคำสั่ง" "$tpl/antigravity/GEMINI.md"'

[ "$fail" -eq 0 ] && echo "all passed" || { echo "some failed"; exit 1; }
