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
n_out=$(find "$R" -type f | wc -l)
check "one wrapper per rule ($n_src)" '[ "$n_src" -eq "$n_out" ]'
check "rules are flat (one level)" '[ -z "$(find "$R" -mindepth 2)" ]'
check "int.md is always_on" 'grep -qx "trigger: always_on" "$R/int.md"'
check "nextjs.md (no paths) is always_on" 'grep -qx "trigger: always_on" "$R/stack-nextjs.md"'
check "data-design globs from paths" 'grep -qx "globs: \"\*\*/prisma/\*\*, \*\*/migrations/\*\*, \*\*/\*.sql, \*\*/\*schema\*.php, \*\*/docs/adr/\*\*\"" "$R/data-design.md"'
check "nested addon name" '[ -f "$R/stack-supabase-$(ls "$tmp/.claude/rules/stack/supabase" | head -1)" ]'
check "include points at the original" 'grep -qx "@\[stack-authz\](../../.claude/rules/stack/authz.md)" "$R/stack-authz.md"'
check "every include resolves" 'for w in "$R"/*.md; do p=$(sed -n "s/^@\[[^]]*\](\(.*\))$/\1/p" "$w"); [ -f "$R/$p" ] || exit 1; done'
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

[ "$fail" -eq 0 ] && echo "all passed" || { echo "some failed"; exit 1; }
