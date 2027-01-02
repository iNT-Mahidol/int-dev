---
description: รับงานใหม่ ประเมินขนาด S/M/L เช็ก repo แตก branch แล้วเขียน intent (PRD หรือหัว plan) ขั้นแรกของ SDLC แบบ INT เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:intent เท่านั้น
argument-hint: "<งานที่ต้องทำ>"
---

# /int:intent

งาน: $ARGUMENTS

กฎอยู่ใน `.claude/rules/int.md` (หัวข้อ ขนาดงาน, Plan, Slash command ตามขั้น), หัวข้อ "รูปแบบไฟล์ plan" ใน `.claude/rules/int-plan.md` (repo ไม่มีไฟล์นี้ให้อ่าน `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/int-plan.md`) และ `.claude/rules/agents.md` (Effort) skill นี้อ้างถึง ไม่คัดลอก

## เงื่อนไขก่อนเริ่ม

- ไม่มีข้อความงาน: ถามว่างานคืออะไรแล้วหยุด
- มี plan ใน `.claude/plans/*.plan.md` ที่สถานะไม่ใช่ `done` และเป็นงานเดียวกัน: บอกให้ใช้ `/int:flow` หรือ command ของขั้นนั้นแล้วหยุด

## 1. เช็ก repo

- ต้องมี `AGENTS.md` และ `.claude/rules/int.md`
- ไม่มีไฟล์ใดไฟล์หนึ่ง: บอกให้รัน `/int:init` แล้วหยุด
- บรรทัด `int-dev:` ใน `AGENTS.md` ไม่ตรงกับ `version` ใน `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`: ทำต่อ (งานอาจเป็นการอัปเกรดเอง) แต่ใส่ในรายงานว่า "int-dev <เดิม> ≠ plugin <ใหม่> ควรรวมการอัปเกรดในงานนี้หรือรัน `/int:doctor` ก่อน"

## 2. ขนาดและ effort

อ่านโค้ดที่งานแตะพอให้ตัดสินขนาดตามตาราง "ขนาดงาน" ใน `int.md` ถ้าชัดเจนให้ตัดสินเองไม่ต้องถาม ถ้าไม่แน่ใจระหว่างสองขนาดให้ถามเจ้าของหนึ่งข้อตาม "รูปแบบการถาม" ใน `int.md` (A/B พร้อมข้อที่แนะนำ) ก่อนเขียน plan ไม่เผื่อขนาดใหญ่เอง requirement กำกวมไม่ใช่ S เขียนเหตุผลหนึ่งบรรทัด และบอก effort ของ session ตาม `agents.md`

## 3. branch

อยู่บน main ให้แตก branch จาก main ชื่อ `feat/<slug>` (ฟีเจอร์), `fix/<slug>` (แก้บั๊ก), `chore/<slug>` (tooling, อัปเกรดมาตรฐาน, dependency) หรือ `docs/<slug>` (เอกสารอย่างเดียว) ห้ามสร้าง git worktree เอง

## 4. intent

มี `docs/mockups/*/brief.md` ของงานนี้ (จาก `/int:ui-brief`): ใช้เป็นข้อมูลตั้งต้นและใช้ slug เดียวกัน ใส่บรรทัด `UI brief: <path>` ใน `## Intent` และคัดป้าย `[NEEDS CLARIFICATION: …]` ที่ค้างใน brief มาไว้ใน PRD (ไม่มี PRD ใส่ใน `## Intent`) ข้อที่ brief เขียนว่า (อนุมาน) หรืออยู่ใต้ "ตัดสินใจเอง" ยังไม่ใช่คำตอบของเจ้าของ ห้ามเขียนเป็น AC โดยไม่มีป้าย

- **S**: ไม่มี PRD ไม่มี plan สรุปงานและขนาดในแชท แล้วไป `/int:build`
- **M**: คัดบรรทัดหัวจาก `.claude/plans/TEMPLATE.md` เป็น `.claude/plans/<YYYY-MM-DD>-<slug>.plan.md` ใส่ `สถานะ: draft`, ขนาด, เหตุผลขนาด และ `## Intent` (ปัญหา, ผลที่ต้องการ, ขอบเขต) ยังไม่ใส่หัวข้ออื่น ไม่แน่ใจตรงไหนใส่ป้าย `[NEEDS CLARIFICATION: <คำถาม>]` แทนการเดา
- **L หรือ requirement กำกวม**: อ่านงานและโค้ดที่เกี่ยว แล้วร่าง PRD ที่ `.claude/prds/<name>.prd.md` ครบทุกหัวข้อของ `.claude/prds/TEMPLATE.md` เขียน AC# ทุกข้อให้ตรวจได้ว่าผ่านหรือไม่ และเขียนสิ่งที่ไม่ทำ **ขั้นนี้ไม่ถามคนและไม่เขียน story ต่อ** จุดที่ไม่รู้ใส่ป้าย `[NEEDS CLARIFICATION: <คำถาม>]` แทน เพราะคำถามทั้งหมดไปถามที่ `/int:clarify` (ไม่เกิน 5 ข้อ แบบ A/B/C) แล้วสร้างไฟล์ plan แบบ M โดย `## Intent` ลิงก์ไปที่ PRD

M/L: commit ไฟล์ที่สร้างรวม UI brief (`docs(plan): <slug> intent`) S ไม่ commit ในขั้นนี้ (UI brief ไปกับ commit แรกของ `/int:build`)

## จบ

รายงานขนาด, เหตุผล, effort, branch และไฟล์ที่สร้าง แล้วบอกขั้นถัดไป: S → `/int:build`, M/L → `/int:clarify`
