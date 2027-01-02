#!/usr/bin/env bash
# Self-check for plan-check.sh. Run: bash plugins/int/skills/analyze/plan-check.test.sh
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
script="$here/plan-check.sh"
tpl="$here/../../templates/base/.claude/plans/TEMPLATE.md"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

pass=0
fail=0
ok() { pass=$((pass + 1)); echo "ok   $1"; }
bad() { fail=$((fail + 1)); echo "FAIL $1"; }

mkdir -p "$tmp/.claude/plans" "$tmp/.claude/prds"

cat > "$tmp/.claude/prds/ok.prd.md" <<'EOF'
# PRD ok
อธิบายรูปแบบ [NEEDS CLARIFICATION: …] และ [NEEDS CLARIFICATION: ...] และ [NEEDS CLARIFICATION: <คำถาม>]
EOF

cat > "$tmp/.claude/prds/bad.prd.md" <<'EOF'
# PRD bad
ยังค้าง [NEEDS CLARIFICATION: ใครอนุมัติ]
EOF

write_valid_m() {
  cat > "$1" <<'EOF'
# Valid M plan
สถานะ: draft · ขนาด: M · อนุมัติโดย: (รอ) · ผู้ขอยืนยัน: PO · Task: Item 1

## Intent
ดู `.claude/prds/ok.prd.md` อธิบาย `[NEEDS CLARIFICATION: …]`, `[NEEDS CLARIFICATION: <คำถาม>]` และบรรทัด ``<!--`` ในข้อความ

## Clarify
ไม่มี

## Constitution check
ตรวจแล้ว: กฎทุกหัวข้อและข้อก่อนออกแบบ 3 ข้อ ไม่ขัดนอกจากในตาราง

| กฎ (`int.md`) | ผล |
| --- | --- |
| ข้อ 1 | ✅ ครบ |
| ข้อ 2 | ❌ ยกเว้นชั่วคราว |

| ก่อนออกแบบ | ผล |
| --- | --- |
| ไม่เพิ่ม layer | ❌ แยกชัด |
| integration ก่อน | ✅ |

### Complexity Tracking
| ข้อที่ไม่ผ่าน | เหตุผล | ทางที่ง่ายกว่าและเหตุที่ไม่เลือก |
| --- | --- | --- |
| layer | แยกชัด | ไม่แยกแล้วผูกกัน |

## ผลกระทบต่อ data model
ไม่มี

## ระดับข้อมูล
ไม่มี

## Requirements
| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | a.md | foo |
| R2 | b.md | bar |

## Milestone M1: main
- [ ] **S1 story one** (S) (R1) ทดสอบแยก: `echo ok` Done: ผ่าน
- [ ] **S2 story two** (S) (R2) ทดสอบแยก: `echo ok2` Done: ผ่าน
- [ ] **T-M1** เจ้าของตรวจแล้ว เขียน test
- [ ] **G2-M1** Gate 2

## Risks
- ไม่มี

## ตัดสินใจเอง (technical, decided)
- ไม่มี

## Gate 1 questions
ไม่มี

### คำตอบ Gate 1
(รอ PO)
EOF
}

write_valid_l() {
  cat > "$1" <<'EOF'
# Valid L plan
สถานะ: draft · ขนาด: L · อนุมัติโดย: (รอ) · ผู้ขอยืนยัน: PO · Task: Item 2

## Intent
งานขนาด L หลาย milestone

## Clarify
ไม่มี

## Constitution check
ตรวจแล้ว: กฎทุกหัวข้อและข้อก่อนออกแบบ 3 ข้อ ไม่ขัดนอกจากในตาราง

| กฎ (`int.md`) | ผล |
| --- | --- |
| ข้อ 1 | ✅ ครบ |

### Complexity Tracking
ไม่มี

## ผลกระทบต่อ data model
ไม่มี

## ระดับข้อมูล
ไม่มี

## Requirements
| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | a.md | foo |
| R2 | b.md | bar |

## Milestone M1: first
จบแล้วลองได้: เจ้าของลองเปิดหน้าจอได้
- [ ] **S1 one** (S) (R1) ทดสอบแยก: `echo 1` Done: ok
- [ ] **T-M1** เจ้าของตรวจแล้ว เขียน test
- [ ] **G2-M1** Gate 2

## Milestone M2: second
จบแล้วลองได้: ไม่มี (เป็นสคริปต์หลังบ้าน)
- [ ] **S2 two** (S) (R2) ทดสอบแยก: `echo 2` Done: ok
- [ ] **T-M2** เจ้าของตรวจแล้ว เขียน test
- [ ] **G2-M2** Gate 2

## Risks
ไม่มี

## ตัดสินใจเอง (technical, decided)
ไม่มี

## Gate 1 questions
ไม่มี

### คำตอบ Gate 1
(รอ PO)
EOF
}

