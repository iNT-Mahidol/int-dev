#!/usr/bin/env bash
# Merge the staged INT settings.json into a project's existing one.
# Usage: merge-settings.sh <project settings.json> <staged template settings.json> [other settings files...]
# Other settings files (local, user, managed) are read only for deny rules that forbid writing the file; missing ones are skipped.
# Also reads <project dir>/hooks/* for a guard hook that names settings.json outside a comment.
# stdout: merged JSON. stderr: one "WARN <kind> ..." line per thing the human must know.
# Project file missing -> the template is printed as is (plain copy).
set -euo pipefail

[ $# -ge 2 ] || { echo "usage: merge-settings.sh <project.json> <template.json> [other settings...]" >&2; exit 2; }
project=$1 template=$2
shift 2

if [ ! -e "$project" ]; then cat "$template"; exit 0; fi

# [rule, file] pairs from the other settings files
other='[]'
for f in "$@"; do
  [ -e "$f" ] || continue
  d=$(jq -c --arg f "$f" '[.permissions.deny // [] | .[] | [., $f]]' "$f") || { echo "cannot read deny rules from $f" >&2; exit 1; }
  other=$(jq -c --argjson d "$d" '. + $d' <<<"$other")
done

out=$(jq -n --slurpfile p "$project" --slurpfile t "$template" --argjson other "$other" --arg pf "$project" '
  # ordered union: first list order kept, then new items from the second, no duplicates
  def union($a; $b): reduce ($a + $b)[] as $x ([]; if any(.[]; . == $x) then . else . + [$x] end);
  # deny rule that may stop Claude from writing .claude/settings.json; false positives are safe (human pastes the JSON)
  # shortcut: heuristic, not Claude Code glob matching; a guard hook or a refused cp is the runtime backstop
  # does glob segment . match the name $n; a glob jq cannot compile counts as a match (false positive is safe)
  def gm($n): . as $g | try ($n | test("^" + ($g | gsub("\\."; "\\.") | gsub("\\*+"; ".*") | gsub("\\?"; ".")) + "$")) catch true;
  def blocks_write:
    type == "string" and (
      test("^(Edit|Write|MultiEdit|Bash)$")
      or test("^Bash\\((\\*|cp\\b|sudo\\b)")
      or (test("^(Edit|Write|MultiEdit)\\(") and (
            test("\\.claude(/(\\*|settings)|\\)|$)") or contains("settings")
            # leading * (e.g. **/*.json, **): flag only if each dir segment can be ** or .claude and the last segment can
            # match settings.json or .claude (or is empty / a brace), so **/.env and **/secrets/** stay unflagged
            or (sub("^[A-Za-z]+\\((\\./|/|~/)?"; "") | rtrimstr(")") as $s | ($s | split("/")) as $g
                | ($s | startswith("*"))
                  and ($g[:-1] | all(. == "**" or gm(".claude")))
                  and ($g[-1] | . == "" or contains("{") or gm("settings.json") or gm(".claude"))))));
  def valid($x; $name):
    if ($x | length) != 1 or ($x[0] | type) != "object" then error("\($name) settings.json is not a JSON object")
    elif ([$x[0].permissions.allow, $x[0].permissions.deny] | any(. != null and type != "array")) then error("\($name) permissions.allow/deny is not an array")
    else . end;
  valid($p; "project") | valid($t; "template")
  | $p[0] as $p | $t[0] as $t
  # $t * $p: project value wins at every depth, template adds only missing keys
  | ($t * $p
     | .permissions.allow = union($p.permissions.allow // []; $t.permissions.allow // [])
     | .permissions.deny = union($p.permissions.deny // []; $t.permissions.deny // [])
     | .enabledPlugins["int@int-dev"] = true) as $m
  # $p * $m: same values as $m, but the project key order comes first (smaller diff)
  # the pin is set after the deep merge, so no project key survives inside it and old commits do not stay forever
  | ($p * $m | .extraKnownMarketplaces.googlechrome = $t.extraKnownMarketplaces.googlechrome) as $m
  | {
      settings: $m,
      warn: (
        [ $m.permissions.allow[] | select(. as $r | $m.permissions.deny | index([$r]))
          | "WARN conflict \(.): อยู่ทั้ง allow และ deny, deny ชนะ ให้ผู้ใช้ตัดสินใจว่าจะเอาออกจากฝั่งไหน" ]
        + [ $p.enabledPlugins // {} | keys[] | select(test("^ecc@|@ecc$"))
            | "WARN ecc enabledPlugins.\(.): ยังอยู่ ไม่ลบ ให้รัน /int:init migrate" ]
        + [ $p.extraKnownMarketplaces // {} | keys[] | select(. == "ecc")
            | "WARN ecc extraKnownMarketplaces.\(.): ยังอยู่ ไม่ลบ ให้รัน /int:init migrate" ]
        + [ $p.env // {} | keys[] | select(startswith("ECC_"))
            | "WARN ecc env.\(.): ยังอยู่ ไม่ลบ ให้รัน /int:init migrate" ]
        + [ $p.permissions.deny // [] | .[] | select(type == "string" and test("^(Read|Edit|Write)\\((\\./|/)?(\\*\\*/)?\\.env\\.?\\*+\\)$"))
            | "WARN env-example \(.): กัน .env.example ด้วย (deny ชนะ allow) รายการแยกชื่อของ template ใช้แทนได้ ให้ผู้ใช้ตัดสินใจลบเอง ไม่ลบให้" ]
        + (if ($p.extraKnownMarketplaces.googlechrome // null) != null and $p.extraKnownMarketplaces.googlechrome != $t.extraKnownMarketplaces.googlechrome
           then ["WARN modern-web extraKnownMarketplaces.googlechrome: ค่าเดิม \($p.extraKnownMarketplaces.googlechrome | tojson) เปลี่ยนเป็นค่าของมาตรฐาน (ล็อก commit ของ modern-web-guidance)"] else [] end)
        + (if $p.enabledPlugins["int@int-dev"] == false then ["WARN int enabledPlugins.int@int-dev: เดิมเป็น false รวมแล้วเป็น true"] else [] end)
        + [ ([$p.permissions.deny // [] | .[] | [., $pf]] + $other)[]
            | select(.[0] | blocks_write)
            | "WARN write-denied \(.[0]) [\(.[1])]: อาจห้าม Claude เขียน .claude/settings.json ให้แสดง JSON ที่รวมแล้วให้ผู้ใช้วางเอง" ]
      )
    }')

jq '.settings' <<<"$out"
jq -r '.warn[]' <<<"$out" >&2

# hook file without its comments: # for shell and the rest, // and /* */ for JS/TS; when unsure, keep the text
code_of() {
  local js=0
  case $1 in *.js|*.mjs|*.cjs|*.jsx|*.ts|*.mts|*.cts|*.tsx) js=1 ;; esac
  awk -v js="$js" '
    block { if (i = index($0, "*/")) { block = 0; $0 = substr($0, i + 2) } else { held = held $0 "\n"; next } }
    js && /^[[:space:]]*\/\*/ { rest = substr($0, index($0, "/*") + 2)
      if (i = index(rest, "*/")) $0 = substr(rest, i + 2); else { block = 1; held = $0 "\n"; next } }
    js ? /^[[:space:]]*\/\// : /^[[:space:]]*#/ { next }
    # a trailing comment is cut only after a space and when no quote follows (a marker inside a string stays)
    { if (js) sub(/[[:space:]]\/\/[^"\047`]*$/, ""); else sub(/[[:space:]]#[^"\047`]*$/, ""); print }
    END { if (block) printf "%s", held }  # never closed: it was not a comment
  ' "$1"
}
for h in "$(dirname "$project")"/hooks/*; do
  [ -f "$h" ] || continue
  # grep reads to the end (no -q): an early exit would break the pipe under pipefail and hide the match
  if code_of "$h" | grep -E 'settings[^[:space:]]{0,20}json' >/dev/null; then
    echo "WARN write-denied hook [$h]: อาจห้าม Claude เขียน .claude/settings.json ให้แสดง JSON ที่รวมแล้วให้ผู้ใช้วางเอง" >&2
  fi
done
