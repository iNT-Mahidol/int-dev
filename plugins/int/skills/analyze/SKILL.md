---
description: รันสคริปต์ตรวจรูปแบบ plan แล้วให้ agent ที่อ่านอย่างเดียวตรวจเนื้อหาหนึ่งรอบ แก้ CRITICAL/HIGH รันสคริปต์ซ้ำ และขอ Gate 1 พร้อมตารางสิ่งที่แก้ (งาน M/L) เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:analyze เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
allowed-tools:
  - Bash(bash ${CLAUDE_PLUGIN_ROOT}/skills/analyze/plan-check.sh *)
---

# /int:analyze

อาร์กิวเมนต์: $ARGUMENTS

## เลือก plan

รัน `bash "${CLAUDE_PLUGIN_ROOT}/skills/flow/plan-step.sh" where <อาร์กิวเมนต์ ถ้ามี>` ได้ plan (อาร์กิวเมนต์คือ path หรือ slug), ขนาด, สถานะ และขั้นของงาน หลาย plan ให้เลือกแบบ A/B/C สคริปต์รันไม่ได้ให้หาเองใน `.claude/plans/` (ไม่รวม `completed/`, ไม่รวมที่ `done`) ตาม "รู้ขั้นจากไฟล์" ใน `.claude/rules/int-plan.md`

## เงื่อนไขก่อนเริ่ม

- `สถานะ:` ต้องเป็น `draft` และมี `## Requirements` ไม่ใช่: บอก ขั้นและ command ตามผลของสคริปต์แล้วหยุด
- plan `draft` ที่มี `Analyze: สะอาด` อยู่แล้ว: รอ Gate 1 ต่อได้ ไม่ต้องตรวจใหม่ เว้นแต่เจ้าของขอแก้
- งาน S: ไม่มีขั้นนี้

## 1. รันสคริปต์ตรวจรูปแบบ

รัน `bash "${CLAUDE_PLUGIN_ROOT}/skills/analyze/plan-check.sh" "<path ของ plan>"` (ไม่ใช้ agent)

- มี `FAIL`: session หลักแก้ plan แล้วรันสคริปต์ซ้ำจน exit 0 ป้าย `[NEEDS CLARIFICATION: …]` ที่ค้างหรือการแก้ที่เปลี่ยน scope หรือ requirement ต้องถามเจ้าของตาม "รูปแบบการถาม" ก่อน
- จด `WARN` ทั้งหมดไว้แสดงที่ Gate 1

## 2. ส่งให้ agent Plan หนึ่งครั้ง

เรียก agent Plan ด้วย `model: "sonnet"` (ไม่มี Edit/Write จึงแก้ไฟล์ไม่ได้) **หนึ่งครั้ง** เพื่อตรวจเฉพาะเนื้อหา อ่าน brief analyze จาก `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/agents.md` หัวข้อ "Brief ตายตัว" **เสมอ** (ไม่เทียบเลข version) แล้วส่งบรรทัด `> override:` ที่เกี่ยวกับ analyze ใน `.claude/rules/agents.md` ของ repo ไปด้วย พร้อม path ของ plan, PRD (ถ้ามี), `int.md` และ `int-plan.md` ห้ามส่งข้อสรุปที่อยากให้ยืนยัน ห้ามตรวจเองแทน

path ของ `int.md` กับ `int-plan.md`: ปกติใน `.claude/rules/` ถ้าบรรทัด `int-dev:` ใน `AGENTS.md` ไม่ตรงกับ `version` ใน `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json` (เช่น ระหว่างรับ int หรืออัปเกรด) ใช้ทั้งสองไฟล์จาก `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/` แทน เพราะไฟล์ของ repo ยังเป็นรุ่นเก่า

## 3. แก้ CRITICAL/HIGH แล้วรันสคริปต์ซ้ำ

