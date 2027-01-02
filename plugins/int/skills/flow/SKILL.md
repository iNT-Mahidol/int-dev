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
  - Bash(bash ${CLAUDE_PLUGIN_ROOT}/skills/flow/plan-step.sh where)
  - Bash(bash ${CLAUDE_PLUGIN_ROOT}/skills/flow/plan-step.sh where *)
---

# /int:flow

อาร์กิวเมนต์: $ARGUMENTS

**อ่านอย่างเดียว** ห้ามแก้ไฟล์ ห้าม commit ห้ามเรียก command อื่น

## หา plan และขั้น

รัน `bash "${CLAUDE_PLUGIN_ROOT}/skills/flow/plan-step.sh" where <อาร์กิวเมนต์ ถ้ามี>` (path หรือ slug ของ plan) สคริปต์หา plan และขั้นตาม "รู้ขั้นจากไฟล์" แล้วรายงานผลตามที่พิมพ์ ไม่เกิน 6 บรรทัดต่อ plan เติมสิ่งที่ผิดปกติที่เห็น

สคริปต์รันไม่ได้ (exit 3): หาเองตาม "รู้ขั้นจากไฟล์" ใน `.claude/rules/int-plan.md` (repo ไม่มีไฟล์นี้ให้อ่าน `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/int-plan.md`) ตรวจบนลงล่าง ข้อแรกที่ตรงคือขั้นปัจจุบัน แล้วรายงาน plan, ขนาด, สถานะ, ขั้นพร้อมหลักฐานหนึ่งบรรทัด และ command ถัดไปหรือสิ่งที่รอเจ้าของ (ได้ขั้น converge จากกฎรุ่นเก่า ให้ตอบ `/int:verify`)