last_out=""
last_rc=0
run_check() {
  local f=$1
  local awk_bin=${2:-awk}
  set +e
  last_out=$(AWK="$awk_bin" bash "$script" "$f" 2>&1)
  last_rc=$?
  set -e
}

expect_ok() {
  local name=$1 f=$2 want_summary=${3:-}
  run_check "$f"
  if [ "$last_rc" -ne 0 ]; then
    bad "$name (expected rc=0 got $last_rc: $last_out)"
  elif [ -n "$want_summary" ] && ! printf '%s\n' "$last_out" | grep -qxF "$want_summary"; then
    bad "$name (missing '$want_summary' in: $last_out)"
  else
    ok "$name"
  fi
}

expect_fail() {
  local name=$1 f=$2 needle=$3
  run_check "$f"
  if [ "$last_rc" -ne 1 ]; then
    bad "$name (expected rc=1 got $last_rc: $last_out)"
  elif ! printf '%s\n' "$last_out" | grep -qF "FAIL " || ! printf '%s\n' "$last_out" | grep -qF -- "$needle"; then
    bad "$name (expected FAIL containing '$needle', got: $last_out)"
  else
    ok "$name"
  fi
}

# --- 1. Valid plans
valid_m="$tmp/.claude/plans/valid-m.plan.md"
write_valid_m "$valid_m"
expect_ok "valid M plan exits 0 (fail=0 warn=0)" "$valid_m" "SUMMARY fail=0 warn=0"

valid_l="$tmp/.claude/plans/valid-l.plan.md"
write_valid_l "$valid_l"
expect_ok "valid L multi-milestone plan exits 0 (fail=0 warn=0)" "$valid_l" "SUMMARY fail=0 warn=0"

# --- 2. TEMPLATE.md heading alignment (both directions)
minimal="$tmp/.claude/plans/minimal-template.plan.md"
{
  echo "# Minimal"
  echo "สถานะ: draft · ขนาด: M · อนุมัติโดย: (รอ)"
  awk '
    /^## Milestone M1/ {
      print "## Milestone M1: x"
      print "- [ ] **S1 x** (S) (R1) ทดสอบแยก: ok Done: ok"
      print "- [ ] **T-M1** t"
      print "- [ ] **G2-M1** g"
      next
    }
    /^## Requirements$/ {
      print
      print "| # | ที่ | เปลี่ยน |"
      print "| --- | --- | --- |"
      print "| R1 | a | b |"
      next
    }
    /^## Constitution check$/ { print; print "ตรวจแล้ว: กฎทุกหัวข้อ ไม่ขัด"; next }
    /^## / || /^### / { print; print "ไม่มี" }
  ' "$tpl"
} > "$minimal"
expect_ok "headings from TEMPLATE.md alone satisfy plan-check" "$minimal" "SUMMARY fail=0 warn=0"

while IFS= read -r heading; do
  case "$heading" in
    "## Milestone M1"*) continue ;;
  esac
  f="$tmp/.claude/plans/missing-heading.plan.md"
  grep -vxF "$heading" "$valid_m" > "$f"
  expect_fail "missing heading '$heading' fails" "$f" "$heading"
done < <(grep -E '^## |^### ' "$tpl")

f="$tmp/.claude/plans/no-ms.plan.md"
sed '/^## Milestone M1:/d' "$valid_m" > "$f"
expect_fail "missing Milestone M<n> fails" "$f" "Milestone M<n>"

