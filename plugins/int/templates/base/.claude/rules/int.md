# กฎของ INT

กฎการทำงานของ INT และข้อตรวจของ `/code-review` รายละเอียดเฉพาะเรื่องอยู่ในไฟล์ในตาราง ก่อนทำเรื่องนั้นต้องมีเนื้อไฟล์ใน context ไม่เห็นให้เปิดอ่าน แม้ไม่ได้เรียก `/int:*`

| ก่อนทำ | อ่าน |
| --- | --- |
| หาว่างานอยู่ขั้นไหน, เขียน แก้ หรือติ๊ก plan, บันทึก Gate, ปรับขนาดงาน, เปิด PR | `.claude/rules/int-plan.md` |
| เปิดหรือปิดระบบบนเครื่อง, แก้ compose, ทำหลาย worktree พร้อมกัน | `.claude/rules/int-local.md` |
| ทำต่างจากกฎ หรือแก้ไฟล์ที่คัดจาก template | `.claude/rules/int-override.md` |

## 5 ขั้น
Plan (story + Check, รอ Gate 1) → Build (โค้ด, Check, Build, commit ทีละ story มี story id ใน subject) → Test (เจ้าของอ่านโค้ดและลองบนเครื่องก่อน แล้วเขียนและรัน test เมื่อเจ้าของสั่ง test ไม่ผ่านให้แก้โค้ด ห้ามแก้ test ให้ผ่าน) → Review (`/code-review` แก้ Important) → Verify (verifier รัน Check, Test, Build ยกผลจริงมา)

