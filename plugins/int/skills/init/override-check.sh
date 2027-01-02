#!/usr/bin/env bash
# Keep a project's override lines when /int:init moves rules from int.md into int-*.md.
# Usage: override-check.sh list|verify <project root> <staging dir>
# list:   one line per project line starting with ">" that the template does not have:
#         <file>:<line> TAB <heading> TAB <rule above> TAB <override>
# verify: every listed line is in the staged rule set (counted), and the staged files differ from the
#         plugin template only by those lines. Prints "LOST <line>" / "EDITED <file>", exit 1.
# Reads only. Claude decides where each line goes.
set -euo pipefail

[ $# -eq 3 ] && { [ "$1" = list ] || [ "$1" = verify ]; } || { echo "usage: override-check.sh list|verify <root> <stage>" >&2; exit 2; }
rules=.claude/rules
root=$2/$rules stage=$3/$rules
tpl=$(cd "$(dirname "$0")/../../templates/base/$rules" && pwd)
files="int.md int-plan.md int-local.md int-override.md"
trim='function trim(s) { sub(/^[[:space:]]+/, "", s); sub(/[[:space:]]+$/, "", s); return s }'

list() {
  local f
  for f in $files; do
    [ -f "$root/$f" ] || continue
    awk -v f="$f" "$trim"'
      FILENAME == ARGV[1] { t = trim($0); if (t ~ /^>/) known[t]++; next }
      /^#+ / { head = $0; rule = ""; next }
      { t = trim($0) }
      t ~ /^>/ { if (known[t] > 0) known[t]--; else print f ":" FNR "\t" head "\t" rule "\t" t; next }
      t != "" { rule = t }
    ' "$tpl/$f" "$root/$f"
  done
}

if [ "$1" = list ]; then list; exit 0; fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
list > "$tmp/list"
cut -f4- "$tmp/list" > "$tmp/want"
staged=()
for f in $files; do [ -f "$stage/$f" ] && staged+=("$stage/$f"); done
# copy each staged file without the wanted lines; each line is used up once, so an extra copy stays and shows as EDITED
lost=$(awk -v out="$tmp" "$trim"'
  FILENAME == ARGV[1] { want[$0]++; next }
  FNR == 1 { n = split(FILENAME, p, "/"); copy = out "/" p[n] }
  { t = trim($0); if (t ~ /^>/ && want[t] > 0) { want[t]--; next }; print > copy }
  END { for (t in want) while (want[t]-- > 0) print "LOST " t }
' "$tmp/want" ${staged[@]+"${staged[@]}"})

rc=0
[ -z "$lost" ] || { printf '%s\n' "$lost"; rc=1; }
for f in $files; do
  cmp -s "$tmp/$f" "$tpl/$f" || { echo "EDITED $f"; rc=1; }
done
exit $rc
