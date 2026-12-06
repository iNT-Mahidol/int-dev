# กฎของ INT

กฎการทำงานของ INT และข้อตรวจของ `/code-review`

## 5 ขั้น
Plan (story + Check, รอ Gate 1) → TDD (test ที่ fail ก่อน ห้ามแก้ test ให้ผ่าน) → Review (`/code-review` แก้ Important) → Verify (verifier รัน Check, Test, Build ยกผลจริงมา) → Commit (ทีละ story มี story id ใน subject)

## เครื่องมือตามเฟส
| เฟส | เครื่องมือ |
| --- | --- |
| Requirement | `superpowers:brainstorming` → `.claude/prds/<name>.prd.md` |
| Design | ADR ใน `docs/adr/`, `a11y-reviewer` เมื่อมีหน้าจอใหม่ |
| Plan | `superpowers:writing-plans` → `.claude/plans/` หัวไฟล์ตามหัวข้อ Plan |
| Build | `superpowers:test-driven-development`, `superpowers:systematic-debugging` |
| Review, Verify | `/code-review`, `/security-review`, `db-reviewer`, `superpowers:verification-before-completion` + verifier ตาม `.claude/rules/agents.md` |
| Deploy | `superpowers:finishing-a-development-branch` เปิด PR คนเป็นผู้ merge |

