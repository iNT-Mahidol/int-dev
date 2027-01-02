#!/usr/bin/env bash
# Add a stack's allow rules to the staged settings.json, leaving out e2e rules the project has no script for.
# Usage: stack-allow.sh <staged settings.json> <stack.json> <project package.json>
# stdout: settings JSON. A missing or unreadable package.json counts as "no e2e script".
set -euo pipefail

[ $# -eq 3 ] || { echo "usage: stack-allow.sh <settings.json> <stack.json> <package.json>" >&2; exit 2; }
scripts=$(jq -c '.scripts // {}' "$3" 2>/dev/null) || scripts='{}'

jq --slurpfile s "$2" --argjson have "${scripts:-{\}}" '
  # only a "pnpm <script>" e2e command can be checked; other rules always go in
  (($s[0].e2e // "") | split(" ")) as $e
  | (if $e[0] == "pnpm" and ($have | type == "object" and has($e[1]) | not)
     then ["Bash(\($s[0].e2e))", "Bash(\($s[0].e2e) *)"] else [] end) as $skip
  | .permissions.allow += ($s[0].allow - $skip - .permissions.allow)
' "$1"
