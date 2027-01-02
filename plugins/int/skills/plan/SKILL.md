---
description: เขียน plan ตาม .claude/plans/TEMPLATE.md พร้อม constitution check, ผลกระทบต่อ data model และ story ที่โยง R# (งาน M/L) เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:plan เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
---

# /int:plan

อาร์กิวเมนต์: $ARGUMENTS

## เลือก plan

รัน `bash "${CLAUDE_PLUGIN_ROOT}/skills/flow/plan-step.sh" where <อาร์กิวเมนต์ ถ้ามี>` ได้ plan (อาร์กิวเมนต์คือ path หรือ slug), ขนาด, สถานะ และขั้นของงาน หลาย plan ให้เลือกแบบ A/B/C สคริปต์รันไม่ได้ให้หาเองใน `.claude/plans/` (ไม่รวม `completed/`, ไม่รวมที่ `done`) ตาม "รู้ขั้นจากไฟล์" ใน `.claude/rules/int-plan.md`

## เงื่อนไขก่อนเริ่ม

ทำได้เมื่อ plan (M/L) มี `## Clarify` แล้วแต่ยังไม่มี `## Requirements` นอกนั้น (รวมงาน S ที่ไม่มี plan) บอก command ตามผลของสคริปต์แล้วหยุด

## 1. อ่าน

`## Intent`, `## Clarify`, PRD และ UI brief ที่ลิงก์, `.claude/rules/int-plan.md`, `.claude/plans/TEMPLATE.md`, ADR ใน `docs/adr/` และโค้ดที่เกี่ยว งาน L ใช้ Explore ค้นก่อน (ตาม `agents.md`)

## 2. design

- การตัดสินใจเชิงโครงสร้าง: ปรึกษา agent Plan แล้วร่าง ADR ใน `docs/adr/`
- หน้าจอใหม่: ให้ `mockup-builder` สร้าง mockup ตาม brief ใน `agents.md` (session หลักไม่เขียน HTML เอง agent นี้โหลด skill `int:ui-designer` และ `int:int-ux-writing` มาแล้ว ไม่ต้องเรียกซ้ำ ก่อนเรียกให้ Grep `int:ui-designer` ใน `.claude/agents/mockup-builder.md` ไม่เจอแปลว่า repo อัปเดต plugin แต่ยังไม่ได้คัดไฟล์ agent ใหม่ ให้บอกผู้ใช้รัน `/int:init` ก่อน ผู้ใช้ให้ทำต่อเลยจึงทำ และเขียนใน plan ว่า mockup นี้ไม่ได้ใช้สอง skill มี UI brief ให้ส่ง path ไปใน brief ด้วย) แล้วให้ `a11y-reviewer` ดู mockup ตาม `.claude/design/DESIGN.md` ผลมี `ต้อง clarify:` ให้ใส่ป้าย `[NEEDS CLARIFICATION: …]` แล้วกลับ `/int:clarify` ก่อน ห้ามเดาแทน

## 3. เขียน plan

เปิดโค้ดจริงก่อนเขียน path หรือชื่อฟังก์ชัน แบ่งงานเป็น story ละหนึ่ง commit ให้ worker ที่เพิ่งเริ่มอ่าน story เดียวแล้วลงมือได้ ห้ามใส่โค้ดเต็มใน plan อ้าง `path:line` แทน เขียนลงไฟล์ plan เดิมตามโครง `TEMPLATE.md` คง `## Intent` และ `## Clarify` เดิมไว้ และไม่เสนอวิธีลงมือ เพราะขั้นถัดไปคือ analyze และ Gate 1:

- **Constitution check**: ตรวจครบทุกกฎที่นับใน `int.md` (หัวข้อ Gate, ขนาดงาน, Plan, คนเขียนทีละคน, ข้อตรวจตอน review, Corporate Identity, ห้าม) และหัวข้อ "บันทึก Gate", "บันทึกขนาดงาน", "รูปแบบไฟล์ plan" ใน `int-plan.md` กับ checklist ก่อนออกแบบ 3 ข้อใน template แล้วเขียนบรรทัด `ตรวจแล้ว:` ตารางมีเฉพาะกฎที่ขัดหรือขอยกเว้น (❌ + เหตุผล) และกฎที่เปลี่ยนวิธีออกแบบจริง (✅) ❌ ต้องแก้ design หรือเขียนเหตุผล
- **Complexity Tracking** (ใต้ Constitution check): ข้อก่อนออกแบบที่ไม่ผ่านใส่แถว ❌ ในตาราง "ก่อนออกแบบ" และเขียนเหตุผลกับทางที่ง่ายกว่าที่ไม่เลือก
- **ผลกระทบต่อ data model**: เขียนตาม `.claude/rules/data-design.md`
- **Requirements**: รหัส R1, R2, …
- **Milestone + story**: ท้ายทุก milestone มี `T-M<n>` แล้ว `G2-M<n>` ตาม TEMPLATE ทุก story โยง R# และมี "ทดสอบแยก:" ที่รันได้โดยไม่ต้องรอ story อื่น ทุก R# มี story story ขนาด L ใหญ่เกินหนึ่ง commit ให้หั่นเป็นหลาย story ที่ละชิ้นทดสอบได้เอง ใต้บรรทัด story มีบรรทัดย่อย (ไม่ใช่ checkbox) ข้อละบรรทัดสั้นๆ: `ไฟล์:` ที่จะแก้, `ตาม:` โค้ดเดิมใน repo ที่ให้ทำตาม, `ไม่ทำ:` สิ่งที่อยู่นอก story ส่วนเกณฑ์เสร็จและคำสั่งตรวจอยู่ที่ `ทดสอบแยก:` และ `Done:` ท้ายทุก milestone มี `- [ ] **G2-M<n>** Gate 2` งาน M มี milestone เดียว
- **แบ่ง milestone** (เฉพาะงาน L ที่มีมากกว่าหนึ่ง milestone): แต่ละ milestone ส่งมอบส่วนเล็กๆ ที่เจ้าของลองใช้ได้จริงตั้งแต่ต้นจนจบ ครบทุกชั้นที่ส่วนนั้นต้องใช้ (เช่น ฐานข้อมูล, logic, หน้าจอ) ไม่แบ่งตามชั้น เช่น M1 ฐานข้อมูลทั้งหมด M2 หน้าจอทั้งหมด ใต้หัวข้อ milestone มีบรรทัด (ไม่ใช่ checkbox) `จบแล้วลองได้: <เจ้าของลองอะไรได้>` ส่วนที่ไม่มีอะไรให้ผู้ใช้ลองจริงๆ (เช่น migration ข้อมูลเดิม, งานโครงสร้าง) แยกเป็น milestone ได้ โดยเขียนในบรรทัดเดียวกันนั้น `จบแล้วลองได้: ไม่มี (<เหตุผล>)` plan เก่าที่ไม่มีบรรทัดนี้ใช้ต่อได้ ไม่ต้องแก้ย้อนหลัง งาน M ไม่ต้องแบ่งเพิ่มและไม่ต้องมีบรรทัดนี้ งาน S ไม่เกี่ยว
- **Gate 1 questions**: เฉพาะเรื่อง design ที่เกิดตอนเขียน plan ตาม "รูปแบบการถาม" ไม่มีให้เขียน "ไม่มี"
- ไม่แน่ใจเรื่องไหนใส่ป้าย `[NEEDS CLARIFICATION: <คำถาม>]` แทนการเดา ป้ายที่เป็นเรื่อง scope หรือ requirement ให้กลับไป `/int:clarify` ก่อน
- หัวข้อที่ไม่เกี่ยว: Complexity Tracking, ผลกระทบต่อ data model, ระดับข้อมูล, Risks, ตัดสินใจเอง ให้ลบแล้วใส่ชื่อหลัง `· ไม่เกี่ยว:` ในบรรทัด `ตรวจแล้ว:` หัวข้ออื่นเขียน "ไม่มี" ห้ามลบ ลบบรรทัด `<!-- … -->` ของ template ออก

`สถานะ:` คงเป็น `draft` commit (`docs(plan): <slug> plan`)

## จบ

บอกขั้นถัดไป: `/int:analyze` (ยังไม่ขอ Gate 1)
