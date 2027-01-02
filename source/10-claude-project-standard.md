# Claude Project Standard

## หลักการ

มาตรฐานนี้กำหนดว่าทุกระบบของ INT พัฒนาด้วย Claude Code อย่างไร **SDLC ตาม AI-Native SDLC Playbook ของ Anthropic เป็นกระบวนการ** ที่บอกว่าต้องผ่านด่านไหน ส่งมอบอะไร และใครอนุมัติ ส่วน **งานประจำวันเดินตาม 5 ขั้น Plan → Build → Test → Review → Verify** plugin `int` ส่งไฟล์กติกาไม่กี่ไฟล์, agent 2 ตัวที่เขียนเอง (`db-reviewer`, `a11y-reviewer`) และ `int:screenshot-verdict` ให้ทุก repo INT ส่วนวิธีทำแต่ละขั้นอยู่ใน skill `/int:*` และใช้คำสั่งที่มากับ Claude Code (`/code-review`, `/security-review`)

1. **ทุกระยะจบด้วย artifact ที่ commit ลง git** ระยะถัดไปเริ่มจากการอ่าน artifact นั้น ห่วงโซ่ของ commit คือ audit trail ว่าใครขออะไร agent ทำอะไร และใครอนุมัติ
2. **คนยืนอยู่เหนือวงจร** คนเป็นผู้เริ่ม กำกับ และอนุมัติที่ gate ส่วนงานระหว่าง gate ให้ agent ทำ
3. **กฎที่ต้องเป็นจริงเสมอบังคับด้วยเครื่องมือ** git hook (lefthook) บังคับทุกคน permission ใน `settings.json` บังคับ Claude ส่วน `CLAUDE.md`, rule และ skill เป็นคำแนะนำ
4. **Agent ทำได้ถึงประตู production แต่ผ่านเองไม่ได้** การ release ขึ้น production ต้องมีคนอนุมัติและกดเองทุกครั้ง
5. **แต่ละโปรเจกต์เก็บเฉพาะมาตรฐานของตัวเอง และทำตาม best practice ของ Claude Code** ไม่คัดลอก rule, agent หรือ hook ชุดใหญ่จากภายนอกมาไว้ใน repo

มาตรฐานนี้ใช้กับทุกระบบของ INT คู่กับแท็บ Profile ของ stack ที่กำหนดโครงสร้างโค้ดและคำสั่งตรวจ

## วงจร 5 ขั้น

ทุกงานเดินตาม 5 ขั้นนี้ ขั้นไหนทำแค่ไหนขึ้นกับขนาดงาน ปัญหาที่พบหลัง release จะเริ่ม Plan รอบใหม่ วงจรจึงเป็นวงวน ไม่ใช่เส้นตรง

| ขั้น | ทำอะไร | Artifact | Gate |
| --- | --- | --- | --- |
| 1. Plan | ทวน requirement แตก story ประเมินความเสี่ยง | plan ใน `.claude/plans/` (งาน M และ L) | Gate 1: Product Owner อนุมัติ plan |
| 2. Build | เขียนโค้ดทีละ story รัน Check กับ Build แล้ว commit บน branch และติ๊ก story ใน plan | commit ที่มี story id | ไม่มี gate ใหม่ ทำตาม plan ที่ผ่าน Gate 1 |
| 3. Test | เจ้าของอ่านโค้ดและลองบนเครื่อง แล้วจึงเขียนและรัน test | test | เจ้าของสั่ง test |
| 4. Review | `/code-review` ใน context สะอาดอ่าน diff | findings ของ reviewer | แก้ Important ก่อน Gate 2 |
| 5. Verify | รันคำสั่ง Check, Test, Build จริง | ผลรันจริงที่ยกมาในรายงาน | Gate 2: Product Owner อ่าน findings และผลรันจริง · merge เมื่อ Product Owner พูดว่า "merge" เท่านั้น |

**บทบาท:** หม่อนเป็น Product Owner ของทุกระบบ ผู้ขอระบบยืนยันว่าหัวข้อ Requirements ของ plan ตรงกับที่ต้องการก่อน Product Owner อนุมัติที่ Gate 1 เมื่อ Product Owner เป็นผู้พัฒนาด้วย ให้ git hook และ `/code-review` เป็นผู้ตรวจที่ไม่ได้เขียนงาน และให้ release ขึ้น production มีผู้อนุมัติอย่างน้อยหนึ่งคนที่ไม่ใช่ผู้พัฒนา

### ขนาดงาน S/M/L

| ขนาด | ตัวอย่าง | Plan | Review |
| --- | --- | --- | --- |
| S | แก้คำผิด, แก้ไฟล์เดียว, ปรับ style, อัปเกรดมาตรฐาน int-dev ที่คัด template ตรงตัว | ไม่มีไฟล์ plan ไม่มี Gate 1 | ไม่มี review ทำแค่ Verify |
| M | ฟีเจอร์เล็กในโดเมนเดียว, อัปเกรดมาตรฐานที่ต้องตัดสิน dependency หรือ process | ไฟล์ plan + Gate 1 | review ครั้งเดียวตอนจบ (มี `C<n>` เพิ่มหลัง review ให้ review เฉพาะส่วนที่เพิ่ม) |
| L | ฟีเจอร์ข้ามโดเมน, migration, auth, หน้าจอใหม่, รับ INT ครั้งแรกในโปรเจกต์ที่มีกระบวนการเดิมอยู่แล้ว (แตะ CI, git hook และวิธีทำงานของทั้งทีม) | ไฟล์ plan แบ่งเป็น milestone + Gate 1 | 1 milestone = 1 session, review ครั้งเดียวต่อ milestone (มี `C<n>` เพิ่มหลัง review ให้ review เฉพาะส่วนที่เพิ่ม) |

ตัดสินขนาดก่อนเริ่มทุกครั้ง ถ้าไม่แน่ใจระหว่างสองขนาด ให้ถามเจ้าของหนึ่งข้อตามรูปแบบการถาม (A/B พร้อมข้อที่แนะนำ) ก่อนเขียน plan ไม่เผื่อขนาดใหญ่เอง แล้วเขียนเหตุผลหนึ่งบรรทัดใน plan

ขนาดเป็นเกณฑ์เลือกขั้นตอนตามความเสี่ยง ไม่ใช่การประมาณเวลา และตอน intent เป็นจุดที่รู้น้อยที่สุด (Cone of Uncertainty) จึงมีสามข้อกำกับ:

- requirement กำกวมตอน intent ไม่ใช่ S ข้อที่เจ้าของยังตอบไม่ได้หลัง clarify ทำให้งานต้องมี PRD แม้เป็น M เพราะตารางวัดจากโค้ดที่แตะ ไม่ได้วัดความไม่แน่นอน
- `/int:clarify` ทบทวนขนาดหนึ่งครั้งจากคำตอบ ใหญ่ขึ้นปรับเองได้ เล็กลงต้องให้ Product Owner เห็นด้วย และเขียนเหตุผลว่าปรับจากอะไรเป็นอะไร
- `/int:pr` บันทึกบรรทัด `ผลจริง:` (ขนาดตอน intent→ตอนจบ, จำนวน story, commit และรอบ clarify) ใต้ `G2-M<n>` หรือใน PR ของงาน S ไว้ทบทวนตารางนี้จากงานจริงแทนการเดา

### Gate และการ merge

- **Gate 1:** Product Owner อนุมัติ plan ไม่มีโค้ดก่อน Gate 1 (ยกเว้นงาน S)
- **เจ้าของตรวจ (ไม่ใช่ Gate):** โค้ดครบแล้ว Claude เปิดระบบบนเครื่อง ส่งข้อความสามบรรทัด (`เปลี่ยน:`, `ไฟล์:`, `ลองที่:`) แล้วหยุด ยังไม่เขียน test จนกว่าเจ้าของอ่านโค้ด ลองระบบ และสั่ง test
- **Gate 2:** Product Owner อ่าน findings ของ reviewer, สิ่งที่แก้หลังเจ้าของตรวจ และผลรันจริงที่ยกมา ไม่ใช่คำสรุปว่า "ผ่าน"
- **Merge:** commit ทีละ story บน branch ของงาน merge เข้า main เมื่อ Product Owner พูดว่า "merge" เท่านั้น การ release ขึ้น production ใช้กติกาในหัวข้อ Deploy

### Test หลังเจ้าของตรวจ ตามชนิดงาน

เขียน test เมื่อเจ้าของอ่านโค้ด ลองระบบ และสั่ง test แล้วเท่านั้น เขียนจาก "ทดสอบแยก:" ของ story ไม่ใช่จากโค้ด test ไม่ผ่านให้แก้โค้ด ห้ามแก้หรือลบ test ให้ผ่าน

| ชนิดงาน | เขียนอะไร |
| --- | --- |
| logic, function | unit test |
| API, server action, handler | integration test ที่เรียกผ่าน interface จริง |
| หน้าจอ, component | component test หรือ e2e ของ flow หลัก (e2e รันตอน release) |
| bug | test ที่ทำให้ bug เกิดซ้ำได้ |
| style (CSS, SCSS), ข้อความ | ไม่มี test อัตโนมัติ เทียบ screenshot หรืออ่านตรวจ แล้วเขียน "ไม่ได้วัด" พร้อมเหตุผล |
| config, เอกสาร | คำสั่งตรวจ (validate, lint) แทน test |

rule ของแต่ละ stack ปรับตารางนี้ให้ตรงกับเครื่องมือของ stack นั้น

**Coverage:** โค้ดที่แก้ต้องมี test ครอบ 80% ขึ้นไป วัดเฉพาะส่วนที่แก้ ไม่ใช่ทั้งโปรเจกต์ ถ้าวัดไม่ได้ เช่น SCSS หรือข้อความ ให้เขียนว่า "ไม่ได้วัด" พร้อมเหตุผล ห้ามเขียน test หลอกเพื่อให้ได้ตัวเลข

## รายละเอียดแต่ละขั้น

### เครื่องมือตามเฟส

| เฟส | command | เครื่องมือ | ผลลัพธ์ |
| --- | --- | --- | --- |
| Requirement | `/int:intent`, `/int:clarify` | - | `.claude/prds/<name>.prd.md` ตาม `.claude/prds/TEMPLATE.md` หรือ `## Intent` ใน plan |
| Design | `/int:plan` | ADR, agent Plan, `mockup-builder` และ `a11y-reviewer` เมื่อมีหน้าจอใหม่ | `docs/adr/NNNN-*.md` |
| Plan (Gate 1) | `/int:plan`, `/int:analyze` | `.claude/plans/TEMPLATE.md`, agent Plan (analyze) | `.claude/plans/<YYYY-MM-DD>-<slug>.plan.md` พร้อมบรรทัดหัวของ INT |
| Build | `/int:build` | `modern-web-guidance` (งาน HTML/CSS/JS ฝั่ง client) | commit ทีละ story |
| Test/Review (Gate 2) | `/int:verify` | `/code-review` (ข้อตรวจ = `rules/int.md`), `/security-review` (เกณฑ์ `int:owasp-top-10`), `db-reviewer`, `a11y-reviewer`, verifier ใน context ใหม่ | findings และผลรันจริง |
| Deploy | `/int:pr`, `/int:release` | `git push -u` branch งาน + `gh pr create` คนเป็นผู้ merge · release: version, `CHANGELOG.md`, e2e, tag | PR, tag `v<เลข>` |
| Maintain | — | ไม่มี agent ประจำ งานใหม่เปิดเป็น task แล้วเริ่ม `/int:intent` | plan ใหม่ |

