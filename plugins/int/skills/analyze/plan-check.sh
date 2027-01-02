#!/usr/bin/env bash
# Read-only format checker for /int:analyze plan files (and linked PRDs).
# Checks structure, IDs, links, tags, Constitution check (the ตรวจแล้ว: line, its ไม่เกี่ยว: list and rows), milestone markers, and leftover template comments.
# Usage: bash plan-check.sh <plan-file>
# Exit codes: 0 = no FAIL (WARN allowed), 1 = at least one FAIL, 2 = bad arguments, unreadable file, or missing awk.
set -u

AWK=${AWK:-awk}
if [ "$#" -ne 1 ]; then
  echo "ERROR usage: plan-check.sh <plan-file>" >&2
  exit 2
fi
PLAN=$1
if ! command -v "$AWK" >/dev/null 2>&1; then
  echo "ERROR awk not found: $AWK" >&2
  exit 2
fi
if [ ! -f "$PLAN" ] || [ ! -r "$PLAN" ]; then
  echo "ERROR cannot read file: $PLAN" >&2
  exit 2
fi

fail_count=0
warn_count=0

run_plan_awk() {
  "$AWK" -v FILE="$PLAN" '
    function trim(s) {
      sub(/^[ \t]+/, "", s)
      sub(/[ \t]+$/, "", s)
      return s
    }
    function is_fence(s,    t) {
      t = s
      sub(/^[ \t]+/, "", t)
      return (index(t, "```") == 1 || index(t, "~~~") == 1)
    }
    function fail(ln, msg) {
      fail_c++
      printf "FAIL %s:%d %s\n", FILE, ln, msg
    }
    function warn(ln, msg) {
      warn_c++
      printf "WARN %s:%d %s\n", FILE, ln, msg
    }
    function is_sep_row(line,    cols, nc, k, cell, any_nonempty) {
      nc = split(line, cols, "|")
      any_nonempty = 0
      for (k = 2; k < nc; k++) {
        cell = trim(cols[k])
        if (cell == "") continue
        any_nonempty = 1
        if (cell !~ /^:?[-]+:?$/) return 0
      }
      return any_nonempty
    }
    function check_nc_tags(s, ln,    pos, after, endp, inner) {
      while ((pos = index(s, "[NEEDS CLARIFICATION")) > 0) {
        after = substr(s, pos + 20)
        if (index(after, ":") == 1) after = substr(after, 2)
        endp = index(after, "]")
        if (endp == 0) {
          fail(ln, "มีป้าย NEEDS CLARIFICATION ค้าง")
          return
        }
        inner = trim(substr(after, 1, endp - 1))
        if (inner != "…" && inner != "..." && inner != "<คำถาม>") {
          fail(ln, "มีป้าย NEEDS CLARIFICATION ค้าง")
        }
        s = substr(after, endp + 1)
      }
    }
    function extract_r_refs(meta, ln, sid,    s, grp_start, grp, found, rest, depth, scan, grp_len, p_open, p_close, mlen, prev_ch, next_ch, tok, dash_p, lo, hi, rnum, rstr, k) {
      found = 0
      s = meta
      while ((grp_start = index(s, "(")) > 0) {
        rest = substr(s, grp_start + 1)
        depth = 1
        scan = rest
        grp_len = 0
        while (depth > 0) {
          p_open = index(scan, "(")
          p_close = index(scan, ")")
          if (p_close == 0) break
          if (p_open > 0 && p_open < p_close) {
            depth++
            grp_len += p_open
            scan = substr(scan, p_open + 1)
          } else {
            depth--
            grp_len += p_close
            scan = substr(scan, p_close + 1)
          }
        }
        if (depth != 0) break
        grp = substr(rest, 1, grp_len - 1)
        s = scan
        gsub(/–/, "-", grp)
        while (match(grp, /R[0-9]+(-R?[0-9]+)?/)) {
          mlen = RLENGTH
          prev_ch = (RSTART > 1) ? substr(grp, RSTART - 1, 1) : ""
          next_ch = (RSTART + mlen <= length(grp)) ? substr(grp, RSTART + mlen, 1) : ""
          tok = substr(grp, RSTART, mlen)
          grp = substr(grp, RSTART + mlen)
          if (prev_ch ~ /[A-Za-z0-9_]/ || next_ch ~ /[A-Za-z0-9_]/) continue
          dash_p = index(tok, "-")
          if (dash_p > 0) {
            lo = substr(tok, 2, dash_p - 2) + 0
            hi = substr(tok, dash_p + 1)
            sub(/^R/, "", hi)
            hi = hi + 0
            if (hi >= lo && (hi - lo) <= 100) {
              for (k = lo; k <= hi; k++) {
                rstr = "R" k
                ref_count++
                ref_line[ref_count] = ln
                ref_sid[ref_count] = sid
                ref_rid[ref_count] = rstr
                found = 1
              }
            }
          } else {
            rnum = substr(tok, 2) + 0
            rstr = "R" rnum
            ref_count++
            ref_line[ref_count] = ln
            ref_sid[ref_count] = sid
            ref_rid[ref_count] = rstr
            found = 1
          }
        }
      }
      return found
    }

    BEGIN {
      # headings a plan may drop when their name is listed after "ไม่เกี่ยว:"
      skip_h["Complexity Tracking"] = "### Complexity Tracking"
      skip_h["ผลกระทบต่อ data model"] = "## ผลกระทบต่อ data model"
      skip_h["ระดับข้อมูล"] = "## ระดับข้อมูล"
      skip_h["Risks"] = "## Risks"
      skip_h["ตัดสินใจเอง"] = "## ตัดสินใจเอง (technical, decided)"

      req_h_n = 11
      req_h[1] = "## Intent"
      req_h[2] = "## Clarify"
      req_h[3] = "## Constitution check"
      req_h[4] = "### Complexity Tracking"
      req_h[5] = "## ผลกระทบต่อ data model"
      req_h[6] = "## ระดับข้อมูล"
      req_h[7] = "## Requirements"
      req_h[8] = "## Risks"
      req_h[9] = "## ตัดสินใจเอง (technical, decided)"
      req_h[10] = "## Gate 1 questions"
      req_h[11] = "### คำตอบ Gate 1"

      in_fence = 0
      cur_skip = ""
      in_skip_table = 0
      checked_line = 0
      na_line = 0
      predesign_rows = 0
      sec = ""
      in_story_sec = 0
      in_cc_table = 0
      in_predesign = 0
      in_ct_table = 0
      predesign_fail = 0
      predesign_fail_line = 1
      ct_rows = 0
      status_line = 0
      plan_size = ""
      req_sec_line = 0
      req_count = 0
      has_history_story = 0
      ms_count = 0
      cur_ms_idx = 0
      ref_count = 0
      fail_c = 0
      warn_c = 0
    }

    {
      line = $0
      sub(/\r$/, "", line)

      if (is_fence(line)) {
        in_fence = !in_fence
        if (cur_skip != "") body[cur_skip] = 1
        next
      }
      if (in_fence) next

      # Leftover template HTML comment lines (not inline code/prose references)
      if (line ~ /^[ \t]*<!--/) {
        fail(NR, "มีบรรทัด <!-- ของ template ค้างอยู่")
      }

      # Check [NEEDS CLARIFICATION...] tags in plan
      check_nc_tags(line, NR)

      # Header status line (first line starting with สถานะ:)
      if (status_line == 0 && index(line, "สถานะ:") == 1) {
        status_line = NR
        sz_pos = index(line, "ขนาด:")
        if (sz_pos > 0) {
          sz_val = substr(line, sz_pos)
          sub(/^ขนาด:/, "", sz_val)
          dot_pos = index(sz_val, "·")
          if (dot_pos > 0) sz_val = substr(sz_val, 1, dot_pos - 1)
          sz_val = trim(sz_val)
          plan_size = sz_val
        }
        if (plan_size != "M" && plan_size != "L") {
          fail(NR, "บรรทัด สถานะ: ต้องระบุ ขนาด: M หรือ L")
        }
      }

      # Headings tracking (strip trailing spaces)
      h = line
      sub(/[ \t]+$/, "", h)

      if (h ~ /^## / || h ~ /^### /) {
        for (i = 1; i <= req_h_n; i++) {
          if (h == req_h[i]) seen_h[i] = NR
        }
        # a "### " subheading stays inside its "## " section; Complexity Tracking ends at any heading
        if (h ~ /^## / || cur_skip == "Complexity Tracking") cur_skip = ""
        else if (cur_skip != "") body[cur_skip] = 1
        for (name in skip_h) if (h == skip_h[name]) cur_skip = name
        in_skip_table = 0
      } else if (cur_skip != "") {
        # content = anything but blank, "ไม่มี", a table header or a separator row
        t = trim(line)
        if (substr(t, 1, 1) == "|") {
          if (in_skip_table && !is_sep_row(line)) body[cur_skip] = 1
          in_skip_table = 1
        } else {
          in_skip_table = 0
          if (t != "" && t != "ไม่มี") body[cur_skip] = 1
        }
      }

      if (h ~ /^## /) {
        in_cc_table = 0
        in_predesign = 0
        in_ct_table = 0
        cur_ms_idx = 0
        in_story_sec = 0

        if (h == "## Requirements") {
          sec = "req"
          req_sec_line = NR
        } else if (h == "## Constitution check") {
          sec = "cc"
        } else if (h ~ /^## Milestone M[0-9]+([: \t]|$)/) {
          sec = "ms"
          in_story_sec = 1
          match(h, /^## Milestone M[0-9]+/)
          ms_num = substr(h, 15, RLENGTH - 14)
          ms_count++
          cur_ms_idx = ms_count
          ms_nums[ms_count] = ms_num
          ms_lines[ms_count] = NR
          ms_t_line[ms_count] = 0
          ms_g2_line[ms_count] = 0
          ms_try_line[ms_count] = 0
          ms_try_val[ms_count] = ""
        } else if (h ~ /^## Converge([ \t]|$)/) {
          sec = "converge"
          in_story_sec = 1
        } else {
          sec = "other"
        }
        next
      }

      if (h ~ /^### /) {
        in_cc_table = 0
        in_predesign = 0
        in_ct_table = 0
        if (h == "### Complexity Tracking") {
          sec = "ct"
        } else if (sec == "cc" || sec == "ct") {
          sec = "other"
        }
        next
      }

      # Inside ## Requirements: collect R# rows
      if (sec == "req" && line ~ /^[ \t]*\|/) {
        if (!is_sep_row(line)) {
          nc = split(line, cols, "|")
          rid = trim(cols[2])
          if (rid ~ /^R[0-9]+$/) {
            if (rid in req_line) {
              fail(NR, "รหัส Requirement ซ้ำ: " rid)
            } else {
              req_line[rid] = NR
              req_count++
              req_list[req_count] = rid
              req_covered[rid] = 0
            }
          }
        }
      }

      # Inside ## Constitution check: the ตรวจแล้ว: line, ❌ reasons, and ก่อนออกแบบ rows
      if (sec == "cc") {
        if (index(line, "ตรวจแล้ว:") == 1) {
          checked_line = NR
          na_pos = index(line, "· ไม่เกี่ยว:")
          if (na_pos > 0) {
            na_line = NR
            na_text = substr(line, na_pos + length("· ไม่เกี่ยว:"))
            na_n = split(na_text, na_parts, ",")
            for (k = 1; k <= na_n; k++) {
              name = trim(na_parts[k])
              if (name != "") na[name] = 1
            }
          }
        }
        if (line ~ /^[ \t]*\|/) {
          if (is_sep_row(line)) next
          nc = split(line, cols, "|")
          c1 = trim(cols[2])
          c2 = (nc >= 3) ? trim(cols[3]) : ""
          if (!in_cc_table) {
            in_cc_table = 1
            in_predesign = (index(c1, "ก่อนออกแบบ") > 0) ? 1 : 0
            next
          }
          if (index(c1, "ก่อนออกแบบ") > 0 && index(c2, "✅") == 0 && index(c2, "❌") == 0) {
            in_predesign = 1
            next
          }
          if (in_predesign && (index(c2, "✅") > 0 || index(c2, "❌") > 0)) predesign_rows++
          if (c2 ~ /^(\*\*)?✅[ \t]*\/[ \t]*❌/) {
            fail(NR, "ยังไม่ได้เลือก ✅ หรือ ❌ ใน Constitution check")
          } else {
            res = c2
            sub(/^\*\*/, "", res)
            sub(/^\*/, "", res)
            res = trim(res)
            if (index(res, "❌") == 1) {
              reason = res
              sub(/^❌/, "", reason)
              sub(/^\*\*/, "", reason)
              sub(/^\*/, "", reason)
              reason = trim(reason)
              extra = (nc >= 4) ? trim(cols[4]) : ""
              if (reason == "" && extra == "") {
                fail(NR, "บรรทัด ❌ ใน Constitution check ไม่มีข้อความเหตุผล")
              }
              if (in_predesign) {
                predesign_fail++
                predesign_fail_line = NR
              }
            }
          }
        } else {
          in_cc_table = 0
          in_predesign = 0
        }
      }

      # Inside ### Complexity Tracking: count non-empty data rows
      if (sec == "ct") {
        if (line ~ /^[ \t]*\|/) {
          if (is_sep_row(line)) next
          nc = split(line, cols, "|")
          if (!in_ct_table) {
            in_ct_table = 1
            next
          }
          has_text = 0
          for (k = 2; k < nc; k++) {
            if (trim(cols[k]) != "") {
              has_text = 1
              break
            }
          }
          if (has_text) ct_rows++
        } else if (trim(line) == "") {
          in_ct_table = 0
        }
      }

      # Inside ## Milestone M<n>: record จบแล้วลองได้:, T-M<n>, G2-M<n>
      if (cur_ms_idx > 0) {
        tline = trim(line)
        if (index(tline, "- ") == 1) {
          tl_no_dash = trim(substr(tline, 3))
        } else {
          tl_no_dash = tline
        }
        if (index(tl_no_dash, "**จบแล้วลองได้:**") == 1 || index(tl_no_dash, "จบแล้วลองได้:") == 1) {
          tv = tl_no_dash
          sub(/^\*\*จบแล้วลองได้:\*\*/, "", tv)
          sub(/^จบแล้วลองได้:/, "", tv)
          ms_try_line[cur_ms_idx] = NR
          ms_try_val[cur_ms_idx] = trim(tv)
        }
        if (line ~ /^[ \t]*- \[[ xX!]\] \*\*T-M[0-9]+([ \t:*]|$)/) {
          tmp = line
          sub(/^[ \t]*- \[[ xX!]\] \*\*T-M/, "", tmp)
          match(tmp, /^[0-9]+/)
          if (substr(tmp, RSTART, RLENGTH) == ms_nums[cur_ms_idx]) {
            ms_t_line[cur_ms_idx] = NR
          }
        }
        if (line ~ /^[ \t]*- \[[ xX!]\] \*\*G2-M[0-9]+([ \t:*]|$)/) {
          tmp = line
          sub(/^[ \t]*- \[[ xX!]\] \*\*G2-M/, "", tmp)
          match(tmp, /^[0-9]+/)
          if (substr(tmp, RSTART, RLENGTH) == ms_nums[cur_ms_idx]) {
            ms_g2_line[cur_ms_idx] = NR
          }
        }
      }

      # Inside ## Milestone M<n> or ## Converge: validate story lines (S<n>, C<n>)
      if (in_story_sec && line ~ /^[ \t]*- \[[ xX!]\] \*\*[SC][0-9]+([ \t:*]|$)/) {
        after_open = line
        sub(/^[ \t]*- \[[ xX!]\] \*\*/, "", after_open)
        match(after_open, /^[SC][0-9]+/)
        sid = substr(after_open, RSTART, RLENGTH)
        if (sid in story_seen) {
          fail(NR, "รหัส story ซ้ำ: " sid)
        } else {
          story_seen[sid] = NR
        }

        if (index(line, "→ history") > 0 || index(line, "-> history") > 0) {
          has_history_story = 1
          next
        }

        close_pos = index(after_open, "**")
        rest = (close_pos > 0) ? substr(after_open, close_pos + 2) : ""
        tpos = index(rest, "ทดสอบแยก:")
        meta = (tpos > 0) ? substr(rest, 1, tpos - 1) : rest

        if (meta ~ /\(L\)/) {
          warn(NR, "story " sid " มีขนาด L ควรหั่นเป็น story ย่อย")
        }

        if (!extract_r_refs(meta, NR, sid)) {
          fail(NR, "story " sid " ไม่ได้ระบุ R#")
        }

        if (tpos == 0) {
          fail(NR, "story " sid " ไม่มี ทดสอบแยก:")
        } else {
          ttext = substr(rest, tpos)
          sub(/^ทดสอบแยก:/, "", ttext)
          sub(/^\*\*?/, "", ttext)
          done_p = index(ttext, "Done:")
          if (done_p > 0) {
            ttext = substr(ttext, 1, done_p - 1)
            sub(/\*\*?[ \t]*$/, "", ttext)
          }
          if (trim(ttext) == "") {
            fail(NR, "story " sid " มี ทดสอบแยก: แต่ไม่มีข้อความตามหลัง")
          }
        }
      }
    }

    END {
      if (status_line == 0) {
        fail(1, "ไม่มีบรรทัดหัวที่ขึ้นต้น สถานะ:")
      }
      for (i = 1; i <= req_h_n; i++) {
        if (!(i in seen_h)) {
          listed = 0
          for (name in na) if ((name in skip_h) && skip_h[name] == req_h[i]) listed = 1
          if (!listed) fail(1, "ขาดหัวข้อ " req_h[i])
        }
      }
      for (name in na) {
        if (!(name in skip_h)) {
          fail(na_line, "ไม่เกี่ยว: มีชื่อที่ข้ามไม่ได้: " name)
        } else if (name in body) {
          fail(na_line, "ไม่เกี่ยว: ขัดกันเอง หัวข้อ " name " มีเนื้อหา")
        }
      }
      if (("ระดับข้อมูล" in na) && ("ผลกระทบต่อ data model" in body)) {
        warn(na_line, "ผลกระทบต่อ data model มีเนื้อหา แต่ ระดับข้อมูล อยู่ใน ไม่เกี่ยว: ให้ยืนยันว่าไม่มีคอลัมน์ใหม่หรือที่เปลี่ยนความหมาย")
      }
      if (checked_line == 0 && predesign_rows < 3) {
        fail(1, "ลืมตรวจ: Constitution check ไม่มีบรรทัด ตรวจแล้ว:")
      }
      if (ms_count == 0) {
        fail(1, "ขาดหัวข้อ ## Milestone M<n>")
      }
      if (req_sec_line > 0 && req_count == 0) {
        fail(req_sec_line, "ตาราง Requirements ไม่มีรหัส R#")
      }

      # Check story -> R# references
      for (i = 1; i <= ref_count; i++) {
        r = ref_rid[i]
        if (!(r in req_line)) {
          fail(ref_line[i], "story " ref_sid[i] " อ้าง " r " ที่ไม่มีในตาราง Requirements")
        } else {
          req_covered[r] = 1
        }
      }

      # Check every R# has a story
      for (i = 1; i <= req_count; i++) {
        rid = req_list[i]
        if (!req_covered[rid]) {
          if (has_history_story) {
            warn(req_line[rid], "Requirement " rid " ไม่พบ story (มี story ที่ย้ายไป history)")
          } else {
            fail(req_line[rid], "Requirement " rid " ไม่มี story รองรับ")
          }
        }
      }

      # Check ก่อนออกแบบ ❌ count <= Complexity Tracking rows
      if (predesign_fail > ct_rows) {
        fail(predesign_fail_line, "ตาราง ก่อนออกแบบ มี ❌ " predesign_fail " ข้อ แต่ Complexity Tracking มี " ct_rows " แถว")
      }

      # Check milestone T-M<n>, G2-M<n>, and L multi-milestone จบแล้วลองได้:
      for (i = 1; i <= ms_count; i++) {
        mn = ms_nums[i]
        ml = ms_lines[i]
        tl = ms_t_line[i]
        gl = ms_g2_line[i]
        if (tl == 0) fail(ml, "Milestone M" mn " ไม่มีบรรทัด T-M" mn)
        if (gl == 0) fail(ml, "Milestone M" mn " ไม่มีบรรทัด G2-M" mn)
        if (tl > 0 && gl > 0 && tl > gl) fail(tl, "Milestone M" mn " ต้องมี T-M" mn " ก่อน G2-M" mn)

        if (plan_size == "L" && ms_count > 1) {
          if (ms_try_line[i] == 0) {
            fail(ml, "งาน L หลาย milestone: Milestone M" mn " ไม่มีบรรทัด จบแล้วลองได้:")
          } else {
            tv = ms_try_val[i]
            if (tv == "") {
              fail(ms_try_line[i], "Milestone M" mn " บรรทัด จบแล้วลองได้: ไม่มีข้อความ")
            } else if (index(tv, "ไม่มี") == 1) {
              trest = tv
              sub(/^ไม่มี/, "", trest)
              trest = trim(trest)
              p_open = index(trest, "(")
              p_close = index(trest, ")")
              if (p_open != 1 || p_close == 0) {
                fail(ms_try_line[i], "Milestone M" mn " จบแล้วลองได้: ไม่มี ต้องมีเหตุผลในวงเล็บ")
              } else {
                inner = trim(substr(trest, 2, p_close - 2))
                if (inner == "") {
                  fail(ms_try_line[i], "Milestone M" mn " จบแล้วลองได้: ไม่มี ต้องมีเหตุผลในวงเล็บ")
                }
              }
            }
          }
        }
      }

      printf "COUNTS %d %d\n", fail_c, warn_c
    }
  ' "$PLAN"
}

check_prd_file() {
  local prd_path=$1
  "$AWK" -v FILE="$prd_path" '
    function trim(s) {
      sub(/^[ \t]+/, "", s)
      sub(/[ \t]+$/, "", s)
      return s
    }
    function is_fence(s,    t) {
      t = s
      sub(/^[ \t]+/, "", t)
      return (index(t, "```") == 1 || index(t, "~~~") == 1)
    }
    BEGIN { in_fence = 0; fail_c = 0 }
    {
      line = $0
      sub(/\r$/, "", line)
      if (is_fence(line)) { in_fence = !in_fence; next }
      if (in_fence) next
      s = line
      while ((pos = index(s, "[NEEDS CLARIFICATION")) > 0) {
        after = substr(s, pos + 20)
        if (index(after, ":") == 1) after = substr(after, 2)
        endp = index(after, "]")
        if (endp == 0) {
          fail_c++
          printf "FAIL %s:%d มีป้าย NEEDS CLARIFICATION ค้าง\n", FILE, NR
          break
        }
        inner = trim(substr(after, 1, endp - 1))
        if (inner != "…" && inner != "..." && inner != "<คำถาม>") {
          fail_c++
          printf "FAIL %s:%d มีป้าย NEEDS CLARIFICATION ค้าง\n", FILE, NR
        }
        s = substr(after, endp + 1)
      }
    }
    END { printf "COUNTS %d 0\n", fail_c }
  ' "$prd_path"
}

extract_prd_links() {
  "$AWK" '
    function is_fence(s,    t) {
      t = s
      sub(/^[ \t]+/, "", t)
      return (index(t, "```") == 1 || index(t, "~~~") == 1)
    }
    BEGIN { in_fence = 0; in_intent = 0 }
    {
      line = $0
      sub(/\r$/, "", line)
      if (is_fence(line)) { in_fence = !in_fence; next }
      if (in_fence) next
      h = line
      sub(/[ \t]+$/, "", h)
      if (h ~ /^## /) {
        in_intent = (h == "## Intent") ? 1 : 0
        next
      }
      if (!in_intent) next
      s = line
      while (match(s, /(\.claude\/prds\/|\.\.\/prds\/)[A-Za-z0-9._-]+\.prd\.md/)) {
        ref = substr(s, RSTART, RLENGTH)
        s = substr(s, RSTART + RLENGTH)
        if (!(ref in seen)) {
          seen[ref] = 1
          printf "%d\t%s\n", NR, ref
        }
      }
    }
  ' "$PLAN"
}

plan_dir=$(cd "$(dirname "$PLAN")" && pwd)

while IFS= read -r out_line; do
  case "$out_line" in
    COUNTS\ *)
      read -r _ fc wc <<< "$out_line"
      fail_count=$((fail_count + fc))
      warn_count=$((warn_count + wc))
      ;;
    *)
      printf '%s\n' "$out_line"
      ;;
  esac
