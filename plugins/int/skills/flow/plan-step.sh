#!/usr/bin/env bash
# Finds the INT step of a plan, and writes ผลตรวจ: / ticks stories only from runs this script did itself.
# "where" follows "รู้ขั้นจากไฟล์" in .claude/rules/int-plan.md. Change one, change the other.
#
# Usage: bash plan-step.sh where [plan path or slug]
#        bash plan-step.sh check                       Check, Build from AGENTS.md
#        bash plan-step.sh full                        Check, Test, Build, Gate 2 on committed code
#        bash plan-step.sh tick <plan> <S1|C1>         write ผลตรวจ: and tick the story
#        bash plan-step.sh record <plan> G2-M<n>       write ผลตรวจ: with the commit, never ticks
# Exit: 0 ok · 1 a command failed or the request is refused (never write the result by hand instead)
#       2 wrong usage · 3 this repo cannot use the script (do the step by hand)
#
# Commands come only from AGENTS.md, and only when they equal the ones on the merged main
# (refs/remotes/origin/main, or refs/heads/main without an origin): they run inside this script, where
# the deny list and int-guard do not see them. A custom or stacked <base> never changes that.
# A command that exits 0 after an inner failure (a script it calls) still counts as passed.
set -u

usage() { echo "usage: plan-step.sh where [plan] | check | full | tick <plan> <S1|C1> | record <plan> G2-M<n>" >&2; exit 2; }
refuse() { echo "ปฏิเสธ: $1" >&2; exit 1; }
unusable() { echo "ใช้สคริปต์กับ repo นี้ไม่ได้: $1" >&2; exit 3; }

[ $# -ge 1 ] || usage
mode=$1
shift
case $mode in
  where) [ $# -le 1 ] || usage ;;
  check | full) [ $# -eq 0 ] || usage ;;
  tick | record) [ $# -eq 2 ] || usage ;;
  *) usage ;;
esac

command -v awk >/dev/null 2>&1 || unusable "ไม่มี awk"
start_dir=$(pwd -P)
root=$(git rev-parse --show-toplevel 2>/dev/null) || unusable "ไม่ได้อยู่ใน git repo"
cd "$root" || unusable "เข้าโฟลเดอร์ราก repo ไม่ได้"
root=$(pwd -P)

branch=$(git branch --show-current)
base=$(git config "branch.$branch.base" 2>/dev/null) || base=main
# <base> only bounds the range of commits. It is never the source of commands.
if git rev-parse -q --verify "refs/remotes/origin/$base" >/dev/null 2>&1; then
  base_ref=origin/$base
elif git rev-parse -q --verify "$base^{commit}" >/dev/null 2>&1; then
  base_ref=$base
else
  base_ref=
fi
main_ref=refs/heads/main
if [ -n "$(git config remote.origin.url)" ] || git show-ref --verify -q refs/remotes/origin/main; then
  main_ref=refs/remotes/origin/main
fi

# ---------------------------------------------------------------- where

