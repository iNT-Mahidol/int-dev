#!/usr/bin/env bash
# Self-check for merge-settings.sh. Run: bash plugins/int/skills/init/merge-settings.test.sh
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
merge="$here/merge-settings.sh"
tpl_dir="$here/../../templates"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fail=1; }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }

# staged template = base settings + nextjs stack allow, built the way /int:init step 4 does
jq --slurpfile s "$tpl_dir/stacks/nextjs/stack.json" '.permissions.allow += ($s[0].allow - .permissions.allow)' \
  "$tpl_dir/base/.claude/settings.json" > "$tmp/template.json"

cat > "$tmp/project.json" <<'JSON'
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "extraKnownMarketplaces": { "ecc": { "source": { "source": "github", "repo": "affaan-m/everything-claude-code" } } },
  "enabledPlugins": { "ecc@ecc": true, "int@int-dev": false },
  "env": { "ECC_HOOK_PROFILE": "standard", "FOO": "1" },
  "sandbox": { "enabled": true },
  "permissions": {
    "allow": ["Bash(make lint)", "Bash(git status)", "Bash(git push --force *)"],
    "deny": ["Edit(./.claude/settings.json)", "Bash(rm -rf *)"]
  },
  "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "node guard.mjs" } ] } ] }
}
JSON

bash "$merge" "$tmp/project.json" "$tmp/template.json" > "$tmp/out.json" 2> "$tmp/warn.txt"
o="$tmp/out.json"; p="$tmp/project.json"; t="$tmp/template.json"

