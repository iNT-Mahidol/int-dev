#!/usr/bin/env bash
# Self-check for plan-step.sh. Run: bash plugins/int/skills/flow/plan-step.test.sh
# PLAN_STEP=<path> runs the same cases against another copy of the script.
set -uo pipefail

here=$(cd "$(dirname "$0")" && pwd)
script=${PLAN_STEP:-$here/plan-step.sh}
stacks="$here/../../templates/stacks"
agents_tpl="$here/../../templates/base/AGENTS.md"
tmp=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$tmp"' EXIT

export HOME="$tmp/home" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
mkdir -p "$HOME" "$tmp/bin" "$tmp/nogh"

# gh is a stub: GH=MERGED|OPEN|none|fail
cat >"$tmp/bin/gh" <<'EOF'
#!/bin/sh
case ${GH:-none} in
  none) echo 'no pull requests found for branch' >&2; exit 1 ;;
  fail) echo 'HTTP 500' >&2; exit 1 ;;
  *) echo "$GH" ;;
esac
EOF
printf '#!/bin/sh\necho "1 passed"\n' >"$tmp/bin/pnpm"
cp "$tmp/bin/pnpm" "$tmp/bin/composer"
chmod +x "$tmp/bin/"*
for c in bash sh git awk sed grep ls head tail tr cut sort mktemp cp mv rm mkdir find dirname basename cat; do
  ln -s "$(command -v "$c")" "$tmp/nogh/$c"
done
PATH="$tmp/bin:$PATH"

pass=0
fail=0
out=''
rc=0

# ---------------------------------------------------------------- helpers

new_repo() { # name; leaves us inside the repo on main
  R="$tmp/$1"
  git init -q -b main "$R" && cd "$R" || exit 1
  mkdir -p .claude/plans
  printf '%s\n' '## Commands' '- Check: sh check.sh' '- Test: sh test.sh' '- Build: true' '- Gate 2: ไม่มี' >AGENTS.md
  echo 'echo "5 passed"' >check.sh
  echo 'echo "3 passed"' >test.sh
  echo '.env' >.gitignore
  echo 'SECRET=fake123' >.env
  commit init
}
with_origin() { git init -q --bare "$R.git" && git remote add origin "$R.git" && git push -q origin main; }
work() { git checkout -qb "${1:-work}"; }
commit() { git add -A && git commit -qm "$1"; }
set_cmd() { # name command
  awk -v k="- $1:" -v v="$2" 'index($0, k) == 1 { print k " " v; next } { print }' AGENTS.md >AGENTS.new && mv AGENTS.new AGENTS.md
}
mkplan() { # file status lines...
  local f=$1 st=$2
  shift 2
  {
    printf '# p\nสถานะ: %s · ขนาด: M · อนุมัติโดย: PO\n\n## Intent\nx\n\n## Clarify\nไม่มี\n\n' "$st"
    printf '## Requirements\n| R1 | a |\n\n## Milestone M1: a\n'
    printf '%s\n' "$@"
  } >"$f"
}
S1='- [ ] **S1 one** (S) (R1)'
S1x='- [x] **S1 one** (S) (R1)'
T='- [ ] **T-M1** test'
Tx='- [x] **T-M1** test'
G='- [ ] **G2-M1** Gate 2'
Gx='- [x] **G2-M1** Gate 2'
P=.claude/plans/p.plan.md
std_plan() { mkplan "$P" approved "$S1" "$T" "$G"; }

# a work branch with an approved plan; no origin
ready() {
  new_repo "$1"
  work
  std_plan
  commit 'docs(plan): p'
}
code() { echo "$1" >>code.txt; commit "${2:-feat: S1 code}"; }

run() { out=$(bash "$script" "$@" 2>&1); rc=$?; }

ok() { pass=$((pass + 1)); echo "ok   $1"; }
bad() { fail=$((fail + 1)); echo "FAIL $1"; printf '%s\n' "     rc=$rc" "$out" | head -n 12 | sed 's/^/     | /'; }
# expect <name> <rc> [text that must appear] [text that must not appear]
expect() {
  local name=$1 want=$2 has=${3:-} lacks=${4:-}
  if [ "$rc" -eq "$want" ] && { [ -z "$has" ] || grep -qF -- "$has" <<<"$out"; } &&
    { [ -z "$lacks" ] || ! grep -qF -- "$lacks" <<<"$out"; }; then ok "$name"
  else bad "$name"; fi
}
step() { run where "${@:3}"; expect "$1" 0 "ขั้น: $2"; } # name step [plan]
ticked() { grep -q '^- \[x\] \*\*S1 ' "$P"; }
assert() { # name command...
  local name=$1
  shift
  if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi
}
refute() {
  local name=$1
  shift
  if "$@" >/dev/null 2>&1; then bad "$name"; else ok "$name"; fi
}

