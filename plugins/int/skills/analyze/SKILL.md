---
description: ให้ agent ที่อ่านอย่างเดียวตรวจว่า prd, plan และ story สอดคล้องกัน แก้จนไม่มี CRITICAL/HIGH แล้วขอ Gate 1 (งาน M/L) เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:analyze เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
---

# /int:analyze

อาร์กิวเมนต์: $ARGUMENTS

## เลือก plan

อาร์กิวเมนต์เป็น path หรือ slug ให้ใช้ไฟล์นั้น ไม่ใส่ให้ใช้ `.claude/plans/*.plan.md` (ไม่รวม `completed/`) ที่สถานะไม่ใช่ `done` มีหลายไฟล์ให้เลือกแบบ A/B/C

## เงื่อนไขก่อนเริ่ม

- `สถานะ:` ต้องเป็น `draft` และมี `## Requirements` ไม่ใช่: บอกขั้นที่ถูกตาม "รู้ขั้นจากไฟล์" ใน `.claude/rules/int.md` แล้วหยุด
- งาน S: ไม่มีขั้นนี้

## 1. ส่งให้ agent Plan

เรียก agent Plan ด้วย `model: "sonnet"` (ไม่มี Edit/Write จึงแก้ไฟล์ไม่ได้) ด้วย brief analyze ใน `.claude/rules/agents.md` หัวข้อ "Brief ตายตัว" ตามตัวอักษร พร้อม path ของ plan, PRD (ถ้ามี) และ `int.md` ห้ามส่งข้อสรุปที่อยากให้ยืนยัน ห้ามตรวจเองแทน

path ของ `int.md`: ปกติ `.claude/rules/int.md` ถ้าบรรทัด `int-dev:` ใน `AGENTS.md` ไม่ตรงกับ `version` ใน `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json` (เช่น ระหว่างรับ int หรืออัปเกรด) ใช้ `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/int.md` แทน เพราะไฟล์ของ repo ยังเป็นรุ่นเก่า

## 2. แก้

- แสดงตาราง findings ตามที่ได้ (ID, ระดับ, ตำแหน่ง, สรุป, วิธีแก้)
- ป้าย `[NEEDS CLARIFICATION: …]` ที่ค้างเป็น HIGH เสมอ: ถามเจ้าของตาม "รูปแบบการถาม" (ไม่เกิน 5 ข้อ) แล้วเขียนคำตอบแทนป้าย ห้ามเดาเอง
- CRITICAL หรือ HIGH อื่น: session หลักแก้ plan (หรือ PRD) แล้วส่ง agent Plan ตรวจใหม่ จนไม่เหลือ ถ้าแก้ต้องเปลี่ยน scope หรือ requirement ให้ถามเจ้าของตาม "รูปแบบการถาม" ก่อน
- ไม่มี CRITICAL/HIGH แล้ว: เขียน `Analyze: สะอาด <วันที่>` ใต้ `## Gate 1 questions` แล้ว commit (`docs(plan): <slug> analyze`)

## 3. Gate 1

แสดง: path ของ plan, ขนาด, Requirements, story, Constitution check, findings MEDIUM/LOW ที่เหลือ และ Gate 1 questions (ทีละข้อ A/B/C + ข้อที่แนะนำ) ใน Orca ส่งผ่าน `orca orchestration ask`

**หยุดรอเจ้าของ** ห้ามเขียนโค้ด

เจ้าของอนุมัติ (ในแชทหรือผ่าน coordinator): แก้บรรทัดหัวเป็น `สถานะ: approved` ใส่ `อนุมัติโดย: <ชื่อ> <วันที่>` บันทึกคำตอบใต้ `### คำตอบ Gate 1` แล้ว commit (`docs(plan): Gate 1 approved by <ชื่อ>`) เจ้าของขอแก้: ลบบรรทัด `Analyze: สะอาด` แก้ plan แล้วรัน `/int:analyze` ใหม่ (plan ที่แก้หลังสะอาดต้อง analyze ใหม่เสมอ) เจ้าของติแค่หน้าตา mockup: ส่งคำติตรงตัวให้ `mockup-builder` แก้ (ไม่แก้ใน session หลัก) แล้วแสดงใหม่โดยไม่ต้อง analyze ซ้ำ ถ้าคำติเพิ่มหรือเปลี่ยน user journey ถือเป็นการขอแก้ plan

## จบ

อนุมัติแล้ว บอกขั้นถัดไป: `/int:build` งาน L ให้บอกเจ้าของเปิด session ใหม่ (หรือ `/clear`) ก่อนรัน `/int:build` เพราะ build ควรเริ่มจาก plan ในไฟล์อย่างเดียว ไม่ใช่บริบทที่ค้างจากตอน plan และ analyze (1 milestone = 1 session ตาม `int.md`)
