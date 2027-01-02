---
paths:
  - "**/.claude/rules/**"
  - "**/.claude/agents/**"
  - "**/.claude/*/TEMPLATE.md"
---
# Override กฎ

- แก้ไฟล์จาก template ตรงๆ แล้ว `/int:init` รอบหน้าจะเสนอทับ ส่วนบรรทัด `> override:` `/int:doctor` ไม่นับเป็นการแก้ไฟล์ และ `/int:init` ไม่ทับไฟล์ที่มีบรรทัดนี้เงียบๆ
- เขียนคำว่า `override:` ตรงตัว ไม่ใช่ชื่อโปรเจกต์ blockquote อื่นเช่น `> หมายเหตุ:` ถือเป็นการแก้ไฟล์ บรรทัดรูปแบบเก่า `> <ชื่อโปรเจกต์>:` ของ 0.10.0 ให้เปลี่ยนเป็นรูปแบบนี้
- บรรทัดเดียวกันใช้เพิ่มกฎได้ด้วย เช่น ไฟล์ constitution ของโปรเจกต์ที่ analyze ต้องตรวจเพิ่ม (ใต้หัวข้อ Plan ของ `int.md`) หรือ agent ของโปรเจกต์ที่ไม่ใช่ reviewer (ใน `agents.md`)
- repo ที่ไม่มีหน้าเว็บตั้ง `"modern-web-guidance@googlechrome": false` ใน `.claude/settings.json` ได้ `/int:init` ไม่เปลี่ยนกลับ
- โปรเจกต์ที่ไม่ใช้ lefthook: เขียน `> override: lefthook <ใช้อะไรแทนและเพราะอะไร>` ใน `AGENTS.md` แล้วไม่ต้องมี `lefthook.yml` (`/int:doctor` ข้ามข้อ lefthook)
