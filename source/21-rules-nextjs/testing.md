---
paths:
  - "**/src/**/*.test.ts"
  - "**/src/**/*.test.tsx"
  - "**/src/test-utils/**"
---
# Testing (ที่มา: Profile: Next.js → Testing)

- Vitest หรือ Node built-in test runner (node:test + sinon + c8) เลือกอย่างใดอย่างหนึ่งต่อ repo (E2E ใช้ Playwright)
- script `test` ต้องรันจบแล้วออก ไม่ค้างแบบ watch (Vitest ใช้ `vitest run`) เพราะ pre-push เรียกคำสั่งนี้
- วางไฟล์ test ข้างไฟล์ที่ทดสอบ: create-project.ts คู่กับ create-project.test.ts
- บังคับ test สำหรับ logic ใน domain/ และ use-case ที่มี invariant
- coverage ขั้นต่ำ 80% ทั้ง repo รวม actions/ และ ui/
- fixture ที่ใช้ร่วมกันอยู่ใน src/test-utils/
- ฟอร์มทดสอบด้วย Testing Library ตามหัวข้อ "ทดสอบ" ใน .claude/rules/stack/react-hook-form.md
- test ที่ fail ห้ามแก้หรือลบเพื่อให้ผ่าน ให้แก้โค้ด

## รันให้กินโทเคนน้อย
ทุกบรรทัดที่คำสั่งพิมพ์ออกมาเข้า context จึงรันเท่าที่ต้องรู้ และอ่านเฉพาะส่วนที่ตก
- ระหว่างเขียน test ก่อนโค้ด รันเฉพาะไฟล์ที่เกี่ยว: Vitest `pnpm vitest related <ไฟล์ที่แก้> --run --reporter=dot --silent` (เจาะ test ข้อเดียว `pnpm vitest run <ไฟล์ test> -t "<ชื่อ test>"`) node:test `node --test --test-reporter=dot <ไฟล์ test>`
- ชุดเต็มยังต้องรันตามคำสั่ง Test ใน AGENTS.md ทุกครั้งที่สั่งให้รัน ไม่แทนด้วยการรันเฉพาะไฟล์
- คำสั่งที่พิมพ์ยาว (Test, Build) ส่ง output ลงไฟล์แล้วอ่านแค่ท้ายเมื่อตก: `pnpm test > node_modules/.cache/test.log 2>&1 || tail -n 60 node_modules/.cache/test.log` ต้องการบรรทัดไหนเพิ่มให้ `grep` จากไฟล์ ห้ามรันซ้ำทั้งชุดเพื่อดู output
- `pnpm check:all` ผ่านพิมพ์บรรทัดเดียว ไม่ต้องส่งลงไฟล์

บังคับด้วย: pnpm test (coverage threshold ใน c8)