# One line of facts about a plan: key=value pairs separated by newlines.
plan_facts() {
  awk '
    { line = $0; sub(/\r$/, "", line) }
    line ~ /^[ \t]*(```|~~~)/ { fence = !fence; next }
    fence { next }
    {
      s = line
      while ((p = index(s, "[NEEDS CLARIFICATION")) > 0) {
        s = substr(s, p + 20)
        if (s !~ /^:?[ \t]*(…|\.\.\.|<คำถาม>)\]/) tag = 1
      }
    }
    status == "" && index(line, "สถานะ:") == 1 {
      split(substr(line, length("สถานะ:") + 1), w, " "); status = w[1]
      if ((p = index(line, "ขนาด:")) > 0) { split(substr(line, p + length("ขนาด:")), z, " "); size = z[1] }
    }
    line ~ /^## / {
      if (line ~ /^## Intent/) intent = 1
      if (line ~ /^## Clarify/) clarify = 1
      if (line ~ /^## Requirements/) req = 1
      cur = -1
      if (match(line, /^## Milestone M[0-9]+/)) {
        cur = substr(line, 15, RLENGTH - 14) + 0
        if (!(cur in seen)) { seen[cur] = 1; order[++n] = cur }
      } else if (line ~ /^## Converge/) {
        cur = match(line, /\(M[0-9]+\)/) ? substr(line, RSTART + 2, RLENGTH - 3) + 0 : 0
      }
    }
    index(line, "Analyze: สะอาด") == 1 { analyzed = 1 }
    line ~ /^[ \t]*- \[[ xX!]\] \*\*/ {
      mark = substr(line, index(line, "[") + 1, 1)
      id = substr(line, index(line, "**") + 2)
      if (match(id, /^(T-M|G2-M)[0-9]+/)) {
        id = substr(id, 1, RLENGTH)
        m = id; sub(/^.*-M/, "", m); m += 0
        if (!(m in seen)) { seen[m] = 1; order[++n] = m }
        if (id ~ /^T/) t[m] = mark; else g[m] = mark
      } else if (match(id, /^[SC][0-9]+/)) {
        id = substr(id, 1, RLENGTH)
        m = cur < 0 ? 0 : cur
        if (mark == " ") open[m] = open[m] " " id
        if (mark == "!") blocked[m] = blocked[m] " " id
      }
    }
    END {
      current = ""
      for (i = 1; i <= n; i++) {
        m = order[i]
        if ((g[m] != "x" && g[m] != "X") || open[m] != "" || blocked[m] != "" || ((m in t) && t[m] != "x" && t[m] != "X")) { current = m; break }
      }
      if (current == "" && n && open[0] blocked[0] != "") current = order[n]
      printf "status=%s\nsize=%s\nintent=%d\nclarify=%d\nreq=%d\ntag=%d\nanalyzed=%d\n", status, size, intent, clarify, req, tag, analyzed
      printf "milestones=%d\nms=%s\n", n, current
      if (current != "") {
        printf "open=%s\nblocked=%s\n", open[current] open[0], blocked[current] blocked[0]
        printf "t=%s\n", (current in t) ? t[current] : "-"
      }
    }
  ' "$1"
}

pr_state() {
  command -v gh >/dev/null 2>&1 || { echo unknown; return; }
  local out
  if out=$(gh pr view --json state -q .state 2>&1); then echo "$out"
  else
    case $out in *"no pull requests found"*) echo none ;; *) echo unknown ;; esac
  fi
}

say() { echo "ขั้น: $1"; echo "หลักฐาน: $2"; echo "ต่อไป: $3"; }

after_gate2() {
  case $(pr_state) in
    MERGED) say done "PR merged" "ไม่มี" ;;
    OPEN) say "รอ merge" "PR เปิดอยู่" "รอเจ้าของ: merge" ;;
    none) say pr "$1 และยังไม่มี PR" "/int:pr" ;;
    *) say pr "$1 · ตรวจ PR ไม่ได้" "/int:pr (ดู PR เองก่อน)" ;;
  esac
}

where_plan() {
  local f=$1 status='' size='' intent=0 clarify=0 req=0 tag=0 analyzed=0 milestones=0 ms='' open='' blocked='' t=- k v
  while IFS='=' read -r k v; do
    case $k in
      status) status=$v ;; size) size=$v ;; intent) intent=$v ;; clarify) clarify=$v ;; req) req=$v ;;
      tag) tag=$v ;; analyzed) analyzed=$v ;; milestones) milestones=$v ;; ms) ms=$v ;;
      open) open=$v ;; blocked) blocked=$v ;; t) t=$v ;;
    esac
  done < <(plan_facts "$f")

  echo "plan: ${f#"$root"/} · ขนาด: ${size:-?} · สถานะ: ${status:-?}${ms:+ · milestone: M$ms}"
  [ -n "$status" ] || echo "ผิดปกติ: ไม่มีบรรทัด สถานะ: (ลอง /int:doctor)"
  if [ "$status" = "done" ]; then say done "สถานะ: done" "ไม่มี"
  elif [ "$req" = 0 ] && { [ "$tag" = 1 ] || { [ "$intent" = 1 ] && [ "$clarify" = 0 ]; }; }; then
    say clarify "ยังไม่มี Requirements$([ "$tag" = 1 ] && echo ' และมีป้าย NEEDS CLARIFICATION')" "/int:clarify"
  elif [ "$req" = 0 ] && [ "$clarify" = 1 ]; then say plan "มี Clarify แต่ไม่มี Requirements" "/int:plan"
  elif [ "$status" = draft ] && [ "$analyzed" = 0 ]; then say analyze "draft ไม่มีบรรทัด Analyze: สะอาด" "/int:analyze"
  elif [ "$status" = draft ]; then say "Gate 1" "draft มีบรรทัด Analyze: สะอาด" "รอเจ้าของ: Gate 1"
  elif [ "$status" != approved ]; then say "ไม่รู้" "สถานะ: ${status:-ไม่มี}" "ตรวจบรรทัดหัวของ plan"
  elif [ "$milestones" = 0 ]; then say "ไม่รู้" "approved แต่ไม่มี Milestone" "ตรวจโครง plan ตาม TEMPLATE"
  elif [ -z "$ms" ]; then after_gate2 "G2 ติ๊กครบ"
  elif [ -n "${open// /}" ]; then say build "ค้าง:$open" "/int:build"
  elif [ -n "${blocked// /}" ]; then say "BLOCKED" "ค้างมีแต่ - [!]:$blocked" "รอเจ้าของ: ปลด BLOCKED"
  elif [ "$t" != x ] && [ "$t" != X ]; then
    say "รอเจ้าของตรวจ" "story ครบ แต่ T-M$ms ยังไม่ติ๊กหรือยังไม่มี" "รอเจ้าของ: ตรวจโค้ดแล้วสั่ง test (สั่งแล้ว → /int:build)"
  else say verify "T-M$ms ติ๊กแล้ว G2-M$ms ยังไม่ติ๊ก" "/int:verify แล้วรอ Gate 2 (verify แล้ว: รอเจ้าของ Gate 2, ผ่านแล้ว → /int:pr)"
  fi
}

do_where() {
  local arg=${1:-} f plans='' changed='' n
  if [ -n "$arg" ]; then
    case $arg in /*) f=$arg ;; *) f=$start_dir/$arg ;; esac
    if [ ! -f "$f" ]; then
      local -a hits=()
      for f in "$root"/.claude/plans/*"$arg"*.plan.md; do [ -f "$f" ] && hits+=("$f"); done
      [ ${#hits[@]} -gt 0 ] || refuse "ไม่พบ plan: $arg"
      [ ${#hits[@]} -eq 1 ] || refuse "$arg ตรงหลาย plan เลือกหนึ่ง: ${hits[*]#"$root"/}"
      f=${hits[0]}
    fi
    where_plan "$f"
    return
  fi
  case $branch in
    release/*)
      n=$(git tag --list 'v*' --points-at HEAD | head -n 1)
      case $(pr_state) in
        none) say release "branch $branch ยังไม่มี PR" "/int:release" ;;
        OPEN) say release "PR เปิดอยู่" "รอเจ้าของ: merge" ;;
        MERGED)
          if [ -n "$n$(git tag --list "v${branch#release/}" "${branch#release/}")" ]; then say done "มี tag แล้ว" "ไม่มี"
          else say release "PR merged ยังไม่มี tag" "/int:release"; fi ;;
        *) say release "branch $branch · ตรวจ PR ไม่ได้" "/int:release (ดู PR และ tag เองก่อน)" ;;
      esac
      return ;;
  esac
  if [ "$branch" = "$base" ]; then
    for f in "$root"/.claude/plans/*.plan.md; do
      [ -f "$f" ] && ! plan_facts "$f" | grep -qx 'status=done' && plans="$plans$f
"
    done
    [ -n "$plans" ] || { say intent "อยู่บน $base ไม่มี plan" "/int:intent"; return; }
  else
    [ -n "$base_ref" ] || unusable "ไม่พบ branch $base (ตั้ง git config branch.$branch.base)"
    # plans this branch added or changed, committed or not
    changed=$({
      git log -z --name-only --format= "$base_ref..HEAD" -- .claude/plans
      git status --porcelain -z --no-renames --untracked-files=all -- .claude/plans |
        tr '\0' '\n' | cut -c4-
    } | tr '\0' '\n' | grep . | sort -u)
    plans=$(grep -E '^\.claude/plans/[^/]+\.plan\.md$' <<<"$changed")
  fi

  n=0
  while IFS= read -r f; do
    [ -n "$f" ] && [ -f "$f" ] || continue
    where_plan "$f"
    n=$((n + 1))
  done <<<"$plans"
  [ "$n" -eq 0 ] || return 0

  # no plan on a work branch. Size S only when that is certain: never guess it from a plan we cannot read
  f=$({
    grep -E '\.plan\.md|\.md$' <<<"$changed" | grep -vE '^\.claude/plans/(TEMPLATE\.md|completed/.*-history\.md)$'
    # a gitignored plan cannot be tied to a branch
    git ls-files -z --others --ignored --exclude-standard -- '.claude/plans/*.plan.md' | tr '\0' '\n' |
      while IFS= read -r f; do [ -z "$f" ] || plan_facts "$f" | grep -qx 'status=done' || echo "$f"; done
  } | head -n 3 | tr '\n' ' ')
  if [ -n "$f" ]; then
    say "ไม่รู้" "บอกไม่ได้ว่า branch นี้ใช้ plan ไหน: $f" "ตรวจแล้วเรียก where <path> ห้ามถือว่าเป็นงาน S"
    return
  fi
  if [ -z "$branch" ]; then
    say "ไม่รู้" "detached HEAD" "กลับเข้า branch งาน"
    return
  fi
  # size S, unless a plan was written somewhere else
  f=$(git -c core.quotePath=false diff --name-only "$base_ref...HEAD" | grep -v '^\.claude/plans/' |
    grep -iE '(plan|spec|prd)[^/]*\.md$' | head -n 3 | tr '\n' ' ')
  if [ -n "$f" ]; then
    echo "อาจมี plan นอก .claude/plans/ ($f) INT อ่าน plan จาก .claude/plans/ เท่านั้น ย้ายมาตาม TEMPLATE หรือยืนยันว่าเป็นงาน S"
    return
  fi
  echo "งาน S (ไม่มี plan ของ branch $branch)"
  if [ -z "$(git log --oneline "$base_ref..HEAD")" ]; then say build "ยังไม่มี commit" "/int:build"
  elif ! git log --format=%s "$base_ref..HEAD" | grep -q '^test:'; then
    say "รอเจ้าของตรวจ" "มี commit แต่ไม่มี test:" "รอเจ้าของ: ตรวจโค้ด (สั่ง test แล้ว → /int:build, ตรวจแล้วไม่มี test ให้เขียน → /int:verify)"
  else
    case $(pr_state) in
      MERGED) say done "PR merged" "ไม่มี" ;;
      OPEN) say "รอ merge" "PR เปิดอยู่" "รอเจ้าของ: merge" ;;
      *) say verify "มี commit test:" "/int:verify แล้วรอ Gate 2 → /int:pr" ;;
    esac
  fi
}

# ---------------------------------------------------------------- commands and evidence

# Prints the command of "- <name>: ..." from AGENTS.md text on stdin; "ไม่มี" stays as is.
# Returns 1 when the line is absent, 3 when it cannot be read safely.
agents_cmd() {
  local lines v
  lines=$(awk -v key="- $1:" '
    { sub(/\r$/, "") }
    index($0, key) == 1 { n++; v = substr($0, length(key) + 1); after = NR + 1 }
    NR == after && /^[ \t]*> *override:/ { over = 1 }
    END { if (n) printf "%d %d %s\n", n, over, v }
  ')
  [ -n "$lines" ] || return 1
  case $lines in "1 0 "*) v=${lines#1 0 } ;; *) return 3 ;; esac
  v=$(printf '%s\n' "$v" | awk '{
    sub(/^[ \t]+/, ""); sub(/[ \t]+$/, "")
    # drop the trailing note of the template, "(ต้องผ่านทุกตัว)": only a non-ASCII one is a note
    if (substr($0, length($0)) == ")") {
      depth = 0
      for (i = length($0); i > 0; i--) {
        c = substr($0, i, 1)
        if (c == ")") depth++
        if (c == "(") depth--
        if (depth == 0) break
      }
      if (i > 1 && substr($0, i - 1, 1) ~ /[ \t]/ && substr($0, i) ~ /[^ -~]/) $0 = substr($0, 1, i - 1)
    }
    sub(/[ \t]+$/, "")
    if ($0 ~ /^`[^`]*`$/) $0 = substr($0, 2, length($0) - 2)
    print
  }')
  case $v in
    ไม่มี*) echo "ไม่มี"; return 0 ;;
    '' | *'{{'* | '<'* | *'`'*) return 3 ;;
  esac
  [ -z "$(printf '%s' "$v" | LC_ALL=C tr -d '\11\40-\176')" ] || return 3
  bash -n -c "$v" 2>/dev/null || return 3
  printf '%s\n' "$v"
}

