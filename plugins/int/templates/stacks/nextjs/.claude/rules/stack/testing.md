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

บังคับด้วย: pnpm test (coverage threshold ใน c8)
