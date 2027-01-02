#!/usr/bin/env bash
# Read-only data dump for /int:doctor: prints raw inputs for checks 1-13 in one call.
# SKILL.md owns the pass/fail rules; this script only collects. Never writes in the repo (check 11 builds into a temp dir), never reads .env.
# Usage (from anywhere inside the target repo): bash doctor.sh <CLAUDE_PLUGIN_ROOT>
set -u
PLUGIN=${1:?usage: doctor.sh <plugin-root>}
ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "ERROR not-a-git-repo"; exit 1; }
cd "$ROOT" || exit 1
S=.claude/settings.json
have_settings() { [ -f "$S" ]; }
q() { jq "$@" 2>&1 || true; }

echo "== 0 AGENTS.md head"
if [ -f AGENTS.md ]; then grep -m3 -E '^(int-dev|stack|design):' AGENTS.md; else echo "MISSING AGENTS.md"; fi
VER=$(grep -m1 '^int-dev:' AGENTS.md 2>/dev/null | sed 's/^int-dev:[[:space:]]*//; s/[[:space:]\r]*$//')
LEFTHOOK_OFF=$(grep -m1 '^> override: lefthook' AGENTS.md 2>/dev/null | sed 's/[[:space:]\r]*$//')
CHECKS_OFF=$(grep -m1 -E '^> override: int-checks([[:space:]]|$)' AGENTS.md 2>/dev/null | sed 's/[[:space:]\r]*$//')
STACK=$(grep -m1 '^stack:' AGENTS.md 2>/dev/null | sed 's/^stack:[[:space:]]*//; s/[[:space:]\r]*$//')
command -v jq >/dev/null || echo "NO-JQ (checks 2, 3, 4, 6, 10, 12 need jq: read the files instead)"

echo "== 1 required files"
for f in CLAUDE.md AGENTS.md lefthook.yml .claude/settings.json .claude/plans/TEMPLATE.md .claude/prds/TEMPLATE.md .claude/rules/int.md .claude/rules/int-plan.md \
  .claude/rules/int-local.md .claude/rules/int-override.md .claude/rules/agents.md .claude/rules/ux-writing.md .claude/rules/data-design.md .claude/rules/data-protection.md .claude/agents/db-reviewer.md \
  .claude/agents/a11y-reviewer.md .claude/agents/mockup-builder.md .claude/design/DESIGN.md; do
  [ "$f" = lefthook.yml ] && [ -n "$LEFTHOOK_OFF" ] && continue
  [ -e "$f" ] || echo "MISSING $f"
done

