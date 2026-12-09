# int-dev: ให้โปรเจกต์ที่ใช้มาตรฐาน INT ได้ skill modern-web-guidance ของ Google Chrome

สถานะ: draft · ขนาด: M · อนุมัติโดย: <PO> <วันที่> · ผู้ขอยืนยัน: หม่อน · Task: task_93a32d8ef847

เพิ่ม dependency ภายนอกให้ทุกโปรเจกต์ และต้องตัดสินเรื่อง process (ติดตั้งแบบไหน, อัปเดตยังไง, ยอมให้ agent รัน `npx @latest` ไหม) ตรงกับแถว M "อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process" ไม่ข้ามโดเมนและไม่มี migration effort ของ session: high (บังคับตาม `agents.md` เพราะเป็น integration ภายนอกและมีประเด็น security ของ supply chain)

## Intent

ปัญหา: agent ในโปรเจกต์ INT เขียน HTML/CSS/JS ฝั่ง client ตามความรู้ใน training ที่อาจล้าสมัย Google Chrome ออก skill `modern-web-guidance` (Apache-2.0, v1.0.4, 7 ธ.ค. 2026) ที่รวม guide ของ web platform สมัยใหม่ไว้ 240 ไฟล์ แต่ตอนนี้ไม่มีโปรเจกต์ INT ไหนได้ skill นี้

ข้อเท็จจริงที่ตรวจแล้ว:
- ต้นทาง `GoogleChrome/modern-web-guidance` เป็น Claude Code marketplace อยู่แล้ว (`.claude-plugin/marketplace.json` ชื่อ `googlechrome`, plugin `modern-web-guidance` source `./`) plugin เดียวได้ทั้ง skill `modern-web-guidance` และ `chrome-extensions`
- `SKILL.md` สั่งให้ agent รัน `npx -y modern-web-guidance@latest search|retrieve` ทุกครั้งที่ทำงานหน้าเว็บ ต้องต่อเน็ต ต้องมี Node 22 ขึ้นไป และไม่ล็อกเวอร์ชัน แพ็กเกจ npm `modern-web-guidance@1.0.4` build จาก repo `-src` และมี `modern-web.mjs` เป็น bin (ใน repo นี้เป็น markdown ล้วน ตัว script อยู่ใน npm เท่านั้น)
- License Apache-2.0 ไม่มีไฟล์ NOTICE vendor ได้ถ้าคัด LICENSE ไปด้วยและเขียนกำกับไฟล์ที่เราแก้ (มาตรา 4)
- มาตรฐานมีแบบอย่างอยู่แล้ว: `templates/base/.claude/settings.json` เปิด `superpowers@claude-plugins-official` และ `int@int-dev` ผ่าน `enabledPlugins` + `extraKnownMarketplaces` และ `merge-settings.sh` ของ init รวมให้

ผลที่ต้องการ: โปรเจกต์ที่รัน `/int:init` (ครั้งแรกหรือรันซ้ำ) ได้ skill modern-web-guidance ตามขอบเขตที่หม่อนเลือก วิธีอัปเดตเวอร์ชันชัดเจน และความเสี่ยงของ `npx @latest` ถูกจัดการตามที่หม่อนตัดสิน

ขอบเขต: `plugins/int/templates/` (settings.json ของ base หรือ stack), `plugins/int/skills/init` (merge-settings.sh และ SKILL.md ถ้าต้องบังคับ key ใหม่), `plugins/int/skills/doctor` ถ้าต้องตรวจ, `source/` ที่เกี่ยว, README, version + CHANGELOG ไม่รวม: แก้ต้นทางของ Google, repo `-src`, การติดตั้งในโปรเจกต์จริง (ทำเองเมื่อแต่ละโปรเจกต์รัน `/int:init`)

[NEEDS CLARIFICATION: ติดตั้งแบบไหน (เปิด plugin จาก marketplace ของ Google ใน settings.json / vendor ไฟล์ลง int-dev / ให้ init รัน `npx skills add`)]
[NEEDS CLARIFICATION: ใส่ทุกโปรเจกต์ หรือเฉพาะ stack ที่มีหน้าเว็บ]
[NEEDS CLARIFICATION: เอา skill chrome-extensions ด้วยไหม]
[NEEDS CLARIFICATION: ล็อกเวอร์ชันหรือตามล่าสุด และยอมให้ agent รัน `npx -y modern-web-guidance@latest` ไหม]