# --- 3. Individual failures from table "แบ่งงานสคริปต์กับ agent"
f="$tmp/.claude/plans/no-status.plan.md"
sed 's/^สถานะ:/\*\*Status\*\*:/' "$valid_m" > "$f"
expect_fail "missing สถานะ: header fails" "$f" "สถานะ:"

f="$tmp/.claude/plans/size-s.plan.md"
sed 's/ขนาด: M/ขนาด: S/' "$valid_m" > "$f"
expect_fail "ขนาด: S fails" "$f" "ขนาด: M หรือ L"

f="$tmp/.claude/plans/uncovered-r2.plan.md"
sed '/\*\*S2 story two\*\*/d' "$valid_m" > "$f"
expect_fail "R2 without story fails" "$f" "R2"

f="$tmp/.claude/plans/story-no-r.plan.md"
sed 's/(S) (R2)/(S)/' "$valid_m" > "$f"
expect_fail "story without R# fails" "$f" "ไม่ได้ระบุ R#"

f="$tmp/.claude/plans/story-bad-r.plan.md"
sed 's/(R2)/(R99)/' "$valid_m" > "$f"
expect_fail "story referencing unknown R99 fails" "$f" "R99"

f="$tmp/.claude/plans/dup-r.plan.md"
awk '{print} /^\| R1 \|/{print "| R1 | a.md | dup |"}' "$valid_m" > "$f"
expect_fail "duplicate R1 fails" "$f" "R1"

f="$tmp/.claude/plans/dup-s.plan.md"
awk '{print} /\*\*S1 story one\*\*/{print "- [ ] **S1 dup** (S) (R2) ทดสอบแยก: ok Done: ok"}' "$valid_m" > "$f"
expect_fail "duplicate S1 fails" "$f" "S1"

f="$tmp/.claude/plans/no-test-label.plan.md"
sed 's/ ทดสอบแยก: `echo ok2`//' "$valid_m" > "$f"
expect_fail "story missing ทดสอบแยก: fails" "$f" "ไม่มี ทดสอบแยก:"

f="$tmp/.claude/plans/empty-test-label.plan.md"
sed 's/ทดสอบแยก: `echo ok2`/ทดสอบแยก:/' "$valid_m" > "$f"
expect_fail "story with empty ทดสอบแยก: fails" "$f" "ไม่มีข้อความตามหลัง"

f="$tmp/.claude/plans/nc-plan.plan.md"
awk '{print} /^## Intent$/{print "[NEEDS CLARIFICATION: เลือกฐานข้อมูลไหน]"}' "$valid_m" > "$f"
expect_fail "NEEDS CLARIFICATION in plan fails" "$f" "NEEDS CLARIFICATION"

f="$tmp/.claude/plans/nc-prd.plan.md"
sed 's/ok\.prd\.md/bad.prd.md/' "$valid_m" > "$f"
expect_fail "NEEDS CLARIFICATION in linked PRD fails" "$f" "bad.prd.md"

f="$tmp/.claude/plans/cross-no-reason.plan.md"
sed 's/❌ ยกเว้นชั่วคราว/❌/' "$valid_m" > "$f"
expect_fail "Constitution check ❌ without reason fails" "$f" "ไม่มีข้อความเหตุผล"

f="$tmp/.claude/plans/ct-short.plan.md"
awk '/^\| layer \|/{next} {print}' "$valid_m" > "$f"
expect_fail "ก่อนออกแบบ ❌ exceeding Complexity Tracking rows fails" "$f" "Complexity Tracking"

f="$tmp/.claude/plans/no-tm1.plan.md"
sed '/\*\*T-M1\*\*/d' "$valid_m" > "$f"
expect_fail "missing T-M1 fails" "$f" "T-M1"

f="$tmp/.claude/plans/no-g2m1.plan.md"
sed '/\*\*G2-M1\*\*/d' "$valid_m" > "$f"
expect_fail "missing G2-M1 fails" "$f" "G2-M1"

f="$tmp/.claude/plans/swapped-tm1-g2m1.plan.md"
awk '/\*\*T-M1\*\*/{t=$0; next} /\*\*G2-M1\*\*/{print; print t; next} {print}' "$valid_m" > "$f"
expect_fail "T-M1 after G2-M1 fails" "$f" "ก่อน G2-M1"

