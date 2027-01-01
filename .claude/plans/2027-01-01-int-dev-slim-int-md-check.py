#!/usr/bin/env python3
"""Check the rule table of this plan: every old int.md line has a row, every kept/moved rule is in its new file,
the step-detection list moved word for word, and sizes. Reads the draft folder, or the template once the draft is gone."""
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

size = {f: len(new[f].encode()) for f in FILES}
if size["int.md"] > 24000:
    bad.append("int.md is over 24,000 bytes")
if sum(size.values()) > len(old.encode()):
    bad.append("all four files together are larger than the old int.md")
print("\n".join(bad) or "OK")
print(len(rows), dict(collections.Counter(r[3] for r in rows)))
print("bytes: old", len(old.encode()), "new", size, "all", sum(size.values()))
sys.exit(bool(bad))
