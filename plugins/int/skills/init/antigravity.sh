#!/usr/bin/env bash
# Build Google Antigravity files from the Claude Code files of a project, so both tools read one set of rules.
#   .claude/rules/**/*.md -> .agents/rules/<path with / as ->.md : frontmatter + @include of the original
#   .claude/agents/*.md   -> .agents/agents/<name>.md            : same body, Antigravity frontmatter
#   ../analyze/plan-check.sh -> .agents/scripts/plan-check.sh    : plugin script Antigravity runs directly
# Usage: bash antigravity.sh <src-root> [out-root]   (out-root defaults to src-root)
# Writes only under <out-root>/.agents/rules, <out-root>/.agents/agents and <out-root>/.agents/scripts. Output is deterministic,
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

if [ -d "$SRC/.claude/rules" ]; then
  mkdir -p "$OUT/.agents/rules"
  (cd "$SRC/.claude/rules" && find . -type f -name '*.md' | sed 's|^\./||' | LC_ALL=C sort) | while IFS= read -r r; do
    name=$(printf '%s' "${r%.md}" | tr '/' '-')
    g=$(globs_of "$SRC/.claude/rules/$r")
    {
      echo '---'
      if [ -n "$g" ]; then echo 'trigger: glob'; echo "globs: \"$g\""; else echo 'trigger: always_on'; fi
      echo "description: \"สร้างจาก .claude/rules/$r ด้วย /int:init แก้ที่ไฟล์ต้นฉบับ ไม่แก้ไฟล์นี้\""
      echo '---'
      echo "@[$name](../../.claude/rules/$r)"
    } > "$OUT/.agents/rules/$name.md"
  done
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