## เครื่องมือตามเฟส
- เลือก subagent, reviewer, model, effort และรูปแบบผลลัพธ์ตาม `.claude/rules/agents.md` และ CLAUDE.md
- การตัดสินใจเชิงโครงสร้างเขียน ADR ใน `docs/adr/` บั๊กให้หา root cause ก่อนแก้
- งาน HTML/CSS/JS ฝั่ง client ใช้ skill `modern-web-guidance` ตาม SKILL.md ของ skill ไม่มีเน็ตหรือ Node ต่ำกว่า 22 ให้ทำงานต่อโดยไม่ใช้ guide และบอกในสรุป
- ไม่ใช้ skill ภายนอกที่แย่งขั้นของ INT: `using-git-worktrees`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review`, `finishing-a-development-branch`, `executing-plans`

## Slash command ตามขั้น
`<base>` ในคำสั่ง git ของทุก skill คือ branch ที่งานจะ merge เข้า: `git config branch.<branch งาน>.base` ถ้าตั้งไว้ ไม่ตั้งคือ `main`

- คนหรือ coordinator ใน Orca สั่งทีละขั้น (worker เรียกผ่าน Skill tool ได้) Claude ไม่เรียก skill ของขั้นหรือ command ถัดไปเองถ้าไม่ได้ถูกสั่ง ข้อห้ามนี้ไม่รวม skill how-to ของ stack (`int:nextjs-*`) และ skill ออกแบบ (`int:ui-designer`, `int:int-ux-writing`) ที่เรียกเองได้เมื่องานตรงกับ description
- ทุก command ตรวจเงื่อนไขก่อนเริ่มจากไฟล์ ไม่ผ่านให้บอก command ที่ควรเรียกแทนแล้วหยุด `/int:flow` บอกขั้นปัจจุบันแบบอ่านอย่างเดียว
- งานหน้าจอเรียก `/int:ui-brief` ก่อนหรือหลัง intent ได้ (ไม่บังคับ) ได้ `docs/mockups/<slug>/brief.md`
- skill ที่ไม่มี `int:` นำหน้า (เช่น `intent`, `analyze`) คือ skill ของโปรเจกต์ ไม่ใช่ `/int:intent`
- S: `/int:intent` → `/int:build` → เจ้าของตรวจ → `/int:build` (รอบ test) → `/int:verify` (แค่ Check, Test, Build) → Gate 2 → `/int:pr`
- M/L: `/int:intent` → `/int:clarify` → `/int:plan` → `/int:analyze` → Gate 1 → `/int:build` → ต่อเหมือน S โดย `/int:verify` มี review และ verifier (L: build ถึง Gate 2 ทุก milestone PO เลือกว่าจะเปิด PR ทุก milestone หรือ PR เดียวตอนจบ)

## Gate
- Gate 1: Product Owner (PO) อนุมัติ plan ไม่มีโค้ดก่อน Gate 1 (ยกเว้นงาน S) ขอได้เมื่อแก้ข้อ CRITICAL/HIGH จาก analyze agent แล้ว รัน `plan-check.sh` ซ้ำไม่มี `FAIL` และ plan มีบันทึกผล analyze PO ตอบแล้ว Claude แก้หัวเป็น `approved` ใส่ `อนุมัติโดย: <ชื่อ> <วันที่>` และบันทึกคำตอบใน plan
- เจ้าของตรวจ (ไม่ใช่ Gate): โค้ดครบแล้ว (L: ครบของ milestone) เปิดระบบด้วยคำสั่งในบรรทัด `- Local:` ของ `AGENTS.md` ส่งข้อความสามบรรทัด `เปลี่ยน:` (เพิ่มหรือแก้อะไร) `ไฟล์:` (อยู่ไหน) `ลองที่:` (ลิงก์หรือหน้าจอ) แล้วหยุด ห้ามเขียน test จนกว่าเจ้าของอ่านโค้ด ลองระบบ และสั่ง test ไม่มีระบบให้เปิดส่งแค่ข้อความ แก้เพิ่มภายหลังแจ้งแบบเดียวกัน
- Gate 2: PO อ่าน findings ของ reviewer, สิ่งที่แก้หลังเจ้าของตรวจ และผลรันจริง ไม่ใช่คำสรุป PO บอกว่าผ่านแล้ว `/int:pr` จึงติ๊ก `G2-M<n>` ก่อน push
- ผล test ของ Gate 2 ต้องมาจากการรัน Check, Test, Build และ `- Gate 2:` ครบทุกคำสั่งและผ่านหมดบน commit เดียวกัน โดยไม่มีโค้ดค้าง commit แก้ไฟล์นอก `.claude/plans/` (รวมการแก้หลัง test ล้ม) แล้วต้องรันครบใหม่บน commit ใหม่ รันเฉพาะตัวที่ล้มได้แค่ระหว่างแก้ `/int:pr` ไม่ push จนกว่าผลตรงกับโค้ด โค้ดเปลี่ยนหลังติ๊ก `G2-M<n>` โดยยังไม่เริ่ม milestone ถัดไปและยังไม่ merge ต้อง `/int:verify` และขอ Gate 2 ใหม่ก่อน push
- Merge: หลัง Gate 2 `/int:pr` ทำ `git push -u` branch งานและ `gh pr create` คนเป็นผู้ merge เข้า main เมื่อ PO พูดว่า "merge" เท่านั้น
- Release (ไม่ใช่ขั้นของงานหนึ่ง): เมื่อ PO สั่ง `/int:release` เท่านั้น → PO ยืนยันเลขและผล → PO merge → ติด tag รวมทุก PR ที่ merge แล้วเป็นหนึ่ง version `MAJOR.MINOR.PATCH` บันทึกใน `CHANGELOG.md` tag `v<เลข>` `/int:release` รัน Check, Build, Test, Gate 2 และ `- E2E:` e2e รันที่ขั้นนี้เท่านั้น บรรทัด Check, Test และ Gate 2 ห้ามมี e2e
- Production: Agent เตรียม release ได้ คนอนุมัติและกดเอง ถ้า PO เป็นผู้พัฒนาด้วย ต้องมีผู้อนุมัติอีกคน
- Requirements เปลี่ยนหลัง Gate 1 ให้แก้ plan แล้วขอ Gate 1 ใหม่ ทำต่างจาก plan ให้แก้ plan ใน commit เดียวกัน

## ขนาดงาน
ตัดสินก่อนเริ่ม ไม่แน่ใจระหว่างสองขนาดให้ถามเจ้าของหนึ่งข้อตาม "รูปแบบการถาม" ก่อนเขียน plan ไม่เผื่อขนาดใหญ่เอง เขียนเหตุผลหนึ่งบรรทัดใน plan

| ขนาด | ตัวอย่าง | Plan | Review |
| --- | --- | --- | --- |
| S | แก้คำผิด, ไฟล์เดียว, ปรับ style, อัปเกรดมาตรฐาน int-dev ที่คัด template ตรงตัว | ไม่มี | ไม่มี เจ้าของตรวจ แล้วทำแค่ Verify |
| M | ฟีเจอร์เล็กในโดเมนเดียว, อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process | ไฟล์ + Gate 1 | ครั้งเดียวตอนจบ |
| L | ข้ามโดเมน, migration, auth, หน้าจอใหม่, รับ INT ครั้งแรกในโปรเจกต์ที่มีกระบวนการเดิมอยู่แล้ว | ไฟล์ แบ่ง milestone + Gate 1 | ครั้งเดียวต่อ milestone, 1 milestone = 1 session |

- มี `C<n>` เพิ่มหลัง review ให้ review เฉพาะส่วนที่เพิ่ม
- requirement กำกวม (มีป้าย `[NEEDS CLARIFICATION: …]` ตอน intent) ไม่ใช่ S ข้อที่เจ้าของยังตอบไม่ได้หลัง clarify (ไม่รู้ หรือรอคนอื่นตัดสิน) ทำให้งานต้องมี PRD แม้เป็น M
- ทบทวนขนาดหนึ่งครั้งตอนจบ clarify (M/L): ใหญ่ขึ้นให้แก้เอง เล็กลงต้องถาม PO ก่อน

## Plan
- ที่เก็บ: `.claude/plans/<YYYY-MM-DD>-<slug>.plan.md` ที่เดียว 1 change = 1 ไฟล์ โครงตาม `.claude/plans/TEMPLATE.md` ทุกหัวข้อ ยกเว้น Complexity Tracking, ผลกระทบต่อ data model, ระดับข้อมูล, Risks, ตัดสินใจเอง ที่ไม่เกี่ยว ลบได้เมื่อใส่ชื่อหลัง `· ไม่เกี่ยว:` ในบรรทัด `ตรวจแล้ว:` หัวข้ออื่นไม่มีเนื้อหาเขียน "ไม่มี"
- Clarify (M/L): ถามก่อนเขียน plan ไม่เกิน 5 ข้อ เรื่อง scope, requirement, data model บันทึกใต้ `## Clarify` ไม่มีจุดกำกวมเขียน "ไม่มี"
- Constitution check: ไฟล์นี้คือ constitution ตรวจครบทุกกฎที่นับ แล้วเขียนบรรทัด `ตรวจแล้ว:` กับตารางเฉพาะกฎที่ขัดหรือขอยกเว้น (❌ + เหตุผล) และกฎที่เปลี่ยนวิธีออกแบบจริง (✅) ไม่ใส่ ✅ ที่แค่บอกว่าทำตาม กฎที่นับคือทุกบรรทัดในหัวข้อ Gate, ขนาดงาน, Plan, คนเขียนทีละคน, ข้อตรวจตอน review, Corporate Identity, ห้าม และหัวข้อ "บันทึก Gate", "บันทึกขนาดงาน", "รูปแบบไฟล์ plan" ใน `int-plan.md` ❌ ต้องแก้หรือมีเหตุผล
- Complexity Tracking: ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น · ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` · ทดสอบแบบ integration ก่อน ตอบครบ 3 ข้อ ข้อที่ไม่ผ่านใส่แถว ❌ ในตาราง "ก่อนออกแบบ" และเขียนในตาราง Complexity Tracking: ข้อ, เหตุผล, ทางที่ง่ายกว่าและเหตุที่ไม่เลือก
- ไม่แน่ใจให้ใส่ป้าย `[NEEDS CLARIFICATION: <คำถาม>]` แทนการเดา ป้ายค้างตอน analyze ต้องถามเจ้าของก่อนแก้
- ทุก requirement มีรหัส R1… ทุก story ระบุ R# และวิธีทดสอบแยก ทุก R# มี story story ขนาด L ใหญ่เกินหนึ่ง commit ให้หั่นเป็นหลาย story ที่ละชิ้นทดสอบได้เอง PRD (`.claude/prds/<name>.prd.md` ตาม `.claude/prds/TEMPLATE.md`) เฉพาะงาน L หรือกำกวม งาน M ใช้ `## Intent`
- ผลกระทบต่อ data model: งานที่เพิ่มหรือแก้ตารางต้องมีหัวข้อนี้ เขียนตาม `.claude/rules/data-design.md` (หรือ ADR เมื่อเป็นการตัดสินใจเชิงโครงสร้าง) ก่อนเขียน migration
- ติ๊ก story ได้หลัง commit ของ story นั้น และเมื่อมีบรรทัด `ผลตรวจ:` จากการรัน Check กับ Build จริง (คำว่า "เสร็จแล้ว" จาก agent หรือ worker ไม่นับ) ไม่ติ๊กก่อน ไม่รวมติ๊กตอนจบ ไม่รัน test ต่อ story ไปต่อไม่ได้ใช้ `- [!]`
- งาน L หลาย milestone: แบ่งเป็นส่วนที่ลองใช้ได้จริงต้นจนจบ ไม่แบ่งตามชั้น