# "bash -e" does not see a failure before ";" in "a && b; c" or "! a; b", nor one in the background.
blind_spot() {
  local s=$1
  case " $s" in *'&&'*';'* | *[' ;({']'! '*';'*) return 0 ;; esac
  s=${s//'&&'/}; s=${s//'>&'/}; s=${s//'<&'/}; s=${s//'&>'/}; s=${s//'|&'/}
  case $s in *'&'*) return 0 ;; esac
  return 1
}

# Tree hash of all code outside .claude/plans/. "work" includes new files not added yet.
code_hash() {
  local tmp index objects rc
  index=$(git rev-parse --git-path index)
  objects=$(cd "$(git rev-parse --git-path objects)" && pwd -P) || return 1
  tmp=$(mktemp -d) && mkdir "$tmp/objects" || return 1
  (
    # new objects go to a throwaway store: untracked files must never enter .git/objects
    export GIT_INDEX_FILE="$tmp/index" GIT_OBJECT_DIRECTORY="$tmp/objects"
    export GIT_ALTERNATE_OBJECT_DIRECTORIES="$objects${GIT_ALTERNATE_OBJECT_DIRECTORIES:+:$GIT_ALTERNATE_OBJECT_DIRECTORIES}"
    if [ "$1" = work ]; then
      # -p keeps the index time, so git still rehashes a file changed in the same instant
      if [ -f "$index" ]; then cp -p "$index" "$tmp/index" || exit 1; fi
      git add -A >/dev/null 2>&1 || exit 1
    else
      git read-tree HEAD || exit 1
    fi
    git rm -r -q -f --cached --ignore-unmatch -- .claude/plans >/dev/null
    git write-tree
  )
  rc=$?
  rm -rf "$tmp"
  return $rc
}

