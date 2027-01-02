---
description: บอกว่างานอยู่ขั้นไหนของ SDLC แบบ INT และควรเรียก command ไหนต่อ อ่านอย่างเดียว ไม่ลงมือ เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:flow เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(git branch --show-current)
  - Bash(git rev-parse *)
  - Bash(git log --oneline *)
  - Bash(git tag --list *)
  - Bash(git status)
  - Bash(gh pr view *)
---

# /int:flow

อาร์กิวเมนต์: $ARGUMENTS

**อ่านอย่างเดียว** ห้ามแก้ไฟล์ ห้าม commit ห้ามเรียก command อื่น

## 1. หา plan

อาร์กิวเมนต์เป็น path หรือ slug ให้ใช้ไฟล์นั้น ไม่ใส่ให้ใช้ plan ที่ถูกเพิ่มหรือแก้ใน `git log --oneline <base>..HEAD -- .claude/plans` ไม่มีให้ดู `.claude/plans/*.plan.md` (ไม่รวม `completed/`) ที่สถานะไม่ใช่ `done` หลายไฟล์ให้รายงานทุกไฟล์ อยู่บน branch งานและไม่มี plan ของ branch นี้ = งาน S ยกเว้น `git diff --name-only <base>...HEAD` มีไฟล์ `.md` นอก `.claude/plans/` ที่ชื่อมี `plan`, `spec` หรือ `prd` (ไม่สนตัวพิมพ์): ไม่เดาว่าเป็นงาน S ให้รายงานว่า "อาจมี plan นอก `.claude/plans/` (<ไฟล์>) INT อ่าน plan จาก `.claude/plans/` เท่านั้น ย้ายมาตาม TEMPLATE หรือยืนยันว่าเป็นงาน S" แล้วหยุดโดยไม่แนะนำ command

branch ขึ้นต้น `release/`: ไม่หา plan รายงานสถานะ release จาก `gh pr view --json state,url` และ `git tag --list 'v*'` (ยังไม่มี PR หรือ merged แล้วยังไม่มี tag → `/int:release`, PR เปิดอยู่ → รอเจ้าของ merge, มี tag แล้ว → done)

## 2. หาขั้น

ใช้ "รู้ขั้นจากไฟล์" ใน `.claude/rules/int-plan.md` (repo ไม่มีไฟล์นี้ให้อ่าน `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/int-plan.md`) ตรวจบนลงล่าง ข้อแรกที่ตรงคือขั้นปัจจุบัน ข้อมูลที่ใช้:

- บรรทัด `สถานะ:` และ `ขนาด:` ของ plan
- มีหัวข้อ `## Intent`, `## Clarify`, `## Requirements` หรือไม่ และมีป้าย `[NEEDS CLARIFICATION: …]` ค้างหรือไม่
- บรรทัด `Analyze: สะอาด` ใต้ `## Gate 1 questions`
- story `- [ ]` / `- [x]` / `- [!]` และบรรทัด `T-M<n>` ของ milestone ปัจจุบัน (milestone แรกที่ `G2-M<n>` ยังไม่ติ๊ก) `- [!]` นับเป็นยังไม่ครบ
- `## Converge <n> (M<k>)` ของ milestone มี story `C<n>` ค้างหรือไม่ (ถ้าอ่านกฎรุ่นเก่าใน repo แล้วได้ขั้น converge หรือ `/int:converge` ให้ตอบ `/int:verify` แทน)
- งาน S (ไม่มี plan): branch งานมี commit นำหน้า `<base>` หรือไม่ และมี commit ที่ subject ขึ้นต้น `test:` หรือไม่ (`git log --oneline <base>..HEAD`)
- ชื่อ branch ขึ้นต้น `release/` หรือไม่ (`git branch --show-current`)
- PR: `gh pr view --json state,url` (ไม่มี `gh` หรือไม่ได้ login ให้เขียนว่า "ตรวจ PR ไม่ได้")

## 3. รายงาน

ไม่เกิน 6 บรรทัดต่อ plan:

- plan, ขนาด, สถานะ
- ขั้นปัจจุบัน และเหตุผลหนึ่งบรรทัด (หลักฐานจากไฟล์ เช่น `S3` ยังไม่ติ๊ก)
- command ที่ควรเรียกต่อ หรือ "รอเจ้าของ: Gate 1 / ตรวจโค้ดแล้วสั่ง test / Gate 2 / merge / ปลด BLOCKED" (`G2-M<n>` ยังไม่ติ๊กหลัง verify แปลว่ารอ Gate 2 หรือเจ้าของผ่านแล้วแต่ยังไม่รัน `/int:pr`)
- สิ่งที่ผิดปกติ เช่น plan ไม่มีบรรทัด `สถานะ:` (แนะนำ `/int:doctor`)
