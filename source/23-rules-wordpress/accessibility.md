# Rule: Accessibility standards

**ทุกงาน** — semantic HTML · heading ไม่ข้ามระดับ · `<button>` สั่งงาน `<a>` ไปหน้าอื่น · form field มี `<label>` · image มี `alt` · focus เห็นชัด · ห้ามบอกสถานะด้วยสีอย่างเดียว · tap target ≥ 44px · mobile ไม่มี horizontal overflow

### Mandatory Checks (P0 — Every Component)
1. Keyboard navigable — Tab reaches it, Enter/Space activates it
2. Focus visible — Focus ring meets 3:1 contrast
3. Screen reader — Announces name, role, state
4. Color contrast — 4.5:1 text, 3:1 UI
5. Target size — ≥ 24×24px
6. No color-only — Information not conveyed by color alone

### WCAG 2.2 New Criteria (Prioritize)
- **2.4.11 Focus Not Obscured** — Sticky headers must not cover focused elements
- **2.5.8 Target Size** — All touch targets ≥ 24×24px
- **3.3.8 Accessible Authentication** — No cognitive function tests; allow password managers
