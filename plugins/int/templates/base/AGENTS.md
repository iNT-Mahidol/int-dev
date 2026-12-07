int-dev: {{VERSION}}
stack: {{STACK}}
design: {{DESIGN}}

## Commands
- Check: {{CHECK_CMD}} (ต้องผ่านทุกตัว)
- Test: {{TEST_CMD}} (เขียวทั้งหมด ห้ามข้ามหรือลบ test ที่ fail)
- Build: {{BUILD_CMD}}
- Gate 2: {{GATE2_CMD}} (คำสั่งตรวจก่อน Gate 2 เพิ่มจาก Check, Test, Build เช่น CI ในเครื่อง)
## Verifying your work
รันทั้งสามคำสั่งก่อนรายงานว่างานเสร็จ และแนบผลลัพธ์ ถ้า test fail ให้แก้โค้ด ไม่ใช่แก้ test
## Workflow
อ่าน .claude/plans/<YYYY-MM-DD>-<slug>.plan.md ก่อนเริ่ม ทำตาม 5 ขั้นใน .claude/rules/int.md commit ทีละ story แล้วติ๊ก story หลัง commit นั้น เดินตามขั้นด้วย /int:intent → /int:clarify → /int:plan → /int:analyze → /int:build → /int:converge → /int:verify → /int:pr ไม่รู้ว่าอยู่ขั้นไหนใช้ /int:flow
## Things Claude gets wrong
- (เพิ่มตามกฎทำผิดสองครั้ง หลัง Product Owner ตอบโอเค)
