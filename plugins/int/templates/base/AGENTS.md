int-dev: {{VERSION}}
stack: {{STACK}}
design: {{DESIGN}}

## Commands
- Check: {{CHECK_CMD}} (ต้องผ่านทุกตัว)
- Test: {{TEST_CMD}} (เขียวทั้งหมด ห้ามข้ามหรือลบ test ที่ fail ไม่มี e2e)
- Build: {{BUILD_CMD}}
- Gate 2: {{GATE2_CMD}} (คำสั่งตรวจก่อน Gate 2 เพิ่มจาก Check, Test, Build เช่น CI ในเครื่อง ไม่มี e2e)
- E2E: {{E2E_CMD}} (รันเฉพาะตอน release ด้วย /int:release)
- Local: {{LOCAL_CMD}} (เปิดระบบให้เจ้าของลองก่อนเขียน test)
## Verifying your work
ก่อนรายงานว่า story เสร็จ รัน Check กับ Build และแนบผลลัพธ์ ส่วน Test กับ Gate 2 รันใน /int:verify หลังเจ้าของตรวจโค้ดและสั่ง test ยังไม่ได้รันห้ามรายงานว่าผ่าน ถ้า test fail ให้แก้โค้ด ไม่ใช่แก้ test
## Workflow
อ่าน .claude/plans/<YYYY-MM-DD>-<slug>.plan.md ก่อนเริ่ม ทำตาม 5 ขั้นใน .claude/rules/int.md commit ทีละ story แล้วติ๊ก story หลัง commit นั้น โค้ดครบแล้วหยุดให้เจ้าของอ่านและลองก่อนเขียน test เดินตามขั้นด้วย /int:intent → /int:clarify → /int:plan → /int:analyze → /int:build → เจ้าของตรวจ → /int:build (รอบ test) → /int:converge → /int:verify → /int:pr ไม่รู้ว่าอยู่ขั้นไหนใช้ /int:flow
## Things Claude gets wrong
- (เพิ่มตามกฎทำผิดสองครั้ง หลัง Product Owner ตอบโอเค)