f="$tmp/.claude/plans/l-no-try.plan.md"
sed '/^จบแล้วลองได้: เจ้าของ/d' "$valid_l" > "$f"
expect_fail "L multi-milestone missing จบแล้วลองได้: fails" "$f" "จบแล้วลองได้:"

f="$tmp/.claude/plans/l-try-none.plan.md"
sed 's/^จบแล้วลองได้: เจ้าของลองเปิดหน้าจอได้/จบแล้วลองได้: ไม่มี/' "$valid_l" > "$f"
expect_fail "L multi-milestone จบแล้วลองได้: ไม่มี without reason fails" "$f" "เหตุผลในวงเล็บ"

f="$tmp/.claude/plans/l-try-empty-parens.plan.md"
sed 's/^จบแล้วลองได้: เจ้าของลองเปิดหน้าจอได้/จบแล้วลองได้: ไม่มี ()/' "$valid_l" > "$f"
expect_fail "L multi-milestone จบแล้วลองได้: ไม่มี () fails" "$f" "เหตุผลในวงเล็บ"

f="$tmp/.claude/plans/template-comment.plan.md"
awk '{print} /^## Intent$/{print "<!-- คำอธิบายที่ลืมลบ -->"}' "$valid_m" > "$f"
expect_fail "leftover <!-- comment line fails" "$f" "<!--"

f="$tmp/.claude/plans/story-l-warn.plan.md"
sed 's/\*\*S1 story one\*\* (S)/\*\*S1 story one\*\* (L)/' "$valid_m" > "$f"
run_check "$f"
if [ "$last_rc" -eq 0 ] && printf '%s\n' "$last_out" | grep -qF "WARN " && printf '%s\n' "$last_out" | grep -qF "SUMMARY fail=0 warn=1"; then
  ok "story size (L) emits WARN and exits 0"
else
  bad "story size (L) emits WARN and exits 0 (rc=$last_rc out=$last_out)"
fi

# --- 4. Unreadable file / invalid CLI args -> exit 2
run_check "$tmp/.claude/plans/does-not-exist.plan.md"
if [ "$last_rc" -eq 2 ]; then ok "unreadable file exits 2"; else bad "unreadable file exits 2 (got $last_rc)"; fi

set +e
bash "$script" >/dev/null 2>&1
rc_noarg=$?
set -e
if [ "$rc_noarg" -eq 2 ]; then ok "missing argument exits 2"; else bad "missing argument exits 2 (got $rc_noarg)"; fi

# --- 5. History stories and C<n> under ## Converge
hist="$tmp/.claude/plans/history-converge.plan.md"
write_valid_m "$hist"
awk '
  /\*\*S1 story one\*\*/ { print "- [x] **S1 story one** → history"; next }
  /\*\*S2 story two\*\*/ { next }
  { print }
  END {
    print ""
    print "## Converge 1 (M1)"
    print "- [x] **C1 old** → history"
    print "- [ ] **C2 fill R2** (R2) ทดสอบแยก: `echo c2` Done: ok"
  }
' "$hist" > "$hist.tmp" && mv "$hist.tmp" "$hist"
run_check "$hist"
if [ "$last_rc" -eq 0 ] \
  && printf '%s\n' "$last_out" | grep -qF "WARN " \
  && printf '%s\n' "$last_out" | grep -qF "Requirement R1" \
  && ! printf '%s\n' "$last_out" | grep -qF "Requirement R2" \
  && printf '%s\n' "$last_out" | grep -qxF "SUMMARY fail=0 warn=1"; then
  ok "history + C<n> produces no false FAIL and warns only for R1"
else
  bad "history + C<n> (rc=$last_rc out=$last_out)"
fi

hist_bad="$tmp/.claude/plans/converge-bad.plan.md"
cp "$hist" "$hist_bad"
printf '%s\n' "- [ ] **C3 bad** (R88)" >> "$hist_bad"
run_check "$hist_bad"
if [ "$last_rc" -eq 1 ] \
  && printf '%s\n' "$last_out" | grep -qF "R88" \
  && printf '%s\n' "$last_out" | grep -qF "ไม่มี ทดสอบแยก:"; then
  ok "active C3 with unknown R88 and missing ทดสอบแยก: fails"
