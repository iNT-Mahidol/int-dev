#!/usr/bin/env bash
# Build Google Antigravity files from the Claude Code files of a project, so both tools read one set of rules.
#   .claude/rules/**/*.md    -> .agents/rules/<path with / as ->.md : frontmatter + @include (or split at ## if > 24000 bytes)
#   .claude/agents/*.md      -> .agents/agents/<name>.md            : same body, Antigravity frontmatter
#   ../analyze/plan-check.sh -> .agents/scripts/plan-check.sh       : plugin script Antigravity runs directly
#   ./int-guard.sh           -> .agents/scripts/int-guard.sh        : PreToolUse guard driven by .claude/settings.json
#   .agents/hooks.json       -> merged with key "int-guard"         : preserves other project hooks
# Usage: bash antigravity.sh <src-root> [out-root]   (out-root defaults to src-root)
# Writes only under <out-root>/.agents/{rules,agents,scripts,hooks.json}. Output is deterministic,
# so /int:init can compare it with the project and /int:doctor can rebuild it into a temp dir and diff.
set -euo pipefail
SRC=${1:?usage: antigravity.sh <src-root> [out-root]}
OUT=${2:-$SRC}
[ -d "$SRC/.claude" ] || { echo "ERROR no $SRC/.claude" >&2; exit 1; }

# YAML list under `paths:` in the frontmatter -> "a, b, c" (empty when the file has no paths:)
globs_of() {
  awk 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit}
       /^paths:[[:space:]]*$/ {p=1; next}
       p && /^[[:space:]]+-[[:space:]]/ {s=$0; sub(/^[[:space:]]+-[[:space:]]+/, "", s); gsub(/^["\047]|["\047][[:space:]]*$/, "", s); out = out (out=="" ? "" : ", ") s; next}
       p && /^[^[:space:]]/ {p=0}
       END {print out}' "$1"
}

MAX_RULE_BYTES=24000
MAX_ALWAYS_ON_BYTES=60000

