#!/usr/bin/env bash
# Antigravity PreToolUse guard driven by the project's .claude/settings.json permissions.deny.
# Installed to <repo>/.agents/scripts/int-guard.sh and invoked from <repo>/.agents/hooks.json.
# Fail-closed: any missing dependency, unreadable settings, empty deny list, or malformed payload denies.
# Reads only toolCall and cwd from the hook payload (ignores lastUserInput and other fields).
set -euo pipefail

json_escape_bash() {
  local s=$1
  s=${s//\\/\\\\}
  s=${s//\"/\\\"}
  s=${s//$'\n'/\\n}
  s=${s//$'\r'/\\r}
  s=${s//$'\t'/\\t}
  printf '%s' "$s"
}

deny() {
  local msg=$1
  if command -v jq >/dev/null 2>&1; then
    jq -nc --arg r "$msg" '{decision: "deny", reason: $r}'
  else
    printf '{"decision":"deny","reason":"%s"}\n' "$(json_escape_bash "$msg")"
  fi
  exit 0
}

allow() {
  printf '{"decision":"allow"}\n'
  exit 0
}

if ! command -v jq >/dev/null 2>&1; then
  deny "int-guard: ไม่พบ jq กรุณาติดตั้ง jq เพื่อให้ตัวบล็อกอ่าน .claude/settings.json ได้"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SETTINGS="$REPO_ROOT/.claude/settings.json"

if [ ! -r "$SETTINGS" ]; then
  deny "int-guard: ไม่พบหรืออ่าน .claude/settings.json ไม่ได้ (รัน /int:init หรือตรวจสิทธิ์ไฟล์)"
fi

if ! jq -e 'type == "object" and (.permissions | type == "object") and (.permissions.deny | type == "array") and ((.permissions.deny | length) > 0)' "$SETTINGS" >/dev/null 2>&1; then
  deny "int-guard: .claude/settings.json ไม่มีรายการ permissions.deny หรืออ่าน JSON ไม่ได้ (รัน /int:init)"
fi

payload=$(cat || true)
if [ -z "$payload" ]; then
  deny "int-guard: ไม่ได้รับ payload จาก agy"
fi

if ! jq -e 'type == "object"' <<<"$payload" >/dev/null 2>&1; then
  deny "int-guard: payload จาก agy ไม่ใช่ JSON object"
fi

# Extract only toolCall and cwd (ignore lastUserInput and all other fields)
parsed_meta=$(jq -c '
  if (.toolCall | type) != "object" or (.toolCall.name | type) != "string" or .toolCall.name == "" then
    {err: "payload ไม่มี toolCall.name"}
  elif (.toolCall.args != null) and (.toolCall.args | type) != "object" then
    {err: "payload มี toolCall.args ที่ไม่ใช่ object"}
  else
    {
      name: .toolCall.name,
      args: (.toolCall.args // {}),
      cwd: (if (.cwd | type) == "string" and .cwd != "" then .cwd else "" end)
    }
  end
' <<<"$payload" 2>/dev/null) || deny "int-guard: อ่าน toolCall จาก payload ไม่ได้"

meta_err=$(jq -r '.err // empty' <<<"$parsed_meta")
if [ -n "$meta_err" ]; then
  deny "int-guard: $meta_err"
fi

TOOL_NAME=$(jq -r '.name' <<<"$parsed_meta")
TOOL_LOWER=$(printf '%s' "$TOOL_NAME" | tr '[:upper:]' '[:lower:]')
HOOK_CWD=$(jq -r '.cwd' <<<"$parsed_meta")
[ -n "$HOOK_CWD" ] || HOOK_CWD="$REPO_ROOT"

# text typed into a running terminal is a command line too (agy 1.6.7: manage_task, Action send_input, field Input)
case "$TOOL_LOWER" in
  manage_task|send_command_input)
    if [ "$(jq -r '.args | has("Input")' <<<"$parsed_meta")" = "true" ]; then
      [ "$(jq -r '.args.Input | type' <<<"$parsed_meta")" = "string" ] || deny "int-guard: Input ของ $TOOL_NAME ไม่ใช่ข้อความ"
      # Enter arrives as CR, and a control key (Ctrl-C, Ctrl-D, Ctrl-U) ends the line before it: each starts a new command
      parsed_meta=$(jq -c '.args = {CommandLine: (.args.Input | gsub("[\u0001-\u0008\u000b-\u001f\u007f]"; "\n"))}' <<<"$parsed_meta")
      [ "$(jq -r '.args.CommandLine | test("[^ \t\n]")' <<<"$parsed_meta")" = "true" ] || allow
      TOOL_LOWER=run_command
    fi
    ;;
esac

if [ "$TOOL_LOWER" = "run_command" ]; then
  CMD_LINE=$(jq -r 'if (.args.CommandLine | type) == "string" then .args.CommandLine else "" end' <<<"$parsed_meta")
  if [ -z "$CMD_LINE" ]; then
    deny "int-guard: payload ของ run_command ไม่มี CommandLine"
  fi
  # a relative path in the command is relative to args.Cwd when agy sends it
  ARG_CWD=$(jq -r 'if (.args.Cwd | type) == "string" then .args.Cwd else "" end' <<<"$parsed_meta")
  case "$ARG_CWD" in
    "") ;;
    /*) HOOK_CWD=$ARG_CWD ;;
    *) HOOK_CWD="$HOOK_CWD/$ARG_CWD" ;;
  esac
fi

# Normalize a path logically (collapsing . and .. without following symlinks)
norm_logical() {
  local p=$1
  awk -v p="$p" 'BEGIN {
    abs = (substr(p, 1, 1) == "/")
    n = split(p, parts, "/")
    depth = 0
    for (i = 1; i <= n; i++) {
      seg = parts[i]
      if (seg == "" || seg == ".") continue
      if (seg == "..") {
        if (depth > 0 && stack[depth] != "..") depth--
        else if (!abs) stack[++depth] = ".."
      } else {
        stack[++depth] = seg
      }
    }
    out = abs ? "/" : ""
    for (i = 1; i <= depth; i++) {
      out = out (i > 1 ? "/" : "") stack[i]
    }
    if (out == "") out = abs ? "/" : "."
    print out
  }'
}

# Resolve physical path (following symlinks even when the final target does not exist)
norm_physical() {
  local p=$1
  if command -v realpath >/dev/null 2>&1; then
    realpath -m -- "$p" 2>/dev/null && return 0
  fi
  local cur="$p" suffix=""
  while [ ! -e "$cur" ] && [ "$cur" != "/" ] && [ "$cur" != "." ]; do
    suffix="/$(basename -- "$cur")$suffix"
    cur="$(dirname -- "$cur")"
  done
  local base="$cur"
  if [ -d "$cur" ]; then
    base=$(cd "$cur" 2>/dev/null && pwd -P || printf '%s' "$cur")
  elif [ -e "$cur" ]; then
    local d b
    d=$(dirname -- "$cur")
    b=$(basename -- "$cur")
    base="$(cd "$d" 2>/dev/null && pwd -P || printf '%s' "$d")/$b"
  fi
  base=${base%/}
  [ -n "$base" ] || base="/"
  norm_logical "${base}${suffix}"
}

REPO_LOG=$(norm_logical "$REPO_ROOT")
REPO_PHYS=$(norm_physical "$REPO_ROOT")
REPO_LOG=${REPO_LOG%/}
REPO_PHYS=${REPO_PHYS%/}

# Emit unique normalized candidate strings (one per line) for a target path
path_variants_json() {
  local raw=$1
  local lines=""
  if [ -z "$raw" ]; then
    printf '[]'
    return 0
  fi
  local p="$raw"
  case "$p" in
    "~") p="$HOME" ;;
    "~/"*) p="$HOME/${p#\~/}" ;;
  esac
  local full="$p"
  case "$full" in
    /*) ;;
    *) full="$HOOK_CWD/$full" ;;
  esac
  local plog pphys
  plog=$(norm_logical "$full")
  pphys=$(norm_physical "$full")
  local stripped="$raw"
  stripped=${stripped#./}
  stripped=${stripped%/}
  lines+="${stripped}"$'\n'
  lines+="${plog}"$'\n'
  lines+="${pphys}"$'\n'
  if [ -n "$REPO_LOG" ] && [[ "$plog" == "$REPO_LOG/"* ]]; then
    lines+="${plog#$REPO_LOG/}"$'\n'
  elif [ "$plog" = "$REPO_LOG" ]; then
    lines+="."$'\n'
  fi
  if [ -n "$REPO_PHYS" ] && [[ "$pphys" == "$REPO_PHYS/"* ]]; then
    lines+="${pphys#$REPO_PHYS/}"$'\n'
  elif [ "$pphys" = "$REPO_PHYS" ]; then
    lines+="."$'\n'
  fi
  printf '%s' "$lines" | awk 'NF && !seen[$0]++' | jq -Rsc 'split("\n") | map(select(length > 0))'
}

# Match a path against Read or Edit/Write/MultiEdit deny rules in SETTINGS.
# Prints the matched rule string on stdout if denied, nothing otherwise.
match_path_rule() {
  local kind=$1  # "read" or "edit"
  local raw_path=$2
  local variants
  variants=$(path_variants_json "$raw_path")
  jq -r --arg kind "$kind" --argjson vars "$variants" '
    def esc: gsub("(?<c>[\\\\.+()\\[\\]{}^$|])"; "\\\(.c)");
    def glob_to_re:
      sub("^\\./"; "")
      | sub("^/"; "")
      | . as $s
      | ($s | length) as $len
      | reduce range(0; $len) as $i ({out: "", skip: 0};
          if .skip > 0 then .skip -= 1
          else
            ($s[$i:]) as $rest |
            if ($rest | startswith("**/")) then {out: (.out + "(?:.*/)?"), skip: 2}
            elif ($rest == "/**") then {out: (.out + "(?:/.*)?"), skip: 2}
            elif ($rest | startswith("/**")) and ($rest[3:4] == "/") then {out: (.out + "/(?:.*/)?"), skip: 3}
            elif ($rest | startswith("**")) then {out: (.out + ".*"), skip: 1}
            elif ($rest | startswith("*")) then {out: (.out + "[^/]*"), skip: 0}
            elif ($rest | startswith("?")) then {out: (.out + "[^/]"), skip: 0}
            else {out: (.out + ($s[$i:$i+1] | esc)), skip: 0}
            end
          end)
      | "^" + .out + "$";
    (.permissions.deny // [])
    | map(select(type == "string"))
    | (if $kind == "read" then
         map(select(test("^Read\\(.*\\)$")) | {rule: ., pat: sub("^Read\\("; "") | sub("\\)$"; "")})
       else
         map(select(test("^(Edit|Write|MultiEdit)\\(.*\\)$")) | {rule: ., pat: sub("^(Edit|Write|MultiEdit)\\("; "") | sub("\\)$"; "")})
       end)
    | map(select(.pat | glob_to_re as $re | any($vars[]; test($re))))
    | (.[0].rule // empty)
  ' "$SETTINGS"
}

check_path_or_deny() {
  local kind=$1
  local raw_path=$2
  local matched
  matched=$(match_path_rule "$kind" "$raw_path")
  if [ -n "$matched" ]; then
    deny "int-guard: ถูกห้ามตามกฎ $matched ใน .claude/settings.json (path: $raw_path)"
  fi
}

# Handle non-run_command tools
if [ "$TOOL_LOWER" != "run_command" ]; then
  bare_flags=$(jq -c '
    (.permissions.deny // []) | map(select(type == "string")) | {
      bare_read: any(.[]; . == "Read"),
      bare_edit: any(.[]; . == "Edit" or . == "Write" or . == "MultiEdit")
    }
  ' "$SETTINGS")
  BARE_READ=$(jq -r '.bare_read' <<<"$bare_flags")
  BARE_EDIT=$(jq -r '.bare_edit' <<<"$bare_flags")

  paths_json=$(jq -c '
    def collect_paths:
      if type == "object" then
        [to_entries[] |
          if (.key | ascii_downcase | test("path|file|dir|uri")) then
            (.value | if type == "string" then [.] elif type == "array" then map(select(type == "string")) else [] end)
          elif (.value | type) == "object" or (.value | type) == "array" then
            (.value | collect_paths)
          else [] end
        ] | add // []
      elif type == "array" then
        map(collect_paths) | add // []
      else [] end;
    .args | collect_paths | map(select(length > 0)) | unique
  ' <<<"$parsed_meta")

  path_count=$(jq 'length' <<<"$paths_json")

  case "$TOOL_LOWER" in
    write_file|edit_file|multi_edit|replace_file_content|multi_replace_file_content|write_to_file|*write*|*edit*|*replace*)
      if [ "$BARE_EDIT" = "true" ]; then
        deny "int-guard: ถูกห้ามตามกฎ Edit/Write ใน .claude/settings.json"
      fi
      if { [ "$TOOL_LOWER" = "write_file" ] || [ "$TOOL_LOWER" = "edit_file" ]; } && [ "$path_count" -eq 0 ]; then
        deny "int-guard: payload ของ $TOOL_NAME ไม่มีอาร์กิวเมนต์ path/file"
      fi
      while IFS= read -r p; do
        [ -n "$p" ] || continue
        check_path_or_deny "edit" "$p"
      done < <(jq -r '.[]' <<<"$paths_json")
      allow
      ;;
    read_file|view_file|view_file_outline|view_code_item|*read*|*view*)
      if [ "$BARE_READ" = "true" ]; then
        deny "int-guard: ถูกห้ามตามกฎ Read ใน .claude/settings.json"
      fi
      if [ "$TOOL_LOWER" = "read_file" ] && [ "$path_count" -eq 0 ]; then
        deny "int-guard: payload ของ $TOOL_NAME ไม่มีอาร์กิวเมนต์ path/file"
      fi
      while IFS= read -r p; do
        [ -n "$p" ] || continue
        check_path_or_deny "read" "$p"
      done < <(jq -r '.[]' <<<"$paths_json")
      allow
      ;;
    *)
      if printf '%s' "$TOOL_LOWER" | grep -qE 'grep|^find|^codebase_search'; then
        deny "int-guard: บล็อกเครื่องมือค้นไฟล์ $TOOL_NAME เพราะอาจอ่านโดน .env ให้ใช้ run_command กับ git grep แทน (--untracked ใช้ได้เพราะยังเคารพ .gitignore)"
      fi
      if [ "$path_count" -gt 0 ]; then
        if [ "$BARE_READ" = "true" ]; then
          deny "int-guard: ถูกห้ามตามกฎ Read ใน .claude/settings.json"
        fi
        if [ "$BARE_EDIT" = "true" ]; then
          deny "int-guard: ถูกห้ามตามกฎ Edit/Write ใน .claude/settings.json"
        fi
        while IFS= read -r p; do
          [ -n "$p" ] || continue
          check_path_or_deny "read" "$p"
          check_path_or_deny "edit" "$p"
        done < <(jq -r '.[]' <<<"$paths_json")
      fi
      allow
      ;;
  esac
fi

# run_command analysis in jq:
# - splits subcommands on ; & | ( ) ` \n (including $(...) and `...` inside double quotes)
# - extracts output redirection targets (> >> >| &> &>>) for edit rule checks
# - strips shell keywords, command prefixes, and unwraps bash/sh/zsh/dash -c and eval
# - strips git global options before git subcommand
# - matches raw, prefix-stripped, and git-option-stripped forms against Bash(...) deny rules
analysis=$(jq -cn --slurpfile s "$SETTINGS" --arg cmd "$CMD_LINE" '
  def esc: gsub("(?<c>[\\\\.+()\\[\\]{}^$|])"; "\\\(.c)");
  def bash_rule_to_re:
    (if endswith(":*") then sub(":\\*$"; " *") else . end) as $p
    | ($p | split("*") | map(esc) | join(".*")) as $re
    | {
        pat: $p,
        re: ("^" + $re + "$"),
        bare: (if ($p | endswith(" *")) and (($p[0:($p|length)-2] | contains("*")) | not)
               then $p[0:($p|length)-2] else null end)
      };
  def matches_bash($cand; $rules):
    reduce $rules[] as $r (null;
      if . != null then .
      elif ($cand | test($r.re)) or ($r.bare != null and $cand == $r.bare) then $r.raw
      else null end);

  # Tokenize a shell command into an array of subcommands; each subcommand is an array of {v, op} objects.
  # Follows the shell on comments, here-documents and $(...) inside double quotes, so none of them can hide a later command.
  # Also collects inner command strings from `...` inside double quotes and from here-document bodies.
  def flush_tok: if .has_tok then .cur += [{v: .tok, op: false, g: .g}] | .tok = "" | .has_tok = false | .g = false else . end;
  def flush_cmd: flush_tok | if (.cur | length) > 0 then .cmds += [.cur] | .cur = [] else . end;

  def push_frame($q; $tick):
    .stack += [{cur: .cur, tok: .tok, g: .g, depth: 0, q: $q, tick: $tick, mark: (.cmds | length)}]
    | .cur = [] | .tok = "" | .has_tok = false | .g = false | .q = null;
  def pop_frame:
    flush_cmd
    | .stack[-1] as $f
    | .cur = $f.cur | .tok = ($f.tok + "$()") | .g = ($f.g or $f.q == null) | .has_tok = true | .q = $f.q | .stack = .stack[:-1];

  # A `case` pattern ends with ")", which must not close the substitution around it
  def in_case:
    .stack[-1].mark as $m
    | [(.cmds[$m:] + [.cur + [{v: .tok}]])[]
       | [.[].v] | until(length == 0 or (.[0] | test("^(then|do|else|elif|if|while|until|time|!|[{]|)$") | not); .[1:])
       | .[0]] as $w
    | ([$w[] | select(. == "case")] | length) > ([$w[] | select(. == "esac")] | length);

  # Skip the bodies of pending here-documents that start after the newline at $i. Only a body that cat, tee, git or gh
  # takes as data is left unchecked (with an unquoted delimiter its substitutions are); any other body is checked as
  # commands of its own, since the reader may be a shell. A closing line is the word alone, or the word before a ")"
  # (bash accepts that inside $( )). No closing line: nothing is skipped.
  def skip_heredocs($str; $i):
    ($str[$i+1:] | split("\n")) as $lines |
    (reduce .hd[] as $h ({used: 0, n: 0, extras: [], stop: false};
      if .stop then .
      else
        .n as $n |
        (first(range($n; $lines | length) as $j
               | ($lines[$j] | if $h.dash then sub("^\t+"; "") else . end) as $t
               | select($t == $h.d or ($t | startswith($h.d + ")"))) | $j) // null) as $end |
        if $end == null then .stop = true
        else
          ($lines[$n:$end] | join("\n")) as $body |
          ($lines[$end] | if $h.dash then sub("^\t+"; "") else . end) as $close |
          .extras += (if $h.run then [$body]
                      elif $h.quoted then []
                      else [$body | scan("\\$\\(((?:[^()]|\\([^()]*\\))*)\\)") | .[0]]
                           + [$body | scan("`([^`]*)`") | .[0]]
                      end)
          | if $close == $h.d then .used += ($lines[$n:$end+1] | map(length + 1) | add) | .n = $end + 1
            else # "EOF) && next": skip up to the word, lex the rest of that line
              .used += (($lines[$n:$end] | map(length + 1) | add // 0) + ($lines[$end] | length) - ($close | length) + ($h.d | length))
              | .stop = true
            end
        end
      end)) as $r |
    .extras += $r.extras | .skip = $r.used | .hd = [];

  def split_cmds($str):
    ($str | length) as $len |
    reduce range(0; $len) as $i (
      {cmds: [], cur: [], tok: "", has_tok: false, q: null, esc: false, skip: 0, extras: [],
       comment: false, bt: false, stack: [], hd: [], g: false};
      if .skip > 0 then .skip -= 1
      else
        ($str[$i:$i+1]) as $ch |
        ($str[$i+1:$i+2]) as $nx |
        if .comment and $ch != "\n" and ((.bt and $ch == "`") | not) then .
        elif .q == "ansi" then
          if .esc then .tok += $ch | .has_tok = true | .esc = false
          elif $ch == "\\" then .esc = true
          elif $ch == "\u0027" then .q = null
          else .tok += $ch | .has_tok = true end
        elif .q == "\u0027" then
          if $ch == "\u0027" then .q = null
          else .tok += $ch | .has_tok = true end
        elif .q == "\"" then
          if .esc then .tok += $ch | .has_tok = true | .esc = false
          elif $ch == "\\" then
            if ($nx == "\"" or $nx == "\\" or $nx == "$" or $nx == "`") then .esc = true
            elif $nx == "\n" then .skip = 1
            else .tok += $ch | .has_tok = true end
          elif $ch == "\"" then .q = null
          elif $ch == "$" and $nx == "(" then push_frame("\""; false) | .skip = 1
          elif $ch == "`" then
            .extras += [
              ((reduce range($i+1; $len) as $j ({s: "", done: false};
                if .done then .
                else ($str[$j:$j+1]) as $c2 |
                  if $c2 == "`" then {s: .s, done: true}
                  else {s: (.s+$c2), done: false} end
                end)) | .s)
            ] | .tok += $ch | .has_tok = true
          else .tok += $ch | .has_tok = true end
        else
          # Unquoted
          .comment = false |
          if .esc then
            if $ch == "\n" then .esc = false
            else .tok += $ch | .has_tok = true | .esc = false end
          elif $ch == "\\" then .esc = true
          elif $ch == "$" and $nx == "\u0027" then .q = "ansi" | .has_tok = true | .skip = 1
          elif $ch == "\u0027" or $ch == "\"" then .q = $ch | .has_tok = true
          elif $ch == "#" and (.has_tok | not)
               and ($i == 0 or ($str[$i-1:$i] as $pv | $pv != ")" and ($pv != "`" or .bt))) then .comment = true
          elif $ch == ")" and (.stack | length) > 0 and (.stack[-1].tick | not) and .stack[-1].depth == 0 and (in_case | not) then pop_frame
          elif $ch == "`" and (.stack | length) > 0 and .stack[-1].tick then pop_frame | .bt = false
          elif $ch == "`" then push_frame(null; true) | .bt = true
          elif $ch == "$" and $nx == "(" then push_frame(null; false) | .skip = 1
          elif ($ch == "<" or $ch == ">") and $nx == "(" then flush_tok | push_frame(null; false) | .skip = 1
          elif ($ch == ";" or $ch == "|" or $ch == "(" or $ch == ")" or $ch == "\n") then
            (if .has_tok then .cur += [{v: .tok, op: false, g: .g}] | .tok = "" | .has_tok = false | .g = false else . end)
            | (if (.cur | length) > 0 then .cmds += [.cur] | .cur = [] else . end)
            | (if ($ch == "|" and $nx == "|") or ($ch == "|" and $nx == "&") or ($ch == ";" and $nx == ";") then .skip = 1 else . end)
            | (if (.stack | length) > 0 and $ch == "(" then .stack[-1].depth += 1
               elif (.stack | length) > 0 and $ch == ")" and .stack[-1].depth > 0 then .stack[-1].depth -= 1
               else . end)
            | (if $ch == "\n" and (.hd | length) > 0 then skip_heredocs($str; $i) else . end)
          elif $ch == "&" then
            if $nx == "&" then
              (if .has_tok then .cur += [{v: .tok, op: false, g: .g}] | .tok = "" | .has_tok = false | .g = false else . end)
              | (if (.cur | length) > 0 then .cmds += [.cur] | .cur = [] else . end)
              | .skip = 1
            elif $nx == ">" then
              (if .has_tok then .cur += [{v: .tok, op: false, g: .g}] | .tok = "" | .has_tok = false | .g = false else . end)
              | (if $str[$i+2:$i+3] == ">" then .cur += [{v: "&>>", op: true}] | .skip = 2
                 else .cur += [{v: "&>", op: true}] | .skip = 1 end)
            else
              (if .has_tok then .cur += [{v: .tok, op: false, g: .g}] | .tok = "" | .has_tok = false | .g = false else . end)
              | (if (.cur | length) > 0 then .cmds += [.cur] | .cur = [] else . end)
            end
          elif $ch == ">" then
            (if (.has_tok and (.tok | test("^[0-9]+$"))) then
               .cur += [{v: (.tok + ">" + (if ($nx == ">" or $nx == "|" or $nx == "&") then $nx else "" end)), op: true}]
               | .tok = "" | .has_tok = false | .g = false
               | (if ($nx == ">" or $nx == "|" or $nx == "&") then .skip = 1 else . end)
             else
               (if .has_tok then .cur += [{v: .tok, op: false, g: .g}] | .tok = "" | .has_tok = false | .g = false else . end)
               | .cur += [{v: (">" + (if ($nx == ">" or $nx == "|" or $nx == "&") then $nx else "" end)), op: true}]
               | (if ($nx == ">" or $nx == "|" or $nx == "&") then .skip = 1 else . end)
             end)
          elif $ch == "<" then
            (if $nx == "<" then
               (if .has_tok then .cur += [{v: .tok, op: false, g: .g}] | .tok = "" | .has_tok = false | .g = false else . end)
               | (if $str[$i+2:$i+3] == "<" then .cur += [{v: "<<<", op: true}] | .skip = 2
                  else
                    .cur += [{v: "<<", op: true}] | .skip = 1
                    | (first($str[$i+2:] | capture("^(?<dash>-?)[ \t]*(?<q>[\\\\\u0027\"]?)(?<d>[A-Za-z0-9_.-]+)")) // null) as $m
                    | ($str[$i:] | split("\n") | first // "") as $rest
                    | (($str[:$i] | split("\n") | last // "") + $rest) as $line
                    | (first(.cur[] | select(.op | not) | .v) // "") as $reader
                    | if $m == null then .
                      else .hd += [{d: $m.d, dash: ($m.dash == "-"), quoted: ($m.q != ""),
                                    run: ((($reader | test("^(cat|tee|git|gh)$")) | not) or ($rest | contains("|")) or
                                          ($line | test("(^|[\\s|;&(/\"])(bash|sh|zsh|dash|ash|ksh|fish|eval|stdin)([\\s<>|;&)\"]|$)")))}]
                      end
                  end)
             elif (.has_tok and (.tok | test("^[0-9]+$"))) then
               .cur += [{v: (.tok + "<" + (if $nx == "&" then "&" else "" end)), op: true}]
               | .tok = "" | .has_tok = false | .g = false
               | (if $nx == "&" then .skip = 1 else . end)
             else
               (if .has_tok then .cur += [{v: .tok, op: false, g: .g}] | .tok = "" | .has_tok = false | .g = false else . end)
               | .cur += [{v: ("<" + (if $nx == "&" then "&" else "" end)), op: true}]
               | (if $nx == "&" then .skip = 1 else . end)
             end)
          elif ($ch == " " or $ch == "\t" or $ch == "\r") then
            (if .has_tok then .cur += [{v: .tok, op: false, g: .g}] | .tok = "" | .has_tok = false | .g = false else . end)
          else
            .tok += $ch | .has_tok = true
            | (if ($ch == "*" or $ch == "?" or $ch == "[" or $ch == "{" or $ch == "$") then .g = true else . end)
          end
        end
      end
    )
    | flush_cmd
    | (.cmds + [.stack[].cur | select(length > 0)]) as $all
    # the words after an unquoted substitution may be the real command (`sudo $(true) git ...`), so check them on their own too
    | {cmds: ($all + [$all[] as $c | range(0; $c | length) as $k
                      | select($c[$k] | .g == true and (.v | contains("$()")))
                      | $c[$k+1:] | select(length > 0)]),
       extras: .extras, open: ((.stack | length) > 0)};

  # Strip redirections out of a token list, returning {argv, out_redirs, in_redirs}
  def extract_redirs($toks):
    reduce $toks[] as $t ({argv: [], out_redirs: [], in_redirs: [], wait: null};
      if .wait == "out" then
        (if $t.op | not then .out_redirs += [$t.v] else . end) | .wait = null
      elif .wait == "dup" then
        (if ($t.op | not) and ($t.v | test("^([0-9]+-?|-)$") | not) then .out_redirs += [$t.v] else . end) | .wait = null
      elif .wait == "in" then
        (if $t.op | not then .in_redirs += [$t.v] else . end) | .wait = null
      elif $t.op then
        if ($t.v | endswith(">&")) then .wait = "dup"
        elif ($t.v | test(">")) then .wait = "out"
        elif ($t.v | test("^([0-9]*<)$")) then .wait = "in"
        else . end
      else
        .argv += [$t.v]
      end);

  def base_name: sub("^.*/"; "");

  # Strip shell keywords, VAR=val, sudo, env, time, nohup, nice, timeout, command, exec, stdbuf
  def strip_prefixes($argv):
    def step($a):
      if ($a | length) == 0 then []
      else
        $a[0] as $c | ($c | base_name) as $b |
        if ($c | test("^[A-Za-z_][A-Za-z0-9_]*=")) then step($a[1:])
        elif ($c == "if" or $c == "then" or $c == "else" or $c == "elif" or $c == "do" or $c == "while" or $c == "until" or $c == "!" or $c == "{" or $c == "}" or $c == "builtin" or $c == "nohup") then step($a[1:])
        elif $b == "sudo" then
          (reduce range(1; $a | length) as $k ({i: 1, done: false};
            if .done then .
            elif $k < .i then .
            elif $a[$k] == "--" then {i: ($k+1), done: true}
            elif ($a[$k] | test("^-[ughprtUCDR]$")) then {i: ($k+2), done: false}
            elif ($a[$k] | test("^[A-Za-z_][A-Za-z0-9_]*=")) then {i: ($k+1), done: false}
            elif ($a[$k] | startswith("-")) then {i: ($k+1), done: false}
            else {i: $k, done: true} end) | .i) as $idx |
          if $idx >= ($a | length) then [] else step($a[$idx:]) end
        elif $b == "env" then
          (reduce range(1; $a | length) as $k ({i: 1, done: false};
            if .done then .
            elif $k < .i then .
            elif $a[$k] == "--" then {i: ($k+1), done: true}
            elif ($a[$k] | test("^-[uCS]$")) then {i: ($k+2), done: false}
            elif ($a[$k] | test("^-(u|C|S).+")) or ($a[$k] | startswith("-")) then {i: ($k+1), done: false}
            elif ($a[$k] | test("^[A-Za-z_][A-Za-z0-9_]*=")) then {i: ($k+1), done: false}
            else {i: $k, done: true} end) | .i) as $idx |
          if $idx >= ($a | length) then [] else step($a[$idx:]) end
        elif $b == "time" then
          (reduce range(1; $a | length) as $k ({i: 1, done: false};
            if .done then .
            elif $k < .i then .
            elif $a[$k] == "--" then {i: ($k+1), done: true}
            elif ($a[$k] | test("^-[fo]$")) then {i: ($k+2), done: false}
            elif ($a[$k] | startswith("-")) then {i: ($k+1), done: false}
            else {i: $k, done: true} end) | .i) as $idx |
          if $idx >= ($a | length) then [] else step($a[$idx:]) end
        elif $b == "nice" then
          (reduce range(1; $a | length) as $k ({i: 1, done: false};
            if .done then .
            elif $k < .i then .
            elif $a[$k] == "--" then {i: ($k+1), done: true}
            elif $a[$k] == "-n" or $a[$k] == "--adjustment" then {i: ($k+2), done: false}
            elif ($a[$k] | startswith("-")) then {i: ($k+1), done: false}
            else {i: $k, done: true} end) | .i) as $idx |
          if $idx >= ($a | length) then [] else step($a[$idx:]) end
        elif $b == "timeout" then
          (reduce range(1; $a | length) as $k ({i: 1, done: false};
            if .done then .
            elif $k < .i then .
            elif $a[$k] == "--" then {i: ($k+2), done: true}
            elif ($a[$k] | test("^-[ks]$")) or $a[$k] == "--kill-after" or $a[$k] == "--signal" then {i: ($k+2), done: false}
            elif ($a[$k] | startswith("-")) then {i: ($k+1), done: false}
            else {i: ($k+1), done: true} end) | .i) as $idx |
          if $idx >= ($a | length) then [] else step($a[$idx:]) end
        elif $b == "command" then
          (reduce range(1; $a | length) as $k ({i: 1, done: false};
            if .done then .
            elif $a[$k] == "--" then {i: ($k+1), done: true}
            elif ($a[$k] | test("^-[pvV]+$")) then {i: ($k+1), done: false}
            else {i: $k, done: true} end) | .i) as $idx |
          if $idx >= ($a | length) then [] else step($a[$idx:]) end
        elif $b == "exec" then
          (reduce range(1; $a | length) as $k ({i: 1, done: false};
            if .done then .
            elif $k < .i then .
            elif $a[$k] == "--" then {i: ($k+1), done: true}
            elif $a[$k] == "-a" then {i: ($k+2), done: false}
            elif ($a[$k] | startswith("-")) then {i: ($k+1), done: false}
            else {i: $k, done: true} end) | .i) as $idx |
          if $idx >= ($a | length) then [] else step($a[$idx:]) end
        elif $b == "stdbuf" then
          (reduce range(1; $a | length) as $k ({i: 1, done: false};
            if .done then .
            elif $k < .i then .
            elif $a[$k] == "--" then {i: ($k+1), done: true}
            elif ($a[$k] | test("^-[ioe]$")) then {i: ($k+2), done: false}
            elif ($a[$k] | startswith("-")) then {i: ($k+1), done: false}
            else {i: $k, done: true} end) | .i) as $idx |
          if $idx >= ($a | length) then [] else step($a[$idx:]) end
        else $a end
      end;
    step($argv);

  # Strip global git options before the git subcommand
  def strip_git_opts($argv):
    if ($argv | length) == 0 then []
    else
      (reduce range(1; $argv | length) as $k ({i: 1, done: false};
        if .done then .
        elif $k < .i then .
        elif ($argv[$k] | test("^(-C|-c|--git-dir|--work-tree|--namespace|--super-prefix|--config-env|--exec-path|--attr-source)$")) then {i: ($k+2), done: false}
        elif ($argv[$k] | test("^(-C.+|-c.+|--git-dir=|--work-tree=|--namespace=|--super-prefix=|--config-env=|--exec-path=|--attr-source=|-p$|-P$|--paginate$|--no-pager$|--no-replace-objects$|--bare$|--no-optional-locks$|--literal-pathspecs$|--glob-pathspecs$|--noglob-pathspecs$|--icase-pathspecs$)")) then {i: ($k+1), done: false}
        elif $argv[$k] == "--" then {i: ($k+1), done: true}
        elif ($argv[$k] | startswith("-")) then {i: ($k+1), done: false}
        else {i: $k, done: true} end) | .i) as $idx |
      ["git"] + $argv[$idx:]
    end;

  # Unwrap bash/sh/zsh/dash -c and eval into extra command strings
  def unwrap_shell($argv):
    if ($argv | length) == 0 then []
    else
      ($argv[0] | base_name) as $b |
      if $b == "eval" and ($argv | length) > 1 then
        [$argv[1:] | join(" ")]
      elif ($b | test("^(bash|sh|zsh|dash|ash|ksh)$")) then
        (reduce range(1; $argv | length) as $k ({skip: 0, found: null, done: false};
          if .done then .
          elif .skip > 0 then .skip -= 1
          elif $argv[$k] == "--" then .done = true
          elif $argv[$k] == "-o" or $argv[$k] == "+o" then .skip = 1
          elif ($argv[$k] | test("^-[a-zA-Z]*c[a-zA-Z]*$")) then
            if ($k + 1) < ($argv | length) then {skip: 0, found: $argv[$k+1], done: true}
            else .done = true end
          elif ($argv[$k] | startswith("-")) or ($argv[$k] | startswith("+")) then .
          else .done = true end) | .found) as $inner |
        if $inner != null then [$inner] else [] end
      else [] end
    end;

  # The command xargs runs, with xargs and its options removed
  def xargs_inner($argv):
    (reduce range(1; $argv | length) as $k ({i: 1, done: false};
      if .done then .
      elif $k < .i then .
      elif $argv[$k] == "--" then {i: ($k+1), done: true}
      elif ($argv[$k] | test("^(-[0rtpxo]*[adEILnPs]|-e|-l|--arg-file|--delimiter|--max-args|--max-procs|--max-chars|--process-slot-var)$")) then {i: ($k+2), done: false}
      elif ($argv[$k] | startswith("-")) then {i: ($k+1), done: false}
      else {i: $k, done: true} end) | .i) as $idx |
    strip_prefixes($argv[$idx:]);

  # Expand queue of command strings up to depth 5
  def collect_all_subcmds($initial):
    def loop($queue; $depth; $acc):
      if ($queue | length) == 0 or $depth > 5 then $acc
      else
        reduce $queue[] as $qstr ({next: [], acc: $acc};
          (split_cmds($qstr)) as $sp |
          # a substitution left open means the command was misread: refuse it
          (if $depth == 0 and $sp.open then error("substitution not closed") else . end) |
          .next += $sp.extras |
          reduce $sp.cmds[] as $toks (.;
            (extract_redirs($toks)) as $er |
            (strip_prefixes($er.argv)) as $argv |
            (unwrap_shell($argv)) as $inner |
            .next += $inner |
            .acc += [{
              raw: ($toks | map(.v) | join(" ")),
              globs: [$toks[] | select(.g == true) | .v],
              argv: $argv,
              base: (if ($argv | length) > 0 then ($argv[0] | base_name) else "" end),
              out_redirs: $er.out_redirs,
              in_redirs: $er.in_redirs
            }]
            | (if ($argv | length) > 0 and ($argv[0] | base_name) == "xargs" then
                 xargs_inner($argv) as $x |
                 if ($x | length) > 0 then
                   .next += unwrap_shell($x)
                   | .acc += [{raw: ($x | join(" ")), globs: [$toks[] | select(.g == true) | .v], argv: $x, base: ($x[0] | base_name), out_redirs: [], in_redirs: []}]
                 else . end
               else . end)
          )
        ) as $step |
        loop($step.next; $depth + 1; $step.acc)
      end;
    loop([$initial]; 0; []);

  # Check whether a command basename reads file contents (used for find -exec and xargs)
  def is_file_reader:
    test("^(grep|egrep|fgrep|rgrep|zgrep|bzgrep|xzgrep|lzgrep|rg|ack|ag|cat|tac|head|tail|less|more|sed|awk|gawk|mawk|nawk|nl|cut|sort|strings|xxd|od|base64|sh|bash|zsh|dash|ash|ksh|fish|csh|tcsh)$");

  # Scan a grep/egrep/fgrep argv for -r, -R, -d, --recursive, --dereference-recursive, --directories
  def grep_is_recursive($argv):
    (reduce range(1; $argv | length) as $k ({skip: 0, stop: false, hit: false};
      if .hit or .stop then .
      elif .skip > 0 then .skip -= 1
      elif $argv[$k] == "--" then .stop = true
      elif ($argv[$k] | test("^--(recursive|dereference-recursive|directories)(=|$)")) then .hit = true
      elif ($argv[$k] | test("^--(regexp|file|max-count|after-context|before-context|context|include|exclude|exclude-from|exclude-dir|label|color|colour|binary-files)$")) then .skip = 1
      elif ($argv[$k] | startswith("--")) then .
      elif ($argv[$k] | test("^-[a-zA-Z0-9]+$")) then
        # Scan short flags until a value-taking flag (e, f, m, A, B, C) consumes the rest of the cluster
        ($argv[$k][1:]) as $fl |
        (reduce range(0; $fl | length) as $j ({endc: false, r: false};
          if .endc or .r then .
          else ($fl[$j:$j+1]) as $c |
            if ($c == "r" or $c == "R" or $c == "d") then .r = true
            elif ($c == "e" or $c == "f" or $c == "m" or $c == "A" or $c == "B" or $c == "C") then .endc = true
            else . end
          end)) as $res |
        if $res.r then .hit = true
        elif ($res.endc | not) and ($fl | test("[efmABC]$")) then .skip = 1
        elif $res.endc and (($fl | test("^[a-zA-Z0-9]*[efmABC]$"))) then .skip = 1
        else . end
      else . end) | .hit);

  # Scan an rg argv for -., -u, --hidden, --unrestricted, --no-ignore*
  def rg_is_unrestricted($argv):
    (reduce range(1; $argv | length) as $k ({skip: 0, stop: false, hit: false};
      if .hit or .stop then .
      elif .skip > 0 then .skip -= 1
      elif $argv[$k] == "--" then .stop = true
      elif ($argv[$k] | test("^--(hidden|unrestricted|no-ignore)")) then .hit = true
      elif ($argv[$k] | test("^--(regexp|file|glob|iglob|type|type-not|type-add|type-clear|max-count|after-context|before-context|context|threads|max-columns|replace|color|colors|encoding|ignore-file|pre|pre-glob|sort|sortr|path-separator|field-match-separator|hostname-bin|dfa-size-limit|regex-size-limit)$")) then .skip = 1
      elif ($argv[$k] | startswith("--")) then .
      elif ($argv[$k] | test("^-[^. ]+$")) or ($argv[$k] | test("^-[a-zA-Z0-9.]*$")) then
        if ($argv[$k] | startswith("-")) and ($argv[$k] != "-") then
          ($argv[$k][1:]) as $fl |
          (reduce range(0; $fl | length) as $j ({endc: false, bad: false};
            if .endc or .bad then .
            else ($fl[$j:$j+1]) as $c |
              if ($c == "." or $c == "u") then .bad = true
              elif ($c == "e" or $c == "f" or $c == "g" or $c == "t" or $c == "T" or $c == "m" or $c == "A" or $c == "B" or $c == "C" or $c == "j" or $c == "M" or $c == "r") then .endc = true
              else . end
            end)) as $res |
          if $res.bad then .hit = true
          elif ($fl | test("^[a-zA-Z0-9]*[efgtTmABCjMr]$")) and ($res.endc or ($fl | test("[efgtTmABCjMr]$"))) then .skip = 1
          else . end
        else . end
      else . end) | .hit);

  # Check find -exec/-execdir/-ok/-okdir invoking a file reader
  def find_exec_reader($argv):
    (reduce range(1; $argv | length) as $k ({hit: null};
      if .hit != null then .
      elif ($argv[$k] | test("^-(exec|execdir|ok|okdir)$")) then
        (strip_prefixes($argv[$k+1:])) as $inner |
        if ($inner | length) > 0 and ($inner[0] | base_name | is_file_reader) then
          .hit = ($argv[$k] + " " + ($inner[0] | base_name))
        else . end
      else . end) | .hit);

  # Check xargs invoking a file reader
  def xargs_reader($argv):
    xargs_inner($argv) as $inner |
    if ($inner | length) > 0 and ($inner[0] | base_name | is_file_reader) then
      ($inner[0] | base_name)
    else null end;

  # Detect recursive searches / file-reader pipelines (deny reason must suggest git grep)
  def search_block($sub):
    if ($sub.argv | length) == 0 then null
    else
      $sub.base as $b |
      if ($b == "rgrep" or $b == "ack" or $b == "ag") then
        "คำสั่งค้นทั้งโฟลเดอร์ \($b)"
      elif ($b == "grep" or $b == "egrep" or $b == "fgrep") and grep_is_recursive($sub.argv) then
        "คำสั่งค้นทั้งโฟลเดอร์ \($b) แบบ recursive"
      elif $b == "rg" and rg_is_unrestricted($sub.argv) then
        "คำสั่ง rg ที่ไม่เคารพ .gitignore หรืออ่านไฟล์ซ่อน"
      elif $b == "git" then
        (strip_git_opts($sub.argv)) as $ga |
        if ($ga | length) >= 2 and $ga[1] == "grep" and ($ga[2:] | any(. == "--no-index" or . == "--no-exclude-standard")) then
          "คำสั่ง git grep --no-index/--no-exclude-standard"
        else null end
      elif $b == "find" then
        (find_exec_reader($sub.argv)) as $fr |
        if $fr != null then "คำสั่ง find \($fr)" else null end
      elif $b == "xargs" then
        (xargs_reader($sub.argv)) as $xr |
        if $xr != null then "คำสั่ง xargs \($xr)" else null end
      else null end
    end;

  # Safe-command exemption (disabled when xargs appears anywhere in CommandLine)
  def is_safe_cmd($sub):
    if ($sub.argv | length) == 0 then true
    elif ($sub.base | test("^(ls|test|\\[|echo|printf|stat|touch|chmod)$")) then true
    elif $sub.base == "git" then
      (strip_git_opts($sub.argv)) as $ga |
      ($ga | length) >= 2 and ($ga[1] | test("^(add|rm|check-ignore|commit|status|ls-files)$"))
      and (($ga[1] == "commit" and ($ga[2:] | any(test("^(-[a-zA-Z]*[Ft]$|-[Ft].|--file(=|$)|--template(=|$))")))) | not)
    else false end;

  # Options of the search tools: short flags without and with a value, long ones the same way
  def search_spec($tool):
    if $tool == "grep" then
      {noval: "ivwxclLnHhoqsaIEFGPzZbTrRUy0123456789", val: "efmABCdD",
       lnoval: ["ignore-case", "line-number", "invert-match", "word-regexp", "line-regexp", "count", "files-with-matches",
                "files-without-match", "with-filename", "no-filename", "only-matching", "quiet", "silent", "extended-regexp",
                "fixed-strings", "perl-regexp", "basic-regexp", "no-messages", "byte-offset", "null", "text", "color", "colour"],
       lval: ["include", "exclude", "exclude-dir", "max-count", "after-context", "before-context", "context", "label", "binary-files"]}
    elif $tool == "rg" then
      {noval: "isSnNlvwxcoqHIFazPUpLbh0", val: "efgtTmABCjMrEd",
       lnoval: ["ignore-case", "smart-case", "case-sensitive", "line-number", "no-line-number", "invert-match", "word-regexp",
                "line-regexp", "count", "files-with-matches", "files-without-match", "with-filename", "no-filename",
                "only-matching", "quiet", "fixed-strings", "pcre2", "multiline", "json", "no-heading", "heading", "column",
                "vimgrep", "stats", "trim"],
       lval: ["glob", "iglob", "type", "type-not", "max-count", "after-context", "before-context", "context", "max-depth",
              "color", "colors", "sort", "sortr", "replace", "max-columns"]}
    else
      {noval: "inlLcwvIaEFGPpqhHoz0123456789", val: "efmABC",
       lnoval: ["cached", "no-color", "color", "line-number", "ignore-case", "files-with-matches", "name-only",
                "files-without-match", "count", "word-regexp", "invert-match", "fixed-strings", "extended-regexp",
                "perl-regexp", "basic-regexp", "untracked", "recurse-submodules", "heading", "break", "show-function",
                "function-context", "quiet", "only-matching", "column", "and", "or", "not", "all-match"],
       lval: ["max-depth", "threads", "context", "after-context", "before-context", "max-count"]}
    end;

  # argv indexes that are certainly search words. Anything unsure (an unknown option, an unquoted wildcard, variable or
  # substitution at or before the word) gives none, and every word is then checked as a file name.
  def pattern_indexes($argv; $globs; $start; $tool):
    search_spec($tool) as $spec |
    (reduce range($start; $argv | length) as $k ({take: null, idx: [], pos: null, has_e: false, bail: false, dd: false};
      $argv[$k] as $a |
      if .bail then .
      elif .take != null then (if .take == "e" then .idx += [$k] else . end) | .take = null
      elif .dd then (if .pos == null and $tool != "git" then .pos = $k else . end)
      elif $a == "--" then .dd = true
      elif ($a | startswith("--")) then
        ($a | sub("=.*$"; "") | .[2:]) as $n | ($a | contains("=")) as $eq |
        if $n == "regexp" then .has_e = true | (if $eq then .idx += [$k] else .take = "e" end)
        elif $n == "file" then .has_e = true | (if $eq then . else .take = "v" end)
        elif any($spec.lnoval[]; . == $n) then .
        elif any($spec.lval[]; . == $n) then (if $eq then . else .take = "v" end)
        else .bail = true end
      elif ($a | startswith("-")) and $a != "-" then
        ($a[1:]) as $fl |
        (reduce range(0; $fl | length) as $j ({st: ., done: false};
          $fl[$j:$j+1] as $c |
          if .done or .st.bail then .
          elif ($spec.val | contains($c)) then
            .done = true
            | (if $c == "e" or $c == "f" then .st.has_e = true else . end)
            | (if $j + 1 < ($fl | length) then (if $c == "e" then .st.idx += [$k] else . end)
               else .st.take = (if $c == "e" then "e" else "v" end) end)
          elif ($spec.noval | contains($c)) then .
          else .st.bail = true end) | .st)
      elif .pos == null then .pos = $k
      else . end)) as $r |
    if $r.bail then []
    else
      ($r.idx + (if $r.has_e or $r.pos == null then [] else [$r.pos] end))
      | map(. as $i | select(any($argv[$start:$i+1][]; . as $w | any($globs[]; . == $w)) | not))
    end;

  def search_words($sub):
    if $sub.base == "grep" then
      pattern_indexes($sub.argv; $sub.globs; 1; "grep")
    elif $sub.base == "rg" then pattern_indexes($sub.argv; $sub.globs; 1; "rg")
    elif $sub.base == "git" then
      (strip_git_opts($sub.argv)) as $ga |
      if ($ga | length) >= 2 and $ga[1] == "grep" then
        # indexes are into the stripped argv; shift them back past the global options
        (($sub.argv | length) - ($ga | length)) as $off |
        pattern_indexes($ga; $sub.globs; 2; "git") | map(. + $off)
      else [] end
    else [] end;

  # Collect candidate path strings from non-exempt argv tokens (skipping --env-file values)
  def token_candidates($argv; $words):
    (reduce range(1; $argv | length) as $k ({skip: false, toks: []};
      if any($words[]; . == $k) then .
      elif .skip then .skip = false
      elif $argv[$k] == "--env-file" then .skip = true
      elif ($argv[$k] | startswith("--env-file=")) then .
      else .toks += [$argv[$k]] end) | .toks) as $toks |
    [ $toks[] as $t |
      $t,
      (if ($t | contains("=")) then ($t | sub("^[^=]*="; "")) else empty end),
      (if ($t | contains(":")) then ($t | sub("^[^:]*:"; "")), ($t | sub("^.*:"; "")) else empty end),
      (if ($t | test("^-[a-zA-Z].+")) then $t[2:] else empty end)
    ]
    | map(., (if test("^[@<]") then (.[1:] | sub(";.*$"; "")) else empty end),
          (if ($argv[0] | base_name) == "curl" and test("@") then (sub("^[^@]*@"; "") | sub(";.*$"; "")) else empty end))
    | map(select(length > 0)) | unique;

  ($s[0].permissions.deny // []) | map(select(type == "string")) as $deny |
  ($deny | any(. == "Bash")) as $bare_bash |
  ($deny | any(. == "Edit" or . == "Write" or . == "MultiEdit")) as $bare_edit |
  ($deny | any(. == "Read")) as $bare_read |
  ($deny | map(select(test("^Bash\\(.*\\)$")) | {raw: .} + (sub("^Bash\\("; "") | sub("\\)$"; "") | bash_rule_to_re))) as $bash_rules |
  (collect_all_subcmds($cmd)) as $subs |
  ($subs | any(.base == "xargs")) as $has_xargs |
  # output of a substitution, xargs or parallel can name files, so a search word is then checked like any other word
  ($has_xargs or ($subs | any(.base == "parallel")) or ($cmd | test("\\$\\(|`"))) as $names_flow |
  (reduce $subs[] as $sub (null;
    if . != null then .
    else
      ([$sub.raw] +
       (if ($sub.argv | length) > 0 then
          [($sub.argv | join(" ")),
           (([$sub.base] + $sub.argv[1:]) | join(" "))] +
          (if $sub.base == "git" then [(strip_git_opts($sub.argv) | join(" "))] else [] end)
        else [] end)) | unique as $cands |
      reduce $cands[] as $c (null;
        if . != null then . else matches_bash($c; $bash_rules) end)
    end)) as $bash_hit |
  (reduce $subs[] as $sub (null;
    if . != null then . else search_block($sub) end)) as $search_hit |
  {
    bare_bash: $bare_bash,
    bare_edit: $bare_edit,
    bare_read: $bare_read,
    bash_hit: $bash_hit,
    search_hit: $search_hit,
    out_redirs: ($subs | map(.out_redirs[]) | unique),
    in_redirs: ($subs | map(.in_redirs[]) | unique),
    read_cands: (
      [ $subs[] as $sub |
        if $has_xargs or (is_safe_cmd($sub) | not) then token_candidates($sub.argv; if $names_flow then [] else search_words($sub) end)[] else empty end
      ] | unique
    )
  }
') || deny "int-guard: วิเคราะห์คำสั่ง run_command ไม่ได้"

if [ "$(jq -r '.bare_bash' <<<"$analysis")" = "true" ]; then
  deny "int-guard: ถูกห้ามตามกฎ Bash ใน .claude/settings.json"
fi

BASH_HIT=$(jq -r '.bash_hit // empty' <<<"$analysis")
if [ -n "$BASH_HIT" ]; then
  deny "int-guard: ถูกห้ามตามกฎ $BASH_HIT ใน .claude/settings.json"
fi

SEARCH_HIT=$(jq -r '.search_hit // empty' <<<"$analysis")
if [ -n "$SEARCH_HIT" ]; then
  deny "int-guard: บล็อก${SEARCH_HIT} เพราะอาจอ่านโดน .env ให้ใช้ git grep แทน (--untracked ใช้ได้เพราะยังเคารพ .gitignore)"
fi

# Check output redirection targets against Edit/Write/MultiEdit deny rules
OUT_COUNT=$(jq '.out_redirs | length' <<<"$analysis")
if [ "$OUT_COUNT" -gt 0 ]; then
  if [ "$(jq -r '.bare_edit' <<<"$analysis")" = "true" ]; then
    deny "int-guard: ถูกห้ามตามกฎ Edit/Write ใน .claude/settings.json"
  fi
  while IFS= read -r target; do
    [ -n "$target" ] || continue
    check_path_or_deny "edit" "$target"
  done < <(jq -r '.out_redirs[]' <<<"$analysis")
fi

# Helper: check a candidate path directly and (if it contains glob chars) via safe expansion in HOOK_CWD
check_read_cand_or_deny() {
  local cand=$1
  check_path_or_deny "read" "$cand"
  case "$cand" in
    *'*'*|*'?'*|*'['*)
      local expanded
      expanded=$(
        cd "$HOOK_CWD" 2>/dev/null || exit 0
        shopt -s nullglob globstar 2>/dev/null || true
        IFS=''
        # shellcheck disable=SC2086  # intentional pathname expansion without eval or word splitting
        for m in $cand; do
          printf '%s\n' "$m"
        done
      )
      if [ -n "$expanded" ]; then
        while IFS= read -r m; do
          [ -n "$m" ] || continue
          check_path_or_deny "read" "$m"
        done <<< "$expanded"
      fi
      ;;
  esac
}

# Check input redirection targets (< always checked, never exempt)
IN_COUNT=$(jq '.in_redirs | length' <<<"$analysis")
if [ "$IN_COUNT" -gt 0 ]; then
  if [ "$(jq -r '.bare_read' <<<"$analysis")" = "true" ]; then
    deny "int-guard: ถูกห้ามตามกฎ Read ใน .claude/settings.json"
  fi
  while IFS= read -r target; do
    [ -n "$target" ] || continue
    check_read_cand_or_deny "$target"
  done < <(jq -r '.in_redirs[]' <<<"$analysis")
fi

# Check shell command argument candidates against Read deny rules (with glob expansion)
READ_CAND_COUNT=$(jq '.read_cands | length' <<<"$analysis")
if [ "$READ_CAND_COUNT" -gt 0 ]; then
  if [ "$(jq -r '.bare_read' <<<"$analysis")" = "true" ]; then
    deny "int-guard: ถูกห้ามตามกฎ Read ใน .claude/settings.json"
  fi
  while IFS= read -r cand; do
    [ -n "$cand" ] || continue
    check_read_cand_or_deny "$cand"
  done < <(jq -r '.read_cands[]' <<<"$analysis")
fi

allow