- แสดงตาราง findings ตามที่ได้ (ID, ระดับ, ตำแหน่ง, สรุป, วิธีแก้)
- CRITICAL หรือ HIGH: session หลักแก้ plan (หรือ PRD) ทุกข้อ ถ้าแก้ต้องเปลี่ยน scope หรือ requirement ให้ถามเจ้าของตาม "รูปแบบการถาม" ก่อน
- แก้เสร็จรัน `plan-check.sh` ซ้ำจนไม่มี `FAIL` **ห้ามเรียก agent Plan ซ้ำ**เพื่อยืนยันการแก้
- เขียนใต้ `## Gate 1 questions`: บรรทัด `Analyze: สะอาด <วันที่>` และตาราง `### สิ่งที่แก้หลัง analyze` หนึ่งแถวต่อข้อ CRITICAL/HIGH ที่ agent เจอ มีช่อง `เจออะไร | แก้เป็นอะไร | อยู่ตรงไหน` (ไม่มีข้อให้แก้เขียน "ไม่มี" ข้อที่สคริปต์เจอไม่ต้องลงตาราง เพราะสคริปต์ยืนยันเองแล้ว) แล้ว commit (`docs(plan): <slug> analyze`)

## 4. Gate 1

แสดง: path ของ plan, ขนาด, Requirements, story, Constitution check, ตาราง `### สิ่งที่แก้หลัง analyze`, `WARN` จากสคริปต์, findings MEDIUM/LOW ที่เหลือ และ Gate 1 questions (ทีละข้อ A/B/C + ข้อที่แนะนำ) ใน Orca ส่งผ่าน `orca orchestration ask` การอนุมัติของเจ้าของคือการยืนยันว่าแก้ข้อจาก analyze ถูกแล้ว

**หยุดรอเจ้าของ** ห้ามเขียนโค้ด

เจ้าของอนุมัติ (ในแชทหรือผ่าน coordinator): แก้บรรทัดหัวเป็น `สถานะ: approved` ใส่ `อนุมัติโดย: <ชื่อ> <วันที่>` บันทึกคำตอบใต้ `### คำตอบ Gate 1` แล้ว commit (`docs(plan): Gate 1 approved by <ชื่อ>`)

เจ้าของขอแก้ plan หลังจากนั้น (รวม plan ที่ `approved` แล้วแต่ต้องมี R# ใหม่ โดยกลับเป็น `draft` ก่อน): ลบบรรทัด `Analyze: สะอาด` แก้ แล้วรัน `plan-check.sh` ทุกครั้ง เรียก agent Plan อีกหนึ่งครั้ง**เฉพาะเมื่อ** `git diff` ของ plan หรือ PRD เปลี่ยน `## Intent`, AC# ของ PRD, `## Requirements`, `## ผลกระทบต่อ data model` หรือ `## ระดับข้อมูล` (รวมการใส่หรือถอนชื่อสองหัวข้อนี้ใน `ไม่เกี่ยว:`) ผ่านแล้วเขียนบรรทัด `Analyze: สะอาด <วันที่>` ใหม่ เพิ่มแถวในตาราง `### สิ่งที่แก้หลัง analyze` และแสดง Gate 1 ใหม่

เจ้าของติแค่หน้าตา mockup: ส่งคำติตรงตัวให้ `mockup-builder` แก้ (ไม่แก้ใน session หลัก) แล้วแสดงใหม่โดยไม่ต้อง analyze ซ้ำ ถ้าคำติเพิ่มหรือเปลี่ยน user journey ถือเป็นการขอแก้ plan

## จบ

อนุมัติแล้ว บอกขั้นถัดไป: `/int:build` งาน L ให้บอกเจ้าของเปิด session ใหม่ (หรือ `/clear`) ก่อนรัน `/int:build` เพราะ build ควรเริ่มจาก plan ในไฟล์อย่างเดียว ไม่ใช่บริบทที่ค้างจากตอน plan และ analyze (1 milestone = 1 session ตาม `int.md`)