else
  bad "active C3 bad (rc=$last_rc out=$last_out)"
fi

# --- 6. Regression tests for the 2 bugs fixed during S1
reg_ms="$tmp/.claude/plans/reg-ms-num.plan.md"
sed -e 's/Milestone M2:/Milestone M10:/' -e 's/T-M2/T-M10/' -e 's/G2-M2/G2-M10/' "$valid_l" > "$reg_ms"
expect_ok "regression bug 1: M1 and M10 parse cleanly" "$reg_ms" "SUMMARY fail=0 warn=0"

reg_ms_miss="$tmp/.claude/plans/reg-ms-miss.plan.md"
sed '/\*\*T-M2\*\*/d' "$valid_l" > "$reg_ms_miss"
run_check "$reg_ms_miss"
if [ "$last_rc" -eq 1 ] && printf '%s\n' "$last_out" | grep -qF "T-M2" && ! printf '%s\n' "$last_out" | grep -qF "T-MM2"; then
  ok "regression bug 1: missing T-M2 reports T-M2 not T-MM2"
else
  bad "regression bug 1 missing T-M2 (rc=$last_rc out=$last_out)"
fi

reg_cc_ok="$tmp/.claude/plans/reg-cc-ok.plan.md"
sed 's/| ข้อ 1 | ✅ ครบ |/| Constitution check | ✅ ข้อ ❌ มีแถวใน Complexity Tracking |/' "$valid_m" > "$reg_cc_ok"
expect_ok "regression bug 2: ✅ prose mentioning ❌ passes" "$reg_cc_ok" "SUMMARY fail=0 warn=0"

reg_cc_bad="$tmp/.claude/plans/reg-cc-bad.plan.md"
sed 's/| ข้อ 1 | ✅ ครบ |/| กฎ | ✅ \/ ❌ <เหตุผล> |/' "$valid_m" > "$reg_cc_bad"
expect_fail "regression bug 2: untouched ✅ / ❌ row fails" "$reg_cc_bad" "ยังไม่ได้เลือก ✅ หรือ ❌"

# --- 8. Nit 1-4 edge cases
# Nit 1: ก่อนออกแบบ table after intervening prose or directly adjacent to first table
nit1a="$tmp/.claude/plans/nit1a-prose.plan.md"
awk '/^\| ก่อนออกแบบ \|/{print "หมายเหตุระหว่างตาราง"} /^\| layer \|/{next} {print}' "$valid_m" \
  | awk 'NF==0 && prev=="| ข้อ 2 | ❌ ยกเว้นชั่วคราว |"{prev=$0; next} {prev=$0; print}' > "$nit1a"
expect_fail "nit 1a: ก่อนออกแบบ after intervening text still counts ❌" "$nit1a" "Complexity Tracking"

nit1b="$tmp/.claude/plans/nit1b-adjacent.plan.md"
awk '/^\| layer \|/{next} NF==0 && prev=="| ข้อ 2 | ❌ ยกเว้นชั่วคราว |"{prev=$0; next} {prev=$0; print}' "$valid_m" > "$nit1b"
expect_fail "nit 1b: ก่อนออกแบบ adjacent to first table still counts ❌" "$nit1b" "Complexity Tracking"

nit1c="$tmp/.claude/plans/nit1c-rule-name.plan.md"
sed 's/| ข้อ 2 | ❌ ยกเว้นชั่วคราว |/| กฎก่อนออกแบบ | ❌ ยกเว้นชั่วคราว |/' "$valid_m" > "$nit1c"
expect_ok "nit 1c: rule row mentioning ก่อนออกแบบ in first table not miscounted" "$nit1c" "SUMMARY fail=0 warn=0"

# Nit 2: nested parentheses in R# groups
nit2a="$tmp/.claude/plans/nit2a-nested-ok.plan.md"
awk '/\*\*S2 story two\*\*/{next} {sub(/\(S\) \(R1\)/, "(S) (R1 (บางส่วน), R2)"); print}' "$valid_m" > "$nit2a"
expect_ok "nit 2a: nested parens (R1 (บางส่วน), R2) covers R1 and R2" "$nit2a" "SUMMARY fail=0 warn=0"