done < <(run_plan_awk)

while IFS=$'\t' read -r ref_ln prd_ref; do
  [ -n "${prd_ref:-}" ] || continue
  resolved=""
  case "$prd_ref" in
    .claude/prds/*)
      if [ "$(basename "$plan_dir")" = "plans" ] && [ "$(basename "$(dirname "$plan_dir")")" = ".claude" ]; then
        cand="$(dirname "$(dirname "$plan_dir")")/$prd_ref"
        [ -f "$cand" ] && resolved="$cand"
      fi
      if [ -z "$resolved" ] && [ -f "$prd_ref" ]; then
        resolved="$prd_ref"
      fi
      if [ -z "$resolved" ] && [ -f "$plan_dir/$prd_ref" ]; then
        resolved="$plan_dir/$prd_ref"
      fi
      ;;
    ../prds/*)
      cand="$plan_dir/$prd_ref"
      [ -f "$cand" ] && resolved="$cand"
      ;;
  esac
  if [ -z "$resolved" ] || [ ! -r "$resolved" ]; then
    printf 'FAIL %s:%s ไม่พบไฟล์ PRD ที่ลิงก์: %s\n' "$PLAN" "$ref_ln" "$prd_ref"
    fail_count=$((fail_count + 1))
  else
    while IFS= read -r prd_out; do
      case "$prd_out" in
        COUNTS\ *)
          read -r _ fc _ <<< "$prd_out"
          fail_count=$((fail_count + fc))
          ;;
        *)
          printf '%s\n' "$prd_out"
          ;;
      esac
    done < <(check_prd_file "$resolved")
  fi
done < <(extract_prd_links)

printf 'SUMMARY fail=%d warn=%d\n' "$fail_count" "$warn_count"
[ "$fail_count" -eq 0 ]