## รูปแบบการถาม (Clarify, Gate 1)
- Gate 1 ถามเฉพาะ design ที่เกิดตอนเขียน plan ไม่มีก็ขออนุมัติอย่างเดียว
- ข้อเท็จจริงเป็นหน้าที่ของ AI ต้องเปิดไฟล์หรือรันคำสั่งก่อนถาม
- ถามคนเฉพาะ design, scope, data model, content และขนาดงาน (เมื่อไม่แน่ใจ) ส่วน tooling, ชื่อ class, ค่า default ให้ AI ตัดสินเองและบอกในบรรทัดเดียว
- ทุกข้อมีคำตอบที่แนะนำพร้อมเหตุผลสั้น ผลที่ตามมาเป็นภาษาคน และทางเลือก A/B/C ห้ามถามปลายเปิดเชิงเทคนิค
- ผู้ใช้ตอบ "ตามที่แนะนำ" คือยืนยันคำตอบที่แนะนำทั้งชุด บันทึกใน plan ว่าใครตัดสิน

## คนเขียนทีละคน
- เขียนโค้ดได้ worktree ละหนึ่ง session หรือ worker เท่านั้น ใช้ worktree ที่ Orca สร้าง (หรือ branch ในโฟลเดอร์หลักของโปรเจกต์)
- ทำพร้อมกันหลาย worktree ได้เมื่อ: ไม่มีสองงานแก้ไฟล์เดียวกัน (ผู้ประสานงานเทียบบรรทัด `ไฟล์:` ของ plan หรือคำสั่งงาน S ซ้ำกันให้รอคิว), แยก DB ตอนเขียนโค้ดและพอร์ต dev server ต่อ worktree, migration ลง DB กลาง (รวม DB ของ compose ที่เปิดให้เจ้าของลอง) ทีละครั้งโดยขอคิวจากผู้ประสานงานก่อน, เปิดระบบให้เจ้าของลองทีละงานด้วย compose ชุดเดิม
- ห้ามสร้าง git worktree เองนอก Orca (`git worktree add`, skill `using-git-worktrees`, `EnterWorktree`)
- subagent ที่แก้ไฟล์ได้ทำงานทีละตัว worker และ subagent ที่อ่านอย่างเดียว (ค้น, รีวิว) ทำพร้อมกันได้

