#!/usr/bin/env python3
"""Check the rule table of this plan: every old int.md line has a row, every kept/moved rule is in its new file,
the step-detection list moved word for word, safety rules stay in int.md, heading references resolve, and sizes. Reads the draft folder, or the template once the draft is gone."""
import collections, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
NAME = os.path.join(HERE, "2027-01-01-int-dev-slim-int-md")
ROOT = os.path.dirname(os.path.dirname(HERE))
RULES = "plugins/int/templates/base/.claude/rules/"
FILES = ["int.md", "int-plan.md", "int-local.md", "int-override.md"]
new_dir = NAME + "-draft/" if os.path.isdir(NAME + "-draft") else os.path.join(ROOT, RULES)

old = subprocess.check_output(["git", "-C", ROOT, "show", "v0.37.0:" + RULES + "int.md"], text=True)
new = {f: open(os.path.join(new_dir, f), encoding="utf-8").read() for f in FILES}
new["agents.md"] = open(os.path.join(ROOT, RULES, "agents.md"), encoding="utf-8").read()
rows = [[c.strip() for c in l.strip().strip("|").split("|")]
        for l in open(NAME + "-rules.md", encoding="utf-8") if re.match(r"\| G\d+ ", l)]
bad = []
covered = {int(r[1]) for r in rows}
for n, line in enumerate(old.split("\n"), 1):
    if line.strip() and not line.startswith("#") and not re.match(r"\| (---|เฟส|ขนาด) ", line) and n not in covered:
        bad.append(f"old line {n} has no row: {line[:60]}")
for r in rows:
    if len(r) != 6 or (r[3] != "ตัด" and r[5] not in new.get(r[4], "")):
        bad.append(f"{r[0]} text not found in {r[4]}: {r[5]}")

flat = lambda s: re.sub(r"\s+", "", s.replace(" · ", ""))
steps_old = old.split("(ข้อแรกที่ตรง): ")[1].split("\n")[0]
steps_new = new["int-plan.md"].split("## รู้ขั้นจากไฟล์\n")[1].split("\n\n## ")[0].split("\n\n", 1)[1]
if flat(steps_old) != flat(re.sub(r"(?m)^ *- ", "", steps_new)):
    bad.append("step detection text differs from v0.37.0")

# prohibitions that must stay in int.md itself
SAFETY = ["ห้ามแก้ test ให้ผ่าน", "ห้าม push เข้า main", "ห้าม force push", "--no-verify", "ห้ามอ่านหรือแก้ `.env` และ secret",
          "ห้ามลดความเข้มของ lint, tsconfig, coverage threshold หรือ check", "แล้วหยุด ห้ามลองซ้ำ", "ห้ามใส่ `-v`",
          "ห้ามรัน `docker compose config`", "ไม่ใส่ secret จริงใน compose", "ใช้ข้อมูลสมมติ", "port ผูก `127.0.0.1`",
          "ต้องเป็นบริการในชุดเดียวกัน", "ไม่มี secret หรือข้อมูลส่วนบุคคลใน log", "ต้องผ่าน `/security-review`",
          "เข้า main เมื่อ PO พูดว่า \"merge\" เท่านั้น", "คนอนุมัติและกดเอง",
          "ยังไม่ merge ต้อง `/int:verify` และขอ Gate 2 ใหม่ก่อน push", "`/int:pr` ทำ `git push -u`"]
bad += [f"safety text missing in int.md: {t}" for t in SAFETY if t not in new["int.md"]]

# every heading the plugin names together with an int*.md file must exist in that file (as the template is now)
live = {f: open(p, encoding="utf-8").read() for f in FILES if os.path.exists(p := os.path.join(ROOT, RULES, f))}
heads = {f: "\n".join(l for l in t.split("\n") if l.startswith("#") or l.startswith("- รู้ขั้นจากไฟล์")) for f, t in live.items()}
refs = 0
F = r"`(?:\.claude/rules/)?(int(?:-[a-z]+)?\.md)`"
for base, _, names in os.walk(os.path.join(ROOT, "plugins/int")):
    for name in names:
        if not name.endswith((".md", ".sh")):
            continue
        path = os.path.join(base, name)
        for n, line in enumerate(open(path, encoding="utf-8", errors="ignore"), 1):
            found = [(h, f) for h, f in re.findall(r'"([^"\n]{2,40})" ใน ' + F, line)]
            found += [(h, f) for f, h in re.findall(F + r' หัวข้อ "([^"\n]{2,40})"', line)]
            for f, hs in re.findall(F + r"[^(\n]{0,40}\(หัวข้อ ([^)\n]+)\)", line):
                found += [(h.strip(), f) for h in hs.split(",")]
            for h, f in found:
                refs += 1
                if h not in heads.get(f, ""):
                    bad.append(f"{os.path.relpath(path, ROOT)}:{n} points to \"{h}\" in {f}: no such heading")

size = {f: len(new[f].encode()) for f in FILES}
if size["int.md"] > 24000:
    bad.append("int.md is over 24,000 bytes")
if sum(size.values()) > len(old.encode()):
    bad.append("all four files together are larger than the old int.md")
print("\n".join(bad) or "OK")
print(len(rows), dict(collections.Counter(r[3] for r in rows)))
print("heading references checked:", refs)
print("bytes: old", len(old.encode()), "new", size, "all", sum(size.values()))
sys.exit(bool(bad))
