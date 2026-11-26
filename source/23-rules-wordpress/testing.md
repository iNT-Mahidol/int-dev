---
paths:
  - "tests/**"
  - "playwright.config.js"
---

# Rule: เทสต์ (PHPUnit / Playwright / integration)

ไฟล์นี้เก็บบทเรียนที่พิสูจน์แล้วและเกณฑ์ test-first ตามชนิดงาน

- เทส `:focus-visible` ต้อง `await page.waitForTimeout(250)` หลังกด Tab ก่อนอ่าน `getComputedStyle` — ปุ่มเกือบทุกตัวมี `transition: box-shadow .15s` อ่านทันทีจะได้ค่ากลาง transition (`box-shadow: none`) แล้วสรุปผิดว่าไม่มี focus ring
- meta box ใหม่บน `page` ต้องเทส save ผ่าน wp-admin จริง (Playwright คลิก Save) — เขียน postmeta ตรงแล้วเช็คแค่ฝั่ง render จะไม่เจอบั๊ก `$_POST['page_template']` (ดู `wordpress.md`)

## Test-first ตามชนิดงาน

| งาน | เทสต์ที่เขียนก่อน | เกณฑ์ |
|---|---|---|
| PHP logic | PHPUnit + Brain Monkey ใน `tests/unit/` (ต้องใช้ DB จริง → `tests/integration/`) | RED ก่อน GREEN · coverage ≥ 80% ของโค้ดที่เพิ่ม/แก้ · ไม่มี PCOV ให้รายงานว่า "ไม่ได้วัด" ห้ามเดาตัวเลข |
| JS | Playwright spec ใน `tests/e2e/` | RED ก่อน GREEN |
| flow ของหน้า | Playwright spec ใน `tests/e2e/` | spec ผ่านที่ 1440 / 768 / 390 |
| SCSS หรือ copy ล้วน | ไม่ต้องเขียนเทสต์ (ห้ามเขียนเทสต์ปลอม) | build ผ่าน + ตรวจ 3 ขนาดจอ |