if [ -d "$SRC/.claude/rules" ]; then
  mkdir -p "$OUT/.agents/rules"
  always_on_total=0
  while IFS= read -r r; do
    name=$(printf '%s' "${r%.md}" | tr '/' '-')
    g=$(globs_of "$SRC/.claude/rules/$r")
    if [ -n "$g" ]; then
      fm=$(printf -- '---\ntrigger: glob\nglobs: "%s"\ndescription: "สร้างจาก .claude/rules/%s ด้วย /int:init แก้ที่ไฟล์ต้นฉบับ ไม่แก้ไฟล์นี้"\n---' "$g" "$r")
    else
      fm=$(printf -- '---\ntrigger: always_on\ndescription: "สร้างจาก .claude/rules/%s ด้วย /int:init แก้ที่ไฟล์ต้นฉบับ ไม่แก้ไฟล์นี้"\n---' "$r")
    fi
    fm_bytes=$(printf '%s\n' "$fm" | LC_ALL=C wc -c | tr -d '[:space:]')
    src_bytes=$(LC_ALL=C wc -c < "$SRC/.claude/rules/$r" | tr -d '[:space:]')
    if [ "$((fm_bytes + src_bytes))" -le "$MAX_RULE_BYTES" ]; then
      printf '%s\n@['"$name"'](../../.claude/rules/%s)\n' "$fm" "$r" > "$OUT/.agents/rules/$name.md"
      if [ -z "$g" ]; then
        always_on_total=$((always_on_total + fm_bytes + src_bytes))
      fi
    else
      parts=$(FM="$fm" LC_ALL=C awk -v max="$MAX_RULE_BYTES" -v fm_bytes="$fm_bytes" -v outdir="$OUT/.agents/rules" -v name="$name" '
        function flush_part(    fname, fpath, total) {
          if (cur == "") return
          part_idx++
          fname = (part_idx == 1) ? name ".md" : name "-" part_idx ".md"
          fpath = outdir "/" fname
          printf "%s\n%s", ENVIRON["FM"], cur > fpath
          close(fpath)
          total = fm_bytes + cur_bytes
          if (total > max) {
            printf "WARN agy-rule-too-large .agents/rules/%s (%d > %d bytes)\n", fname, total, max > "/dev/stderr"
          }
          print fpath
          cur = ""
          cur_bytes = 0
        }
        BEGIN {
          nsec = 0
          in_fence = 0
          part_idx = 0
          cur = ""
          cur_bytes = 0
        }
        {
          line = $0 "\n"
          if ($0 ~ /^(```|~~~)/) {
            in_fence = !in_fence
          }
          if (!in_fence && $0 ~ /^## / && nsec > 0) {
            nsec++
            secs[nsec] = line
            sec_b[nsec] = length(line)
          } else {
            if (nsec == 0) nsec = 1
            secs[nsec] = secs[nsec] line
            sec_b[nsec] += length(line)
          }
        }
        END {
          for (i = 1; i <= nsec; i++) {
            if (cur != "" && fm_bytes + cur_bytes + sec_b[i] > max) {
              flush_part()
            }
            cur = cur secs[i]
            cur_bytes += sec_b[i]
          }
          flush_part()
        }
      ' "$SRC/.claude/rules/$r")
      if [ -z "$g" ]; then
        while IFS= read -r pf; do
          [ -n "$pf" ] || continue
          pb=$(LC_ALL=C wc -c < "$pf" | tr -d '[:space:]')
          always_on_total=$((always_on_total + pb))
        done <<< "$parts"
      fi
    fi
  done < <(cd "$SRC/.claude/rules" && find . -type f -name '*.md' | sed 's|^\./||' | LC_ALL=C sort)
  if [ "$always_on_total" -gt "$MAX_ALWAYS_ON_BYTES" ]; then
    echo "WARN agy-rules-total ($always_on_total > $MAX_ALWAYS_ON_BYTES bytes): กฎ always_on รวมเกิน 60,000 bytes" >&2
  fi
fi

if [ -d "$SRC/.claude/agents" ]; then
  mkdir -p "$OUT/.agents/agents"
  for f in "$SRC"/.claude/agents/*.md; do
    [ -f "$f" ] || continue
    awk '
      function add(t) { if (!(t in seen)) { seen[t]=1; tools = tools (tools=="" ? "" : ", ") t } }
      NR==1 && $0=="---" {fm=1; next}
      fm && $0=="---" {
        fm=0
        m = (model ~ /^opus/) ? "pro" : (model ~ /^(sonnet|haiku)/) ? "flash" : "inherit"
        print "---"; print name; print desc
        print "tools: [" tools "]"
        print "model: " m
        print "subagent: true"; print "mainAgent: false"; print "commandExecutionPolicy: sandbox"
        print "---"; next
      }
      fm && /^name:/ {name=$0; next}
      fm && /^description:/ {desc=$0; next}
      fm && /^model:/ {model=$0; sub(/^model:[[:space:]]*/, "", model); next}
      fm && /^tools:/ {
        s=$0; sub(/^tools:[[:space:]]*/, "", s); n=split(s, a, /,[[:space:]]*/)
        for (i=1; i<=n; i++) {
          t=a[i]
          if (t ~ /^(Read|Grep|Glob)$/) add("read_file")
          else if (t ~ /^(Edit|MultiEdit)$/) add("edit_file")
          else if (t == "Write") add("write_file")
          else if (t ~ /^Bash/) add("run_command")
          else if (t ~ /^Web(Search|Fetch)$/) add("search_web")
        }
        next
      }
      fm {next}
      {print}
    ' "$f" > "$OUT/.agents/agents/$(basename "$f")"
  done
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLAN_CHECK="$SCRIPT_DIR/../analyze/plan-check.sh"
if [ -f "$PLAN_CHECK" ]; then
  mkdir -p "$OUT/.agents/scripts"
  cp "$PLAN_CHECK" "$OUT/.agents/scripts/plan-check.sh"
fi

INT_GUARD="$SCRIPT_DIR/int-guard.sh"
if [ -f "$INT_GUARD" ]; then
  mkdir -p "$OUT/.agents/scripts"
  cp "$INT_GUARD" "$OUT/.agents/scripts/int-guard.sh"
  chmod +x "$OUT/.agents/scripts/int-guard.sh"

  if command -v jq >/dev/null 2>&1; then
    guard_entry='{
      "PreToolUse": [
        {
          "matcher": "*",
          "hooks": [
            {
              "type": "command",
              "command": "bash ./scripts/int-guard.sh || printf \u0027{\"decision\":\"deny\",\"reason\":\"int-guard failed: check bash, jq and .agents/scripts/int-guard.sh\"}\\n\u0027",
              "timeout": 10
            }
          ]
        }
      ]
    }'
    if [ -f "$SRC/.agents/hooks.json" ]; then
      if jq -e 'type == "object"' "$SRC/.agents/hooks.json" >/dev/null 2>&1; then
        merged=$(jq --argjson g "$guard_entry" '.["int-guard"] = $g' "$SRC/.agents/hooks.json")
        printf '%s\n' "$merged" > "$OUT/.agents/hooks.json"
      else
        echo "ERROR $SRC/.agents/hooks.json is not a valid JSON object" >&2
        exit 1
      fi
    else
      jq -n --argjson g "$guard_entry" '{"int-guard": $g}' > "$OUT/.agents/hooks.json"
    fi
  else
    echo "WARN no jq: skipped generating .agents/hooks.json" >&2
  fi
fi

# Report deny rules in .claude/settings.json that int-guard cannot map to agy tools/commands
if [ -f "$SRC/.claude/settings.json" ] && command -v jq >/dev/null 2>&1; then
  while IFS= read -r unmapped; do
    [ -n "$unmapped" ] || continue
    echo "WARN agy-deny-unmapped $unmapped" >&2
  done < <(jq -r '(.permissions.deny // [])[] | select(type == "string") | select(test("^(Bash|Read|Edit|Write|MultiEdit)(\\(.*\\))?$") | not)' "$SRC/.claude/settings.json" 2>/dev/null || true)
fi