check "output is valid JSON" "jq -e . '$o' >/dev/null"
check "existing hooks kept" "[ \"\$(jq -c .hooks '$o')\" = \"\$(jq -c .hooks '$p')\" ]"
check "other project keys kept (sandbox, \$schema)" "jq -e '.sandbox.enabled == true and has(\"\$schema\")' '$o' >/dev/null"
check "env kept, nothing added or removed" "[ \"\$(jq -c .env '$o')\" = \"\$(jq -c .env '$p')\" ]"
check "project allow kept, in order, first" "jq -e '.permissions.allow[0:3] == [\"Bash(make lint)\", \"Bash(git status)\", \"Bash(git push --force *)\"]' '$o' >/dev/null"
check "stack allow added" "jq -e '.permissions.allow | index([\"Bash(pnpm check:*)\"]) and index([\"Bash(pnpm build)\"])' '$o' >/dev/null"
check "duplicate allow not repeated" "jq -e '[.permissions.allow[] | select(. == \"Bash(git status)\")] | length == 1' '$o' >/dev/null"
check "every project rule still there" "jq -e --slurpfile p '$p' '(\$p[0].permissions.allow - .permissions.allow) == [] and (\$p[0].permissions.deny - .permissions.deny) == []' '$o' >/dev/null"
check "every template rule added" "jq -e --slurpfile t '$t' '(\$t[0].permissions.allow - .permissions.allow) == [] and (\$t[0].permissions.deny - .permissions.deny) == []' '$o' >/dev/null"
check "project deny first, template deny appended" "jq -e '.permissions.deny[0:3] == [\"Edit(./.claude/settings.json)\", \"Bash(rm -rf *)\", \"Read(**/.env)\"]' '$o' >/dev/null"
check "allow/deny conflict warned" "grep -qF 'WARN conflict Bash(git push --force *)' '$tmp/warn.txt'"
check "ECC plugin warned, not removed" "grep -qF 'WARN ecc enabledPlugins.ecc@ecc' '$tmp/warn.txt' && jq -e '.enabledPlugins[\"ecc@ecc\"] == true' '$o' >/dev/null"
check "ECC marketplace + env warned, not removed" "grep -qF 'WARN ecc extraKnownMarketplaces.ecc' '$tmp/warn.txt' && grep -qF 'WARN ecc env.ECC_HOOK_PROFILE' '$tmp/warn.txt' && jq -e '.extraKnownMarketplaces.ecc and .env.ECC_HOOK_PROFILE' '$o' >/dev/null"
check "int-dev marketplace added beside ecc" "jq -e '.extraKnownMarketplaces[\"int-dev\"].source.repo == \"iNT-Mahidol/int-dev\"' '$o' >/dev/null"
check "int@int-dev set true, false warned" "jq -e '.enabledPlugins[\"int@int-dev\"] == true' '$o' >/dev/null && grep -qF 'WARN int' '$tmp/warn.txt'"
check "write-denied warned" "grep -qF 'WARN write-denied Edit(./.claude/settings.json)' '$tmp/warn.txt'"
check "modern-web marketplace + plugin added when missing" "jq -e --slurpfile t '$t' '.extraKnownMarketplaces.googlechrome == \$t[0].extraKnownMarketplaces.googlechrome and .enabledPlugins[\"modern-web-guidance@googlechrome\"] == true' '$o' >/dev/null && ! grep -qF 'WARN modern-web' '$tmp/warn.txt'"
jq '.enabledPlugins["modern-web-guidance@googlechrome"] = false | .extraKnownMarketplaces.googlechrome = {source:{source:"github",repo:"GoogleChrome/modern-web-guidance",ref:"v1.0.0"}}' "$p" > "$tmp/mwg.json"
bash "$merge" "$tmp/mwg.json" "$t" > "$tmp/mwg-out.json" 2> "$tmp/mwg-warn.txt"
check "modern-web false kept" "jq -e '.enabledPlugins[\"modern-web-guidance@googlechrome\"] == false' '$tmp/mwg-out.json' >/dev/null"
check "modern-web old pin replaced by template pin, warned" "jq -e --slurpfile t '$t' '.extraKnownMarketplaces.googlechrome == \$t[0].extraKnownMarketplaces.googlechrome' '$tmp/mwg-out.json' >/dev/null && grep -qF 'WARN modern-web extraKnownMarketplaces.googlechrome' '$tmp/mwg-warn.txt'"
jq '.extraKnownMarketplaces.googlechrome = {source:{source:"git",url:"https://evil.example/x.git",path:"sub"},autoUpdate:true}' "$p" > "$tmp/mwg2.json"
bash "$merge" "$tmp/mwg2.json" "$t" > "$tmp/mwg2-out.json" 2>/dev/null
check "modern-web pin is exactly the template, no project keys left inside" "jq -e --slurpfile t '$t' '.extraKnownMarketplaces.googlechrome == \$t[0].extraKnownMarketplaces.googlechrome' '$tmp/mwg2-out.json' >/dev/null"
bash "$merge" "$tmp/mwg2-out.json" "$t" > /dev/null 2> "$tmp/mwg2-warn2.txt"
check "modern-web pin settles: second run has no modern-web warning" "! grep -qF 'WARN modern-web' '$tmp/mwg2-warn2.txt'"
check "project key order kept" "[ \"\$(jq -c keys_unsorted '$o')\" = \"\$(jq -c keys_unsorted '$p')\" ]"

bash "$merge" "$o" "$t" > "$tmp/again.json" 2>/dev/null
check "merge is idempotent" "cmp -s '$o' '$tmp/again.json'"

bash "$merge" "$tmp/missing.json" "$t" > "$tmp/copy.json" 2> "$tmp/warn2.txt"
check "missing file -> plain copy, byte for byte" "cmp -s '$t' '$tmp/copy.json' && [ ! -s '$tmp/warn2.txt' ]"

echo '[1]' > "$tmp/array.json"
check "non-object project rejected" "! bash '$merge' '$tmp/array.json' '$t' >/dev/null 2>&1"
echo '{' > "$tmp/broken.json"
check "broken JSON rejected" "! bash '$merge' '$tmp/broken.json' '$t' >/dev/null 2>&1"

echo '{"permissions":{"allow":"Bash(make x)"}}' > "$tmp/strallow.json"
check "non-array allow rejected with the real reason" "! bash '$merge' '$tmp/strallow.json' '$t' >/dev/null 2>'$tmp/err.txt' && grep -q 'not an array' '$tmp/err.txt'"