store_dir() {
  local d
  d=$(git rev-parse --git-common-dir) || return 1
  d=$(cd "$d" && pwd -P)/int
  mkdir -p "$d" && find "$d" -type f -mtime +30 -exec rm -f {} + 2>/dev/null
  echo "$d"
}

summary_of() {
  awk '
    { gsub(/\033\[[0-9;]*[A-Za-z]/, ""); gsub(/[\r\t]/, " "); sub(/^ +/, ""); sub(/ +$/, "") }
    $0 != "" { last = $0 }
    /[0-9]/ && /passed|failed|errors|problems/ { hit = $0 }
    END { s = hit != "" ? hit : last; print s == "" ? "ไม่มีข้อความ" : substr(s, 1, 200) }
  ' "$1"
}

do_run() {
  local names name cmd rc main_cmd main_rc sha merged i n=0 failed=0 before after dir record log sum
  [ -f AGENTS.md ] || unusable "ไม่มี AGENTS.md"
  # the exact ref only: no short name, no symref, no replace object may stand in for the merged main
  sha=$(git show-ref --verify --hash "$main_ref" 2>/dev/null) && ! git symbolic-ref -q "$main_ref" >/dev/null ||
    unusable "ไม่พบ $main_ref"
  merged=$(git --no-replace-objects cat-file blob "$sha:AGENTS.md" 2>/dev/null) || unusable "ไม่มี AGENTS.md บน $main_ref"
  if [ "$mode" = full ]; then names="Check Test Build Gate_2"; else names="Check Build"; fi

  local -a cmds=()
  for name in $names; do
    name=${name/_/ }
    cmd=$(agents_cmd "$name" <AGENTS.md); rc=$?
    main_cmd=$(printf '%s\n' "$merged" | agents_cmd "$name"); main_rc=$?
    [ "$name" = "Gate 2" ] && [ $rc -eq 1 ] && [ $main_rc -eq 1 ] && continue
    [ $rc -eq 0 ] || unusable "อ่านบรรทัด - $name: ใน AGENTS.md ไม่ออก"
    [ $main_rc -eq 0 ] && [ "$cmd" = "$main_cmd" ] || unusable "บรรทัด - $name: ต่างจาก AGENTS.md ของ $main_ref"
    blind_spot "$cmd" && unusable "บรรทัด - $name: มี && ตามด้วย ; หรือมี & สคริปต์จับคำสั่งที่ล้มไม่ได้"
    [ "$cmd" = "ไม่มี" ] || cmds+=("$cmd")
  done
  [ ${#cmds[@]} -gt 0 ] || unusable "ไม่มีคำสั่งให้รัน"

  if [ "$mode" = full ]; then
    [ -z "$(git status --porcelain --untracked-files=all -- . ':(exclude).claude/plans')" ] || refuse "มีไฟล์ค้างนอก .claude/plans/ commit ก่อนรัน full"
  fi
  dir=$(store_dir) || unusable "เขียนใน git dir ไม่ได้"
  before=$(code_hash work) || unusable "คิด hash ของโค้ดไม่ได้"
  rm -f "$dir/$before.$mode"
  record=$(mktemp) || unusable "สร้างไฟล์ชั่วคราวไม่ได้"
  echo "commit $(git rev-parse HEAD)" >"$record"

  for i in "${!cmds[@]}"; do
    cmd=${cmds[$i]}
    n=$((n + 1))
    log=$dir/${before:0:12}-$mode-$n.log
    echo "รัน: $cmd"
    bash -e -o pipefail -c "$cmd" >"$log" 2>&1 </dev/null
    rc=$?
    sum=$(summary_of "$log")
    echo "  exit $rc · $sum · log: $log"
    printf '%s\t%s\t%s\n' "$cmd" "$rc" "$sum" >>"$record"
    if [ $rc -ne 0 ]; then
      failed=$((failed + 1))
      tail -n 40 "$log"
    fi
  done

  after=$(code_hash work)
  if [ "$failed" -ne 0 ]; then
    rm -f "$record" "$dir/$before.check" "$dir/$before.full"
    echo "ไม่ผ่าน $failed จาก $n คำสั่ง" >&2
    exit 1
  fi
  if [ "$before" != "$after" ]; then
    rm -f "$record"
    refuse "คำสั่งแก้ไฟล์ระหว่างรัน ตรวจ git status แล้วรันใหม่"
  fi
  mv "$record" "$dir/$before.$mode"
  echo "ผ่าน $n คำสั่ง บันทึกผลแล้ว (HEAD $(git rev-parse --short HEAD))"
}

# ---------------------------------------------------------------- tick and record

do_write() {
  local plan=$1 id=$2 dir head work record='' line commit sha found='' tmp rc
  case $plan in /*) ;; *) plan=$start_dir/$plan ;; esac
  [ -f "$plan" ] && [ ! -L "$plan" ] || refuse "ไม่พบไฟล์ plan: $1"
  plan=$(cd "$(dirname "$plan")" && pwd -P)/$(basename "$plan")
  case $plan in "$root"/.claude/plans/*/*) refuse "เขียนได้เฉพาะ .claude/plans/*.plan.md" ;; "$root"/.claude/plans/*.plan.md) ;; *) refuse "เขียนได้เฉพาะ .claude/plans/*.plan.md" ;; esac

  if [ "$mode" = tick ]; then
    printf '%s' "$id" | grep -qxE '[SC][0-9]+' || refuse "ติ๊กได้เฉพาะ story S<n> หรือ C<n> ($id เป็น Gate หรือรหัสผิด)"
  else
    printf '%s' "$id" | grep -qxE 'G2-M[0-9]+' || refuse "record ใช้กับ G2-M<n> เท่านั้น"
  fi
  plan_facts "$plan" | grep -qx 'status=approved' || refuse "plan ไม่ใช่ สถานะ: approved"

  if [ "$mode" = record ]; then
    local left
    left=$(plan_facts "$plan" | awk -F= -v n="${id#G2-M}" '
      $1 == "ms" { ms = $2 } $1 == "open" || $1 == "blocked" { s = s $2 } $1 == "t" && $2 != "x" && $2 != "X" { s = s " T-M" }
      END { if (ms != n || s ~ /[^ ]/) print "ปัจจุบัน M" ms s }')
    [ -z "$left" ] || refuse "record ได้เฉพาะ milestone ปัจจุบันที่ไม่มี story หรือ T-M ค้าง ($left)"
  else
    [ -n "$base_ref" ] || unusable "ไม่พบ branch $base"
    for sha in $(git log --no-merges --format=%H "$base_ref..HEAD"); do
      git log -1 --format=%s "$sha" | grep -qwF -- "$id" || continue
      if git -c core.quotePath=false diff-tree --no-commit-id --name-only -r "$sha" | grep -qv '^\.claude/plans/'; then found=1; break; fi
    done
    [ -n "$found" ] || refuse "ไม่มี commit โค้ดใน $base_ref..HEAD ที่ subject มี $id"
  fi

  dir=$(store_dir) || unusable "เขียนใน git dir ไม่ได้"
  head=$(code_hash head) && work=$(code_hash work) || unusable "คิด hash ของโค้ดไม่ได้"
  [ "$head" = "$work" ] || refuse "มีโค้ดที่ยังไม่ commit (git status) ผลต้องเป็นของโค้ดที่ commit แล้ว"
  if [ -f "$dir/$head.full" ]; then record=$dir/$head.full
  elif [ "$mode" = tick ] && [ -f "$dir/$head.check" ]; then record=$dir/$head.check
  fi
  [ -n "$record" ] || refuse "ไม่มีผลรันของโค้ดชุดนี้ รัน plan-step.sh $([ "$mode" = tick ] && echo check || echo full) ก่อน"
  awk -F '\t' 'NR > 1 && $2 != 0 { bad = 1 } END { exit bad || NR < 2 }' "$record" || refuse "ผลรันมีคำสั่งที่ไม่ผ่าน"

  line="ผลตรวจ: $(awk -F '\t' 'NR > 1 { printf "%s%s → exit %s, %s", (NR > 2 ? " · " : ""), $1, $2, $3 }' "$record")"
  if [ "$mode" = record ]; then
    commit=$(sed -n '1s/^commit //p' "$record")
    git merge-base --is-ancestor "$commit" HEAD 2>/dev/null || commit=HEAD
    line="$line ($(git rev-parse --short "$commit"))"
  fi

  tmp=$(mktemp) || unusable "สร้างไฟล์ชั่วคราวไม่ได้"
  PS_LINE=$line awk -v id="$id" -v tick="$([ "$mode" = tick ] && echo 1)" '
    function indent(s) { match(s, /^[ \t]*/); return RLENGTH }
    {
      raw[NR] = $0
      s = $0; cr[NR] = sub(/\r$/, "", s); text[NR] = s
      if (s ~ /^[ \t]*(```|~~~)/) { fence = !fence; next }
      if (fence) next
      if (s ~ /^[ \t]*- \[[ xX!]\] \*\*/) {
        rest = substr(s, index(s, "**") + 2)
        if (index(rest, id) == 1 && substr(rest, length(id) + 1, 1) !~ /[0-9A-Za-z_-]/) { at = NR; hits++ }
      }
    }
    END {
      if (hits != 1) exit (hits ? 11 : 10)
      if (tick && text[at] ~ /^[ \t]*- \[!\]/) exit 12
      last = at; old = 0
      for (i = at + 1; i <= NR; i++) {
        if (text[i] !~ /[^ \t]/ || indent(text[i]) <= indent(text[at])) break
        last = i
        if (!old && text[i] ~ /^[ \t]*(- )?ผลตรวจ:/) old = i
      }
      for (i = 1; i <= NR; i++) {
        if (i == at && tick) sub(/- \[ \]/, "- [x]", raw[i])
        if (i == old) {
          prefix = substr(text[i], 1, index(text[i], "ผลตรวจ:") - 1)
          print prefix ENVIRON["PS_LINE"] (cr[i] ? "\r" : "")
        } else print raw[i]
        if (!old && i == last) print substr(text[at], 1, indent(text[at])) "  - " ENVIRON["PS_LINE"] (cr[at] ? "\r" : "")
      }
    }
  ' "$plan" >"$tmp"
  rc=$?
  case $rc in
    0) ;;
    10) rm -f "$tmp"; refuse "ไม่พบ $id ใน plan" ;;
    11) rm -f "$tmp"; refuse "$id ซ้ำใน plan" ;;
    12) rm -f "$tmp"; refuse "$id เป็น - [!] (BLOCKED)" ;;
    *) rm -f "$tmp"; unusable "แก้ plan ไม่ได้" ;;
  esac
  cat "$tmp" >"$plan" && rm -f "$tmp"
  echo "$id: $line"
}

case $mode in
  where) do_where "$@" ;;
  check | full) do_run ;;
  tick | record) do_write "$@" ;;
esac