# ---------------------------------------------------------------- (ก) where

new_repo a-main
step "where: main without plan" intent
new_repo a-release
work release/1.2.0
GH=none step "where: release without PR" release
GH=OPEN step "where: release PR open" release
GH=MERGED step "where: release merged, no tag" release
git tag v1.2.0
GH=MERGED step "where: release merged and tagged" done

new_repo a-outside
work
mkdir docs && echo x >docs/plan.md && commit 'docs: plan'
run where
expect "where: plan outside .claude/plans warns" 0 "อาจมี plan นอก" "ต่อไป:"

new_repo a-size-s
work
step "where: size S, no commit" build
code a 'feat: a'
step "where: size S, code without test:" "รอเจ้าของตรวจ"
code b 'test: b'
step "where: size S, test: commit" verify
GH=OPEN step "where: size S, PR open" "รอ merge"
GH=MERGED step "where: size S, PR merged" done

new_repo a-plans
work
printf '# p\nสถานะ: draft · ขนาด: M\n\n## Intent\nx\n' >"$P"
step "where: intent only" clarify
printf '\n## Clarify\nไม่มี\n' >>"$P"
step "where: clarify without requirements" plan
printf '\n## Requirements\n| R1 | a |\n' >>"$P"
step "where: draft" analyze
echo 'Analyze: สะอาด' >>"$P"
step "where: draft analyzed" "Gate 1"
mkplan "$P" bogus "$S1" "$T" "$G"
step "where: unknown status" "ไม่รู้"
printf '# p\nสถานะ: approved\n\n## Requirements\nx\n' >"$P"
step "where: approved without milestone" "ไม่รู้"
mkplan "$P" approved "$S1" "$T" "$G"
step "where: open story" build
mkplan "$P" approved '- [!] **S1 one** (S) (R1)' "$T" "$G"
step "where: only blocked stories" BLOCKED
mkplan "$P" approved "$S1x" "$T" "$G"
step "where: T-M unticked" "รอเจ้าของตรวจ"
mkplan "$P" approved "$S1x" "$G"
step "where: T-M missing" "รอเจ้าของตรวจ"
mkplan "$P" approved "$S1x" "$Tx" "$G"
step "where: ready to verify" verify
mkplan "$P" approved "$S1x" "$Tx" "$Gx"
GH=none step "where: G2 ticked, no PR" pr
GH=OPEN step "where: G2 ticked, PR open" "รอ merge"
GH=MERGED step "where: PR merged" done
GH=fail run where
expect "where: gh fails" 0 "ตรวจ PR ไม่ได้"
PATH="$tmp/nogh" run where
expect "where: no gh" 0 "ตรวจ PR ไม่ได้"
mkplan "$P" 'done' "$S1x" "$Tx" "$Gx"
step "where: status done" done
mkplan .claude/plans/q.plan.md approved "$S1" "$T" "$G"
run where
expect "where: every plan of the branch (1)" 0 "q.plan.md"
expect "where: every plan of the branch (2)" 0 "p.plan.md"

# ---------------------------------------------------------------- (ข) tick

ready b
echo a >code.txt
run check
expect "check passes before commit" 0 "ผ่าน 2 คำสั่ง"
commit 'feat: S1 code'
run tick "$P" S1
expect "tick after check and commit" 0 "ผลตรวจ: sh check.sh → exit 0, 5 passed"
assert "story is ticked" ticked

# ---------------------------------------------------------------- (ค) refusals

ready c-norecord
code a
run tick "$P" S1
expect "tick without a run" 1 "ไม่มีผลรัน"

ready c-s10
code a 'feat: S10 code'
run check
run tick "$P" S1
expect "tick S1 with only an S10 commit" 1 "ไม่มี commit โค้ด"

ready c-planonly
echo x >>"$P"
commit 'docs(plan): S1'
run check
run tick "$P" S1
expect "tick with only a plan commit" 1 "ไม่มี commit โค้ด"

