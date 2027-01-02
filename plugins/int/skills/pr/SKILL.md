---
description: หลังเจ้าของผ่าน Gate 2 ติ๊ก G2 push branch งานและเปิด PR ให้เจ้าของ merge เอง agent ไม่ merge และไม่ deploy เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:pr เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
---

# /int:pr

อาร์กิวเมนต์: $ARGUMENTS

## เลือก plan

รัน `bash "${CLAUDE_PLUGIN_ROOT}/skills/flow/plan-step.sh" where <อาร์กิวเมนต์ ถ้ามี>` ได้ plan (อาร์กิวเมนต์คือ path หรือ slug), ขนาด, สถานะ และขั้นของงาน หลาย plan ให้เลือกแบบ A/B/C ขึ้น `งาน S` = ไม่มี plan (plan เก่าที่ค้างใน repo ไม่นับ) สคริปต์รันไม่ได้ให้หาเองใน `.claude/plans/` (ไม่รวม `completed/`, ไม่รวมที่ `done`) ตาม "รู้ขั้นจากไฟล์" ใน `.claude/rules/int-plan.md`

## เงื่อนไขก่อนเริ่ม

- เจ้าของบอกว่าผ่าน Gate 2 แล้ว ในแชทหรือผ่าน coordinator ไม่แน่ใจให้ถาม ห้ามเดา
- อยู่บน branch งาน ไม่ใช่ main
- ผล test ยังตรงกับโค้ด: `<commit>` คือค่าใน `ผลตรวจ:` ใต้ `G2-M<n>` (งาน S ใช้ commit ที่ `/int:verify` รายงาน) รัน `git diff --name-only --no-renames <commit>..HEAD` ต้องมีแต่ไฟล์ใต้ `.claude/plans/` และ `git status --porcelain` ไม่มีไฟล์ค้างนอก `.claude/plans/` ไม่ผ่าน ไม่มีบรรทัดนั้น หรือไม่รู้ commit → ห้าม push บอกให้ `/int:verify` ใหม่ (`G2-M<n>` ที่ติ๊กไปแล้วให้กลับเป็น `- [ ]` ลบ `ผลตรวจ:` ใต้มัน และ commit ก่อน ต้องขอ Gate 2 ใหม่) (PR ที่ merge แล้วไม่ต้องตรวจข้อนี้)
- ถ้า PR ของ branch นี้ merge แล้ว (`gh pr view --json state` ได้ `MERGED`): ยังมี milestone ค้าง → แตก branch ใหม่จาก `<base>` ล่าสุด (`git switch <base>`, `git pull --ff-only`, `git switch -c <branch>-m<n>`) แล้วบอกให้ไป `/int:build` ไม่มี milestone ค้าง → ข้ามไปหัวข้อ "หลัง merge"

## เปิด PR

1. M/L: ติ๊ก `G2-M<n>` ของ milestone นี้ แล้วเพิ่มบรรทัด `ผลจริง:` ใต้บรรทัดนั้นตาม "บันทึกขนาดงาน" ใน `.claude/rules/int-plan.md` (repo ไม่มีไฟล์นี้ให้อ่าน `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/int-plan.md`) (ขนาดตอน intent ดูจาก `git log --reverse -p -- <plan>` ครั้งแรก, story = story ที่ติ๊กของ milestone นี้, commit = `git rev-list --count --no-merges <base>..HEAD`, clarify = จำนวน commit `docs(plan): <slug> clarify` ใน `git log`) แล้ว commit (`docs(plan): <slug> tick G2-M<n>`) งาน L: ครั้งแรกให้ถามเจ้าของแบบ A/B (A: PR ทุก milestone, B: PR เดียวตอนจบ) แล้วบันทึกบรรทัด `PR ของ L: ทุก milestone` หรือ `PR ของ L: ตอนจบ` ใต้ `### คำตอบ Gate 1` (มีอยู่แล้วให้ใช้ตามนั้น) ถ้าเป็นตอนจบและยังมี milestone ค้าง: commit แล้วหยุดตรงนี้ บอกให้เปิด session ใหม่แล้วไป `/int:build` ของ milestone ถัดไป
2. ตรวจ `git diff --name-only --no-renames <commit>..HEAD` ตามเงื่อนไขก่อนเริ่มอีกครั้ง แล้ว `git push -u origin <branch งาน>` ห้าม push เข้า main ห้าม force push ห้าม `--no-verify`
3. branch นี้มี PR เปิดอยู่แล้ว: ไม่สร้างใหม่ แก้ body ด้วย `gh pr edit` ยังไม่มี: `gh pr create --base <base>` body มี: ข้อความสามบรรทัด (`เปลี่ยน:`, `ไฟล์:`, `ลองที่:`), ลิงก์ plan, story ที่ทำ, ผล Check/Test/Build จริง, findings ที่เหลือ และคำตอบ Gate 2 ของเจ้าของ (งาน S ไม่มี plan ใส่สรุปงานและบรรทัด `ผลจริง:` แทน)
4. รายงานลิงก์ PR งาน L ที่ยังมี milestone ค้าง: บอกให้เปิด session ใหม่แล้วไป `/int:build` ของ milestone ถัดไป

**หยุด** เจ้าของเป็นคน merge ห้ามรัน `gh pr merge`, `git merge` เข้า main หรือกด merge แทน

## หลัง merge

- PR ที่มี milestone สุดท้าย merge แล้ว: แก้บรรทัดหัวเป็น `สถานะ: done` บน branch ใหม่หรือรวมกับงานถัดไป (ห้าม commit เข้า main ตรง)
- deploy production เป็นหน้าที่ของเจ้าของ คำสั่ง deploy ถูก deny agent เตรียม release ได้เท่านั้น
- งานต่อไปหรือปัญหาหลัง release เปิดเป็น task ใหม่แล้วเริ่ม `/int:intent`