## ข้อตรวจตอน review (`/code-review` ใช้หัวข้อนี้)
- ตรงกับ Requirements ของ plan, ไม่มีงานนอกขอบเขต, ไม่มี secret หรือข้อมูลส่วนบุคคลใน log
- คอลัมน์ใหม่หรือที่เปลี่ยนความหมายมีระดับใน `## ระดับข้อมูล` ของ plan และป้องกันตาม `.claude/rules/data-protection.md` คอลัมน์ระดับอ่อนไหวหรือความลับ, crypto หรือ key ต้องผ่าน `/security-review` ด้วย `int:owasp-top-10` หมวด A04
- โค้ดทำตาม rule ใน `.claude/rules/stack/` ที่ `paths:` ตรงกับไฟล์ที่แก้ (เช่นฟอร์มตาม `react-hook-form.md`)
- Important คือสิ่งที่ทำให้ระบบพัง ข้อมูลรั่ว หรือผิดนโยบาย เรื่องชื่อและสไตล์เป็น Nit
- โค้ดที่แก้มี test ครอบ 80% ขึ้นไป วัดไม่ได้ (เช่น SCSS, ข้อความ) ให้เขียน "ไม่ได้วัด" พร้อมเหตุผล ห้ามเขียน test หลอก

## Corporate Identity
- ลำดับแหล่งอ้างอิง: INT Brand Guidelines → INT System Standard → `.claude/design/DESIGN.md` ถ้าขัดกัน ชั้นบนชนะ
- UI ใช้ token และ component ตาม `DESIGN.md` เท่านั้น ห้ามใส่ค่าสี ฟอนต์ หรือระยะตรงๆ และตรวจกับ Nielsen's 10 Heuristics
- pattern หน้าจอใหม่ที่ยังไม่มีในมาตรฐาน ทำ mockup ให้ PO อนุมัติก่อน ระบบที่จะออกนอก Corporate Identity ต้องมี ADR
- งานของลูกค้าภายนอกใช้ `DESIGN.md` ตามแบรนด์ลูกค้า