ready c-checkfail
echo 'echo "1 failed"; exit 1' >check.sh
commit 'feat: S1 broken'
run check
expect "failing check exits 1" 1 "ไม่ผ่าน"
run tick "$P" S1
expect "tick after failing check" 1 "ไม่มีผลรัน"

ready c-changed
code a
run check
code b
run tick "$P" S1
expect "tick after code changed" 1 "ไม่มีผลรัน"

ready c-forgot
code a
echo new >new.txt
run check
run tick "$P" S1
expect "tick with an untracked file" 1 "ยังไม่ commit"

ready c-writes
set_cmd Check 'echo y >>generated.txt'
commit 'chore: cmd'
git branch -qf main HEAD
code a
run check
expect "command that writes files" 1 "แก้ไฟล์ระหว่างรัน"

ready c-state
code a
run check
mkplan "$P" approved '- [!] **S1 one** (S) (R1)' "$T" "$G"
run tick "$P" S1
expect "tick a blocked story" 1 "BLOCKED"
mkplan "$P" draft "$S1" "$T" "$G"
run tick "$P" S1
expect "tick on a draft plan" 1 "approved"
std_plan
run tick "$P" T-M1
expect "tick T-M1" 1 "ติ๊กได้เฉพาะ story"
run tick "$P" G2-M1
expect "tick G2-M1" 1 "ติ๊กได้เฉพาะ story"

# ---------------------------------------------------------------- (ง) record

ready d
mkplan "$P" approved "$S1x" "$Tx" "$G"
code a
run check
run record "$P" G2-M1
expect "record after check only" 1 "ไม่มีผลรัน"
run full
expect "full passes" 0 "ผ่าน 3 คำสั่ง"
run record "$P" G2-M1
expect "record after full" 0 "sh test.sh → exit 0, 3 passed"
assert "record writes the commit" grep -q "($(git rev-parse --short HEAD))" "$P"
assert "record never ticks the gate" grep -qxF -- "$G" "$P"
echo dirty >dirty.txt
run full
expect "full with uncommitted files" 1 "มีไฟล์ค้าง"

# ---------------------------------------------------------------- (จ) AGENTS.md templates

for sj in "$stacks"/*/stack.json; do
  stack=$(basename "$(dirname "$sj")")
  new_repo "e-$stack"
  CHECK=$(sed -n 's/.*"check": "\([^"]*\)".*/\1/p' "$sj")
  TEST=$(sed -n 's/.*"test": "\([^"]*\)".*/\1/p' "$sj")
  BUILD=$(sed -n 's/.*"build": "\([^"]*\)".*/\1/p' "$sj")
  sed -e "s/{{CHECK_CMD}}/$CHECK/" -e "s/{{TEST_CMD}}/$TEST/" -e "s/{{BUILD_CMD}}/$BUILD/" \
    -e 's/{{GATE2_CMD}}/ไม่มี/' "$agents_tpl" >AGENTS.md
  commit agents
  run full
  expect "AGENTS.md template runs: $stack" 0 "ผ่าน 3 คำสั่ง"
done
new_repo e-nocheck
sed -i '/^- Check:/d' AGENTS.md
commit agents
run check
expect "AGENTS.md without a Check line" 3

# ---------------------------------------------------------------- (ฉ) commands differ from main

ready f
set_cmd Check 'echo changed'
commit 'feat: S1 cmd'
run check
expect "command differs from main" 3 "ต่างจาก" "รัน:"

# ---------------------------------------------------------------- 1. only the merged main may define commands

evil() { set_cmd Check 'cat .env'; commit 'feat: S1 evil'; }

new_repo p1-selfbase; with_origin; work; evil
git config branch.work.base work
run check
expect "1: base set to the work branch" 3 "" "fake123"

new_repo p1-stacked; with_origin; work feature1; evil; git push -q origin feature1; work work
git config branch.work.base feature1
run check
expect "1: stacked branch as base" 3 "" "fake123"

new_repo p1-shadow; with_origin; work; evil
git branch origin/main HEAD
run check
expect "1: local branch named origin/main" 3 "" "fake123"

new_repo p1-fakeref; with_origin; work; evil
git update-ref -d refs/remotes/origin/main
git branch refs/remotes/origin/main HEAD
run check
expect "1: local branch named refs/remotes/origin/main" 3 "" "fake123"

new_repo p1-localmain; with_origin; evil; work
run check
expect "1: local main ahead of origin/main" 3 "" "fake123"

new_repo p1-noref; with_origin; work
git update-ref -d refs/remotes/origin/main
run check
expect "1: origin without origin/main" 3 "" "รัน:"