- ตามขนาด: S ไม่ใช้ `brainstorming` และ `writing-plans`, M plan ในแชทได้ ใช้ `writing-plans` เมื่อเขียนเป็นไฟล์, `brainstorming` เมื่อ requirement กำกวมหรือต้องมี PRD
- skill ของ superpowers บันทึกไฟล์ที่ที่เก็บข้างบน ห้ามใช้ `docs/superpowers/`
- ไม่ใช้ `using-git-worktrees`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review`

## Gate
- Gate 1: Product Owner (PO) อนุมัติ plan ไม่มีโค้ดก่อน Gate 1 (ยกเว้นงาน S)
- Gate 2: PO อ่าน findings ของ reviewer และผลรันจริง ไม่ใช่คำสรุป
- Merge: เข้า main เมื่อ PO พูดว่า "merge" เท่านั้น
- Production: Agent เตรียม release ได้ คนอนุมัติและกดเอง ถ้า PO เป็นผู้พัฒนาด้วย ต้องมีผู้อนุมัติอีกคน
- Requirements เปลี่ยนหลัง Gate 1 ให้แก้ plan แล้วขอ Gate 1 ใหม่ ทำต่างจาก plan ให้แก้ plan ใน commit เดียวกัน

## ขนาดงาน
ตัดสินก่อนเริ่ม ไม่แน่ใจให้เลือกขนาดที่ใหญ่กว่า เขียนเหตุผลหนึ่งบรรทัดใน plan

| ขนาด | ตัวอย่าง | Plan | Review |
| --- | --- | --- | --- |
| S | แก้คำผิด, ไฟล์เดียว, ปรับ style | ไม่มี | ไม่มี ทำแค่ Verify |
| M | ฟีเจอร์เล็กในโดเมนเดียว | ในแชทหรือไฟล์ + Gate 1 | ครั้งเดียวตอนจบ |
| L | ข้ามโดเมน, migration, auth, หน้าจอใหม่ | ไฟล์ แบ่ง milestone + Gate 1 | ครั้งเดียวต่อ milestone, 1 milestone = 1 session |

## Plan
- ที่เก็บ: `.claude/plans/<YYYY-MM-DD>-<slug>.plan.md` 1 change = 1 ไฟล์
- บรรทัดหัว (ขึ้นต้นด้วย `สถานะ:` ตรงตัว ห้ามใช้แบบอื่นเช่น `**Status**:` เพราะ `/int:doctor` อ่านบรรทัดนี้): `สถานะ: draft | approved | done · ขนาด: S | M | L · อนุมัติโดย: <PO> <วันที่> · ผู้ขอยืนยัน: <ชื่อ> · Task: <ลิงก์>`
- งานที่เพิ่มหรือแก้ตาราง: มีหัวข้อ "Data model" ตาม `.claude/rules/data-design.md` (หรือ ADR เมื่อเป็นการตัดสินใจเชิงโครงสร้าง) ก่อนเขียน migration
- บรรทัด story: `- [ ] **S1 <ชื่อ>**` ติ๊กเป็น `- [x]` หลัง commit ของ story ไม่ติ๊กก่อน ไม่รวมติ๊กตอนจบ
- plan เกิน 40 KB: ย้ายเนื้อ story ที่เสร็จไป `.claude/plans/completed/<plan>-history.md` เหลือ `- [x] **<ID> <ชื่อ>** → history`

## รูปแบบการถาม (Gate 1)
- ข้อเท็จจริงเป็นหน้าที่ของ AI ต้องเปิดไฟล์หรือรันคำสั่งก่อนถาม
- ถามคนเฉพาะ design, scope, data model และ content ส่วน tooling, ชื่อ class, ค่า default ให้ AI ตัดสินเองและบอกในบรรทัดเดียว
- ทุกข้อมีคำตอบที่แนะนำพร้อมเหตุผลสั้น ผลที่ตามมาเป็นภาษาคน และทางเลือก A/B/C ห้ามถามปลายเปิดเชิงเทคนิค
- ผู้ใช้ตอบ "ตามที่แนะนำ" คือยืนยันคำตอบที่แนะนำทั้งชุด บันทึกใน plan ว่าใครตัดสิน

## คนเขียนทีละคน
- 1 repo มี session หรือ worker ที่เขียนโค้ดได้ทีละหนึ่ง นับรวมทุก worktree ทำบน branch ในโฟลเดอร์ของโปรเจกต์ หรือใน Orca workspace (git worktree ที่ Orca สร้าง) worker ที่อ่านอย่างเดียว (ค้น, รีวิว) ทำพร้อมกันได้
- ห้ามสร้าง git worktree เองนอก Orca (`git worktree add`, skill `using-git-worktrees`, `EnterWorktree`)
- subagent ที่แก้ไฟล์ได้ทำงานทีละตัว subagent ที่อ่านอย่างเดียว (ค้น, รีวิว) ทำพร้อมกันได้

## ผลจาก subagent
เลือก subagent, model, effort และรูปแบบผลลัพธ์ตาม `.claude/rules/agents.md` และ CLAUDE.md

## ข้อตรวจตอน review (`/code-review` ใช้หัวข้อนี้)
- ตรงกับ Requirements ของ plan, ไม่มีงานนอกขอบเขต, ไม่มี secret หรือข้อมูลส่วนบุคคลใน log
- โค้ดทำตาม rule ใน `.claude/rules/stack/` ที่ `paths:` ตรงกับไฟล์ที่แก้ (เช่นฟอร์มตาม `react-hook-form.md`)
- Important คือสิ่งที่ทำให้ระบบพัง ข้อมูลรั่ว หรือผิดนโยบาย เรื่องชื่อและสไตล์เป็น Nit
- โค้ดที่แก้มี test ครอบ 80% ขึ้นไป วัดไม่ได้ (เช่น SCSS, ข้อความ) ให้เขียน "ไม่ได้วัด" พร้อมเหตุผล ห้ามเขียน test หลอก

## Corporate Identity
- ลำดับแหล่งอ้างอิง: INT Brand Guidelines → INT System Standard → `.claude/design/DESIGN.md` ถ้าขัดกัน ชั้นบนชนะ
- UI ใช้ token และ component ตาม `DESIGN.md` เท่านั้น ห้ามใส่ค่าสี ฟอนต์ หรือระยะตรงๆ และตรวจกับ Nielsen's 10 Heuristics
- pattern หน้าจอใหม่ที่ยังไม่มีในมาตรฐาน ทำ mockup ให้ PO อนุมัติก่อน ระบบที่จะออกนอก Corporate Identity ต้องมี ADR
- งานของลูกค้าภายนอกใช้ `DESIGN.md` ตามแบรนด์ลูกค้า

## ผิดซ้ำสองครั้ง
Claude ทำผิดเรื่องเดียวกันครั้งที่สอง ให้เสนอกฎหนึ่งบรรทัดในรายงานท้ายงาน แล้วเพิ่มใต้ `## Things Claude gets wrong` ใน AGENTS.md หลัง PO ตอบโอเคเท่านั้น

## ห้าม
- ห้าม push เข้า main ห้าม force push และห้ามข้าม git hook ด้วย `--no-verify`
- ห้ามอ่านหรือแก้ `.env` และ secret อ่าน `.env.example` แทน
- ห้ามลดความเข้มของ lint, tsconfig, coverage threshold หรือ check เพื่อให้ผ่าน
- อ้าง commit จากผล `git log --oneline` ที่รันจริงเท่านั้น
- คำสั่งถูก deny ให้เขียน `BLOCKED: <เหตุผล>` แล้วหยุด ห้ามลองซ้ำ