## Override กฎ
ไฟล์ที่คัดจาก template (`.claude/rules/`, `.claude/agents/`, `.claude/plans/TEMPLATE.md`, `.claude/prds/TEMPLATE.md`) แก้ตรงๆ ไม่ได้ ต้องทำต่างจากกฎข้อไหนให้เพิ่มบรรทัด `> override: <ทำอะไรแทนและเพราะอะไร>` ใต้กฎข้อนั้น บรรทัดนี้ชนะกฎข้างบน วิธีเขียนและกรณีพิเศษอยู่ใน `int-override.md`

## เปิดระบบบนเครื่อง
- เปิดด้วยบรรทัด `- Local:` ของ `AGENTS.md` compose มีชุดเดียวต่อโปรเจกต์ ทุกงานและทุก worktree ใช้ชุดเดิม เปิดทีละงาน
- ปิดระบบห้ามใส่ `-v` ต้องล้างข้อมูลให้ agent พิมพ์คำสั่งให้ เจ้าของรันเอง
- ห้ามรัน `docker compose config` เพราะพิมพ์ค่าจาก `.env` ไม่ใส่ secret จริงใน compose ใช้ข้อมูลสมมติ และ port ผูก `127.0.0.1`
- ก่อนเปิดครั้งแรก agent อ่านไฟล์ compose: DB ที่แอปและ `migrate` ต่อต้องเป็นบริการในชุดเดียวกัน และ port ผูก `127.0.0.1` ค่ามาจาก `env_file` หรือตัวแปรที่ตรวจไม่ได้ให้ถามเจ้าของก่อนเปิด

## ผิดซ้ำสองครั้ง
Claude ทำผิดเรื่องเดียวกันครั้งที่สอง ให้เสนอกฎหนึ่งบรรทัดในรายงานท้ายงาน แล้วเพิ่มใต้ `## Things Claude gets wrong` ใน AGENTS.md หลัง PO ตอบโอเคเท่านั้น

## ห้าม
- ห้าม push เข้า main ห้าม force push และห้ามข้าม git hook ด้วย `--no-verify`
- ห้ามอ่านหรือแก้ `.env` และ secret อ่าน `.env.example` แทน
- ห้ามลดความเข้มของ lint, tsconfig, coverage threshold หรือ check เพื่อให้ผ่าน
- อ้าง commit จากผล `git log --oneline` ที่รันจริงเท่านั้น
- คำสั่งถูก deny ให้เขียน `BLOCKED: <เหตุผล>` แล้วหยุด ห้ามลองซ้ำ
