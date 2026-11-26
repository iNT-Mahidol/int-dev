#!/usr/bin/env bash
# Merge the staged INT settings.json into a project's existing one.
# Usage: merge-settings.sh <project settings.json> <staged template settings.json>
# stdout: merged JSON. stderr: one "WARN <kind> ..." line per thing the human must know.
# Project file missing -> the template is printed as is (plain copy).
set -euo pipefail

[ $# -eq 2 ] || { echo "usage: merge-settings.sh <project.json> <template.json>" >&2; exit 2; }
project=$1 template=$2

if [ ! -e "$project" ]; then cat "$template"; exit 0; fi

out=$(jq -n --slurpfile p "$project" --slurpfile t "$template" '
  # ordered union: first list order kept, then new items from the second, no duplicates
  def union($a; $b): reduce ($a + $b)[] as $x ([]; if any(.[]; . == $x) then . else . + [$x] end);
  if ($p | length) != 1 or ($p[0] | type) != "object" then error("project settings.json is not a JSON object") else . end
  | if ($t | length) != 1 or ($t[0] | type) != "object" then error("template settings.json is not a JSON object") else . end
  | $p[0] as $p | $t[0] as $t
  # $t * $p: project value wins at every depth, template adds only missing keys
  | ($t * $p
     | .permissions.allow = union($p.permissions.allow // []; $t.permissions.allow // [])
     | .permissions.deny = union($p.permissions.deny // []; $t.permissions.deny // [])
     | .enabledPlugins["int@int-dev"] = true) as $m
  # $p * $m: same values as $m, but the project key order comes first (smaller diff)
  | ($p * $m) as $m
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
        + (if $p.enabledPlugins["int@int-dev"] == false then ["WARN int enabledPlugins.int@int-dev: เดิมเป็น false รวมแล้วเป็น true"] else [] end)
        # shortcut: matches rules naming settings.json or a whole-tree glob, not every glob that could cover it; extend if a repo uses another pattern
        + [ $p.permissions.deny // [] | .[]
            | select(test("^(Edit|Write)\\(") and (contains("settings.json") or test("\\((\\./)?(\\.claude/)?\\*\\*\\)$")))
            | "WARN write-denied \(.): ห้าม Claude เขียน .claude/settings.json ให้แสดง JSON ที่รวมแล้วให้ผู้ใช้วางเอง" ]
      )
    }')

jq '.settings' <<<"$out"
jq -r '.warn[]' <<<"$out" >&2