new_repo p1-symref; with_origin; work; evil
git symbolic-ref refs/remotes/origin/main refs/heads/work
run check
expect "1: origin/main turned into a symref" 3 "" "fake123"

new_repo p1-replace; with_origin; work
old=$(git rev-parse origin/main:AGENTS.md)
evil
git replace "$old" "$(git rev-parse HEAD:AGENTS.md)"
run check
expect "1: git replace of the main AGENTS.md" 3 "" "fake123"

new_repo p1-noorigin; work; evil
git config branch.work.base work
run check
expect "1: no origin, base set to the work branch" 3 "" "fake123"

new_repo p1-nomain; git branch -qm trunk; work
run check
expect "1: no origin and no main" 3 "" "รัน:"

new_repo p1-good; with_origin; work; code a
git config branch.work.base work
run check
expect "1: same commands as origin/main still run with a custom base" 0 "ผ่าน 2 คำสั่ง"
new_repo p1-good-local; work; code a
run check
expect "1: same commands as local main run without origin" 0 "ผ่าน 2 คำสั่ง"

# ---------------------------------------------------------------- 2. a failure inside the line counts

# the owner merged this Check line
merged_check() { # repo command
  new_repo "$1"
  set_cmd Check "$2"
  commit 'chore: cmd'
  work
  std_plan
  commit 'docs(plan): p'
  code a
}
i=0
for cmd in 'echo "3 problems"; false; true' 'false | cat' 'false && true; true' 'true && false; echo done'; do
  i=$((i + 1))
  merged_check "p2-$i" "$cmd"
  run check
  assert "2: not a pass: $cmd" test "$rc" -ne 0
  run tick "$P" S1
  refute "2: cannot tick after: $cmd" ticked
done
merged_check p2-not '! grep -q FIXME code.txt; echo "1 passed"'
echo FIXME >>code.txt
commit 'feat: S1 fixme'
run check
assert "2: a failed ! before ; is not a pass" test "$rc" -ne 0
run tick "$P" S1
refute "2: cannot tick after a failed !" ticked
merged_check p2-bg 'false & true'
run check
assert "2: a background command is not a pass" test "$rc" -ne 0
i=0
for cmd in 'true && echo ok' 'echo ok 2>&1 | cat' 'false || true' 'true; true'; do
  i=$((i + 1))
  merged_check "p2-good-$i" "$cmd"
  run check
  expect "2: still passes: $cmd" 0 "ผ่าน 2 คำสั่ง"
done

# ---------------------------------------------------------------- 3. an unclear plan is never size S

draft_repo() {
  new_repo "$1"
  work
  mkplan "$P" draft "$S1" "$T" "$G"
  commit 'docs(plan): p'
}
draft_repo p3-rename
git mv "$P" .claude/plans/renamed.plan.md
run where
expect "3: renamed plan, not committed" 0 "ขั้น: analyze" "งาน S"
new_repo p3-space
work
mkplan '.claude/plans/my plan.plan.md' draft "$S1" "$T" "$G"
run where
expect "3: new plan with a space in its name" 0 "ขั้น: analyze" "งาน S"
commit 'docs(plan): space'
run where
expect "3: committed plan with a space in its name" 0 "ขั้น: analyze" "งาน S"
draft_repo p3-delete
git rm -q "$P"
run where
expect "3: deleted plan" 0 "ขั้น: ไม่รู้" "/int:build"
draft_repo p3-nonplan
git mv "$P" .claude/plans/p.md
run where
expect "3: plan renamed away from .plan.md" 0 "ขั้น: ไม่รู้" "/int:build"
new_repo p3-ignored
echo '.claude/' >>.gitignore
commit ignore
work
mkdir -p .claude/plans
mkplan "$P" draft "$S1" "$T" "$G"
run where
expect "3: gitignored plan is unclear, not size S" 0 "ขั้น: ไม่รู้" "/int:build"
expect "3: gitignored plan is named" 0 "p.plan.md"
mkplan "$P" approved "$S1x" "$Tx" "$Gx"
run where
expect "3: old gitignored plan is not this branch's PR" 0 "ขั้น: ไม่รู้" "/int:pr"
mkplan "$P" 'done' "$S1x" "$Tx" "$Gx"
run where
expect "3: finished gitignored plan leaves size S" 0 "งาน S"
new_repo p3-junk
work
code a 'feat: a'
touch .claude/plans/.DS_Store
mkdir .claude/plans/completed
echo x >.claude/plans/completed/old-history.md
run where
expect "3: junk and history files leave size S" 0 "งาน S"
new_repo p3-detached
git checkout -q --detach
run where
expect "3: detached HEAD" 0 "ขั้น: ไม่รู้" "/int:build"
new_repo p3-template
work
echo '# template' >.claude/plans/TEMPLATE.md
commit 'chore: template'
run where
expect "3: TEMPLATE.md alone is still size S" 0 "งาน S"

