---
description: ลงมือทีละ story แบบ test ก่อน รันคำสั่งตรวจ commit แล้วติ๊ก story ใน plan (หลัง Gate 1 หรืองาน S) เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:build เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
---

# /int:build

อาร์กิวเมนต์: $ARGUMENTS

## เลือก plan

อาร์กิวเมนต์เป็น path หรือ slug ให้ใช้ไฟล์นั้น ไม่ใส่ให้ใช้ `.claude/plans/*.plan.md` (ไม่รวม `completed/`) ที่สถานะไม่ใช่ `done` มีหลายไฟล์ให้เลือกแบบ A/B/C อยู่บน branch งานและไม่มีไฟล์ plan ที่ถูกเพิ่มหรือแก้ใน `git log <base>..HEAD -- .claude/plans` = งาน S (plan เก่าที่ค้างใน repo ไม่นับ)

## เงื่อนไขก่อนเริ่ม

ทำได้เมื่อ plan เป็น `สถานะ: approved` และมี story `- [ ]` ค้าง หรือเป็นงาน S บน branch งาน นอกนั้น (เช่น `draft` ยังไม่ผ่าน Gate 1) บอก command ที่ถูกตาม "รู้ขั้นจากไฟล์" ใน `.claude/rules/int.md` แล้วหยุด ห้ามเขียนโค้ดก่อน Gate 1 ห้ามทำบน main

## ทีละ story

milestone ปัจจุบัน = milestone แรกที่ `G2-M<n>` ยังไม่ติ๊ก ทำ story ที่ยังไม่ติ๊กของ milestone นั้นตามลำดับ: story ใต้หัวข้อ milestone ก่อน แล้วจึง story `C<n>` ใต้ `## Converge … (M<n>)` ของ milestone เดียวกัน (อยู่ท้ายไฟล์) ห้ามข้ามไป milestone ถัดไปขณะที่ยังมี `C<n>` ค้าง

1. อ่าน story, R# ที่โยง, "ทดสอบแยก:" และบรรทัดย่อย `ไฟล์:`/`ตาม:`/`ไม่ทำ:` (plan เก่าอาจไม่มี)
2. เขียน test ก่อนตามตาราง "Test ก่อน ตามชนิดงาน" ของ stack รันให้เห็นว่า fail ด้วยเหตุที่คาด แล้วเขียนโค้ดเท่าที่ทำให้ผ่าน พังแบบไม่รู้สาเหตุ: ทำให้พังซ้ำได้ อ่าน error จริง ตั้งสมมติฐานทีละข้อ แก้ที่ root cause build พัง ส่ง general-purpose ตาม `.claude/rules/agents.md`
3. รัน Check, Test, Build จาก `AGENTS.md` ต้องผ่านทั้งหมด test fail ให้แก้โค้ด ห้ามแก้หรือลบ test ห้ามลดความเข้มของ check
4. commit หนึ่ง story ใส่ story id ใน subject (`feat: S3 <สรุป>`) git hook ต้องผ่าน ห้าม `--no-verify`
5. ติ๊ก story เป็น `- [x]` หลัง commit ของ story นั้น ทำต่างจาก plan ให้แก้ plan ใน commit เดียวกัน

ไม่ใช้ `executing-plans`, `subagent-driven-development` หรือ `dispatching-parallel-agents` session นี้เป็นคนเขียนคนเดียว

## จบ

- story ของ milestone ครบ: งาน M/L → `/int:converge`
- งาน S เสร็จ: → `/int:verify`
- รายงาน story ที่ทำ, commit (จาก `git log --oneline` ที่รันจริง) และผล Check/Test/Build จริง
