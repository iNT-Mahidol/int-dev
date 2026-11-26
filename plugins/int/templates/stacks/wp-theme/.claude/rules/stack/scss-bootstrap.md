---
paths:
  - "assets/scss/**"
  - "template-parts/**"
  - "page-templates/**"
  - "*.php"
---

# Rule: Bootstrap-first และ SCSS

โหลดเมื่อแตะ SCSS หรือ template

**Bootstrap ก่อนเสมอ** — ใช้ grid, spacing, display, `card`, `btn`, `badge`, `nav`, `offcanvas`, `dropdown`, `form-*`, `accordion`, `modal`, `collapse`, `pagination`, utility ทั้งหมดให้หมดก่อน เขียน custom SCSS เฉพาะเมื่อไม่พอและอธิบายเหตุผลได้
ห้าม: grid/container/spacing utility ที่ซ้ำ Bootstrap · jQuery กับ Bootstrap 5.3 · inline style สำหรับ layout/spacing/color · CSS framework อื่น · Bootstrap JS โหลดครั้งเดียว

**SCSS วางที่ไหน**

| ต้องการ | ที่ |
|---|---|
| token / variable / mixin / breakpoint | `assets/scss/abstracts/` |
| typography และ element ระดับ global | `assets/scss/base/` |
| header / footer / main | `assets/scss/layout/` |
| component ที่ใช้ซ้ำ | `assets/scss/components/` |
| ใช้หน้าเดียว | `assets/scss/pages/` |
| หน้าจอ admin | `assets/scss/admin/` |

partial ใหม่ต้องถูก import ใน `assets/scss/main.scss` — **เปิดดูไฟล์จริงก่อนแก้ ห้ามเดารูปแบบหรือลำดับ** · `assets/css/*.css` เป็น output ห้ามแก้มือ

**class ใหม่** — `site-*` + BEM-like (`site-card--featured`) ซ้อน Bootstrap เสมอ · class legacy ห้ามลบก่อนตรวจ dependency · ห้ามใช้ emoji เป็น icon

**ห้าม** ใช้สีส้มเกินจำเป็น หรือ gradient / glow ประดับ · สร้าง component ใช้ครั้งเดียวโดยไม่ตรวจของเดิมใน `template-parts/common/` และ `assets/scss/components/` ก่อน

**Animation ใช้ได้เมื่อมีความหมาย** — 1 จังหวะหลักต่อหน้า มาจากเนื้อหาจริง · `prefers-reduced-motion` แสดงสถานะสุดท้ายทันที · เคลื่อนไหว > 5 วินาที / วน / เล่นซ้ำเอง ต้องมีปุ่มหยุด · ชั้นที่เคลื่อนไหว `aria-hidden` + `pointer-events: none` ห้ามทับข้อความหรือ focus (ตรวจ e2e ที่ 1440 / 768 / 390) · ไม่มี JS ต้องเห็นเนื้อหาครบ · ใช้ motion token ของโปรเจกต์ ห้าม bounce โดยไม่มีเหตุผล