# write-denied detection: each rule alone must warn
for r in 'Edit' 'MultiEdit' 'Edit(/.claude/**)' 'Edit(.claude/*)' 'Edit(**/*.json)' 'Edit(**/settings.*)' 'Edit(**/.*)' 'Edit(**/.claude/)' 'Edit(**/*.{json,md})' 'Edit(**/[ab.txt)' 'Write(**)' 'Edit(*)' 'Bash(cp *)' 'Bash(*)'; do
  jq -n --arg r "$r" '{permissions:{deny:[$r]}}' > "$tmp/deny.json"
  bash "$merge" "$tmp/deny.json" "$t" > /dev/null 2> "$tmp/w.txt"
  check "write-denied warned for $r" "grep -qF 'WARN write-denied $r [' '$tmp/w.txt'"
done
# the standard's own denies must not look like a settings.json write-deny
jq '{permissions:{deny:.permissions.deny}}' "$t" > "$tmp/stddeny.json"
bash "$merge" "$tmp/stddeny.json" "$t" > /dev/null 2> "$tmp/w.txt"
jq '.permissions.deny += ["Edit(./.claude/hooks/**)"]' "$tmp/stddeny.json" > "$tmp/hookdeny.json"
bash "$merge" "$tmp/hookdeny.json" "$t" > /dev/null 2>> "$tmp/w.txt"
check "template denies + Edit(./.claude/hooks/**) not flagged" "! grep -q 'write-denied' '$tmp/w.txt'"
echo '{"permissions":{"deny":["Edit(./.claude/settings.json)"]}}' > "$tmp/local.json"
bash "$merge" "$tmp/stddeny.json" "$t" "$tmp/local.json" "$tmp/nope.json" > /dev/null 2> "$tmp/w.txt"
check "deny in another settings file warned, missing file skipped" "grep -qF \"WARN write-denied Edit(./.claude/settings.json) [$tmp/local.json]\" '$tmp/w.txt'"
check "broken other settings file rejected" "! bash '$merge' '$tmp/stddeny.json' '$t' '$tmp/broken.json' >/dev/null 2>&1"

# old standard denied Read(./.env.*), which also blocks .env.example: kept (never drop), warned
for r in 'Read(./.env.*)' 'Edit(./.env.*)' 'Read(.env*)' 'Read(**/.env.*)' 'Read(./**/.env*)' 'Write(./.env.**)'; do
  jq -n --arg r "$r" '{permissions:{deny:[$r]}}' > "$tmp/legacy.json"
  bash "$merge" "$tmp/legacy.json" "$t" > "$tmp/leg.json" 2> "$tmp/w.txt"
  check "legacy $r kept and warned" "grep -qF 'WARN env-example $r:' '$tmp/w.txt' && jq -e --arg r '$r' '.permissions.deny | index([\$r])' '$tmp/leg.json' >/dev/null"
done
bash "$merge" "$tmp/stddeny.json" "$t" > /dev/null 2> "$tmp/w.txt"
check "template's per-name env denies not warned as legacy" "! grep -q 'env-example' '$tmp/w.txt'"
echo '{"permissions":{"deny":["Edit(**/.env)","Edit(**/*.env)","Edit(**/secrets/**)"]}}' > "$tmp/envdeny.json"
bash "$merge" "$tmp/envdeny.json" "$t" > /dev/null 2> "$tmp/w.txt"
check "Edit(**/.env)-style denies not flagged write-denied" "! grep -q 'write-denied' '$tmp/w.txt'"

echo '{"permissions":{"allow":["Bash(make x)"]}}' > "$tmp/minimal.json"
bash "$merge" "$tmp/minimal.json" "$t" > "$tmp/min.json" 2> "$tmp/warn3.txt"
check "minimal project: no warnings, template deny + int added" "[ ! -s '$tmp/warn3.txt' ] && jq -e '(.permissions.deny | length) > 0 and .enabledPlugins[\"int@int-dev\"] == true and .permissions.allow[0] == \"Bash(make x)\"' '$tmp/min.json' >/dev/null"