ตามขนาดงาน: S ไม่มี PRD และไม่มีไฟล์ plan, M และ L เขียนไฟล์ plan, PRD ใช้เมื่องาน L หรือ requirement ยังกำกวม ไม่ใช้ skill ภายนอกที่แย่งขั้นของ INT: `using-git-worktrees`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review` (ขัดกับกฎคนเขียนทีละคน ห้ามสร้าง worktree เองนอก Orca และ review ผ่าน `/code-review`), `finishing-a-development-branch` (มีตัวเลือก merge เองและลบ worktree) และ `executing-plans` (ลบ workspace และ review ซ้ำกับ `/int:verify`)

modern-web-guidance (`@googlechrome`) เปิดทุก repo และล็อก commit ของ marketplace ไว้ใน `.claude/settings.json` ใช้ตอน Build งาน HTML/CSS/JS ฝั่ง client ทำตาม SKILL.md ของ skill (รัน `modern-web-guidance@latest` ผ่าน `npx -y` หรือ `pnpx` ที่ allow ไว้) ไม่มีเน็ตหรือ Node ต่ำกว่า 22 ให้ทำงานต่อโดยไม่ใช้ guide และบอกในสรุป repo ที่ไม่มีหน้าเว็บตั้ง `"modern-web-guidance@googlechrome": false` ได้ `/int:init` ไม่เปลี่ยนกลับ skill `chrome-extensions` มาด้วยเพราะอยู่ใน plugin เดียวกัน

### Slash command ตามขั้น

หนึ่งขั้นเป็นหนึ่ง command ของ plugin `int` ทุกตัวเป็น skill ที่ผู้ใช้หรือ coordinator ใน Orca สั่งทีละขั้น (worker เรียกผ่าน Skill tool ได้ จึงไม่ตั้ง `disable-model-invocation`) Claude ไม่เรียก skill ของขั้นเองถ้าไม่ได้ถูกสั่ง (skill how-to ของ stack เช่น `int:nextjs-prisma`, `int:nextjs-better-auth`, `int:nextjs-rbac` และ skill ออกแบบ `int:ui-designer`, `int:int-ux-writing` เรียกเองได้เมื่องานตรงกับ description) และไม่เรียก command ถัดไปต่อเอง `<base>` ในคำสั่ง git คือ branch ที่งานจะ merge เข้า (`git config branch.<branch งาน>.base` ถ้าตั้งไว้ ไม่ตั้งคือ `main`) ทุกตัวตรวจเงื่อนไขก่อนเริ่มจากไฟล์ ไม่ผ่านให้บอก command ที่ควรเรียกแทนแล้วหยุด และจบด้วยชื่อ command ถัดไป `/int:flow` อ่านอย่างเดียว บอกขั้นปัจจุบันและ command ที่ควรเรียกต่อ งานหน้าจอเรียก `/int:ui-brief` ก่อนหรือหลัง intent ได้ (ไม่บังคับ) เพื่อเก็บความต้องการเป็น `docs/mockups/<slug>/brief.md` แล้ว `/int:intent`, `/int:clarify` และ `mockup-builder` อ่านต่อ ไม่ถามซ้ำ branch ที่ไม่มี plan แต่แก้ไฟล์ plan/spec/prd นอก `.claude/plans/` ได้คำเตือนแทนการเดาว่าเป็นงาน S skill ที่ไม่มี `int:` นำหน้า (เช่น `intent`) คือ skill ของโปรเจกต์ ติดตั้ง plugin ระดับ project ไม่ใช่ user เพราะชื่อ skill ชนกับ repo อื่นที่มี spec workflow ของตัวเอง

| command | เงื่อนไขก่อนเริ่ม | ทำ | จบด้วย |
| --- | --- | --- | --- |
| `/int:intent <งาน>` | ยังไม่มี plan ของงานนี้ | เช็ก repo เบา, ขนาด S/M/L + เหตุผล, branch จาก main, PRD (L หรือกำกวม) หรือ plan ที่มีแค่บรรทัดหัว + Intent | S → `/int:build`, M/L → `/int:clarify` |
| `/int:clarify` | M/L, plan ยังไม่มี `## Clarify` หรือมีป้าย `[NEEDS CLARIFICATION: …]` ค้าง | ถามไม่เกิน 5 ข้อ ไม่มีจุดกำกวมเขียน "ไม่มี" แล้วทบทวนขนาดจากคำตอบ | **หยุด** รอคำตอบ → `/int:plan` |
| `/int:plan` | M/L, Clarify ตอบครบ | plan ตาม `TEMPLATE.md` | → `/int:analyze` |
| `/int:analyze` | M/L, `สถานะ: draft` | รัน `plan-check.sh` จนไม่มี `FAIL` แล้วเรียก agent Plan หนึ่งครั้งตรวจเนื้อหา แก้ CRITICAL/HIGH แล้วรันสคริปต์ซ้ำ (ไม่เรียก agent ซ้ำ) เขียน `Analyze: สะอาด <วันที่>` และตาราง `### สิ่งที่แก้หลัง analyze` ใต้ `## Gate 1 questions` | **หยุด** Gate 1 |
| `/int:build` | S หรือ `approved` มี story ค้าง หรือเจ้าของสั่ง test (`T-M<n>` ค้าง) | รอบโค้ด: ทีละ story โค้ด, Check/Build, commit, ติ๊ก ครบแล้วเปิดระบบและส่งข้อความสามบรรทัด · รอบ test: เขียนและรัน test แล้วติ๊ก `T-M<n>` | รอบโค้ด: **หยุด** เจ้าของตรวจ · รอบ test: → `/int:verify` |
| `/int:converge` | (ป้ายบอกทาง) | แจ้งว่าการตรวจงานที่ขาดย้ายไปอยู่ใน `/int:verify` แล้วหยุด ไม่อ่าน plan ไม่เรียก agent ไม่แก้ไฟล์ | → `/int:verify` |
| `/int:verify` | build และ test เสร็จ (`T-M<n>` ติ๊กและไม่มี `C<n>` ค้าง), `G2-M<n>` ยังไม่ติ๊ก | reviewer ตาม diff (รอบหลังมี `C<n>` อ่านเฉพาะ `git diff <commit ใน review ถึง:>..HEAD`), แก้ Important, verifier เทียบทุก story และ R# ของ milestone ก่อนรันรอบเต็ม ขาดให้ต่อท้าย `## Converge` | ขาด → `/int:build`, ครบ → **หยุด** Gate 2 |
| `/int:pr` | PO บอกว่าผ่าน Gate 2 (ในแชทหรือผ่าน coordinator) | ติ๊ก `G2-M<n>` พร้อมบรรทัด `ผลจริง:` (งาน S ไม่มี ใส่คำตอบ PO และ `ผลจริง:` ใน PR body), push branch งาน (ไม่ push ถ้าโค้ดเปลี่ยนหลังรอบ test นั้น), เปิด PR, PR ของ milestone สุดท้าย merged แล้วแก้เป็น `done` | **หยุด** PO merge เอง |
| `/int:release` | PO สั่ง release | PR ที่ merge ตั้งแต่ tag ก่อน → เสนอเลข, branch `release/v<เลข>`, manifest + `CHANGELOG.md`, Check/Build/Test/Gate 2/E2E, เปิด PR, tag หลัง merge | **หยุด** PO ยืนยันเลขและผล แล้ว PO merge |

| command | S | M | L |
| --- | --- | --- | --- |
| `/int:clarify`, `/int:plan`, `/int:analyze` | ข้าม | ✔ (clarify 0 ข้อได้, analyze ครั้งเดียว) | ✔ |
| `/int:converge` | ป้ายบอกทางไป `/int:verify` | ป้ายบอกทางไป `/int:verify` | ป้ายบอกทางไป `/int:verify` |
| `/int:verify` | แค่ Check/Test/Build | ตอนจบ | ทุก milestone |

**รู้ขั้นจากไฟล์** (ตรวจบนลงล่าง ข้อแรกที่ตรงคือขั้นปัจจุบัน): อยู่บน main ไม่มี plan → intent · branch `release/*` → release · branch งานที่ไม่มี plan ของ branch นี้ แต่แก้ไฟล์ `.md` ที่ชื่อมี plan/spec/prd นอก `.claude/plans/` → เตือน ไม่เดา · branch งานที่ไม่มี plan ของ branch นี้ (งาน S): ยังไม่มี commit → build · มี commit แต่ไม่มี commit ที่ subject ขึ้นต้น `test:` → รอเจ้าของตรวจ (สั่ง test แล้ว → build, ตรวจแล้วและไม่มี test ให้เขียน → verify) · มี commit `test:` → verify แล้วรอ Gate 2 → pr · plan มีแค่ Intent หรือยังไม่มี Requirements แต่มีป้าย `[NEEDS CLARIFICATION: …]` ค้าง → clarify · มี `## Clarify` (คำถามที่ตอบแล้ว หรือ "ไม่มี") แต่ไม่มี Requirements → plan · `draft` ไม่มีบรรทัด `Analyze: สะอาด` → analyze · `draft` มีบรรทัดนั้น → รอ Gate 1 · `approved` + story (`S<n>`, `C<n>`) ค้าง `- [ ]` → build · story ค้างมีแต่ `- [!]` → รอเจ้าของปลด BLOCKED · story ของ milestone ครบ แต่ `T-M<n>` ไม่ติ๊กหรือยังไม่มี → รอเจ้าของตรวจ (สั่ง test แล้ว → build) · `T-M<n>` ติ๊กและ `G2-M<n>` ไม่ติ๊ก (ไม่ว่ามี `## Converge` เดิมหรือไม่) → verify แล้วรอ Gate 2 · `G2-M<n>` ติ๊ก ยังไม่มี PR → pr · PR ที่มี milestone สุดท้าย merged → done

งาน L: Gate 2 ทุก milestone PO เลือกว่า `/int:pr` จะ push และเปิด PR ทุก milestone หรือแค่ติ๊ก `G2-M<n>` แล้วทำ milestone ถัดไปบน branch เดิม (PR เดียวตอนจบ) `/int:pr` บันทึกที่เลือกเป็นบรรทัด `PR ของ L: ทุก milestone | ตอนจบ` ใต้ `### คำตอบ Gate 1` PR ทุก milestone: milestone ถัดไปแตก branch ใหม่จาก main หลัง PR ก่อนหน้า merge

### 1. Plan: requirement อยู่ใน plan

