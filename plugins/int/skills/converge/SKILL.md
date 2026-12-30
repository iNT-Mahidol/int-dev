---
description: ให้ agent ที่อ่านอย่างเดียวเทียบ diff กับ story ใน plan แล้วต่อท้าย story ที่ขาด (ต่อท้ายได้อย่างเดียว งาน M/L) เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:converge เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
---

# /int:converge

อาร์กิวเมนต์: $ARGUMENTS

## เลือก plan

อาร์กิวเมนต์เป็น path หรือ slug ให้ใช้ไฟล์นั้น ไม่ใส่ให้ใช้ `.claude/plans/*.plan.md` (ไม่รวม `completed/`) ที่สถานะไม่ใช่ `done` มีหลายไฟล์ให้เลือกแบบ A/B/C อยู่บน branch งานและไม่มีไฟล์ plan ที่ถูกเพิ่มหรือแก้ใน `git log <base>..HEAD -- .claude/plans` = งาน S (plan เก่าที่ค้างใน repo ไม่นับ)

## เงื่อนไขก่อนเริ่ม

ทำได้เมื่อ plan (M/L) เป็น `approved` และ story กับ `T-M<n>` ของ milestone ปัจจุบันติ๊กครบ (`- [!]` ยังไม่ครบ) งาน S ไม่มีขั้นนี้ นอกนั้นบอก command ที่ถูกตาม "รู้ขั้นจากไฟล์" ใน `.claude/rules/int.md` แล้วหยุด

## 1. ส่งให้ agent Plan

เรียก agent Plan ด้วย `model: "sonnet"` (แก้ไฟล์ไม่ได้) ด้วย brief converge ใน `.claude/rules/agents.md` หัวข้อ "Brief ตายตัว" ตามตัวอักษร พร้อม path ของ plan และ milestone ที่ตรวจ ห้ามส่งข้อสรุปที่อยากให้ยืนยัน ห้ามตรวจเองแทน

## 2. ต่อท้าย plan

session หลักเป็นคนเขียน ต่อท้ายไฟล์ได้อย่างเดียว ห้ามแก้หรือลบบรรทัดเดิม:

- ขาด: หัวข้อ `## Converge <n> (M<k>)` แล้ว story `- [ ] **C<n> <ชื่อ>** (R#) ทดสอบแยก: …` เลข `C` ต่อจากเดิม
- ครบ: หัวข้อ `## Converge <n> (M<k>)` แล้วบรรทัด `ครบ <วันที่>`
- story ที่ต้องมี R# ใหม่ (ไม่อยู่ใน Requirements): ไม่ต่อท้าย หยุดแล้วบอกเจ้าของว่าต้องแก้ plan และขอ Gate 1 ใหม่ (`/int:analyze`)

commit (`docs(plan): <slug> converge <n>`)

## จบ

ขาด → `/int:build` (ทำโค้ดของ `C<n>` เจ้าของตรวจและสั่ง test แล้วจึง converge ใหม่), ครบ → `/int:verify` story ที่เพิ่มแสดงที่ Gate 2