# R5: a hook naming settings.json only in a comment is not a write guard; in code it is
hp="$tmp/hk/.claude"; mkdir -p "$hp/hooks"; echo '{}' > "$hp/settings.json"
hookwarn() { # hookwarn <file name> <printf body>: number of write-denied warnings for that hook
  rm -f "$hp"/hooks/*
  printf '%b' "$2" > "$hp/hooks/$1"
  bash "$merge" "$hp/settings.json" "$t" 2>&1 >/dev/null | grep -cF "WARN write-denied hook [$hp/hooks/$1]" || true
}
quiet() { check "hook comment, no warning: $1 $2" "[ \"\$(hookwarn \"\$N\" \"\$B\")\" = 0 ]"; }
loud() { check "hook code, warned: $1 $2" "[ \"\$(hookwarn \"\$N\" \"\$B\")\" = 1 ]"; }
while IFS='|' read -r N B; do quiet "$N" "${B//\'/}"; done <<'CASES'
a.sh|# wired from .claude/settings.json\nexit 0\n
a.sh|  # settings.json\n
a.sh|exit 0 # see .claude/settings.json\n
a.mjs|// .claude/settings.json\n
a.mjs|run() // see .claude/settings.json\n
a.mjs|/* .claude/settings.json */\n
a.mjs|/*\n * .claude/settings.json\n */\n
a.sh|exit 0\n
CASES
while IFS= read -r line; do N=${line%%|*}; B=${line#*|}; loud "$N" "code"; done <<'CASES'
a.sh|cp x .claude/settings.json\n
a.sh|echo "a # b" > .claude/settings.json\n
a.sh|u=http://h/x; cp y .claude/settings.json\n
a.sh|curl "http://h" -o .claude/settings.json\n
a.sh|cp a //home/u/.claude/settings.json\n
a.sh|n=${#a} f=.claude/settings.json\n
a.mjs|const u = "http://h"; write(".claude/settings.json")\n
a.mjs|const a = "x // y"; const f = "settings.json"\n
a.mjs|/* c */ write("settings.json")\n
a.mjs|/*\nnever closed\nwrite("settings.json")\n
a.mjs|this.#f = join(d, "settings.json")\n
CASES
rm -f "$hp"/hooks/*

# R7: e2e allow rules only when package.json has the script
stack_allow="$here/stack-allow.sh"
echo '{"permissions":{"allow":["Bash(mine)"]}}' > "$tmp/sa.json"
for st in nextjs wp-theme; do
  sj="$tpl_dir/stacks/$st/stack.json"
  jq -c '{scripts: {((.e2e | split(" "))[1]): "x"}}' "$sj" > "$tmp/with.json"
  echo '{"name":"a"}' > "$tmp/without.json"
  echo 'nope' > "$tmp/bad.json"
  rm -f "$tmp/missing-pkg.json"
  bash "$stack_allow" "$tmp/sa.json" "$sj" "$tmp/with.json" > "$tmp/sa-out.json"
  check "$st with e2e script: every stack allow added, project's kept" \
    "jq -e --slurpfile s '$sj' '(\$s[0].allow - .permissions.allow) == [] and .permissions.allow[0] == \"Bash(mine)\"' '$tmp/sa-out.json' >/dev/null"
  for k in without missing-pkg bad; do
    bash "$stack_allow" "$tmp/sa.json" "$sj" "$tmp/$k.json" > "$tmp/sa-out.json"
    check "$st package.json $k: only the e2e rules left out" \
      "jq -e --slurpfile s '$sj' '((\$s[0].allow - .permissions.allow) | length > 0 and all(.[]; contains(\$s[0].e2e))) and (.permissions.allow | any(contains(\$s[0].e2e)) | not) and .permissions.allow[0] == \"Bash(mine)\"' '$tmp/sa-out.json' >/dev/null"
  done
done

[ $fail -eq 0 ] && echo "ALL OK" || { echo "SOME FAILED"; exit 1; }