- ผู้ขอเล่าปัญหาด้วยภาษาของตัวเองให้ Claude ฟัง Claude ทวน requirement ประเมินความเสี่ยง แตก story เขียน Check ของแต่ละ story แล้วหยุดรอ Gate 1
- Clarify (M/L): ก่อนเขียน plan ถาม Product Owner ไม่เกิน 5 ข้อ เรื่อง scope, requirement และ data model เรียงผลกระทบมากก่อน ตามรูปแบบการถามใน `rules/int.md` ไม่มีจุดกำกวมก็ไม่ต้องถาม (เขียน "ไม่มี" ใต้ `## Clarify`) เขียนคำตอบลงหัวข้อที่เกี่ยวและบันทึกใต้ `## Clarify`
- requirement กำกวมหรือเสี่ยงสูง (เงิน ข้อมูลส่วนบุคคล migration) ซักให้ชัดก่อนเขียน plan
- plan ใช้โครงตาม `.claude/plans/TEMPLATE.md` ทุกหัวข้อ หัวข้อที่ไม่เกี่ยวเขียน "ไม่มี" ห้ามลบ
- ไม่แน่ใจเรื่องไหนใน PRD หรือ plan ให้ใส่ป้าย `[NEEDS CLARIFICATION: <คำถาม>]` ตรงจุดนั้นแทนการเดา `/int:clarify` ตั้งคำถามจากป้ายก่อน แล้วลบป้ายเมื่อได้คำตอบ ป้ายที่ค้างตอน analyze เป็น `FAIL` จาก `plan-check.sh` ต้องถามเจ้าของก่อนแก้
- Constitution check: `rules/int.md` คือ constitution ไม่มีไฟล์แยก plan ใส่หนึ่งบรรทัดต่อกฎที่เกี่ยวกับงาน ✅ หรือ ❌ พร้อมเหตุผล กฎที่นับคือทุกบรรทัดในหัวข้อ Gate, ขนาดงาน, Plan, คนเขียนทีละคน, ข้อตรวจตอน review, Corporate Identity และ ห้าม ❌ ต้องแก้หรือมีเหตุผลใน plan
- Complexity Tracking (อยู่ใน Constitution check ไม่ใช่ขั้นใหม่): checklist ก่อนออกแบบ 3 ข้อ ไม่เพิ่ม abstraction, layer หรือ dependency ที่ไม่จำเป็น · ไม่เพิ่มตารางเกินจำเป็นตาม `.claude/rules/data-design.md` · ทดสอบแบบ integration ก่อน ข้อที่ไม่ผ่านเขียนในตาราง Complexity Tracking: ข้อ, เหตุผล, ทางที่ง่ายกว่าและเหตุที่ไม่เลือก
- ผลกระทบต่อ data model: มีทุก plan ไม่มีให้เขียน "ไม่มี" งานที่เพิ่มหรือแก้ตารางเขียนตาม `.claude/rules/data-design.md` (หรือ ADR เมื่อเป็นการตัดสินใจเชิงโครงสร้าง) ก่อนเขียน migration
- ทุก requirement มีรหัส R1, R2, … ทุก story ระบุ R# ที่ครอบ และวิธีทดสอบแยก (คำสั่งหรือ test ที่รันได้โดยไม่ต้องรอ story อื่น) ทุก R# มี story story ขนาด L ใหญ่เกินหนึ่ง commit ให้หั่นเป็นหลาย story ที่ละชิ้นทดสอบได้เอง
- PRD ที่ `.claude/prds/<name>.prd.md` ตามโครง `.claude/prds/TEMPLATE.md` (แหล่งจริง `source/13-prd-template.md`: ปัญหา, ผู้ใช้, user stories, acceptance criteria AC#, นอกขอบเขต, design) เฉพาะงาน L หรือ requirement กำกวม งาน M เขียน `## Intent` ใน plan
- Analyze (M/L): ก่อนขอ Gate 1 รันสคริปต์ `plan-check.sh` ตรวจรูปแบบจนไม่มี `FAIL` (ไม่ใช้ agent) แล้วเรียก agent Plan (อ่านอย่างเดียว) หนึ่งครั้งตรวจเฉพาะเนื้อหาตาม brief ใน `rules/agents.md` แก้ CRITICAL/HIGH แล้วรันสคริปต์ซ้ำโดยไม่เรียก agent ใหม่ แสดงตาราง `### สิ่งที่แก้หลัง analyze` พร้อม `WARN` ของสคริปต์และ MEDIUM/LOW ที่ Gate 1 เรียก agent ซ้ำได้เฉพาะเมื่อเจ้าของขอแก้แล้ว Intent, AC# ของ PRD, Requirements, ผลกระทบต่อ data model หรือระดับข้อมูลเปลี่ยน
- ซักถาม plan: อะไรอาจพัง ขั้นไหนเสี่ยงที่สุด และทางเลือกที่ไม่เลือก วนจนคนที่ไม่เคยเห็นบทสนทนาลงมือตามได้
- คำถามถึง Product Owner ใช้รูปแบบการถามใน `rules/int.md` หัวข้อ Gate 1 ของ plan ถามเฉพาะเรื่อง design ที่เกิดขึ้นตอนเขียน plan ไม่มีให้เขียน "ไม่มี" แล้วขออนุมัติอย่างเดียว
- Product Owner ตอบในแชทหรือผ่าน coordinator แล้ว Claude แก้บรรทัดหัวเป็น `approved` ใส่ `อนุมัติโดย: <ชื่อ> <วันที่>` และบันทึกคำตอบใต้ `### คำตอบ Gate 1`
- ผู้ขอยืนยัน Requirements แล้ว Product Owner อนุมัติ บันทึกเป็น `.claude/plans/<YYYY-MM-DD>-<slug>.plan.md` (ที่เดียว เครื่องมือไม่อ่าน plan ที่อื่น) พร้อมบรรทัดสถานะ (ขึ้นต้นด้วย `สถานะ:` ตรงตัว ห้ามใช้แบบอื่นเช่น `**Status**:` เพราะ `/int:doctor` อ่านบรรทัดนี้ marker ที่เครื่องมืออ่าน เช่น `สถานะ:`, `Analyze: สะอาด`, `## Clarify`, `## Converge` คัดตรงตัว ห้ามแปลแม้ repo ใช้ภาษาอังกฤษ) แล้ว commit (Gate 1) ไม่มีโค้ดก่อน commit นี้

โครงเต็มอยู่ใน `.claude/plans/TEMPLATE.md` (แหล่งจริง `source/12-plan-template.md`): บรรทัดหัว, เหตุผลขนาด, Intent, Clarify, Constitution check, ผลกระทบต่อ data model, Requirements (R#), Milestone + story, Risks, ตัดสินใจเอง, Gate 1 questions

- บรรทัด story เขียนเป็น `- [ ] **<ID> <ชื่อ>** (<ขนาด>) (R#) ทดสอบแยก: <...> Done: <...>` ใต้บรรทัดมีบรรทัดย่อย `ไฟล์:`, `ตาม:`, `ไม่ทำ:` (ไม่ใช่ checkbox, plan เก่าไม่มีก็ใช้ต่อได้) ติ๊กเป็น `- [x]` ได้หลัง commit ของ story และเมื่อมีบรรทัดย่อย `ผลตรวจ: <คำสั่ง Check, Build> → <ยอดรวมจากการรันจริง>` ของ story นั้น (คำว่า "เสร็จแล้ว" จาก agent หรือ worker ไม่นับ) ไม่รัน test ต่อ story ไม่ติ๊กก่อน ไม่รวมติ๊กตอนจบ ไปต่อไม่ได้: เปลี่ยนเป็น `- [!]` เพิ่มบรรทัดย่อย `BLOCKED: <เหตุผลบรรทัดเดียว และสิ่งที่ต้องได้เพื่อไปต่อ>` ปลดแล้วกลับเป็น `- [ ]` และลบบรรทัด BLOCKED `- [!]` นับเป็น story ค้าง (ยังไม่ครบ) story ที่ติ๊กไปแล้วไม่ต้องย้อนเติม
- ท้ายทุก milestone มีสองบรรทัดตามลำดับ: `- [ ] **T-M<n>** เจ้าของตรวจแล้ว เขียน test` แล้ว `- [ ] **G2-M<n>** Gate 2` ติ๊ก `T-M<n>` เมื่อเจ้าของตรวจและสั่ง test แล้ว เขียน test ตาม "ทดสอบแยก:" ครบ และไฟล์ test ที่เขียนรันผ่าน (ไม่รวม e2e) มีบรรทัดย่อย `ตรวจโดย: <ชื่อ> <วันที่>` และ `ผลตรวจ:` ไม่มี test ให้เขียนใส่ `ผลตรวจ: ไม่ได้วัด (<เหตุผล>)` story `C<n>` ใต้ `## Converge` ที่ทำโค้ดแล้ว เปิด `T-M<n>` ของ milestone นั้นกลับเป็น `- [ ]`
- plan เก่า: ไม่มี `T-M<n>` ให้ `/int:build` เติมก่อน `G2-M<n>` story ที่ค้าง `ผลตรวจ: รอ test` นับว่าโค้ดเสร็จ รัน Check, Build แล้วติ๊ก
- งาน L แบ่ง story เป็น milestone ที่จบได้ใน session เดียว
- งาน L ที่มีมากกว่าหนึ่ง milestone: แบ่งเป็นส่วนที่ลองใช้ได้จริงต้นจนจบ ไม่แบ่งตามชั้น ใต้หัวข้อมี `จบแล้วลองได้:` (กฎเต็มใน `/int:plan`)

### 2. Design: ADR และ mockup

- เมื่อมีการตัดสินใจเชิงโครงสร้าง บันทึกเป็น ADR (`docs/adr/NNNN-*.md`, สถานะ proposed → accepted → superseded) ถ้า plan เปลี่ยนการตัดสินใจเดิม ให้เขียน ADR ใหม่ที่ supersede ฉบับเดิมใน commit เดียวกัน
- งานที่มีผู้ใช้: ใช้ ISO 9241-210 เป็นแกน เริ่มด้วย Jobs To Be Done และ Service Blueprint แล้วเขียนผลลงหัวข้อ Requirements
- งานหน้าจอ: ให้ `mockup-builder` (sonnet) ทำ mockup ตาม `.claude/design/DESIGN.md` ด้วยวิธีของ skill `int:ui-designer` และ `int:int-ux-writing` จาก plan ที่ clarify แล้วและ UI brief ที่ลิงก์ไว้ (ถ้ามี จาก `/int:ui-brief`) เจอ user journey ที่ยังไม่ clarify ให้กลับ `/int:clarify` ไม่เดาแทน ตรวจกับ Nielsen's 10 Heuristics แล้วให้ Product Owner ยืนยันก่อนลงมือ
- จุดที่น่ากังวลหรือนโยบายขัดกัน ระบุในหัวข้อ Risks และปิดกับเจ้าของนโยบายก่อนลงมือ
- ถ้า design ทำให้ Requirements เปลี่ยน ให้แก้ plan แล้วขอ Gate 1 ใหม่

### 3. Build และ Test: เจ้าของตรวจก่อนเขียน test

- เริ่ม session ด้วยการอ่าน plan แล้วหา story แรกที่ยังไม่ติ๊ก (`grep -n '^\s*- \[ \]' <plan>`) ส่วน `- [!]` คือค้าง ไม่ใช่เสร็จ plan คือสิ่งที่ส่งต่อระหว่าง session
- รอบโค้ด: ลงมือทีละ story ตามลำดับใน plan เขียนโค้ด รัน Check กับ Build แล้ว commit ยังไม่เขียน test ทำต่างจาก plan ต้องแก้ plan ใน commit เดียวกัน
- เจ้าของตรวจ: โค้ดครบแล้วเปิดระบบบนเครื่องและส่งข้อความสามบรรทัด แล้วหยุดให้เจ้าของอ่านโค้ดและลอง
- รอบ test (เจ้าของสั่ง): เขียน test ตามตาราง "Test หลังเจ้าของตรวจ ตามชนิดงาน" รันเฉพาะไฟล์ที่เขียน test fail ให้แก้โค้ด ห้ามแก้หรือลบ test เพื่อให้ผ่าน
- UI ใช้ token และ component ตาม `.claude/design/DESIGN.md` เท่านั้น

### 4. Review และ Verify: ตรวจด้วยหลักฐาน ไม่ใช่คำยืนยัน

- คำสั่ง Check, Test, Build ต้องรันได้ด้วยคำสั่งเดียวและคืนค่า non-zero เมื่อพัง (กำหนดใน AGENTS.md และแท็บ Profile)
- Check ของทุก story และทุกข้อใน Success Criteria ต้องตรวจด้วยคำสั่งได้
- Review: `/code-review` ใน context ใหม่ รอบแรกตรวจ `git diff <base>...HEAD` รอบหลังเติม `C<n>` ตรวจเฉพาะ `git diff <commit ใน review ถึง:>..HEAD` เทียบกับข้อตรวจใน `rules/int.md` แก้ Important ทั้งหมด ที่เหลือแจ้งที่ Gate 2 รวม findings ทุกรอบ reviewer เฉพาะทางตาม diff: `/security-review` (auth, permission/authz, API, ข้อมูลส่วนบุคคล, secret, upload, input จากภายนอก, คอลัมน์ระดับอ่อนไหวหรือความลับ, crypto, key, export ข้อมูลส่วนบุคคล · ใช้ skill `int:owasp-top-10` หมวดที่ตรงกับ diff เป็นเกณฑ์ เรื่องข้อมูลและ crypto ใช้หมวด A04), `db-reviewer` (schema, migration, query: `prisma/`, db-functions, `supabase/migrations/`, SQL), `a11y-reviewer` (UI ที่โต้ตอบได้)
- Verify: verifier ใน context ใหม่เทียบทุก story และ R# ของ milestone กับ `git diff <base>...HEAD` เป็นตาราง `มี`/`ขาด` พร้อม `file:line` ก่อน (ตารางนี้ไม่อยู่ในเพดาน 10 ข้อ) มีข้อ `ขาด` ให้ส่งผลกลับทันทีโดยไม่รันคำสั่งตรวจ session หลักไม่แก้โค้ดในขั้นนี้: ต้องมี R# ใหม่ให้หยุดขอ Gate 1 ใหม่ นอกนั้นต่อท้าย plan ด้วย `## Converge <n> (M<k>)` ใส่ story `- [ ] **C<n> <ชื่อ>** (R#) ทดสอบแยก: ...` พร้อม `review ถึง: <commit>` และ `findings:` (Important ที่แก้แล้วพร้อมไฟล์ และ Nit ที่เหลือ) commit แล้วหยุดไป `/int:build` → เจ้าของตรวจและสั่ง test → `/int:verify` ใหม่ เมื่อครบแล้ว verifier จึงรัน Check, Test, Build และบรรทัด `- Gate 2:` ของ AGENTS.md (ถ้ามีและไม่ใช่ `ไม่มี`) จริง หลังแก้ Important ครบ (ไม่รัน test ต่อ story และไม่รัน e2e) ผลที่ใช้ที่ Gate 2 ต้องผ่านครบทุกคำสั่งบน commit เดียวกัน `/int:pr` ไม่ push ถ้าไฟล์นอก `.claude/plans/` เปลี่ยนหลัง commit นั้น ล้มให้แก้โค้ดแล้วรันเฉพาะตัวที่ล้ม แก้แตะไฟล์นอก `.claude/plans/` ต้องรันเต็มชุดอีกรอบบน commit สุดท้าย ดู coverage ตามเกณฑ์ งานหน้าจอเทียบ screenshot ทุกธีมที่ระบบมี (light และ dark หรือ light อย่างเดียวตาม DESIGN.md ของระบบ) กับ mockup ผ่าน `int:screenshot-verdict`
- Gate 2: git hook ผ่าน และ Product Owner อ่าน findings กับผลรันจริง รายงานว่าเสร็จได้เมื่อแนบผลการรันจริงเท่านั้น

### 5. Commit: ทีละ story

- commit ทีละ story บน branch ของงาน ใส่ story id ใน subject เช่น `feat: S3 <สรุป>` แล้วติ๊ก story นั้นใน plan หลัง commit
- git hook ต้องผ่าน ห้ามข้ามด้วย `--no-verify`
- merge เข้า main เมื่อ Product Owner พูดว่า "merge" เท่านั้น

### Deploy: คนกดเอง

- ปิด branch ด้วย `/int:pr` เปิด PR แล้วคนเป็นผู้ merge
- release เมื่อ Product Owner สั่งเท่านั้น (`/int:release`) รวมหลาย PR ที่ merge แล้วเป็นหนึ่ง version `MAJOR.MINOR.PATCH` บันทึก `CHANGELOG.md` รัน test เต็มชุดและ e2e ตอนนั้น Product Owner ยืนยันเลขและผล แล้ว merge เอง จึงติด tag `v<เลข>` บน commit ที่โค้ดตรงกับที่ test
- คำสั่ง deploy production ถูก deny ไว้ใน `settings.json` Claude เตรียม release ได้ แต่ผู้รับผิดชอบ release เป็นคนอนุมัติและรันเอง
- rollback ต้องเป็นคำสั่งเดียวที่ซ้อมบน staging แล้ว
- หลัง release ทำเอกสารให้ตรงกับโค้ด อัปเดต Decision Log หรือ ADR และเปลี่ยนสถานะ plan เป็น done

| สภาพแวดล้อม | Agent ทำได้ |
| --- | --- |
| Development | deploy ได้เอง |
| Staging | deploy ได้เมื่อ check ทั้งหมดผ่าน |
| Production | เตรียม release ได้ แต่คนเป็นผู้อนุมัติและกด |

### Maintain: ปิดวงจร

- ไม่มี agent ประจำ งานใหม่ (Orca automation, ticket ใน SC - IT Request Tracking) เปิดเป็น task แล้วเริ่ม Plan รอบใหม่
- เหตุการณ์ (error, ticket) ให้ Claude วินิจฉัยแบบอ่านอย่างเดียว แล้วเริ่ม Plan รอบใหม่ แก้ได้เฉพาะผ่าน plan ใหม่ หรือ runbook ที่อนุมัติไว้ล่วงหน้า เช่น rollback
- บันทึกบทเรียนที่ `docs/lessons/<YYYY-MM-DD>-<slug>.md` หนึ่งเรื่องหนึ่งไฟล์ หัวข้อ 4 บรรทัด: เกิดอะไร, สาเหตุ, แก้อย่างไร, กฎ (ถ้ามี) รูปแบบอยู่ใน `docs/lessons/README.md` ที่ `/int:init` วางให้
- การลบโค้ดที่ไม่ใช้ทุกเดือนเป็น plan ขนาด S หรือ M ตามปกติ
- Claude ทำผิดเรื่องเดียวกันครั้งที่สอง: Claude เสนอกฎหนึ่งบรรทัดในรายงานท้ายงาน แล้วเพิ่มใต้ `## Things Claude gets wrong` ใน AGENTS.md หลัง Product Owner ตอบโอเคเท่านั้น

## Quality gate บนเครื่อง

รอบนี้ยังไม่ใช้ GitHub บังคับกติกา ตัวบังคับอยู่บนเครื่องของผู้พัฒนา 2 ชั้น

| ชั้น | ใช้อะไร | กันอะไร |
| --- | --- | --- |
| Git hook | `lefthook.yml` | ทุกคน ทั้งคนและ Claude: commit หรือ push ไม่ได้ถ้า check ไม่ผ่าน |
| Permission | `deny` ใน `.claude/settings.json` | Claude อ่านหรือแก้ secret, ข้าม hook, push เข้า main, force push และ deploy production เองไม่ได้ |

```yaml
# lefthook.yml: คำสั่งชุดเดียวกับใน AGENTS.md
# pre-push ไม่รัน test: test รันใน /int:verify และ /int:release ส่วน /int:pr ไม่ push ถ้าโค้ดเปลี่ยนหลังรอบ test
output: [summary, failure]   # คำสั่งที่ผ่านไม่พิมพ์ output
pre-commit:
  parallel: true
  commands:
    lint:
      glob: "*.{ts,tsx,js,jsx,css}"
      run: pnpm exec eslint {staged_files}
    secrets:
      run: gitleaks ...   # สแกน secret ในไฟล์ที่ stage
pre-push:
  commands:
    no-main:
      run: test "$(git rev-parse --abbrev-ref HEAD)" != "main"
    check:
      run: pnpm check:all
    build:
      run: pnpm build
```

`deny` จับ pattern ของข้อความคำสั่ง จึงกัน flag รวมได้ไม่ครบ (มีแค่ `-fu`/`-uf` ส่วน `-fq`, `-vf` ฯลฯ หลุดได้) และไม่เพิ่ม glob กว้างอย่าง `-*f*` เพราะจะกัน `git push -u origin feat/x` ไปด้วย ด่านจริงของ force push คือ guard hook ของโปรเจกต์ (PreToolUse) และ branch protection เมื่อทีมเพิ่มบน GitHub

push เข้า main กันทั้งแบบ `git push origin main` และแบบระบุปลายทาง เช่น `HEAD:main` หรือ `x:refs/heads/main` ส่วน `--no-verify` กันทุกตำแหน่งในคำสั่ง ข้อความ commit ที่มีคำว่า `--no-verify` หรือ ` -n ` จึงถูกกันไปด้วย ให้เขียนข้อความลงไฟล์แล้วใช้ `git commit -F <ไฟล์>` คำสั่งที่มี option ก่อน `push` เช่น `git -C <path> push` ยังหลุด deny และ `no-main` ของ lefthook ดูแค่ชื่อ branch ที่ยืนอยู่ ไม่ดูปลายทาง ด่านจริงของ main จึงเป็น branch protection

ใส่ `"prepare": "lefthook install"` ใน `package.json` เพื่อให้ hook ติดตั้งเองตอน `pnpm install` ต้องเพิ่ม `lefthook` ใน devDependencies ก่อนหรือใน commit เดียวกัน ไม่อย่างนั้น `pnpm install --frozen-lockfile` (CI, Docker) จะพัง build ที่ไม่มี `.git` เช่น Docker ให้ใช้ `--ignore-scripts` หรือกัน script นี้ไว้ ข้อจำกัดคือคนยังพิมพ์ `--no-verify` ข้ามได้ แต่ Claude ถูก deny ไว้ เมื่อทีมโตขึ้นค่อยเพิ่ม CI บน GitHub โดยใช้คำสั่งชุดเดียวกัน

### เปิดระบบบนเครื่อง

- compose ทั้งระบบมีชุดเดียวต่อโปรเจกต์ `name:` เป็นข้อความตายตัว ไม่ใช้ตัวแปร และไม่ตั้ง `COMPOSE_PROJECT_NAME` ทุกงานและทุก worktree ใช้ container ชุดเดิม เปิดระบบให้เจ้าของลองทีละงาน
- ทำงานขนานหลาย worktree: แยกเฉพาะ DB ตอนเขียนโค้ดชื่อ `<app>_<งาน>` ใน Postgres ตัวเดิม (`docker compose exec db createdb`) และแยกพอร์ต dev server ต่อ worktree เจ้าของตั้ง `DATABASE_URL` กับพอร์ตใน `.env` ครั้งหนึ่งต่อ worktree และเป็นคนรัน migration ส่วน `db-test` ใช้ร่วมกัน จึงรัน test ที่แตะ DB ทีละ worktree และเริ่ม `db-test` ใหม่ก่อนรัน repo ที่แยก DB แบบนี้ไม่ได้ (Supabase, WordPress) งานที่แตะ DB รอคิว
- เปิดด้วย `docker compose up -d --build --wait --remove-orphans` (บรรทัด `- Local:` ของ `AGENTS.md`)
- ข้อมูลอยู่ใน named volume และเป็นข้อมูลสมมติ port ผูก `127.0.0.1` ไม่ใส่ secret จริง บริการของ test อยู่ใน `profiles: [test]` ของไฟล์เดียวกัน
- ปิดด้วย `docker compose --profile test down` หรือ `docker compose --profile test stop` ห้ามใส่ `-v` ต้องล้างข้อมูลให้ agent พิมพ์คำสั่งให้ เจ้าของรันเอง
- ก่อนเปิดครั้งแรก agent อ่านไฟล์ compose (ไม่เปิด `.env` และไม่รัน `docker compose config` เพราะพิมพ์ค่าจาก `.env`): DB ที่แอปและ `migrate` ต่อต้องเป็นบริการในชุดเดียวกัน และ port ผูก `127.0.0.1` ค่ามาจาก `env_file` หรือตัวแปรที่ตรวจไม่ได้ให้ถามเจ้าของก่อนเปิด
- DB ของ compose ที่เปิดให้เจ้าของลองนับเป็น DB กลาง: งานที่มี migration ใหม่ต้องขอคิวจากผู้ประสานงานก่อนเปิดระบบ เปิดไม่ขึ้นหรือเจอ migration ของงานอื่นที่ branch นี้ไม่มีให้หยุดถามเจ้าของ
- Supabase ใช้ชุด `docker/supabase/` ที่มีชื่อตายตัวอยู่แล้ว ห้ามแก้

## Override กฎ

- ไฟล์ที่คัดจาก template (`.claude/rules/`, `.claude/agents/`, `.claude/plans/TEMPLATE.md`, `.claude/prds/TEMPLATE.md`) ไม่แก้ตรงๆ ถ้าโปรเจกต์ต้องทำต่างจากกฎข้อไหน ให้เพิ่มบรรทัด `> override: <ทำอะไรแทนและเพราะอะไร>` ใต้กฎข้อนั้น (คำว่า `override:` ตรงตัว blockquote อื่นนับเป็นการแก้ไฟล์) บรรทัดนี้ชนะกฎข้างบน `/int:doctor` เทียบไฟล์ด้วย `diff -I` ที่ข้ามบรรทัดแบบนี้ และ `/int:init` เตือนก่อนทับไฟล์ที่มีบรรทัดนี้
- บรรทัด override ใช้เพิ่มกฎได้ด้วย เช่น ไฟล์ constitution ของโปรเจกต์ที่ analyze ต้องตรวจเพิ่ม หรือ agent ของโปรเจกต์ที่ไม่ใช่ reviewer
- รูปแบบเก่าของ 0.10.0 (`> <ชื่อโปรเจกต์>: …`) `/int:doctor` รายงานเป็น ⚠️ ให้เปลี่ยนเป็น `> override: …`
- โปรเจกต์ที่ไม่ใช้ lefthook เขียน `> override: lefthook <ใช้อะไรแทนและเพราะอะไร>` ใน `AGENTS.md` แล้วไม่ต้องมี `lefthook.yml` `/int:doctor` ข้ามข้อ lefthook และแสดงเหตุผล
- โปรเจกต์ที่ไม่ใช้โครง `domains` เขียน `> override: int-checks <ใช้อะไรแทนและเพราะอะไร>` ใน `AGENTS.md` เพื่อยกเว้น `scripts/int-checks/` ทั้งชุด `/int:init` ไม่วางสคริปต์กับ `int-checks.config.mjs` ไม่เพิ่ม `check:*` และถามคำสั่ง Check ของโปรเจกต์เอง ส่วน `/int:doctor` ข้ามข้อสคริปต์ check ชุดกลางและแสดงเหตุผล

## Corporate Identity

- ลำดับแหล่งอ้างอิง: INT Brand Guidelines → INT System Standard → `.claude/design/DESIGN.md` ของแต่ละ repo ถ้าขัดกัน ชั้นบนชนะ
- UI ของระบบ INT ใช้ token และ component ตาม `DESIGN.md` เท่านั้น ห้ามใส่ค่าสี ฟอนต์ หรือระยะตรงๆ ในโค้ด บังคับด้วย lint ใน `check:all`
- pattern หน้าจอใหม่ที่ยังไม่มีในมาตรฐาน ทำ mockup ให้ Product Owner อนุมัติก่อน แล้วเพิ่มเข้า INT System Standard
- ระบบที่จะออกนอก Corporate Identity ต้องมี ADR บอกเหตุผล
- งานของลูกค้าภายนอกใช้ `DESIGN.md` ตามแบรนด์ลูกค้า ไม่ใช้ Corporate Identity ของ INT

## โครงสร้างโฟลเดอร์

✏️ INT ดูแล (คัดลอกด้วย `/int:init`) · 🤖 สร้างระหว่างทำงาน

```text
<repo>/
├── CLAUDE.md                 # ✏️ @AGENTS.md + เรื่องเฉพาะ Claude Code (ไม่เกิน 2 KB)
├── GEMINI.md                 # ✏️ เรื่องเฉพาะ Google Antigravity (เฉพาะ `tool=both`, ไม่เกิน 2 KB)
├── AGENTS.md                 # ✏️ หัวไฟล์ (int-dev, stack, design), คำสั่ง Check / Test / Build / Gate 2, Workflow (ไม่เกิน 8 KB)
├── lefthook.yml              # ✏️ quality gate บนเครื่อง (ของโปรเจกต์ ตัดงานที่ซ้ำกับ Check ได้)
├── package.json              # "prepare": "lefthook install"
├── .mcp.json                 # MCP ที่ทีมใช้ร่วม (ถ้ามี)
├── .claude/
│   ├── settings.json         # ✏️ เปิด int และ modern-web-guidance, deny
│   ├── settings.local.json   # ค่าส่วนตัว (gitignore)
│   ├── rules/
│   │   ├── int.md            # ✏️ 5 ขั้น, ขนาดงาน, gate, รูปแบบ plan, Corporate Identity, ข้อตรวจตอน review
│   │   ├── agents.md         # ✏️ subagent ไหนใช้เมื่อไร, model และ effort
│   │   ├── ux-writing.md     # ✏️ ข้อความบนหน้าจอ ภาษาไทย
│   │   ├── data-design.md    # ✏️ ออกแบบตาราง (3NF, view, JSON, data contract) โหลดเมื่อแตะ schema, migration, SQL, ADR
│   │   ├── data-protection.md # ✏️ ระดับข้อมูล 4 ระดับ, TLS, เข้ารหัสคอลัมน์อ่อนไหว, รหัสผ่าน/token, กุญแจ, ไฟล์และ export (OWASP A04) โหลดเมื่อแตะ schema, migration, SQL, ADR, plan, crypto
│   │   └── stack/            # ✏️ rule ของ stack (ถ้ามี) addon supabase อยู่ใน stack/supabase/
│   ├── agents/               # ✏️ db-reviewer.md, a11y-reviewer.md, mockup-builder.md
│   ├── design/DESIGN.md      # ✏️ Corporate Identity ของ repo นี้
│   ├── prds/                 # 🤖 PRD ของงานใหญ่ + TEMPLATE.md
│   └── plans/                # 🤖 1 change = 1 ไฟล์, TEMPLATE.md = โครง plan (⚙️ จาก plugin)
│       └── completed/        # 🤖 เนื้อ story ที่เสร็จแล้ว (<plan>-history.md)
├── .agents/                  # ⚙️ เฉพาะ `tool=both` สร้างจาก `.claude/` และ plugin ห้ามแก้ตรง
│   ├── hooks.json            # int-guard (PreToolUse) บังคับ permissions.deny ของ repo ใน agy
│   ├── rules/                # ตัวชี้ไป `.claude/rules/` ไฟล์ละหนึ่ง rule (trigger + @include หรือแบ่งตาม ## )
│   ├── agents/               # db-reviewer.md, a11y-reviewer.md, mockup-builder.md แบบ Antigravity
│   └── scripts/              # สคริปต์จาก plugin ที่ Antigravity เรียกใช้ (plan-check.sh, int-guard.sh)
└── docs/
    ├── adr/                  # การตัดสินใจที่อยู่ยาว
    └── lessons/              # บทเรียนหลังเกิดเหตุ
```

`db-reviewer`, `a11y-reviewer` และ `mockup-builder` คัดลอกลง `.claude/agents/` ของ repo ด้วย `/int:init` ส่วน `int:screenshot-verdict` มากับ plugin `int` อัปเดตพร้อม plugin

`.gitignore` ต้องมี `.claude/settings.local.json`, `.claude/worktrees/`, `CLAUDE.local.md` และ `.claude/settings.json.bak-int` (ไฟล์สำรองตอน `/int:init` รวม settings) ส่วน `.claude/plans/` และ `.claude/prds/` ต้อง commit เพราะเป็นหลักฐานของ gate

### เลือกที่วางให้ถูก

| ต้องการ | วางที่ | บังคับได้จริงไหม |
| --- | --- | --- |
| บริบทและคำสั่งที่ใช้ทุก session | `CLAUDE.md` / `AGENTS.md` | ไม่ (คำแนะนำ) |
| 5 ขั้น, gate และข้อตรวจตอน review | `.claude/rules/int.md` | ไม่ |
| subagent ไหนใช้เมื่อไร, model และ effort | `.claude/rules/agents.md` | ไม่ |
| subagent ที่ทุก repo ใช้ร่วม | `.claude/agents/` (จาก `/int:init`), plugin `int` | ไม่ |
| ห้าม Claude/Antigravity รันคำสั่งหรืออ่านไฟล์ | `settings.json` → `permissions.deny` (agy อ่านผ่าน `.agents/hooks.json`) | ใช่ (Claude และ agy ผ่าน `int-guard`) |
| check ที่ต้องผ่านก่อน commit และ push | `lefthook.yml` | ใช่ (ทุกคน) |

ไฟล์ใน `~/.claude/` ของแต่ละคนเป็นของส่วนตัว ห้ามใส่กฎที่ทีมต้องใช้ร่วมไว้ที่นั่น

## การติดตั้ง

```json
{
  "extraKnownMarketplaces": {
    "int-dev": { "source": { "source": "github", "repo": "iNT-Mahidol/int-dev" } },
    "googlechrome": { "source": { "source": "github", "repo": "GoogleChrome/modern-web-guidance", "ref": "583b65a74d801452949eee62242c1e432b804b1e" } }
  },
  "enabledPlugins": {
    "int@int-dev": true,
    "modern-web-guidance@googlechrome": true
  },
  "permissions": {
    "allow": ["Read(./.env.example)", "Bash(git status)", "Bash(git diff *)", "Bash(git log *)", "Bash(npx -y modern-web-guidance@latest *)", "Bash(pnpx modern-web-guidance@latest *)"],
    "deny": [
      "Read(**/.env)", "Read(**/*.env)", "Read(**/.env.local*)", "Read(**/.env.*.local)", "Read(**/.env.dev*)", "Read(**/.env.test*)",
      "Read(**/.env.stag*)", "Read(**/.env.prod*)", "Read(**/.env.uat*)", "Read(**/.env.qa*)", "Read(**/.env.ci*)", "Read(**/.env.preview*)",
      "Read(**/.env.sit*)", "Read(**/.env.docker*)", "Read(**/.env.e2e*)", "Read(**/.env.live*)", "Read(**/.env.beta*)", "Read(**/.env.demo*)",
      "Read(**/.env.sandbox*)", "Read(**/.env.bak*)", "Read(**/.env.backup*)", "Read(**/.env.old*)", "Read(**/.env.orig*)", "Read(**/.env.save*)",
      "Read(**/.env.copy*)", "Read(**/.env.tmp*)", "Read(**/.env.temp*)", "Read(**/.env~)", "Read(**/.env.secret*)", "Read(**/.env.example.*)",
      "Read(**/.env.keys)", "Read(**/.env.vault)", "Read(**/.env.me)", "Read(**/.env-*)", "Read(**/.env_*)", "Read(**/.envrc)",
      "Read(**/secrets/**)",
      "Edit(**/.env)", "Edit(**/*.env)", "Edit(**/.env.local*)", "Edit(**/.env.*.local)", "Edit(**/.env.dev*)", "Edit(**/.env.test*)",
      "Edit(**/.env.stag*)", "Edit(**/.env.prod*)", "Edit(**/.env.uat*)", "Edit(**/.env.qa*)", "Edit(**/.env.ci*)", "Edit(**/.env.preview*)",
      "Edit(**/.env.sit*)", "Edit(**/.env.docker*)", "Edit(**/.env.e2e*)", "Edit(**/.env.live*)", "Edit(**/.env.beta*)", "Edit(**/.env.demo*)",
      "Edit(**/.env.sandbox*)", "Edit(**/.env.bak*)", "Edit(**/.env.backup*)", "Edit(**/.env.old*)", "Edit(**/.env.orig*)", "Edit(**/.env.save*)",
      "Edit(**/.env.copy*)", "Edit(**/.env.tmp*)", "Edit(**/.env.temp*)", "Edit(**/.env~)", "Edit(**/.env.secret*)", "Edit(**/.env.example.*)",
      "Edit(**/.env.keys)", "Edit(**/.env.vault)", "Edit(**/.env.me)", "Edit(**/.env-*)", "Edit(**/.env_*)", "Edit(**/.envrc)",
      "Edit(**/secrets/**)",
      "Bash(git commit *--no-verify*)", "Bash(git commit -n *)", "Bash(git commit * -n)", "Bash(git commit * -n *)",
      "Bash(git commit -nm *)", "Bash(git commit -anm *)", "Bash(git push *--no-verify*)",
      "Bash(git push * main)", "Bash(git push * main *)", "Bash(git push *:main)", "Bash(git push *:main *)",
      "Bash(git push *refs/heads/main)", "Bash(git push *refs/heads/main *)", "Bash(git push *--all*)", "Bash(git push *--mirror*)",
      "Bash(git push --force *)", "Bash(git push -f *)", "Bash(git reset --hard *)",
      "Bash(git push --force)", "Bash(git push -f)", "Bash(git push --force-with-lease*)", "Bash(git push * --force*)",
      "Bash(git push * -f)", "Bash(git push * -f *)", "Bash(git push -fu*)", "Bash(git push -uf*)", "Bash(git push * -fu*)", "Bash(git push * -uf*)", "Bash(git push *+*)", "Bash(git reset --hard)", "Bash(git reset * --hard*)",
      "Bash(git diff *--output*)", "Bash(git log *--output*)", "Bash(git diff *--no-index*)",
      "Bash(docker compose down *-v*)", "Bash(docker compose * down *-v*)", "Bash(docker-compose down *-v*)", "Bash(docker-compose * down *-v*)",
      "Bash(docker volume rm *)", "Bash(docker volume remove *)", "Bash(docker volume prune*)", "Bash(docker system prune *--volumes*)",
      "Bash(pnpm deploy:prod *)"
    ]
  }
}
```

`allow` ของคำสั่ง Check, Test, Build มาจาก stack (`templates/stacks/<stack>/stack.json`) `/int:init` รวมเข้าให้ (allow ของ e2e เข้าเฉพาะเมื่อ `package.json` มี script นั้น)

ถ้าโปรเจกต์มี `.claude/settings.json` อยู่แล้ว `/int:init` รวมให้แทนการทับ: allow และ deny ของโปรเจกต์อยู่ครบตามลำดับเดิม เพิ่มเฉพาะกฎที่ยังไม่มี, เปิด `int@int-dev`, key อื่น (`hooks`, `env` ฯลฯ) ใช้ค่าของโปรเจกต์ เพิ่มเฉพาะ key ที่ยังไม่มี แสดง diff และถามก่อนเขียน สำรองไฟล์เดิมเป็น `.claude/settings.json.bak-int` ถ้าโปรเจกต์ห้าม Claude แก้ `settings.json` init จะแสดง JSON ที่รวมแล้วให้คนวางเอง ของ ECC ไม่ลบให้ (เป็นงานของ `/int:init migrate`)

| ชนิดโปรเจกต์ | ตรวจจาก | stack |
| --- | --- | --- |
| Next.js | `next` ใน package.json ที่ root หรือ `apps/*`, `packages/*` ของ monorepo (มี `@supabase/supabase-js` เพิ่ม addon supabase) | `nextjs` |
| WordPress theme | `style.css` มี `Theme Name:` | `wp-theme` |
| WordPress plugin | ไฟล์ PHP ที่รากมี `Plugin Name:` | `wp-plugin` |
| Event landing (Astro) | `astro.config.*` | `event-landing` |

1. commit `.claude/settings.json` คนที่ clone repo จะได้ plugin `int` และ deny ชุดเดียวกันโดยไม่ต้องตั้งเอง
2. รัน `/int:init` ครั้งเดียวต่อ repo เพื่อคัดลอกไฟล์ตามโครงสร้างข้างบน แล้วใช้ `/int:doctor` ตรวจว่ายังตรงมาตรฐาน
3. ตรวจด้วย `claude plugin list` ว่า `int@int-dev` เปิดอยู่
4. อัปเดต plugin `int` กับ repo เดียวก่อน แล้วค่อยขยายไประบบอื่น

ชื่อคำสั่ง deploy ใน deny ให้เปลี่ยนตามที่แต่ละระบบใช้จริง

### Plugin อื่นใน repo INT

Claude เลือก skill จากคำอธิบาย ถ้ามีสอง plugin ที่ทำงานเดียวกัน Claude อาจหยิบขั้นตอนของอีกชุดมาใช้แทน จึงกำหนด plugin ต่อเฟสไว้ในตาราง "เครื่องมือตามเฟส"

| Plugin | ใน repo INT | เหตุผล |
| --- | --- | --- |
| modern-web-guidance (`@googlechrome`) | เปิด (repo ที่ไม่มีหน้าเว็บปิดได้) | guide ของ web platform สมัยใหม่จาก Google Chrome ใช้ตอน Build งาน HTML/CSS/JS ฝั่ง client ล็อก marketplace ที่ commit ของ release (ตอนนี้ v1.0.4 commit `583b65a`) ส่วนคำสั่ง `npx -y modern-web-guidance@latest` ตามต้นทาง ยอมรับว่าแพ็กเกจ npm รุ่นใหม่ถึงทุกเครื่องทันทีที่ Google publish allow เฉพาะชื่อแพ็กเกจนี้ ไม่ allow `npx *` |
| impeccable, ui-ux-pro-max, design | เปิดได้ | งานดีไซน์ |
| engineering, product-management | เปิดได้ | เรียกด้วยชื่อเต็ม ไม่ชน แต่ review ต้องผ่าน `/code-review` เสมอ |

### ความต่อเนื่องระหว่าง session

ไม่มีสมุดจดนอก repo ไฟล์ plan ใน repo คือสิ่งที่ส่งต่อระหว่าง session

- ทุก session เริ่มจากอ่าน plan แล้วหา story แรกที่ยังไม่ติ๊ก (ข้าม `- [!]`) story ครบแต่ `T-M<n>` ไม่ติ๊กคือรอเจ้าของตรวจ งาน L ใช้ 1 milestone = 1 session ใหม่
- บรรทัด story เขียนเป็น `- [ ] **S1 <ชื่อ>**` เพราะตัว sync จับ `^\s*- \[x\] \*\*<ID>\b`
- ติ๊ก story หลัง commit ที่มี story id ใน subject เท่านั้น
- ตอน compact ให้เก็บ: path ของ plan, story id ที่กำลังทำ, ไฟล์ที่แก้, คำสั่ง check และผลล่าสุด
- การตัดสินใจที่มีผลเกิน session ต้องลง plan หรือ ADR

### สภาพแวดล้อม WSL

- Claude Code, plugin และ repo ทั้งหมดอยู่ฝั่ง WSL plugin อยู่ที่ `~/.claude/plugins` ของ Linux แยกจาก Claude ฝั่ง Windows
- เก็บ repo ไว้ใน filesystem ของ Linux เช่น `~/projects/` ห้ามไว้ใต้ `/mnt/c/` เพราะช้าและ file watching ไม่นิ่ง
- e2e ด้วย Playwright ต้องติดตั้ง browser ใน WSL ด้วย `pnpm exec playwright install --with-deps chromium`
- เปิด repo ใน VS Code ผ่าน WSL extension เพื่อให้ editor กับ Claude Code เห็นไฟล์ชุดเดียวกัน

## CLAUDE.md, AGENTS.md และ rules/int.md

AGENTS.md เป็นกฎชุดเดียวที่ agent ทุกตัวอ่าน `CLAUDE.md` มีแค่บรรทัด `@AGENTS.md` กับพฤติกรรมเฉพาะ Claude Code

- เริ่มด้วย `/int:init` แล้วตัดให้เหลือเฉพาะสิ่งที่คนมาใหม่ต้องรู้ในวันแรก CLAUDE.md ไม่เกิน 2 KB และ AGENTS.md ไม่เกิน 8 KB (`/int:doctor` เตือน)
- ทุกบรรทัดต้องผ่านคำถาม "ถ้าลบบรรทัดนี้ Claude จะทำผิดไหม" ถ้าไม่ ให้ลบ
- Claude ทำผิดเรื่องเดียวกันครั้งที่สอง: Claude เสนอกฎหนึ่งบรรทัดในรายงานท้ายงาน แล้วเพิ่มเข้า AGENTS.md หลัง Product Owner ตอบโอเคเท่านั้น
- ใช้ `IMPORTANT` เน้นได้ไม่เกินหนึ่งหรือสองบรรทัด และแก้ไฟล์เหล่านี้ผ่าน commit เหมือนโค้ด

| ใส่ | ไม่ใส่ |
| --- | --- |
| คำสั่ง build, test, lint ที่ Claude เดาไม่ได้ | สิ่งที่อ่านจากโค้ดแล้วรู้เอง |
| กฎที่ต่างจากค่าปกติของภาษา | convention มาตรฐานที่ Claude รู้อยู่แล้ว |
| การตัดสินใจทางสถาปัตยกรรมเฉพาะโปรเจกต์ | เอกสาร API ละเอียด (ใส่ลิงก์แทน) |
| ข้อควรระวังที่ไม่ชัดเจน | ข้อมูลที่เปลี่ยนบ่อย |

### ส่วนบังคับใน AGENTS.md

```markdown
int-dev: <เวอร์ชัน>
stack: <stack>
design: <design>

## Commands
- Check: pnpm check:all (ต้องผ่านทุกตัว)
- Test: pnpm test (เขียวทั้งหมด ห้ามข้ามหรือลบ test ที่ fail ไม่มี e2e)
- Build: pnpm build
- Gate 2: ไม่มี (คำสั่งตรวจก่อน Gate 2 เพิ่มจาก Check, Test, Build เช่น CI ในเครื่อง ไม่มี e2e)
- E2E: pnpm test:e2e (รันเฉพาะตอน release ด้วย /int:release)
- Local: docker compose up -d --build --wait --remove-orphans (เปิดระบบให้เจ้าของลองก่อนเขียน test)
## Verifying your work
ก่อนรายงานว่า story เสร็จ รัน Check กับ Build และแนบผลลัพธ์ ส่วน Test กับ Gate 2 รันใน /int:verify หลังเจ้าของตรวจโค้ดและสั่ง test ยังไม่ได้รันห้ามรายงานว่าผ่าน ถ้า test fail ให้แก้โค้ด ไม่ใช่แก้ test
## Workflow
อ่าน .claude/plans/<YYYY-MM-DD>-<slug>.plan.md ก่อนเริ่ม ทำตาม 5 ขั้นใน .claude/rules/int.md commit ทีละ story แล้วติ๊ก story หลัง commit นั้น โค้ดครบแล้วหยุดให้เจ้าของอ่านและลองก่อนเขียน test เดินตามขั้นด้วย /int:intent → /int:clarify → /int:plan → /int:analyze → /int:build → เจ้าของตรวจ → /int:build (รอบ test) → /int:verify → /int:pr ไม่รู้ว่าอยู่ขั้นไหนใช้ /int:flow
## Things Claude gets wrong
- (เพิ่มตามกฎทำผิดสองครั้ง หลัง Product Owner ตอบโอเค)
```

### rules/int.md

ไฟล์เดียวที่รวมกฎการทำงานของ INT และ `/code-review` ใช้เป็นข้อตรวจ

- 5 ขั้นและ gate: ไม่มีโค้ดก่อน Gate 1 และไม่ merge ก่อน Product Owner พูดว่า "merge"
- ที่เก็บ plan, บรรทัดหัว plan `สถานะ · ขนาด (S/M/L) · อนุมัติโดย · ผู้ขอยืนยัน · Task`, บรรทัด story และการติ๊ก
- ขนาดงาน S/M/L ตัดสินก่อนเริ่มทุกครั้งตามตาราง "ขนาดงาน S/M/L" ถ้าไม่แน่ใจให้ถามเจ้าของหนึ่งข้อก่อนเขียน plan (ไม่เผื่อขนาดใหญ่) แล้วเขียนเหตุผลหนึ่งบรรทัดใน plan ทบทวนหนึ่งครั้งหลัง clarify และบันทึกผลจริงตอนเปิด PR
- UI ตาม `.claude/design/DESIGN.md` และ Nielsen's 10 Heuristics
- coverage ของโค้ดที่แก้ 80% ขึ้นไป วัดไม่ได้ให้เขียน "ไม่ได้วัด" พร้อมเหตุผล
- ข้อตรวจตอน review: ตรงกับ Requirements ของ plan, ไม่มีงานนอกขอบเขต, ไม่มี secret หรือข้อมูลส่วนบุคคลใน log, คอลัมน์ใหม่หรือที่เปลี่ยนความหมายมีระดับใน `## ระดับข้อมูล` ของ plan และป้องกันตาม `rules/data-protection.md` (ระดับอ่อนไหว/ความลับ, crypto หรือ key ผ่าน `/security-review` ด้วย `int:owasp-top-10` หมวด A04), โค้ดทำตาม rule ใน `rules/stack/` ที่ `paths:` ตรงกับไฟล์ที่แก้ Important คือสิ่งที่ทำให้ระบบพัง ข้อมูลรั่ว หรือผิดนโยบาย เรื่องชื่อและสไตล์เป็น Nit
- reviewer เฉพาะทางเรียกเมื่อ diff เข้าเงื่อนไขเท่านั้น: `/security-review` (auth, permission/authz, API, ข้อมูลส่วนบุคคล, secret, upload, input จากภายนอก, คอลัมน์ระดับอ่อนไหวหรือความลับ, crypto, key, export ข้อมูลส่วนบุคคล · ใช้ skill `int:owasp-top-10` หมวดที่ตรงกับ diff เป็นเกณฑ์ เรื่องข้อมูลและ crypto ใช้หมวด A04), `db-reviewer` (schema, migration, query: `prisma/`, db-functions, `supabase/migrations/`, SQL), `a11y-reviewer` (UI ที่โต้ตอบได้) reviewer เพิ่มของ stack เป็นของแต่ละ repo rule ใน `rules/stack/` เตือนซ้ำตอน Claude แตะไฟล์ในโฟลเดอร์นั้น
- รูปแบบการถามที่ Gate: ข้อเท็จจริงให้ AI เปิดไฟล์ หรือรันคำสั่งหาเอง ถามคนเฉพาะ design, scope, data model, content และขนาดงาน (เมื่อไม่แน่ใจ) ทุกข้อมีคำตอบที่แนะนำพร้อมเหตุผลสั้น ผลที่ตามมาเป็นภาษาคน และทางเลือกให้เลือก ห้ามถามปลายเปิดเชิงเทคนิค
- plan ตาม `.claude/plans/TEMPLATE.md`: constitution check, ผลกระทบต่อ data model, R# โยง story, วิธีทดสอบแยก, `G2-M<n>` ท้ายทุก milestone, clarify ไม่เกิน 5 ข้อก่อนเขียน plan, คำถาม Gate 1 เฉพาะ design ที่เกิดตอนเขียน plan
- slash command ตามขั้น (`/int:intent` … `/int:pr`) และ "รู้ขั้นจากไฟล์"
- คนเขียนทีละคน: เขียนโค้ดได้ worktree ละหนึ่งคน (ใช้ worktree ที่ Orca สร้าง, ห้ามสองงานแก้ไฟล์เดียวกัน, แยก DB ตอนเขียนโค้ดและพอร์ตต่อ worktree, migration ลง DB กลางรวม DB ของ compose และเปิดระบบให้เจ้าของลองทีละครั้งผ่านผู้ประสานงาน) และ subagent ที่แก้ไฟล์ได้ทำทีละตัว (หัวข้อ "ทำงานคู่ขนาน")

### Google Antigravity

repo ที่มีคนใช้ Antigravity ใช้ `/int:init tool=both` กฎยังอยู่ที่ `.claude/rules/` ที่เดียว Antigravity อ่าน `AGENTS.md` และ `GEMINI.md` เอง ส่วน `.agents/rules/` เป็นตัวชี้ที่ดึงเนื้อจาก `.claude/rules/` ด้วย `@[ชื่อ](path)` (ไฟล์ที่เกิน 24,000 bytes หลังขยาย include จะถูกแบ่งตามหัวข้อ `## ` เป็น `<ชื่อ>.md`, `<ชื่อ>-2.md`, … โดยใช้ frontmatter เดียวกัน และ `/int:doctor` เตือนเมื่อหัวข้อเดียวเกิน 24,000 bytes ด้วย `WARN agy-rule-too-large` หรือกฎ `always_on` รวมเกิน 60,000 bytes ด้วย `WARN agy-rules-total`), `.agents/agents/` เป็น reviewer เนื้อเดียวกับ `.claude/agents/` และ `.agents/scripts/` เก็บสคริปต์ที่คัดจาก plugin เช่น `plan-check.sh` (ที่มา: antigravity.google/docs หน้า Customization discovery, Rules, Custom subagents, Migrating from Claude Code อ่านเมื่อ 20 Dec 2026)

- `.agents/hooks.json` (`int-guard` แบบ `PreToolUse`) เรียก `.agents/scripts/int-guard.sh` อ่านรายการ `permissions.deny` เดิมจาก `.claude/settings.json` ของ repo และปฏิเสธพร้อมเหตุผลเมื่ออ่านรายการไม่ได้หรือสคริปต์ล้ม (fail-closed, รองรับ Linux/macOS/WSL ต้องมี `bash` และ `jq`) กฎที่แปลงไม่ได้ เช่น `WebFetch` หรือ `mcp__` พิมพ์ `WARN agy-deny-unmapped` ให้เห็นใน init และ doctor ข้อ 11 ส่วน lefthook และ gitleaks ยังเป็นด่านหลังเหมือนเดิม
- ติดตั้ง plugin ใน agy ด้วย `agy plugin install https://github.com/iNT-Mahidol/int-dev` (รันคำสั่งเดิมซ้ำเพื่ออัปเดตและแทนที่ชุดเดิม) ใช้คำสั่ง `/int:*` ได้ตามตารางแปลค่าใน `GEMINI.md` (`${CLAUDE_PLUGIN_ROOT}`, `$ARGUMENTS`, subagent และคำสั่ง review) และหยุดรอที่ Gate 1, Gate 2 เหมือนเดิม ผลลองรายคำสั่งอยู่ใน `README.md` งาน L เปิด conversation ใหม่ก่อนลงมือทุก milestone (บอกไว้ใน `GEMINI.md` แทนบรรทัดที่ `/int:analyze` และ `/int:pr` บอกใน Claude Code)
- `/int:doctor` ข้อ 11 สร้าง `.agents/` ใหม่จาก `.claude/` และสคริปต์ใน plugin แล้วเทียบ เตือนเมื่อไม่ตรง

### ส่วนบังคับใน CLAUDE.md

```markdown
@AGENTS.md

# Claude Code only
## Subagents
- เรียกเฉพาะ subagent ใน .claude/rules/agents.md และเฉพาะเมื่อมีเหตุตามตารางนั้น
- ทุกครั้งที่ส่งงาน กำหนดรูปแบบผลลัพธ์: รายการไม่เกิน 10 ข้อ มี file:line ห้ามแปะโค้ด log หรือเนื้อไฟล์
## Session
- plan คือสิ่งที่ส่งต่อระหว่าง session เริ่มจาก story แรกที่ยังไม่ติ๊ก (ข้าม `- [!]`) story ครบแต่ `T-M<n>` ไม่ติ๊กคือรอเจ้าของตรวจ ห้ามเขียน test ก่อนเจ้าของสั่ง
- ตอน compact ให้เก็บ path ของ plan, story id ที่กำลังทำ, ไฟล์ที่แก้, คำสั่ง check และผลล่าสุด
- คำสั่งถูก deny ให้เขียน BLOCKED: <เหตุผล> แล้วหยุด ห้ามลองซ้ำ
```

## Subagent และ token

ระบบหลาย agent ใช้ token มากกว่าแชทปกติประมาณ 15 เท่า (ตามที่ Anthropic วัดจากระบบของตัวเอง) และคุ้มกับงานที่แยกทำพร้อมกันได้ ไม่คุ้มกับงานที่ทุกส่วนต้องรู้บริบทเดียวกัน จึงใช้ subagent เป็นตัวกรอง context ไม่ใช่การเพิ่มคนในทีม ขนาดงานกำหนดว่าต้อง review แค่ไหน (ตาราง "ขนาดงาน S/M/L")

**1. ใช้ subagent เมื่อไร** (ฉบับเต็มใน `rules/agents.md`)

ใช้ subagent เมื่ออ่านเยอะแต่ผลสั้น หรือต้องการมุมมองใหม่ที่ไม่ลำเอียง งานที่ต้องใช้บริบทบทสนทนาหรือแก้ไฟล์ต่อเนื่องให้ session หลักทำ

| เฟส | subagent |
| --- | --- |
| Requirement | ไม่ใช้ |
| Design | ประเมิน: ผู้ออกแบบสถาปัตยกรรม (agent Plan ที่มากับ Claude Code) เมื่อมีการตัดสินใจเชิงโครงสร้างหรือ ADR, `mockup-builder` สร้างและแก้ mockup ของหน้าจอใหม่ (sonnet โหลด skill `int:ui-designer` และ `int:int-ux-writing` เอง), `a11y-reviewer` เมื่อมีหน้าจอใหม่ |
| Plan | S ไม่มี plan, M session หลักเขียนเอง, L ใช้ Explore ค้นก่อน |
| Analyze ก่อน Gate 1 | ทุกงาน M/L: รันสคริปต์ `plan-check.sh` ตรวจรูปแบบก่อน แล้วเรียก agent Plan (อ่านอย่างเดียว) หนึ่งครั้งตรวจเฉพาะเนื้อหา (ไม่เรียกซ้ำหลังแก้ เรียกซ้ำได้เฉพาะเมื่อเจ้าของเปลี่ยน requirement หรือ data model) |
| ค้น codebase | ทุกขนาด: Explore เมื่ออ่านเยอะแต่ผลสั้น |
| Build | ไม่ใช้ ยกเว้น build พัง ให้ general-purpose แก้ build ตาม brief |
| Review | ทุกงาน M/L ด้วย `/code-review` ผู้รีวิวต้องไม่ใช่คนเขียน |
| Reviewer เฉพาะทาง | ประเมินตาม diff: `/security-review` (auth, permission/authz, API, ข้อมูลส่วนบุคคล, secret, upload, input จากภายนอก, คอลัมน์ระดับอ่อนไหวหรือความลับ, crypto, key, export ข้อมูลส่วนบุคคล · ใช้ skill `int:owasp-top-10` หมวดที่ตรงกับ diff เป็นเกณฑ์ เรื่องข้อมูลและ crypto ใช้หมวด A04), `db-reviewer` (schema, migration, query: `prisma/`, db-functions, `supabase/migrations/`, SQL), `a11y-reviewer` (UI ที่โต้ตอบได้) |
| Verify ก่อน Gate 2 | ทุกงาน M/L: verifier ใน context ใหม่ เทียบทุก story และ R# ของ milestone ก่อนรันคำสั่งตรวจครบชุดพร้อมหลักฐาน (ใน Orca เป็น worker แยก) |
| E2E | เฉพาะตอน release (`/int:release`): subagent รัน `- E2E:` แล้วกรอง log เหลือเฉพาะที่ fail |
| Deploy, Docs | ไม่ใช้ |
| Maintain | ประเมิน: วินิจฉัยแบบอ่านอย่างเดียว |

| ขนาด | subagent |
| --- | --- |
| S | ไม่มี (lefthook พอ หรือ git hook ที่บรรทัด `> override: lefthook` ใน `AGENTS.md` ระบุ) |
| M | analyze + reviewer + verifier (+ เฉพาะทางเมื่อเข้าเงื่อนไข) |
| L | Explore + analyze + reviewer + เฉพาะทาง + verifier |

- ห้ามส่งต่อเป็นทอด subagent ไม่เรียก subagent อื่น
- brief ส่งแค่โค้ดกับ prd/plan ไม่ส่งข้อสรุปที่อยากให้ยืนยัน
- reviewer ไม่เจอปัญหา ไม่ต้องเรียกตัวที่สองมาตรวจซ้ำ
- agent ที่เขียนเองมีให้น้อยที่สุด: `db-reviewer`, `a11y-reviewer`, `mockup-builder` (ใน `.claude/agents/` ของ repo) และ `int:screenshot-verdict` (มากับ plugin เปิดภาพแทน session หลัก) นอกนั้นใช้ `/code-review`, `/security-review` และ agent ที่มากับ Claude Code (Explore, Plan, general-purpose)
- session หลักไม่เปิดไฟล์ภาพ (`.png`) เอง เพราะภาพค้างอยู่ใน context จนจบ session
- brief ตายตัว (ส่งพร้อม path ของ plan ทุกครั้ง ผลไม่เกิน 10 ข้อ ยกเว้นตาราง story และ R# ของ verifier ห้ามแก้ไฟล์):
  - analyze (agent Plan): อ่าน prd (ถ้ามี), plan และ `int.md` ตาม path ที่ได้ (ปกติ `rules/int.md` ระหว่างรับ int ที่ `int-dev:` ไม่ตรงกับ plugin ใช้ `templates/base/.claude/rules/int.md` ของ plugin) สคริปต์ `plan-check.sh` ตรวจโครงสร้าง, รหัส, ป้ายค้าง และ story ขนาด L ไปแล้ว (ใน Antigravity รัน `bash .agents/scripts/plan-check.sh <path ของ plan>` ก่อนเรียก agent) ตรวจเฉพาะเนื้อหา: ทุก AC# ของ prd มี R# ที่ตรงความหมาย, story ทำให้ R# ครบจริงไม่ใช่แค่อ้างรหัส, วิธีทดสอบแยกพิสูจน์ R# นั้นได้และรันได้โดยไม่รอ story อื่น, มีเรื่องกำกวมที่ไม่ได้ติดป้ายหรือไม่, เหตุผลของ ❌ ฟังขึ้นและ Constitution check ไม่ตกกฎที่เกี่ยว, milestone ของงาน L ไม่แบ่งตามชั้น, ไม่มีงานนอก Intent และไม่ขัดกับ PRD หรือกฎใน `int.md` ตอบเป็นตาราง ID, ระดับ, ตำแหน่ง, สรุป, วิธีแก้ ระดับ CRITICAL = ขัดกฎ `rules/int.md` หรือ story ไม่ทำให้ R# ครบจริง, HIGH = AC# ของ prd ไม่มี R# ที่ตรงความหมาย, วิธีทดสอบไม่พิสูจน์ R# หรือรอ story อื่น, ขัดกับ prd/Intent, มีเรื่องกำกวมที่ไม่ได้ติดป้าย หรือเหตุผลของ ❌ ไม่ฟังขึ้น, MEDIUM/LOW = ที่เหลือ
  - verifier (general-purpose ใน context ใหม่): อ่าน plan ส่วนของ milestone นี้และ `git diff <base>...HEAD` ก่อนรันคำสั่งตรวจให้ตอบตารางทุก story และ R# ของ milestone ว่า `มี` หรือ `ขาด` พร้อม `file:line` (ตารางนี้ไม่อยู่ในเพดาน 10 ข้อ) มีข้อ `ขาด` ให้เสนอ `C<n> <ชื่อ> (R#) ทดสอบแยก: ...` และส่งผลกลับทันทีโดยไม่รันคำสั่งตรวจ ครบแล้วจึงรัน Check, Test, Build และบรรทัด `- Gate 2:` ของ `AGENTS.md` (ถ้ามีและไม่ใช่ `ไม่มี`) ครบทุกคำสั่ง ไม่รัน `- E2E:` ยกผลจริงพร้อม commit ที่รัน (และบอกถ้ามีไฟล์ค้าง commit นอก `.claude/plans/`)
- reviewer เฉพาะ stack (เช่น wp-reviewer) เป็นของแต่ละ repo อยู่ใน `.claude/agents/` และประกาศใน `rules/agents.md` ของ repo นั้น ห้ามเรียก subagent ที่ไม่อยู่ใน `rules/agents.md`

**2. effort ของ session หลัก** (ฉบับเต็มใน `rules/agents.md`)

- ค่าเริ่มต้นตามขนาดงาน: S low, M medium, L high
- งานที่เข้าข้อบังคับใช้ opus/high เสมอ: เขียนหรือแก้ plan, การตัดสินใจเชิง design หรือสถาปัตยกรรม, schema หรือ migration, auth หรือ security, ข้อมูลส่วนบุคคล, integration ภายนอก, refactor ข้ามหลายชั้น, ขั้น release
- ห้ามใช้ `xhigh` หรือ `max` เป็นค่าเริ่มต้น ยกขึ้นหนึ่งขั้นเมื่อ review มี Important ที่แก้ไม่ได้ หรือ session วนซ้ำ และบันทึกเหตุผลใน plan ห้ามลดขั้นกลาง story

**3. subagent ส่งผลกลับสั้นเสมอ**

- ตอบเป็นรายการปัญหา แต่ละข้อมี `file:line` ไม่เกิน 10 ข้อ (ยกเว้นตาราง story และ R# ของ verifier) แยก Important กับ Nit
- ห้ามแปะโค้ด log หรือเนื้อไฟล์กลับมา เพราะผลที่ส่งกลับเข้า context หลักทันที

**4. กฎ token ที่ผูกกับไฟล์ใน repo** (plugin `int` ส่งให้ทุก repo)

- plan เกิน 40 KB: ย้ายเนื้อ story ที่เสร็จแล้วไป `.claude/plans/completed/<plan>-history.md` เหลือบรรทัด `- [x] **<ID> <ชื่อ>** → history` ต่อ story รายละเอียด design ที่ยาว (โครง module, รายชื่อไฟล์, key ของ i18n) ไปอยู่ใน PRD หรือ ADR plan เก็บ requirement และ story
- CLAUDE.md ไม่เกิน 2 KB และ AGENTS.md ไม่เกิน 8 KB (`/int:doctor` เตือน)
- ทุก stack มีคำสั่ง check แบบเงียบคำสั่งเดียว (`checkpoint`) ที่พิมพ์แค่ผลรวมกับสิ่งที่พัง
- อ่าน `.env.example` ห้ามอ่าน `.env`
- อ้าง commit จากผล `git log --oneline` ที่รันจริงเท่านั้น
- คำสั่งถูก deny ให้เขียน `BLOCKED: <เหตุผล>` แล้วหยุด ห้ามลองซ้ำ

e2e รันตอน release (`/int:release`) ไม่รันต่อ story หรือ milestone นิสัยระหว่าง session เช่น รวมคำสั่ง shell ไว้ในครั้งเดียว และ `grep -n` ก่อนอ่านไฟล์ใหญ่ อยู่ใน `~/.claude/CLAUDE.md` ของแต่ละคน ไม่คัดลอกเข้า repo

**วัดผล:** เก็บ token ต่อ plan แยกตามขนาด S/M/L จากรายงานการใช้งานของ Claude Code แล้วทบทวนกติกานี้ทุกเดือนพร้อมตัวชี้วัดอื่น

## แนวปฏิบัติประจำวัน

ข้อจำกัดหลักของ Claude คือ context window ยิ่งเต็ม Claude ยิ่งลืมคำสั่งเดิม แนวปฏิบัติส่วนใหญ่จึงเป็นการรักษา context ให้สะอาด

### ระหว่างทำงาน

- ให้ Claude มีทางตรวจงานตัวเองเสมอ ระบุ test, build หรือภาพที่ต้องตรงกัน และขอหลักฐานแทนคำยืนยัน
- สำรวจ → วางแผน → ลงมือ → commit ใช้ plan mode เมื่อแก้หลายไฟล์หรือยังไม่แน่ใจแนวทาง
- prompt ให้เจาะจง ระบุไฟล์ สถานการณ์ และชี้ไปที่โค้ดต้นแบบ ใช้ `@` อ้างไฟล์แทนการอธิบาย
- แก้ทิศทางเร็ว กด `Esc` เพื่อหยุด `Esc Esc` หรือ `/rewind` เพื่อย้อนกลับ

### จัดการ context

- `/clear` ทุกครั้งที่เปลี่ยนไปทำงานที่ไม่เกี่ยวกัน แก้เรื่องเดิมไม่สำเร็จสองครั้ง ให้ `/clear` แล้วเริ่มใหม่ด้วย prompt ที่ดีกว่า
- งานสำรวจ codebase ส่งให้ sub-agent Explore ทำ เพื่อไม่ให้ context หลักเต็ม
- ตั้งชื่อ session ด้วย `/rename` และกลับมาทำต่อด้วย `claude --continue`

### ทำงานคู่ขนาน

- เขียนโค้ดได้ worktree ละหนึ่ง session หรือ worker เท่านั้น ใช้ worktree ที่ Orca สร้าง (หรือ branch ในโฟลเดอร์หลักของโปรเจกต์) เงื่อนไขเมื่อทำพร้อมกันหลาย worktree: ห้ามสองงานแก้ไฟล์เดียวกัน (ผู้ประสานงานเทียบบรรทัด `ไฟล์:` ของ plan หรือคำสั่งงาน S ซ้ำกันให้รอคิว), แยก DB ตอนเขียนโค้ด (`<app>_<งาน>` ใน Postgres ตัวเดิม) และพอร์ต dev server ต่อ worktree โดย `db-test` ใช้ร่วมกันและรันทีละ worktree (Supabase/WordPress รอคิว), DB ของ compose นับเป็น DB กลาง งานที่มี migration ใหม่ขอคิวจากผู้ประสานงานก่อนเปิดระบบ, เปิดระบบให้เจ้าของลองทีละงานด้วย compose ชุดเดิม worker ที่อ่านอย่างเดียว (ค้น, รีวิว) ทำพร้อมกันได้
- ห้ามสร้าง git worktree เองนอก Orca (`git worktree add`, skill `using-git-worktrees`, `EnterWorktree`)
- ใน session เดียว subagent ที่แก้ไฟล์ได้ทำงานทีละตัว ส่วน subagent ที่อ่านอย่างเดียว (ค้น, รีวิว) ทำพร้อมกันได้ เพราะคนเขียนหลายคนพร้อมกันจะตัดสินใจขัดกันเอง
- รูปแบบ Writer/Reviewer: session หนึ่งเขียน แล้ว `/code-review` ที่ context สะอาดอ่าน diff หลังเขียนเสร็จ

| อาการ | วิธีแก้ |
| --- | --- |
| ทำหลายเรื่องปนกันใน session เดียว | `/clear` ระหว่างงาน |
| แก้ซ้ำไปซ้ำมา | หลังสองครั้ง `/clear` แล้วเขียน prompt ใหม่ |
| AGENTS.md ยาวจน Claude ข้ามกฎ | ตัดให้สั้น กฎที่ต้องเป็นจริงเสมอย้ายไป lefthook หรือ permission |
| เชื่อว่าเสร็จโดยไม่มีหลักฐาน | ตรวจไม่ได้ ไม่ส่ง |
| สำรวจไม่มีขอบเขต | จำกัดขอบเขต หรือส่งให้ sub-agent |

## ตัวชี้วัด

วัดจากข้อมูลที่ git และไฟล์ใน repo เก็บอยู่แล้ว ไม่ต้องกรอกเพิ่ม ทุกเดือน Product Owner ทบทวนตัวชี้วัด AGENTS.md และ `rules/int.md` ว่ายังตรงกับสิ่งที่เกิดจริง

| ขั้น | ตัวชี้วัด | อ่านจาก |
| --- | --- | --- |
| Plan | เวลาจากคุยครั้งแรกถึง plan ผ่าน Gate 1 | git log |
| Plan | จำนวน commit ที่แก้ Requirements หลังผ่าน Gate 1 | git log |
| Build, Test | จำนวนครั้งที่ Claude ทำผิดซ้ำเรื่องที่ AGENTS.md ควรกันไว้ | ประวัติ AGENTS.md |
| Review, Verify | bug ที่พบหลัง release ต่อ plan | `docs/lessons/`, ticket |
| Deploy | เวลาจาก plan ผ่าน Gate 1 ถึง release | git log, tag |
| Maintain | ปัญหาประเภทเดิมที่เกิดซ้ำ | `docs/lessons/`, ประวัติ `## Things Claude gets wrong` |

## ยังไม่บังคับในรอบนี้

- CI บน GitHub, branch protection, CODEOWNERS และ Environments ของ production เพิ่มเมื่อทีมโตขึ้น โดยใช้คำสั่งชุดเดียวกับ `lefthook.yml`
- package กลางของ Corporate Identity (`@int/ui`) ที่ทุกระบบติดตั้งแทนการคัดลอก token

## แหล่งอ้างอิง

- [The AI-Native SDLC Playbook](<https://cdn.prod.website-files.com/6889473510b50328dbb70ae6/6aba736348bdf4f08183f463_AI%20Native%20SDLC%20Playbook_designv2%20(1).pdf>) (Anthropic)
- [Explore the .claude directory](https://code.claude.com/docs/en/claude-directory)
- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices)
- [Lefthook](https://github.com/evilmartians/lefthook)

## ประวัติ

- 0.4.0 (26 Nov 2026): เอา ECC (Everything Claude Code) และ ck ออกทั้งหมด แทนด้วย 5 ขั้น, ขนาดงาน S/M/L, Gate 1 และ Gate 2 และ subagent ของ plugin `int`
- repo เดิมที่ยังมีของจาก ECC อยู่ ให้ `/int:doctor` แสดงรายการที่ต้องเอาออก
- 0.6.0 (6 Dec 2026): เครื่องมือตามเฟส SDLC เปิด superpowers, review ด้วย `/code-review` และ `/security-review` แทน `int:reviewer` และ `int:security-reviewer`, agent `db-reviewer` และ `a11y-reviewer` ใน `.claude/agents/`, หลักการใช้ subagent ตามเฟสและขนาด, effort ตามขนาดงาน
- 0.10.0 (7 Dec 2026): skill เรียกผ่าน Skill tool ได้ (Orca worker), `doctor.sh` รันครั้งเดียว, `/int:init overwrite=unchanged`, หัวข้อ Override กฎ, verify รันคำสั่งก่อน Gate 2 ของโปรเจกต์
- 0.11.0 (7 Dec 2026): monorepo (ตรวจ stack ใน `apps/*`, `packages/*`, `paths:` ขึ้นต้น `**/`), override เป็น `> override: …`, บรรทัด `- Gate 2:` ใน AGENTS.md, PRD template, `<base>` แทน `main`, deny force push แบบอื่น, กฎ Prisma/`src/domains/` ใช้เฉพาะเมื่อโปรเจกต์ใช้, data-design สำหรับ schema เดิม
- 0.12.0 (7 Dec 2026): `> override: lefthook <เหตุผล>` ใน AGENTS.md, doctor เตือน hook ที่ไม่ได้ต่อ, addon ที่ไม่อยู่ในหัว และ plugin ใหม่กว่า session, analyze ใช้ `int.md` ของ plugin ระหว่างรับ int, deny `git push -fu`/`-uf`, Prisma/Better Auth ย้ายออกจาก `nextjs.md`, เทสต์ฟอร์มตามนโยบายโปรเจกต์
- 0.13.0 (7 Dec 2026): init ไม่คัด `lefthook.yml` เมื่อมี `> override: lefthook`, กฎ stack ของ Better Auth ย้ายไป `nextjs.md`, doctor ไม่เตือน helper ที่ hook ที่ต่อแล้ว import, ข้อจำกัดของ deny กับ flag รวม
- 0.17.0 (9 Dec 2026): กฎ base `data-protection.md` (ระดับข้อมูล 4 ระดับ, TLS, เข้ารหัสคอลัมน์อ่อนไหวในแอป, รหัสผ่าน/token, กุญแจ, ไฟล์และ export ตาม OWASP A04), TEMPLATE หัวข้อ `## ระดับข้อมูล`, review ส่งคอลัมน์อ่อนไหว/ความลับไป `/security-review` A04, ส่วน stack nextjs, supabase, wp-plugin
- 0.9.0 (7 Dec 2026): หนึ่งขั้น SDLC ต่อหนึ่ง slash command (`/int:intent` … `/int:pr`, `/int:flow`), plan template ตายตัวพร้อม constitution check และ Complexity Tracking, clarify ไม่เกิน 5 ข้อ, ป้าย NEEDS CLARIFICATION, analyze ก่อน Gate 1, converge หลัง build
- 0.35.0 (30 Dec 2026): เจ้าของอ่านโค้ดและลองบนเครื่องก่อนเขียน test (marker `T-M<n>`), ไม่รัน test ต่อ story และไม่รันใน pre-push, test ชุดเต็มรันใน `/int:verify`, e2e รันตอน release ด้วย `/int:release` ใหม่ (version `MAJOR.MINOR.PATCH`, `CHANGELOG.md`, tag), compose ทั้งระบบชุดเดียวต่อโปรเจกต์ เลิกใช้ลำดับ test ก่อนโค้ด