# ---------------------------------------------------------------- 4. open work comes before G2

new_repo p4
work
mkplan "$P" approved "$S1" "$T" "$Gx"
step "4: open story under a ticked G2" build
mkplan "$P" approved "$S1x" "$Tx" "$Gx" '' '## Converge 1 (M1)' '- [ ] **C1 more** (R1)'
step "4: open C<n> under a ticked G2" build
mkplan "$P" approved "$S1x" "$Tx" "$Gx" '' '## Converge 1' '- [ ] **C1 more** (R1)'
step "4: open C<n> under no milestone" build
mkplan "$P" approved '- [!] **S1 one** (S) (R1)' "$Tx" "$Gx"
step "4: blocked story under a ticked G2" BLOCKED
mkplan "$P" approved "$S1x" "$T" "$Gx"
step "4: open T-M under a ticked G2" "รอเจ้าของตรวจ"
mkplan "$P" approved "$S1x" "$Gx"
step "4: old plan with ticked G2 and no T-M" pr

# ---------------------------------------------------------------- 5. status comes from the header

ready p5
printf '# p\nสถานะ: draft · ขนาด: M\n\n## Requirements\nx\n\n## Milestone M1: a\n%s\n%s\n%s\n\nตัวอย่างบรรทัดหัว:\nสถานะ: approved · ขนาด: M\n' "$S1" "$T" "$G" >"$P"
code a
run check
run tick "$P" S1
expect "5: draft header with an approved example line" 1 "approved"
refute "5: story stays open" ticked

# ---------------------------------------------------------------- 6. an ambiguous slug is refused

new_repo p6
mkplan .claude/plans/2026-12-01-x-old.plan.md done "$S1x" "$Tx" "$Gx"
mkplan .claude/plans/2026-12-02-x.plan.md draft "$S1" "$T" "$G"
run where x
expect "6: slug matching two plans lists both" 1 "2026-12-02-x.plan.md"
expect "6: slug matching two plans lists both (old)" 1 "2026-12-01-x-old.plan.md"
run where 12-02
expect "6: slug matching one plan" 0 "2026-12-02-x.plan.md"

# ---------------------------------------------------------------- 7. no file content enters .git/objects

ready p7
code a
echo "TOKEN=fake-$RANDOM-$$" >.env.staging
blob=$(git hash-object .env.staging)
run check
expect "7: check still passes with an untracked file" 0
refute "7: untracked file is not stored in .git/objects" git cat-file -e "$blob"
run tick "$P" S1
expect "7: untracked file still blocks tick" 1 "ยังไม่ commit"
refute "7: nor after tick" git cat-file -e "$blob"

# ---------------------------------------------------------------- 8. record needs a finished milestone

pending() { # repo lines...
  local name=$1
  shift
  ready "$name"
  mkplan "$P" approved "$@"
  code a
  run full
  run record "$P" G2-M1
}
pending p8-story "$S1" "$Tx" "$G"
expect "8: record with an open story" 1 "ค้าง"
pending p8-blocked '- [!] **S1 one** (S) (R1)' "$Tx" "$G"
expect "8: record with a blocked story" 1 "ค้าง"
pending p8-t "$S1x" "$T" "$G"
expect "8: record with an unticked T-M" 1 "ค้าง"
pending p8-not "$S1x" "$G"
expect "8: record with no T-M" 1 "ค้าง"
pending p8-conv "$S1x" "$Tx" "$G" '' '## Converge 1 (M1)' '- [ ] **C1 more** (R1)'
expect "8: record with an open C<n>" 1 "ค้าง"

ready p8-order
mkplan "$P" approved "$S1" "$T" "$G" '' '## Milestone M2: b' '- [x] **S2 two** (R1)' '- [x] **T-M2** test' '- [ ] **G2-M2** Gate 2'
code a
run full
run record "$P" G2-M2
expect "8: record for a later milestone while M1 is open" 1 "ค้าง"

echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