echo "== 2 version"
echo "project=${VER:-none} plugin=$(jq -r .version "$PLUGIN/.claude-plugin/plugin.json")"
# a running session keeps the skill copy it loaded; a newer version folder in the same cache means restart
# shortcut: assumes the cache keeps one folder per version (<cache>/int/<x.y.z>), says nothing otherwise
cur=$(basename "$PLUGIN")
if [[ $cur =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  newest=$(ls -1 "$(dirname "$PLUGIN")" | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)
  [ "$newest" != "$cur" ] && echo "NEWER-INSTALLED $newest (this session runs $cur: open a new session)"
fi
# this folder's project/local entry can stay old: in a worktree `claude plugin update` may move another folder's entry
# shortcut: matches projectPath as text, says nothing when Claude Code records another spelling (Windows backslashes)
REG=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/plugins/installed_plugins.json
[ -f "$REG" ] && jq -r --arg here "$ROOT" --arg v "$(jq -r .version "$PLUGIN/.claude-plugin/plugin.json")" '
  def sv: (. // "0") | split(".") | map(tonumber? // 0);
  (.plugins["int@int-dev"] // []) as $e | ([$v, $e[].version] | max_by(sv)) as $new
  | $e[] | select(.scope != "user" and .projectPath == $here and (.version | sv) < ($new | sv))
  | "ENTRY-BEHIND \(.scope) \(.version)"' "$REG"

echo "== 3 leftovers"
for d in .claude/rules/ecc .claude/ecc .claude/ck; do [ -d "$d" ] && echo "DIR $d"; done
[ -f .claude/rules/ecc-agents.md ] && echo "FILE .claude/rules/ecc-agents.md"
ls -1 .claude/hooks/ck-* .claude/hooks/ecc-* .claude/hooks/*-ecc.* 2>/dev/null | sed 's/^/HOOKFILE /'
if have_settings; then
  echo "ecc-plugin=$(q '.enabledPlugins // {} | has("ecc@ecc")' "$S")"
  echo "ecc-marketplace=$(q '.extraKnownMarketplaces // {} | has("ecc")' "$S")"
  echo "ecc-env=$(q '.env // {} | has("ECC_HOOK_PROFILE")' "$S")"
  echo "ecc-hooks=$(q -c '[.hooks // {} | .. | .command? // empty | select(test("\\bck-|\\becc\\b|/ck\\b"; "i"))]' "$S")"
  echo "int=$(q '.enabledPlugins["int@int-dev"]' "$S")"
  echo "modern-web=$(q '.enabledPlugins["modern-web-guidance@googlechrome"]' "$S")"
  mw_p=$(q -c '.extraKnownMarketplaces.googlechrome' "$S"); mw_t=$(q -c '.extraKnownMarketplaces.googlechrome' "$PLUGIN/templates/base/.claude/settings.json")
  if [ "$mw_p" = "$mw_t" ]; then echo "modern-web-pin=same"; else echo "modern-web-pin=differs project=$mw_p template=$mw_t"; fi
else
  echo "settings=missing (see check 1)"
fi
echo "-- ecc lines in CLAUDE.md/AGENTS.md"
grep -niE '\becc\b|/ck\b' CLAUDE.md AGENTS.md 2>/dev/null | head -10
echo "-- int:reviewer refs"
grep -rnE 'int:(reviewer|security-reviewer)' .claude/rules .claude/agents CLAUDE.md AGENTS.md 2>/dev/null | head -10
echo "-- retired workflow skills"
grep -rnE 'finishing-a-development-branch|executing-plans|subagent-driven-development|dispatching-parallel-agents|requesting-code-review|using-git-worktrees' \
  .claude/rules .claude/agents CLAUDE.md AGENTS.md 2>/dev/null | grep -v '^\.claude/rules/int\.md:' | head -10

echo "== 4 permissions.deny"
if have_settings; then
  echo "missing=$(q -c -n --slurpfile tpl "$PLUGIN/templates/base/.claude/settings.json" --slurpfile cur "$S" '$tpl[0].permissions.deny - ($cur[0].permissions.deny // [])')"
  echo "legacy-env-glob=$(q -c '[.permissions.deny // [] | .[] | select(test("\\.env\\.\\*\\)$"))]' "$S")"
  # hook files no settings command names (init 0.2.0 dropped a project's hooks key); match by file name
  cmds=$(cat "$S" .claude/settings.local.json 2>/dev/null | jq -r '.hooks // {} | .. | .command? // empty' 2>/dev/null)
  wired=(); unwired=()
  for h in .claude/hooks/*; do
    [ -f "$h" ] || continue
    case ${h##*/} in lib*|*.test.*) continue ;; esac
    if printf '%s\n' "$cmds" | grep -qF "${h##*/}"; then wired+=("$h"); else unwired+=("$h"); fi
  done
  # a helper a wired hook imports ('./util', './util.mjs') is not unwired; one level only
  for h in ${unwired[@]+"${unwired[@]}"}; do  # bash 3.2 + set -u: empty array is unbound
    n=${h##*/}; n=${n%.*}
    # name must end at '.', a quote or backtick so './guard-push' does not hide 'guard', '/env node' does not hide 'env'
    [ ${#wired[@]} -gt 0 ] && grep -qF -e "/$n." -e "/$n'" -e "/$n\"" -e "/$n\`" -- "${wired[@]}" && continue
    echo "HOOK-UNWIRED $h"
  done
else
  echo "settings=missing (see check 1)"
fi

echo "== 5 lefthook"
[ -n "$LEFTHOOK_OFF" ] && echo "lefthook=override${LEFTHOOK_OFF#> override: lefthook}"
[ "$LEFTHOOK_OFF" = "> override: lefthook" ] && echo "LEFTHOOK-OVERRIDE-NO-REASON"
[ -z "$LEFTHOOK_OFF" ] && for h in pre-commit pre-push; do
  p=$(git rev-parse --git-path "hooks/$h")
  if [ ! -f "$p" ]; then echo "$h=missing"; elif grep -q lefthook "$p"; then echo "$h=ok"; else echo "$h=no-lefthook"; fi
done

echo "== 6 stack rules (override lines '> override:' ignored)"
if [ -z "$STACK" ] || [ "$STACK" = none ]; then
  echo "stack=${STACK:-unknown}"
else
  DIR=${STACK%%+*}
  if [ ! -f "$PLUGIN/templates/stacks/$DIR/stack.json" ]; then
    echo "NO-STACK-JSON $DIR"
  else
    LAYERS=$(jq -r '.layers[]' "$PLUGIN/templates/stacks/$DIR/stack.json")
    [ "$STACK" != "$DIR" ] && LAYERS="$LAYERS $(echo "${STACK#*+}" | tr '+' ' ')"
    # an addon's files live in .claude/rules/stack/<addon>/; without '+<addon>' in the header they are never compared
    for d in .claude/rules/stack/*/; do
      x=$(basename "$d")
      [ -d "$PLUGIN/templates/stacks/$x" ] || continue
      case " $(echo $LAYERS) " in *" $x "*) ;; *) echo "ADDON-NOT-IN-HEADER $x (add +$x to stack: in AGENTS.md)" ;; esac
    done
    for L in $LAYERS; do
      base="$PLUGIN/templates/stacks/$L/.claude/rules/stack"
      [ -d "$base" ] || { echo "NO-LAYER $L"; continue; }
      (cd "$base" && find . -name '*.md' | sort) | while IFS= read -r f; do
        f=${f#./}; t=".claude/rules/stack/$f"
        if [ ! -f "$t" ]; then echo "MISSING $t"; continue; fi
        n=$(grep -cE '^> override:' "$t")
        # only '> X:' lines the project added; a blockquote the template already has is not an old override
        o=$(diff "$base/$f" "$t" | grep -E '^> > [^:]+:' | grep -cvE '^> > override:')
        [ "$o" -gt 0 ] && echo "OLD-OVERRIDE $t ($o lines '> X:'; if they are 0.10.0 overrides change them to '> override:', otherwise they count as edits)"
        if diff -q -I '^> override:' "$base/$f" "$t" >/dev/null; then
          [ "$n" -gt 0 ] && echo "OVERRIDE $t ($n lines)" || echo "SAME $t"
        else
          echo "CHANGED $t (override lines: $n)"
          diff -u -I '^> override:' "$base/$f" "$t" | sed -n '3,12p'
        fi
      done
    done
  fi
fi

echo "== 7 plan status"
for p in .claude/plans/*.plan.md; do
  [ -f "$p" ] || continue
  echo "$p: $(grep -m1 '^สถานะ:' "$p" || echo NO-STATUS)"
done

echo "== 8 sizes"
for f in CLAUDE.md AGENTS.md GEMINI.md .claude/plans/*.plan.md; do [ -f "$f" ] && echo "$(wc -c <"$f") $f"; done

echo "== 9 story lines not matching '- [x] **<ID>'"
for p in .claude/plans/*.plan.md; do
  [ -f "$p" ] || continue
  grep -nE '^\s*- \[[xX]\] *(\*\*[A-Za-z0-9]|[A-Z][A-Za-z0-9]*-?[A-Za-z0-9]*[0-9]\b|PLAN\b)' "$p" \
    | grep -vE '^[0-9]+:\s*- \[x\] \*\*[A-Za-z0-9-]+\b' | sed "s|^|$p:|" | head -10
done

echo "== 10 stack detection"
# monorepo: apps/* and packages/* too (shortcut: other workspace layouts not scanned, add when one appears)
for pj in package.json apps/*/package.json packages/*/package.json; do
  [ -f "$pj" ] && echo "next/supabase=$(q -r '((.dependencies // {}) + (.devDependencies // {})) | [has("next"), has("@supabase/supabase-js")] | @tsv' "$pj") $pj"
done
grep -lE '^[[:space:]*#/]*Theme Name:' style.css 2>/dev/null | sed 's/^/wp-theme /'
grep -lE '^[[:space:]*#/]*Plugin Name:' ./*.php 2>/dev/null | sed 's/^/wp-plugin /'
ls astro.config.* 2>/dev/null | sed 's/^/event-landing /'
echo "== 11 antigravity (only when GEMINI.md or .agents/ exists)"
if [ -f GEMINI.md ] || [ -d .agents/rules ] || [ -d .agents/agents ] || [ -d .agents/scripts ] || [ -f .agents/hooks.json ]; then
  [ -f GEMINI.md ] || echo "MISSING GEMINI.md"
  T=$(mktemp -d)
  if bash "$PLUGIN/skills/init/antigravity.sh" . "$T" 2>&1; then
    for d in rules agents scripts; do
      if [ -d "$T/.agents/$d" ]; then
        for f in "$T/.agents/$d"/*; do
          [ -f "$f" ] || continue
          t=".agents/$d/$(basename "$f")"
          if [ ! -f "$t" ]; then echo "MISSING $t"; elif ! cmp -s "$f" "$t"; then echo "DIFF $t"; fi
        done
      fi
      if [ -d ".agents/$d" ]; then
        for t in .agents/"$d"/*; do
          [ -f "$t" ] && [ ! -f "$T/$t" ] || continue
          if [ "$d" = rules ] && grep -qF 'สร้างจาก .claude/rules/' "$t"; then
            echo "EXTRA $t (generated)"
          else
            echo "EXTRA $t"
          fi
        done
      fi
    done
    if [ ! -f .agents/hooks.json ]; then
      echo "MISSING .agents/hooks.json"
    elif [ -f "$T/.agents/hooks.json" ] && command -v jq >/dev/null 2>&1; then
      if [ "$(jq -c . .agents/hooks.json 2>/dev/null)" != "$(jq -c . "$T/.agents/hooks.json" 2>/dev/null)" ]; then
        echo "DIFF .agents/hooks.json"
      fi
    fi
  fi
  rm -rf "$T"
else
  echo "not used"
fi
echo "== 12 int-checks (stack layers that ship files/)"
CHK=0
if [ "$CHECKS_OFF" = "> override: int-checks" ]; then
  CHK=1; echo "INT-CHECKS-OVERRIDE-NO-REASON"
elif [ -n "$CHECKS_OFF" ]; then
  CHK=1; echo "int-checks=override${CHECKS_OFF#> override: int-checks}"
elif [ -n "$STACK" ] && [ "$STACK" != none ] && [ -f "$PLUGIN/templates/stacks/${STACK%%+*}/stack.json" ]; then
  for L in $(jq -r '.layers[]' "$PLUGIN/templates/stacks/${STACK%%+*}/stack.json") $( [ "$STACK" != "${STACK%%+*}" ] && echo "${STACK#*+}" | tr '+' ' '); do
    base="$PLUGIN/templates/stacks/$L/files"
    [ -d "$base/scripts/int-checks" ] || continue
    CHK=1
    (cd "$base" && find scripts/int-checks -type f | sort) | while IFS= read -r f; do
      if [ ! -f "$f" ]; then echo "MISSING $f"; elif ! cmp -s "$base/$f" "$f"; then echo "DIFF $f"; fi
    done
    for f in scripts/int-checks/*; do [ -f "$f" ] && [ ! -f "$base/$f" ] && echo "EXTRA $f"; done
    [ -f int-checks.config.mjs ] || echo "MISSING int-checks.config.mjs"
    if [ -f package.json ]; then
      q -r --slurpfile s "$PLUGIN/templates/stacks/$L/stack.json" '($s[0].scripts // {}) as $t | (.scripts // {}) as $p | $t | to_entries[] | if $p[.key] == null then "SCRIPT-MISSING \(.key)" elif $p[.key] != .value then "SCRIPT-OTHER \(.key)=\($p[.key])" else empty end' package.json
    fi
  done
fi
[ "$CHK" = 1 ] || echo "not used"

echo "== 13 base rules and agents (override lines '> override:' ignored)"
# a missing file is reported by check 1; counts only, these files have very long lines
for f in "$PLUGIN"/templates/base/.claude/rules/*.md "$PLUGIN"/templates/base/.claude/agents/*.md; do
  t=${f#"$PLUGIN/templates/base/"}
  [ -f "$t" ] || continue
  n=$(grep -cE '^> override:' "$t")
  if diff -q -I '^> override:' "$f" "$t" >/dev/null; then
    [ "$n" -gt 0 ] && echo "OVERRIDE $t ($n lines)" || echo "SAME $t"
  else
    d=$(diff "$f" "$t")
    echo "CHANGED $t (override lines: $n, only in project: $(printf '%s\n' "$d" | grep -c '^>'), only in template: $(printf '%s\n' "$d" | grep -c '^<'))"
  fi
done
# int.md from before the split together with int-plan.md = two rule versions at once
[ -f .claude/rules/int-plan.md ] && grep -q '^- รู้ขั้นจากไฟล์' .claude/rules/int.md 2>/dev/null && echo "INT-RULES-MIXED"
# an override line that the int rule set had since the upgrade before the latest one, and now has fewer times
INTSET=".claude/rules/int.md .claude/rules/int-plan.md .claude/rules/int-local.md .claude/rules/int-override.md"
ovr() { sed -n 's/^[[:space:]]*\(>.*\)$/\1/p' | sed 's/[[:space:]]*$//'; }
since=$(git log --format=%H -G '^int-dev:' -- AGENTS.md 2>/dev/null | sed -n 2p)
# shortcut: a line dropped before that commit is not seen; walk the whole history if that is ever needed
revs="$since $(git log --full-history --format=%H ${since:+$since..}HEAD -- $INTSET 2>/dev/null)"
awk 'FILENAME == ARGV[1] { now[$0]++; next }
     { i = index($0, "\t"); n = substr($0, 1, i - 1) + 0; t = substr($0, i + 1); if (n > max[t]) max[t] = n }
     END { for (t in max) if (max[t] > now[t]) print "OVERRIDE-LOST " t }' \
  <(for f in $INTSET; do [ -f "$f" ] && { cat "$f"; echo; }; done | ovr) \
  <(for r in $revs; do for f in $INTSET; do git show "$r:$f" 2>/dev/null; echo; done | ovr | awk '{ c[$0]++ } END { for (t in c) print c[t] "\t" t }'; done)
echo "== end"