nit2b="$tmp/.claude/plans/nit2b-nested-bad.plan.md"
sed 's/(S) (R1)/(S) (R1 (x), R99)/' "$valid_m" > "$nit2b"
expect_fail "nit 2b: nested parens (R1 (x), R99) catches unknown R99" "$nit2b" "R99"

# Nit 3: bold **ทดสอบแยก:** with no text after it
nit3a="$tmp/.claude/plans/nit3a-bold-empty.plan.md"
sed 's/ทดสอบแยก: `echo ok2` Done: ผ่าน/**ทดสอบแยก:** Done: ผ่าน/' "$valid_m" > "$nit3a"
expect_fail "nit 3a: bold **ทดสอบแยก:** followed by Done: fails" "$nit3a" "ไม่มีข้อความตามหลัง"

nit3b="$tmp/.claude/plans/nit3b-bold-eol.plan.md"
sed 's/ทดสอบแยก: `echo ok2` Done: ผ่าน/**ทดสอบแยก:**/' "$valid_m" > "$nit3b"
expect_fail "nit 3b: bold **ทดสอบแยก:** at end of line fails" "$nit3b" "ไม่มีข้อความตามหลัง"

nit3c="$tmp/.claude/plans/nit3c-bold-with-text.plan.md"
sed 's/ทดสอบแยก: `echo ok2` Done: ผ่าน/**ทดสอบแยก:** `echo ok2` Done: ผ่าน/' "$valid_m" > "$nit3c"
expect_ok "nit 3c: bold **ทดสอบแยก:** with text passes" "$nit3c" "SUMMARY fail=0 warn=0"

# Nit 4: prose PRD path outside ## Intent ignored, real link in ## Intent still checked
nit4a="$tmp/.claude/plans/nit4a-prose-prd.plan.md"
awk '{print} /^## Risks$/{print "- ตัวอย่าง `.claude/prds/sample.prd.md` ในความเสี่ยง"}' "$valid_m" > "$nit4a"
expect_ok "nit 4a: example PRD path in Risks does not fail" "$nit4a" "SUMMARY fail=0 warn=0"

nit4b="$tmp/.claude/plans/nit4b-intent-missing-prd.plan.md"
sed 's/ok\.prd\.md/missing.prd.md/' "$valid_m" > "$nit4b"
expect_fail "nit 4b: missing PRD link in ## Intent still fails" "$nit4b" "missing.prd.md"

