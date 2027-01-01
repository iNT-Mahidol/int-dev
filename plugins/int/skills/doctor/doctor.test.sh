#!/usr/bin/env bash
# Self-check for doctor.sh. Run: bash plugins/int/skills/doctor/doctor.test.sh
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
src_plugin=$(cd "$here/../.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fail=1; }
has() { if grep -qF -- "$2" "$tmp/out"; then ok "$1"; else bad "$1 (no '$2')"; fi; }
hasnt() { if grep -qF -- "$2" "$tmp/out"; then bad "$1 (found '$2')"; else ok "$1"; fi; }

# fake plugin cache: <cache>/0.11.0 is the running copy (a full copy, so its templates can be edited)
cache="$tmp/cache"
plugin="$cache/0.11.0"
mkdir -p "$cache"
cp -r "$src_plugin" "$plugin"
jq '.version = "0.11.0"' "$src_plugin/.claude-plugin/plugin.json" > "$plugin/.claude-plugin/plugin.json"

repo="$tmp/repo"
mkdir -p "$repo/.claude/hooks" "$repo/.claude/rules/stack"
cd "$repo"
git init -q
printf 'int-dev: 0.11.0\nstack: nextjs\n' > AGENTS.md
cp "$plugin/templates/base/.claude/settings.json" .claude/settings.json
cp -r "$plugin/templates/stacks/nextjs/.claude/rules/stack/." .claude/rules/stack/
echo 'x' > .claude/hooks/guard.mjs
echo 'x' > .claude/hooks/lib.mjs
echo 'x' > .claude/hooks/guard.test.mjs
mkdir -p .claude/rules/stack/supabase
run() { bash "$plugin/skills/doctor/doctor.sh" "$plugin" > "$tmp/out" 2>&1; }

# --- case 1: defaults
run
has   "R1 unwired hook reported" "HOOK-UNWIRED .claude/hooks/guard.mjs"
hasnt "R1 lib file not counted" "HOOK-UNWIRED .claude/hooks/lib.mjs"
hasnt "R1 test file not counted" "HOOK-UNWIRED .claude/hooks/guard.test.mjs"
has   "R4 addon folder without header" "ADDON-NOT-IN-HEADER supabase"
hasnt "R5 single version: no warning" "NEWER-INSTALLED"
has   "R10 no override: lefthook.yml required" "MISSING lefthook.yml"
hasnt "R10 no override: no skip line" "lefthook=override"
has   "data-protection rule required" "MISSING .claude/rules/data-protection.md"

# --- case 2: hook wired, header has addon, newer copy installed, lefthook override
jq '.hooks = {PreToolUse: [{matcher: "Bash", hooks: [{type: "command", command: "node .claude/hooks/guard.mjs"}]}]}' \
  .claude/settings.json > "$tmp/s.json" && mv "$tmp/s.json" .claude/settings.json
printf 'int-dev: 0.11.0\nstack: nextjs+supabase\n\n> override: lefthook ไม่ใช้ ทีมใช้ .githooks/\n' > AGENTS.md
mkdir -p "$cache/0.12.0/.claude-plugin" "$cache/0.9.0/.claude-plugin"
run
hasnt "R1 wired hook not reported" "HOOK-UNWIRED"
hasnt "R4 addon in header: no warning" "ADDON-NOT-IN-HEADER"
has   "R5 newer copy reported" "NEWER-INSTALLED 0.12.0"
hasnt "R10 override: lefthook.yml not required" "MISSING lefthook.yml"
has   "R10 override: check 5 skipped" "lefthook=override"
hasnt "R10 override: hooks not read" "pre-commit=missing"
hasnt "R10 reason given: no warning" "LEFTHOOK-OVERRIDE-NO-REASON"

# --- case 2b: CRLF line and no reason
printf 'int-dev: 0.11.0\r\nstack: nextjs+supabase\r\n> override: lefthook\r\n' > AGENTS.md
run
has   "R10 empty reason warned" "LEFTHOOK-OVERRIDE-NO-REASON"
if grep '^lefthook=override' "$tmp/out" | grep -q $'\r'; then bad "R10 CRLF stripped"; else ok "R10 CRLF stripped"; fi

# --- case 3: blockquote that the template already has is not an old override
f=components.md
printf '\n> หมายเหตุ: บรรทัดของ template\n' >> "$plugin/templates/stacks/nextjs/.claude/rules/stack/$f"
cp "$plugin/templates/stacks/nextjs/.claude/rules/stack/$f" ".claude/rules/stack/$f"
run
hasnt "R8 template blockquote not counted" "OLD-OVERRIDE .claude/rules/stack/$f"
echo '> INT-Gateway: ใช้ feature folder' >> ".claude/rules/stack/$f"
run
has   "R8 added '> X:' line counted" "OLD-OVERRIDE .claude/rules/stack/$f (1 lines"

# --- case 4: helper a wired hook imports is not unwired (one level only)
printf "import { x } from './util.mjs'\n" > .claude/hooks/guard.mjs
printf "import { y } from './deep'\n" > .claude/hooks/util.mjs
echo 'x' > .claude/hooks/deep.mjs
echo 'x' > .claude/hooks/orphan.mjs
echo 'x' > .claude/hooks/uti.mjs
run
hasnt "R3 helper imported by wired hook skipped" "HOOK-UNWIRED .claude/hooks/util.mjs"
has   "R3 helper of a helper still reported" "HOOK-UNWIRED .claude/hooks/deep.mjs"
has   "R3 unreferenced file still reported" "HOOK-UNWIRED .claude/hooks/orphan.mjs"
has   "R3 name prefix of an import still reported" "HOOK-UNWIRED .claude/hooks/uti.mjs"
hasnt "R3 wired hook itself not reported" "HOOK-UNWIRED .claude/hooks/guard.mjs"


# --- case 5: modern-web-guidance state and pin
cp "$plugin/templates/base/.claude/settings.json" .claude/settings.json
run
has   "MW enabled from template" "modern-web=true"
has   "MW pin same as template" "modern-web-pin=same"
jq 'del(.enabledPlugins["modern-web-guidance@googlechrome"], .extraKnownMarketplaces.googlechrome)' .claude/settings.json > "$tmp/s.json" && mv "$tmp/s.json" .claude/settings.json
run
has   "MW missing key" "modern-web=null"
has   "MW missing pin" "modern-web-pin=differs project=null"
jq '.enabledPlugins["modern-web-guidance@googlechrome"] = false | .extraKnownMarketplaces.googlechrome = {source:{source:"github",repo:"GoogleChrome/modern-web-guidance",ref:"v1.0.0"}}' .claude/settings.json > "$tmp/s.json" && mv "$tmp/s.json" .claude/settings.json
run
has   "MW false" "modern-web=false"
has   "MW old pin shows project value" 'modern-web-pin=differs project={"source":{"source":"github","repo":"GoogleChrome/modern-web-guidance","ref":"v1.0.0"}}'
has   "MW old pin shows template value" 'template={"source":{"source":"github","repo":"GoogleChrome/modern-web-guidance","ref":"583b65a74d801452949eee62242c1e432b804b1e"}}'

# --- case 6: central check scripts (int-checks)
sed -n '/== 12/,/== end/p' "$tmp/out" > "$tmp/c12"
grep -qF "MISSING scripts/int-checks/run-all.mjs" "$tmp/c12" && ok "C12 missing scripts reported" || bad "C12 missing scripts reported"
cp -r "$plugin/templates/stacks/nextjs/files/." .
jq -n --slurpfile s "$plugin/templates/stacks/nextjs/stack.json" '{scripts: $s[0].scripts}' > package.json
run
sed -n '/== 12/,/== end/p' "$tmp/out" > "$tmp/c12"
if grep -qE '^(MISSING|DIFF|EXTRA|SCRIPT-)' "$tmp/c12"; then bad "C12 fresh copy clean"; cat "$tmp/c12"; else ok "C12 fresh copy clean"; fi
echo '// local edit' >> scripts/int-checks/lib.mjs
echo 'x' > scripts/int-checks/check-own.mjs
rm int-checks.config.mjs
jq '.scripts["check:all"] = "pnpm a && pnpm b" | del(.scripts["check:design-tokens"])' package.json > "$tmp/p.json" && mv "$tmp/p.json" package.json
run
has   "C12 edited script" "DIFF scripts/int-checks/lib.mjs"
has   "C12 project script in plugin folder" "EXTRA scripts/int-checks/check-own.mjs"
has   "C12 config missing" "MISSING int-checks.config.mjs"
has   "C12 script missing" "SCRIPT-MISSING check:design-tokens"
has   "C12 script points elsewhere" "SCRIPT-OTHER check:all=pnpm a && pnpm b"
printf 'int-dev: 0.11.0\nstack: none\n' > AGENTS.md
run
sed -n '/== 12/,/== end/p' "$tmp/out" > "$tmp/c12"
grep -qx "not used" "$tmp/c12" && ok "C12 no stack: not used" || bad "C12 no stack: not used"

# --- case 7: base rules and agents compared by content
mkdir -p .claude/agents
cp "$plugin"/templates/base/.claude/rules/*.md .claude/rules/
cp "$plugin"/templates/base/.claude/agents/*.md .claude/agents/
echo 'กฎของโปรเจกต์' > .claude/rules/own.md
run
sed -n '/== 13/,/== end/p' "$tmp/out" > "$tmp/c13"
if grep -q '^CHANGED' "$tmp/c13"; then bad "C13 fresh copy clean"; else ok "C13 fresh copy clean"; fi
has   "C13 rule compared" "SAME .claude/rules/int.md"
has   "C13 agent compared" "SAME .claude/agents/mockup-builder.md"
hasnt "C13 project's own rule skipped" ".claude/rules/own.md"
echo '> override: ใช้ npm แทน pnpm เพราะ host ไม่มี pnpm' >> .claude/rules/int.md
sed -i '/^skills:/,/int-ux-writing$/d' .claude/agents/mockup-builder.md
rm .claude/rules/ux-writing.md
run
has   "C13 override line is not a change" "OVERRIDE .claude/rules/int.md (1 lines)"
has   "C13 old agent reported" "CHANGED .claude/agents/mockup-builder.md (override lines: 0, only in project: 0, only in template: 3)"
hasnt "C13 missing file left to check 1" "CHANGED .claude/rules/ux-writing.md"
has   "C13 missing file in check 1" "MISSING .claude/rules/ux-writing.md"

# --- case 8: antigravity scripts (check 11)
sed -n '/== 11 /,/== 12 /p' "$tmp/out" > "$tmp/c11"
grep -qx "not used" "$tmp/c11" && ok "C11 claude-only repo: not used" || bad "C11 claude-only repo: not used"
hasnt "C11 claude-only repo: no script warning" "MISSING .agents/scripts/plan-check.sh"
cp "$plugin/templates/antigravity/GEMINI.md" .
bash "$plugin/skills/init/antigravity.sh" .
run
sed -n '/== 11 /,/== 12 /p' "$tmp/out" > "$tmp/c11"
if grep -qE '^(MISSING|DIFF|EXTRA)' "$tmp/c11"; then bad "C11 fresh antigravity copy clean"; cat "$tmp/c11"; else ok "C11 fresh antigravity copy clean"; fi
echo '# local edit' >> .agents/scripts/plan-check.sh
echo '# extra' > .agents/scripts/custom.sh
run
has   "C11 edited plan-check.sh reported as DIFF" "DIFF .agents/scripts/plan-check.sh"
has   "C11 extra script reported as EXTRA" "EXTRA .agents/scripts/custom.sh"
rm .agents/scripts/plan-check.sh .agents/scripts/custom.sh
run
has   "C11 missing plan-check.sh reported as MISSING" "MISSING .agents/scripts/plan-check.sh"

exit $fail