# --- 7. Constitution check: the ตรวจแล้ว: line and the ไม่เกี่ยว: list
drop_sections() { # file heading... : remove each heading and its body
  local f=$1 h
  shift
  for h in "$@"; do
    awk -v h="$h" '$0 == h { skip = 1; next } /^##/ { skip = 0 } !skip' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  done
}
not_related() { # file names: put them after ไม่เกี่ยว: on the ตรวจแล้ว: line
  sed "s/^ตรวจแล้ว:.*/& · ไม่เกี่ยว: $2/" "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}
optional=('### Complexity Tracking' '## ผลกระทบต่อ data model' '## ระดับข้อมูล' '## Risks' '## ตัดสินใจเอง (technical, decided)')

f="$tmp/.claude/plans/r2-short.plan.md"
sed 's/❌ แยกชัด/✅/' "$valid_m" > "$f"
drop_sections "$f" "${optional[@]}"
not_related "$f" "Complexity Tracking, ผลกระทบต่อ data model, ระดับข้อมูล, Risks, ตัดสินใจเอง"
expect_ok "R2: every optional heading dropped and listed" "$f" "SUMMARY fail=0 warn=0"

f="$tmp/.claude/plans/r2-unlisted.plan.md"
cp "$valid_m" "$f"
drop_sections "$f" '## Risks'
expect_fail "R2: dropped heading that is not listed fails" "$f" "ขาดหัวข้อ ## Risks"

f="$tmp/.claude/plans/r2-unknown.plan.md"
cp "$valid_m" "$f"
not_related "$f" "Requirements"
expect_fail "R2: ไม่เกี่ยว: naming a required heading fails" "$f" "ข้ามไม่ได้: Requirements"

f="$tmp/.claude/plans/r2-conflict.plan.md"
sed 's/^## Risks$/## Risks\n- อาจพัง/' "$valid_m" > "$f"
not_related "$f" "Risks"
expect_fail "R2: listed heading that has content fails" "$f" "ขัดกันเอง หัวข้อ Risks"

f="$tmp/.claude/plans/r2-data.plan.md"
sed 's/^## ผลกระทบต่อ data model$/&\nเพิ่มคอลัมน์ users.note/' "$valid_m" > "$f"
drop_sections "$f" '## ระดับข้อมูล'
not_related "$f" "ระดับข้อมูล"
run_check "$f"
if [ "$last_rc" -eq 0 ] && printf '%s\n' "$last_out" | grep -qF "WARN " && printf '%s\n' "$last_out" | grep -qxF "SUMMARY fail=0 warn=1"; then
  ok "R2: data model has content but ระดับข้อมูล is listed warns"
else
  bad "R2: ระดับข้อมูล warn (rc=$last_rc out=$last_out)"
fi

f="$tmp/.claude/plans/r2-forgot.plan.md"
sed '/^ตรวจแล้ว:/d' "$valid_m" > "$f"
expect_fail "R2: no ตรวจแล้ว: line and fewer than 3 ก่อนออกแบบ rows fails" "$f" "ลืมตรวจ"

f="$tmp/.claude/plans/r2-old.plan.md"
sed -e '/^ตรวจแล้ว:/d' -e 's/^| integration ก่อน | ✅ |$/&\n| เจ้าของตรวจก่อน test | ✅ |/' "$valid_m" > "$f"
expect_ok "R2: old plan with all 3 ก่อนออกแบบ rows still passes" "$f" "SUMMARY fail=0 warn=0"

# --- 9. Identical output and exit code across mawk and gawk
if command -v mawk >/dev/null 2>&1 && command -v gawk >/dev/null 2>&1; then
  multi_bad="$tmp/.claude/plans/multi-bad.plan.md"
  sed -e 's/ขนาด: M/ขนาด: S/' -e 's/(R2)/(R99)/' -e 's/❌ ยกเว้นชั่วคราว/❌/' "$valid_m" > "$multi_bad"
  nit_parity="$tmp/.claude/plans/nit-parity.plan.md"
  awk '
    /\*\*S2 story two\*\*/ { print "- [ ] **S2 story two** (S) (R2) **ทดสอบแยก:** Done: ผ่าน"; next }
    { sub(/\(S\) \(R1\)/, "(S) (R1 (บางส่วน), R99)") }
    /^\| layer \|/ { next }
    NF==0 && prev=="| ข้อ 2 | ❌ ยกเว้นชั่วคราว |" { prev=$0; next }
    { prev=$0; print }
    /^## Risks$/ { print "- ตัวอย่าง `.claude/prds/sample.prd.md`" }
  ' "$valid_m" > "$nit_parity"
  for label_path in "valid-m:$valid_m" "valid-l:$valid_l" "multi-bad:$multi_bad" "history:$hist" "nit1a:$nit1a" "nit2a:$nit2a" "nit-parity:$nit_parity" "r2-unknown:$tmp/.claude/plans/r2-unknown.plan.md" "r2-data:$tmp/.claude/plans/r2-data.plan.md"; do
    lbl=${label_path%%:*}
    p=${label_path#*:}
    run_check "$p" mawk; out_m=$last_out; rc_m=$last_rc
    run_check "$p" gawk; out_g=$last_out; rc_g=$last_rc
    if [ "$rc_m" -eq "$rc_g" ] && [ "$out_m" = "$out_g" ]; then
      ok "mawk equals gawk ($lbl)"
    else
      bad "mawk differs from gawk ($lbl: rc $rc_m vs $rc_g)"
      diff -u <(printf '%s\n' "$out_m") <(printf '%s\n' "$out_g") || true
    fi
  done
else
  bad "mawk and gawk must both be installed for parity check"
fi

echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
