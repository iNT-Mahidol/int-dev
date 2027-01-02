# Changelog

## 0.38.0 - 2027-01-02

มีอะไรใหม่:

- Antigravity (`agy`) (#41): `/int:init tool=both` สร้างตัวบล็อก `int-guard` ที่ปฏิเสธคำสั่งและการอ่านไฟล์ตามรายการห้าม (`permissions.deny`) ของ repo มี `GEMINI.md` แปลคำสั่ง `/int:*` ให้ และแบ่งไฟล์กฎที่ใหญ่เกินกว่า `agy` จะอ่านได้
- แก้ปัญหาที่เจอตอนอัปเดต 0.37.0 (#41): ขั้นอัปเดตใน README ใช้ได้ใน git worktree และ `/int:doctor` เตือน `ENTRY-BEHIND`, คอมเมนต์ใน hook ไม่ถูกนับเป็นการห้ามเขียน `settings.json`, ไม่เพิ่ม allow ของ e2e ที่โปรเจ็คไม่มี script และยกเว้นสคริปต์ check ชุดกลางได้ด้วยบรรทัด override ใน `AGENTS.md`
- `int.md` ที่โหลดทุก session เล็กลงจาก 34,673 เหลือ 22,441 bytes (#42, #43) กฎที่ใช้เฉพาะบางขั้นย้ายไป `int-plan.md`, `int-local.md` และ `int-override.md` ซึ่งเปิดเฉพาะตอนใช้
- `/int:verify` รัน Check กับ Build ครั้งเดียว โดย verifier บนโค้ดสุดท้าย (#43)
- plan เขียนเฉพาะกฎที่ขัดหรือเกี่ยวข้อง และมีบรรทัด `ตรวจแล้ว:` (#43)
- `/int:build` หยุดเป็น `BLOCKED` เพื่อถาม เมื่อแก้อาการเดิมไม่ผ่านครบ 3 รอบ (#43)
- สคริปต์ `plan-step.sh` (#43): หาขั้นของงาน ติ๊ก story และเขียน `ผลตรวจ:` จากการรันจริง ไม่ติ๊ก Gate
- skill ของ nextjs (`nextjs-prisma`, `nextjs-better-auth`) สั้นลง และเอา `int:shadcn` ออกจาก plugin (#43)

สิ่งที่ต้องทำตอนอัปเดต:

- ก่อนอัปเดต: ถ้า `int.md` มี override ยาวหลายบรรทัด ให้ใส่ `>` หน้าทุกบรรทัด บรรทัดที่ไม่มี `>` ไม่ถูกย้ายตามไป
- อัปเดต plugin ตาม README หัวข้อ "ผู้ใช้อัปเดตอย่างไร" ปิดและเปิด session ใหม่ แล้วรัน `/int:init` ในแต่ละโปรเจ็ค
- โปรเจ็คที่มีบรรทัด override ใน `int.md`: ตอน `/int:init` เลือก "ทับและย้าย" จึงจะได้ชุดกฎใหม่ (เลือกข้าม หรือรันแบบ `overwrite=unchanged` จะคงชุดกฎเดิมไว้)
- โปรเจ็คที่ใช้ `agy`: ติดตั้ง plugin ใน `agy` ซ้ำ และรัน `/int:init tool=both` เพื่อสร้างไฟล์ของ `agy` ใหม่
- โปรเจ็คที่ใช้ skill `int:shadcn`: หลังอัปเดตจะไม่มี skill นี้จนกว่าจะติดตั้งจากต้นทางเอง รันที่ราก repo ที่มี `components.json` แล้ว commit `.agents/skills/shadcn/`, `.claude/skills/shadcn` และ `skills-lock.json` (component ในโปรเจ็คไม่ต้องแก้ และชื่อ skill เปลี่ยนเป็น `shadcn`):

  ```bash
  npx skills add shadcn/ui --skill shadcn -a claude-code antigravity   # ใช้แค่ Claude Code ให้ตัด antigravity
  ```

- plan เดิมที่ตาราง "ก่อนออกแบบ" ไม่ครบ 3 แถวและไม่มีบรรทัด `ตรวจแล้ว:` จะไม่ผ่านตัวตรวจเพิ่ม 1 ข้อ

ข้อจำกัดที่รู้แล้ว:

- `int-guard` กันการเผลออ่านไฟล์ลับหรือเผลอรันคำสั่งห้าม ไม่ใช่ตัวกันคนที่ตั้งใจหลบ ต้องมี `bash` กับ `jq` (Windows ที่ไม่มี bash ยังไม่ได้ลอง) บางคำสั่งปกติอาจถูกบล็อกเกิน รายละเอียดใน README หัวข้อ Antigravity
- ใน `agy`: `/int:release` ยังลองไม่จบ, `/int:init`, `/int:verify`, `/int:pr` ลองได้บางส่วน และยังไม่ได้ลองหน้าจอโต้ตอบกับ Antigravity IDE
- `plan-step.sh` ใช้ได้กับ repo ที่ branch หลักชื่อ `main` นอกนั้นต้องทำด้วยมือ คำสั่งตรวจต้องตรงกับ `AGENTS.md` บน `main` ที่ merge แล้ว และอาจปฏิเสธคำสั่งที่เขียนทับไฟล์ที่ track ไว้ระหว่างรัน
- skill `shadcn` ของต้นทางรัน `npx shadcn@latest` เองตอนโหลด โดยไม่ล็อกเวอร์ชัน อ่านความเสี่ยงใน README หัวข้อ shadcn ก่อนติดตั้ง

## 0.37.0 - 2027-01-01

- `/int:analyze` เรียก agent น้อยลง (#39): เพิ่ม `plan-check.sh` ตรวจรูปแบบ plan (bash + awk ไม่พึ่ง dependency) รันก่อนและหลังแก้ และเรียก agent Plan ตรวจเนื้อหาเพียงรอบเดียว พร้อมตาราง `### สิ่งที่แก้หลัง analyze`
- รวมงานตรวจของขาดจาก `/int:converge` เข้า verifier ใน `/int:verify` (#39): เทียบทุก story และ `R#` เป็นตาราง `มี`/`ขาด` ก่อนรันชุดเต็ม ส่วน `/int:converge` เหลือเป็นป้ายบอกทางไป `/int:verify` ทั้ง `/int:analyze` และ `/int:verify` อ่าน brief จาก plugin เสมอพร้อมบรรทัด `> override:` ของ repo
- Antigravity และ `/int:doctor` (#39): `antigravity.sh` คัด `plan-check.sh` ไป `.agents/scripts/plan-check.sh` เมื่อใช้ `tool=both` และ `/int:doctor` ข้อ 11 ตรวจโฟลเดอร์ `scripts/`
- กฎขนาดงานและ worktree (#39): ไม่แน่ใจระหว่างสองขนาดให้ถามเจ้าของ 1 ข้อ (A/B) ก่อนเขียน plan แทนการเผื่อขนาดใหญ่ และอนุญาตคนเขียน 1 คนต่อ worktree (ห้ามแก้ไฟล์ซ้ำ แยก DB `<app>_<งาน>` และพอร์ต dev server ต่อ worktree, `db-test` รันทีละ worktree, DB ของ compose ขอคิวเมื่อมี migration ใหม่ และเปิดระบบให้เจ้าของลองทีละงาน) พร้อมเพิ่มวิธีใน `int:nextjs-prisma`
- plan เก่าใช้ต่อได้: `draft` ที่ `Analyze: สะอาด` แล้วรอ Gate 1 ต่อได้, `approved` ที่ค้างทำ `/int:build` ต่อได้, `T-M<n>` ที่ติ๊กแล้วเข้า `/int:verify` ได้ทันที และ `/int:flow` แปลขั้น `converge` เดิมเป็น `/int:verify`
- repo ที่ init ไว้แล้ว:
  1. อัปเดต plugin ด้วย `claude plugin update int` (ตาม scope ที่ติดตั้งไว้) แล้วปิดและเปิด session ใหม่
  2. รัน `/int:init` ซ้ำเพื่อรับ `.claude/rules/int.md`, `.claude/rules/agents.md`, `AGENTS.md` (ตัด `/int:converge` ออกจากบรรทัด Workflow) และ `.agents/scripts/plan-check.sh` (สำหรับ repo ที่ใช้ `tool=both`)
  3. รัน `/int:doctor` ตรวจว่าข้อ 11 และ 13 ผ่านครบ

## 0.36.0 - 2026-12-30

- `stack/storage.md` (nextjs): key ของไฟล์จัดกลุ่มตาม domain เป็น `<domain>/<entity>/<entityId>/<fileId>` ไฟล์ที่อัปก่อนมี entity ใช้ `<domain>/_pending/<userId>/<fileId>` โปรเจกต์ที่มีไฟล์ key แบบเก่าอยู่แล้วไม่ต้องย้ายไฟล์ ให้รับรูปแบบเก่าเฉพาะตอน `get` และ `delete` (#37)
- repo ที่ init ไว้แล้ว: รัน `/int:init` แล้วรับ `stack/storage.md` ใหม่ และแก้ service ให้สร้างและตรวจ key ตามรูปแบบใหม่

## 0.35.0

- ลำดับใหม่: `/int:build` เขียนโค้ดครบทุก story แล้วเปิดระบบบนเครื่อง ส่งข้อความสามบรรทัด (`เปลี่ยน:`, `ไฟล์:`, `ลองที่:`) และหยุดให้เจ้าของอ่านโค้ดกับลองก่อน เขียนและรัน test เมื่อเจ้าของสั่งเท่านั้น เลิกใช้ลำดับ test ก่อนโค้ด plan มีบรรทัดใหม่ `T-M<n>` ก่อน `G2-M<n>`
- ไม่รัน test ต่อ story: story ติ๊กได้หลัง Check กับ Build ผ่าน test ชุดเต็มรันใน `/int:verify` `/int:pr` ไม่ push ถ้าโค้ดเปลี่ยนหลังรอบ test นั้น
- `lefthook.yml`: pre-push ไม่รัน test แล้ว เหลือกัน push เข้า main, Check และ Build
- e2e แยกเป็นบรรทัด `- E2E:` ของ `AGENTS.md` รันตอน release เท่านั้น เพิ่มบรรทัด `- Local:` (คำสั่งเปิดระบบ) stack WordPress เปลี่ยน Test เป็น `composer test` งาน JS และ flow ของ WordPress ที่มีแต่ e2e จึงไม่มี test อัตโนมัติก่อน push
- command ใหม่ `/int:release`: version `MAJOR.MINOR.PATCH` จาก PR ที่ merge แล้ว, `CHANGELOG.md`, รัน test เต็มชุดและ e2e, เจ้าของยืนยันแล้ว merge เอง จึงติด tag `v<เลข>`
- compose ทั้งระบบชุดเดียวต่อโปรเจกต์ (หัวข้อ "เปิดระบบบนเครื่อง" ใน `int.md`) `permissions.deny` กันคำสั่งลบ volume
- repo ที่ init ไว้แล้ว:
  1. รัน `/int:init` แล้วรับ `int.md`, `agents.md`, `TEMPLATE.md`, `CLAUDE.md`, rule ของ stack, `lefthook.yml` และ deny ใหม่ใน `settings.json`
  2. เติมบรรทัด `- E2E:` และ `- Local:` ใน `AGENTS.md` และแก้หัวข้อ `## Verifying your work` กับ `## Workflow` ให้ตรง template (ข้อความเดิมสั่งรัน test ก่อนรายงานว่าเสร็จ)
  3. ย้าย e2e ออกจากบรรทัด Test, Gate 2 และ script `ci:local` (stack WordPress เพิ่ม script `composer test`)
  4. เอา test ออกจาก pre-push ใน `lefthook.yml` ถ้าแก้ไฟล์นั้นเอง
  5. ใส่ `name:` เป็นข้อความตายตัวใน compose ของโปรเจกต์
  6. โปรเจกต์ที่มี `pnpm test:db` ใส่ในบรรทัด `- Gate 2:`
- plan เดิมที่ยังไม่จบ: `/int:build` เติม `T-M<n>` ให้ และ story ที่ค้าง `รอ test` นับว่าโค้ดเสร็จ

## 0.34.1

- `design-tokens.json`: คำอธิบาย `space-3` บอกว่าป้ายชื่อห่างช่องกรอก 6px (`gap-1.5` ใน `Field`) ให้ตรงกับโค้ดและ INT System Standard เดิมเขียนเหมือนใช้ 12px ค่า token และ component ไม่เปลี่ยน
- repo ที่ init ไว้แล้ว: รัน `/int:init` แล้วรับ `.claude/design/design-tokens.json` ใหม่

## 0.34.0

- command ใหม่ `/int:ui-brief`: รับความต้องการออกแบบหน้าจอจากข้อความ ภาพ ลิงก์ หรือ plan ถามเฉพาะที่ขาดไม่เกิน 5 ข้อ แล้วเขียน `docs/mockups/<slug>/brief.md` ไม่ใช่ขั้นบังคับ ไม่ออกแบบและไม่อนุมัติอะไร
- `/int:intent` ลิงก์ brief ใน `## Intent` และคัดป้ายที่ค้างมาด้วย, `/int:clarify` ไม่ถามข้อที่ brief ตอบแล้ว, `/int:plan` ส่ง path ของ brief ให้ `mockup-builder`, `int:ui-designer` อ่าน brief ก่อนเริ่ม
- repo ที่ init ไว้แล้ว: command ใช้ได้ทันทีเมื่ออัปเดต plugin รัน `/int:init` แล้วรับ `int.md`, `agents.md` และ `mockup-builder.md` ใหม่ เพื่อให้ `mockup-builder` อ่าน brief เอง

## 0.33.0

- skill ใหม่ `int:ui-designer` และ `int:int-ux-writing` สำหรับออกแบบหน้าจอและเขียนข้อความบนหน้าจอ เก็บแค่วิธีทำงาน กฎอ่านจาก INT System Standard Claude เรียกเองได้เมื่องานตรงกับ description
- `mockup-builder` โหลดสอง skill นี้ผ่าน `skills:` ใน frontmatter mockup ใน `/int:plan` จึงใช้วิธีออกแบบ เขียนข้อความ และตรวจ (Nielsen, WCAG 2.2 AA) ชุดเดียวกับงานนอกขั้นนั้น กฎของ agent ยังชนะเมื่อขัดกัน เช่น ห้ามเดา user journey แทน Clarify
- `ux-writing.md` เพิ่มหมวด "น้ำเสียงของเว็บภายใน INT": ภาษาทางการแบบแนะนำ (กรุณา, แนะนำให้, ท่านสามารถ) เฉพาะระบบ INT ที่ต้องเข้าสู่ระบบ ชนะหมวดอื่นในไฟล์เมื่อขัดกัน
- `int.md`: เพิ่มสอง skill นี้ในรายชื่อที่ Claude เรียกเองได้
- `/int:doctor` ข้อ 13 ใหม่: เทียบเนื้อไฟล์กฎกลางและ agent กับ template (ข้าม `> override:`) เดิมดูแค่ว่ามีไฟล์ ไฟล์รุ่นเก่าจึงผ่านเมื่อบรรทัด `int-dev:` เป็นรุ่นใหม่แล้ว
- `permissions.deny`: กัน push เข้า main แบบระบุปลายทาง (`HEAD:main`, `x:refs/heads/main`), `--all`, `--mirror` และกัน `--no-verify` กับ `git commit -n` ทุกตำแหน่งในคำสั่ง พร้อม `deny.test.sh`
- `/int:plan` ตรวจว่า `mockup-builder.md` ใน repo เป็นรุ่นที่โหลดสอง skill แล้วก่อนเรียก
- repo ที่ init ไว้แล้ว: รัน `/int:init` แล้วรับ `ux-writing.md`, `int.md`, `agents.md`, `mockup-builder.md` และ deny ใหม่ใน `settings.json` ส่วน skill ใช้ได้ทันทีเมื่ออัปเดต plugin ถ้ายังไม่รัน mockup ใน `/int:plan` จะยังไม่ใช้สอง skill

## 0.32.0

- `ux-writing.md` หมวด helper text เขียนใหม่: มีเฉพาะเมื่อช่วยให้กรอกถูกตั้งแต่ครั้งแรก, ห้ามเล่าว่าระบบทำอะไร, กติกาทั้งหมวดของฟอร์มเขียนครั้งเดียวใต้หัวข้อ, ห้ามมีแค่ใน placeholder พร้อมตัวอย่างก่อน/หลังจากฟอร์มผู้ประดิษฐ์
- เปลี่ยนจากเดิม: helper text ไม่บอกว่า "ใครจะเห็น" แล้ว (เป็นเรื่องสิทธิ์และข้อมูลส่วนบุคคล) และตอน UI review helper text ที่ผิดหมวดนี้ได้ Nit ทุกแบบ ไม่เฉพาะที่อธิบายกระบวนการ
- `mockup-builder` และ `a11y-reviewer` อ้างถึงหมวดนี้
- repo ที่ init ไว้แล้ว: รัน `/int:init` แล้วรับ `ux-writing.md`, `mockup-builder.md` และ `a11y-reviewer.md` ใหม่

## 0.31.0

- agent ใหม่ `mockup-builder` (`model: sonnet`) สร้างและแก้ mockup HTML ของหน้าจอใหม่ตอน Design ก่อนปิด Gate 1 เพราะถึงขั้นนี้โจทย์ clarify แล้วและต้องแก้หลายรอบตามคำติของ PO จึงไม่จำเป็นต้องใช้ Opus
- การตีโจทย์ยังอยู่กับ session หลัก: `agents.md` บังคับ opus/high ที่ clarify, plan, design และ analyze ยังใช้ agent Plan เหมือนเดิม
- `mockup-builder` ห้ามคิดแทน: เจอ user journey, สิทธิ์, ช่องข้อมูล หรือ state ที่ Clarify ไม่ได้บอก ให้ตอบ `ต้อง clarify:` แล้ว `/int:plan` ใส่ป้าย `[NEEDS CLARIFICATION: …]` กลับไป `/int:clarify`
- `/int:plan` ข้อ design เรียก `mockup-builder` ก่อน `a11y-reviewer` ส่วน `/int:analyze` ที่ Gate 1: PO ติแค่หน้าตา mockup ส่งให้ `mockup-builder` แก้โดยไม่ต้อง analyze ซ้ำ คำติที่เปลี่ยน user journey ถือเป็นการแก้ plan
- `/int:doctor` ข้อ 1 นับ `.claude/agents/mockup-builder.md` เป็นไฟล์ที่ต้องมี
- Antigravity: `/int:init tool=both` แปลงเป็น `.agents/agents/mockup-builder.md` (`model: flash`, เขียนไฟล์ได้) ให้อัตโนมัติ ไม่ต้องแก้ `GEMINI.md`
- repo ที่ init ไว้แล้ว: รัน `/int:init` แล้วรับ `agents.md` และ `.claude/agents/mockup-builder.md` ใหม่

## 0.30.0

- ขนาด S/M/L เป็นเกณฑ์เลือกขั้นตอนตามความเสี่ยง ตัดสินตอน intent ซึ่งรู้น้อยที่สุด จึงเพิ่มสามข้อใต้ตาราง "ขนาดงาน" ใน `int.md`
- requirement กำกวมตอน intent ไม่ใช่ S ข้อที่เจ้าของยังตอบไม่ได้หลัง clarify ทำให้งานต้องมี PRD แม้เป็น M
- `/int:clarify` ข้อ 4 ทบทวนขนาดจากคำตอบ: ใหญ่ขึ้นแก้เอง เล็กลงถาม PO แบบ A/B ก่อน เขียนเหตุผลว่าปรับจากอะไรเป็นอะไร
- `/int:pr` บันทึกบรรทัด `ผลจริง:` (ขนาดตอน intent→ตอนนี้, story, commit, รอบ clarify) ใต้ `G2-M<n>` หรือใน PR ของงาน S ไว้ทบทวนตารางจากงานจริง
- Antigravity ได้ทั้งสามข้อผ่าน `int.md` (`.agents/rules/`) ไม่ต้องแก้ `GEMINI.md`
- repo ที่ init ไว้แล้ว: รัน `/int:init` แล้วรับ `int.md` ใหม่

## 0.29.0

- ให้สองข้อของ 0.28.0 ใช้กับ Google Antigravity ได้ด้วย เพราะ Antigravity ไม่มีคำสั่ง `/int:*` และอ่านแค่ `.claude/rules/` (ผ่าน `.agents/rules/`) กับ `GEMINI.md`
- `int.md` หัวข้อ Plan: story ขนาด L ใหญ่เกินหนึ่ง commit ให้หั่น (เดิมอยู่แค่ใน `/int:plan`) ส่วน brief analyze ใน `agents.md` ถึง Antigravity อยู่แล้วผ่าน `.agents/rules/`
- `GEMINI.md` หัวข้อ Session: งาน L เปิด conversation ใหม่ก่อนลงมือทุก milestone (แทนบรรทัดที่ `/int:analyze` และ `/int:pr` บอกใน Claude Code)
- repo ที่ init ไว้แล้ว: รัน `/int:init` แล้วรับ `int.md` ใหม่ repo ที่ใช้ `tool=both` รับ `GEMINI.md` ใหม่ด้วย

## 0.28.0

- `/int:plan`: story ขนาด L ใหญ่เกินหนึ่ง commit ให้หั่นเป็นหลาย story ที่ละชิ้นทดสอบได้เอง (ข้อ Small ของ INVEST ส่วนข้ออื่นมีอยู่แล้ว: ทดสอบแยก, โยง R#, ขนาดต่อ story)
- brief analyze ใน `agents.md`: ตรวจว่าไม่มี story ขนาด L นับเป็น MEDIUM
- `/int:analyze` และ `/int:pr`: งาน L บอกให้เปิด session ใหม่ (หรือ `/clear`) ก่อน `/int:build` ของแต่ละ milestone เพื่อให้ build เริ่มจาก plan ในไฟล์ ไม่ใช่บริบทที่ค้างจากตอน plan (ทำให้กฎ 1 milestone = 1 session ใน `int.md` เห็นตอนลงมือ)
- repo ที่ init ไว้แล้ว: รัน `/int:init` แล้วรับ `agents.md` ใหม่

## 0.27.0

- nextjs `domains.md`: infrastructure/ import ไฟล์ port (`application/use-cases/ports.ts` หรือโฟลเดอร์ `ports/`) ได้ เพื่อ implement สัญญาที่ use-case ประกาศไว้ ไฟล์ port มีแค่ type ของสัญญาและ error class ที่สัญญากำหนด ห้ามมี logic และห้าม import infrastructure/ หรือ ui/ ส่วน application/ อื่นยัง import ไม่ได้เหมือนเดิม
- `check:domain-boundary` ยอม import จากไฟล์ port และเตือนเมื่อไฟล์ port import infrastructure/ หรือ ui/
- repo ที่ init ไว้แล้ว: รัน `/int:init` แล้วเลือก "ทับ" ที่ `scripts/int-checks/` และรับ `domains.md` ใหม่

## 0.26.0

- stack nextjs มีสคริปต์ check ชุดกลางใน `scripts/int-checks/` (Node ล้วน ไม่มี dependency): `check:domain-boundary`, `check:shared-purity`, `check:app-purity`, `check:server-action`, `check:prisma-boundary`, `check:design-tokens` ตรวจตามกฎ 0.25.0 ทุกโปรเจกต์ใช้ไฟล์ชุดเดียวกัน ห้ามแก้ในโปรเจกต์
- ค่าที่ต่างกันตามโปรเจกต์อยู่ใน `int-checks.config.mjs` ที่ root (ทิศทางระหว่างโดเมน, ชื่อไฟล์ประตูของโดเมน, ไฟล์ที่ยอมให้ใช้ Prisma, `baseline` ของหนี้ที่รู้แล้ว, `extraChecks` สำหรับ check เฉพาะโปรเจกต์) ไฟล์นี้ init สร้างครั้งเดียวแล้วไม่ทับอีก
- `pnpm check:all` รันทุกตัวในคำสั่งเดียว ผ่านพิมพ์บรรทัดเดียว ไม่ผ่านพิมพ์เฉพาะตัวที่ตก (ตัวละไม่เกิน `maxLines` บรรทัด ดูทั้งหมดด้วย `--verbose`) จึงกินโทเคนน้อยลงเมื่อ agent รันซ้ำ
- `/int:init` วางสคริปต์และ config และเพิ่ม script `check:*` ใน `package.json` โดยไม่ทับ script ชื่อเดียวกันที่โปรเจกต์มีอยู่แล้ว
- nextjs `testing.md` หัวข้อใหม่ "รันให้กินโทเคนน้อย": ระหว่างเขียน test รันเฉพาะไฟล์ที่เกี่ยว (`vitest related`, reporter `dot`) ชุดเต็มยังรันตามคำสั่ง Test ทุกครั้ง และส่ง output ของ Test, Build ลงไฟล์แล้วอ่านแค่ท้ายเมื่อตก
- template `lefthook.yml` ตั้ง `output: [summary, failure]` คำสั่งที่ผ่านใน pre-commit และ pre-push ไม่พิมพ์ output (repo เดิมได้เมื่อรัน `/int:init` แล้วเลือกรับ `lefthook.yml` ใหม่ หรือเพิ่มสามบรรทัดนี้เอง)
- `/int:doctor` ข้อ 12 เตือนเมื่อสคริปต์ในโปรเจกต์ไม่ตรงกับ plugin, มีไฟล์ของโปรเจกต์ในโฟลเดอร์ของ plugin, ไม่มี config หรือ script ใน `package.json` หายหรือชี้ไปที่อื่น
- repo ที่ init ไว้แล้ว: รัน `/int:init` แล้วใส่ค่าของโปรเจกต์ใน `int-checks.config.mjs` ย้าย check เฉพาะโปรเจกต์ไป `extraChecks` แล้วลบ script เดิมที่ซ้ำกับชุดกลาง

## 0.25.0

- nextjs `domains.md`: จำนวนชั้นในโดเมนขึ้นกับงานของโดเมน **โดเมนมีกฎธุรกิจ** (กฎที่ Zod ตรวจไม่ได้, สถานะมากกว่า 2 หรือ flow อนุมัติ, การคำนวณที่ต้องทดสอบ, สิทธิ์ระดับ record และ identity เสมอ) มี `domain/` ครบสามชั้นเหมือนเดิม **โดเมน CRUD** มีแค่ `application/` กับ `infrastructure/` ไม่มีไฟล์ type กลาง (db-function ใช้ type ในตัว, type ของ ui export จากไฟล์ use-case) เมื่อเพิ่มกฎข้อแรกให้สร้าง `domain/` ในงานนั้นโดยไม่ต้องมี ADR ส่วนการเพิ่มโดเมนใหม่ ADR ต้องระบุชนิดโดเมน
- `domains.md` เขียนทิศทาง import ภายในโดเมนเป็นตาราง (domain/ → domain/, application/ → domain/ infrastructure/ application/, infrastructure/ → domain/ infrastructure/, ui/ → application/ domain/ ui/) ใช้กับทั้งสองชนิด และระบุสิ่งที่ `pnpm check:domain-boundary` ต้องตรวจ: โดเมนที่ไม่มี `domain/` ไม่นับเป็นข้อผิด แต่ infrastructure/ ยัง import application/ ไม่ได้
- nextjs `app-router.md` หัวข้อใหม่ app/ บาง: ไฟล์ใน `src/app/` ทำได้แค่ gate ด้วย `requireActor()`, parse `params`/`searchParams` ด้วย schema จาก `application/validation/`, เรียก use-case หรือ `composition/queries` และแปลง Result เป็น redirect/notFound/response ห้ามตัดสินสิทธิ์เอง (`can()`, `scopesFor()`), ห้ามเงื่อนไขหรือการคำนวณจากข้อมูลธุรกิจ, ห้ามเรียก db-function หรือ Prisma พร้อมรายการ import ที่ใช้ได้ และให้ `pnpm check:app-purity` ตรวจรายการ import ด้วย
- `nextjs.md`, `actions.md` อ้างชนิดโดเมน (โดเมน CRUD ไม่มี phase domain และขั้นตรวจ invariant)
- `int:nextjs-rbac`: use-case ใหม่ `userListPermissions(actor)` คืนค่าซ่อนปุ่มของหน้าผู้ใช้งาน หน้า `/admin/users` จึงไม่ import `domain/policies/can` แล้ว พร้อม db test
- repo ที่ init ไว้แล้ว: รัน `/int:init` เพื่อรับกฎใหม่ แล้วแก้ script ของ `check:domain-boundary` (ไม่บังคับ `domain/`, ตรวจตาราง import) และ `check:app-purity` (ตรวจ import ของ `src/app/`) ในโปรเจกต์ script อยู่ในแต่ละ repo ไม่ได้มากับ plugin โดเมนเดิมที่มี `domain/` อยู่แล้วไม่ต้องย้าย หน้าที่เรียก `can()` หรือมีเงื่อนไขธุรกิจใน `src/app/` แก้เมื่อแตะ

## 0.24.0

- `/int:init tool=both` วางไฟล์ของ Google Antigravity เพิ่ม: `GEMINI.md` (เรื่องเฉพาะ Antigravity เทียบกับ `CLAUDE.md`), `.agents/rules/` ที่ดึงเนื้อจาก `.claude/rules/` ด้วย `@[ชื่อ](path)` จึงมีกฎที่เดียว และ `.agents/agents/` ที่เป็น `db-reviewer`, `a11y-reviewer` แบบ Antigravity ไฟล์ใน `.agents/` สร้างด้วย `skills/init/antigravity.sh` ห้ามแก้ตรง
- `/int:doctor` ข้อ 11 เตือนเมื่อ `.agents/` ไม่ตรงกับ `.claude/` และข้อ 8 เตือนเมื่อ `GEMINI.md` เกิน 2 KB
- ค่าเริ่มต้นยังเป็น `tool=claude` repo เดิมไม่เปลี่ยน คำสั่ง `/int:*` ยังใช้ได้เฉพาะ Claude Code

## 0.23.0

- งาน L ที่มีมากกว่าหนึ่ง milestone: แต่ละ milestone ต้องเป็นส่วนที่เจ้าของลองใช้ได้จริงต้นจนจบ ไม่แบ่งตามชั้น และมีบรรทัด `จบแล้วลองได้:` ใต้หัวข้อ (ไม่มีอะไรให้ลองเขียน `ไม่มี (<เหตุผล>)`) กฎเต็มอยู่ใน `/int:plan` และ brief analyze ตรวจข้อนี้ก่อน Gate 1
- plan เก่าใช้ต่อได้ งาน M และ S ไม่เปลี่ยน repo ที่ init ไว้แล้วรัน `/int:init` เพื่อรับ `rules/int.md`, `rules/agents.md` และ `plans/TEMPLATE.md` ใหม่

## 0.22.0

- story ที่ไปต่อไม่ได้เป็น `- [!]` พร้อมบรรทัดย่อย `BLOCKED:` `/int:build` ข้ามไปทำข้อที่ไม่ขึ้นกับมัน และหยุดรายงานเมื่อไม่เหลือข้อที่ทำได้
- ติ๊ก `- [x]` ได้เมื่อ story มีบรรทัดย่อย `ผลตรวจ: <คำสั่ง> → <ยอดรวมจากการรันจริง>` ถ้าเจ้าของยังไม่สั่งรัน test ให้คง `- [ ]` พร้อม `ผลตรวจ: รอ test (<commit>)` รอบถัดไปไม่เขียนโค้ดข้อนั้นซ้ำ
- `/int:flow`, `/int:converge`, `/int:verify` นับ `- [!]` และ `รอ test` เป็น story ค้าง
- plan เก่าใช้ต่อได้ ไม่ต้องย้อนเติม story ที่ติ๊กแล้ว repo ที่ init ไว้แล้วรัน `/int:init` เพื่อรับ `rules/int.md`, `plans/TEMPLATE.md` และ `CLAUDE.md` ใหม่

## 0.21.0

- ทุกขั้นของ `/int:*` ทำงานได้โดยไม่ต้องมี plugin superpowers: `/int:intent`, `/int:plan`, `/int:build`, `/int:verify` เขียนวิธีทำที่จำเป็นไว้ในขั้นเอง และ `rules/int.md` ไม่อ้าง skill ของ superpowers ลำดับขั้นและ Gate เหมือนเดิม
- template `settings.json` ไม่เปิด superpowers แล้ว `/int:init` ไม่บังคับเป็น `true` (ใช้ค่าของโปรเจกต์) และ `/int:doctor` ไม่ตรวจข้อนี้
- story ใน `plans/TEMPLATE.md` มีบรรทัดย่อย `ไฟล์:`, `ตาม:`, `ไม่ทำ:` บรรทัด story เดิมไม่เปลี่ยน plan เก่าใช้ต่อได้

## 0.20.1

- `/int:analyze` และ `/int:converge` เรียก agent Plan ด้วย `model: "sonnet"` เพราะ `subagent_type` Plan ไม่ทำตาม `CLAUDE_CODE_SUBAGENT_MODEL` และรันเป็น Opus พฤติกรรมอื่นเหมือนเดิม

## 0.20.0

- skill ภายนอกใหม่สองตัว คัดตรงตัวพร้อม `ATTRIBUTION.md` (repo, commit, license) ทุก repo ที่เปิด plugin `int` ได้ทันทีโดยไม่ต้องรัน `/int:init` (README หัวข้อ shadcn, web-design-guidelines):
  - `int:shadcn`: skill ทางการของ shadcn/ui จาก `shadcn-ui/ui` commit `c666d3c` (MIT)
  - `int:web-design-guidelines`: skill ของ Vercel จาก `vercel-labs/agent-skills` commit `5a37a63` (MIT ตาม `README.md` ของ repo, `references/command.md` จาก `vercel-labs/web-interface-guidelines` MIT)
- ความเสี่ยงที่ยอมรับ: `int:shadcn` รัน `npx shadcn@latest info --json` **อัตโนมัติทุกครั้งที่โหลด skill** (dynamic context) และ allow `npx`/`pnpm dlx`/`bunx` `shadcn@latest *` โดยไม่ถาม ไม่ล็อกเวอร์ชัน skill โหลดเองเมื่องานเกี่ยวกับ shadcn/ui หรือโปรเจกต์มี `components.json`

## 0.19.0

- skill how-to ใหม่สามตัวของ stack nextjs (Claude เรียกเองได้เมื่องานตรง, ใช้เฉพาะโปรเจกต์ที่มี `.claude/rules/stack/nextjs.md`, อ้างกฎใน `.claude/rules/stack/` ไม่คัดลอก):
  - `int:nextjs-prisma`: Prisma 7.10 schema หลายไฟล์, `prisma.config.ts` (`process.loadEnvFile`), generator `prisma-client` + `@prisma/adapter-pg`, migration `--create-only`, seed idempotent, db-function + แปลง P2002/P2025, transaction, `pnpm test:db` กับ Postgres ใน docker พร้อม guard (ชื่อ DB ลงท้าย `_test`, host ตายตัว, ห้าม query string, ต้องตรงกับ `.env.test`)
  - `int:nextjs-better-auth`: Better Auth 1.7 กับ App Router + Prisma adapter, ADFS ผ่าน `genericOAuth` (PKCE), magic link เฉพาะ dev login, `nextCookies()` ตัวสุดท้าย, `getSessionUser` ใน DAL ด้วย `disableCookieCache`, hook `databaseHooks.session.create.before` กัน user ที่ปิดแล้ว, mock OIDC (`navikt/mock-oauth2-server`, MIT) ใน docker, test ด้วย `testUtils`
  - `int:nextjs-rbac`: template RBAC ตาม `authz.md` (schema role/role_permission/user_role/audit_log, CHECK และ COMMENT, `role_code` ON UPDATE RESTRICT, trigger ให้ `audit_log` เพิ่มได้อย่างเดียว, seed ที่มอบ super admin คนแรกครั้งเดียวพร้อม audit, `PERMISSIONS`, `can()`/`scopesFor()`, grant guard (ให้ได้เฉพาะที่มี, แก้ role ของตัวเองไม่ได้, `super_admin` scope `all` เท่านั้น), super admin คนสุดท้าย, `loadActor` ต่อ request, use-case พร้อม audit, test matrix, permission matrix) และ checklist ตรวจโปรเจกต์เดิม
    - ตาราง `unit` (lookup หน่วยงาน มีแถว `all`) และ `user_role.unit_code` เป็น FK, `audit_log.reason` บังคับ ทุก mutation ของ RBAC รับเหตุผล, `PERMISSIONS` มี label, group และ `sensitive`, `updateRoleGrants` แก้หลาย role ใน transaction เดียวและต้องยืนยันก่อนให้ permission อ่อนไหว, use-case ใหม่ `createRole`, `updateRole`, `reactivateUser` และ query ของหน้าจอใน `admin-queries.ts`
    - หน้าจอตั้งค่าสิทธิ์ตามแบบที่ PO อนุมัติ ใช้ component ของ INT System Standard: `/admin/users` (ตัวกรองใน `searchParams`, ค้นชื่อหรืออีเมลผ่าน `POST /api/admin/users/search`), `/admin/users/[userId]`, `/admin/roles` (ตาราง role × permission บันทึกพร้อมเหตุผล), `/admin/audit` และ dialog มอบบทบาท (`react-hook-form` + `zodResolver`) ยืนยันพร้อมเหตุผล และผู้ดูแลระบบสูงสุดคนสุดท้าย พร้อม `loading.tsx`, `error.tsx`, `not-found.tsx`, Server Action ใน `application/actions/rbac.ts` และ component test (jsdom + Testing Library)
- ไม่ vendor skill ทางการ: `better-auth/skills` ไม่มีไฟล์ LICENSE (GitHub ระบุ license none) · `prisma/skills` เป็น MIT แต่สอน `migrate deploy`/`migrate reset` แบบมี consent และบริการเสียเงิน (Prisma Postgres, Compute) ซึ่งขัดกฎ migration ของมาตรฐาน จึงเขียนเองโดยอ้างเอกสารทางการ
- nextjs `data.md`: ข้อยกเว้น `pnpm test:db` apply migration ได้เฉพาะ DB ทดสอบ (`_test` บน `localhost`/`127.0.0.1`/service ใน compose ของ test) และ script ต้องหยุดก่อนแตะ DB ถ้าไม่ใช่ agent ยังห้ามรัน `migrate deploy` ตรง · ไฟล์ที่ import Prisma ได้นอก db-function: client ตัวเดียว, config ของ Better Auth และ `prisma/seed.ts` · `data-model.md` อ้างข้อยกเว้นนี้
- nextjs `authz.md`: ปิด user = ตั้ง `status` และลบแถว `session` ใน transaction เดียว (ลบใน `secondaryStorage` ด้วยถ้ามี), DAL อ่าน session ด้วย `disableCookieCache: true` เมื่อเปิด `cookieCache`, hook `session.create.before` ไม่สร้าง session ให้ user ที่ปิดแล้ว, ไม่เปิด plugin `admin` เพื่อ ban/revoke
- `int.md` และ source/10: "Claude ไม่เรียก skill เอง" ใช้กับ skill ของขั้น SDLC skill how-to ของ stack เรียกเองได้
- repo ที่ init ไว้แล้ว: รัน `/int:init` เพื่อรับกฎใหม่ แล้วตรวจจุดที่มักไม่ตรง: script test ที่รัน `migrate deploy` กับ DB ใดก็ได้, import Prisma ใน use-case หรือ component, ปิด user โดยไม่ลบ session หรือใช้ plugin `admin` ของ Better Auth, `cookieCache` ที่ทำให้ status ค้าง · โปรเจกต์ RBAC เดิมใช้ checklist ใน `int:nextjs-rbac` จดหนี้แล้วทำ plan แยก

## 0.18.0

- nextjs `app-router.md` หัวข้อใหม่ Route path: segment อังกฤษ lowercase kebab-case, collection พหูพจน์ (`/projects`, `/projects/new`, `/projects/[projectId]`, `/projects/[projectId]/edit`), ซ้อนไม่เกิน 3 ชั้นเฉพาะลูกที่เป็นของแม่, คำกริยาใน path มีแค่ `new`/`edit` (ลบ, อนุมัติ เป็น Server Action), dynamic segment `[<entity>Id]` ค่าเป็น uuid/cuid2 ไม่ใช่เลขรัน, `(admin)` มีโฟลเดอร์ `admin/` เพราะ route group ไม่อยู่ใน URL, filter/page/tab อยู่ใน `searchParams` ตรวจด้วย Zod, ห้ามข้อมูลส่วนบุคคลใน URL, `typedRoutes: true` (Next.js 15.5+), เปลี่ยน URL ต้องมี redirect ถาวร, `api/v1/` เฉพาะผู้เรียกภายนอกและ webhook
- nextjs กฎใหม่ `stack/storage.md`: storage service ตัวเดียว (`src/shared/storage/` หรือ `src/lib/storage/`) เลือก driver ตาม `STORAGE_DRIVER` ห้ามเรียก `fs`/S3 ตรง, ตาราง `file` (key, original_name, mime, size, sha256, data_level, created_by_id, deleted_at) ผูก entity ด้วย FK จริง (`<entity>.<name>_file_id` หรือตาราง `<entity>_file`), key `<entity>/<entityId>/<fileId>` ไม่ใช้ชื่อไฟล์ผู้ใช้, allowlist ชนิดและขนาด ตรวจ magic bytes ด้วย `file-type`, ผูกไฟล์ได้เฉพาะผู้อัปที่มีสิทธิ์แก้ entity, รูปลบ EXIF/GPS, ไฟล์ใหญ่อัปด้วย presigned POST ที่มี `content-length-range` (ห้าม presigned PUT) แล้วตรวจก่อนผูก entity, ไฟล์ระดับอ่อนไหวขึ้นไปอัปผ่าน server และเข้ารหัสเนื้อไฟล์ด้วย helper กลางของ `data-protection.md`, ดาวน์โหลดผ่าน route ที่ตรวจสิทธิ์ต่อ entity (ไม่มีสิทธิ์ตอบ 404) พร้อม `attachment` + `nosniff` + CSP sandbox ไม่ serve HTML/SVG inline, signed URL เฉพาะไฟล์ระดับทั่วไปและใช้ชื่อกลาง, localfs นอก `public/` และ repo มี backup, ลบแบบ soft delete + job ล้างไฟล์กำพร้า, test สัญญา driver บน localfs · `nextjs.md` เพิ่ม `file-type` ในรายการ Stack
- repo ที่ init ไว้แล้ว: รัน `/int:init` เพื่อรับกฎใหม่ แล้วตรวจจุดที่มักไม่ตรง: route ภาษาไทยหรือ camelCase, `[id]` หรือเลขรันใน URL, path ที่เป็นคำกริยา (`/delete`, `/approve`), อีเมลหรือเลขบัตรใน query string, ไฟล์ที่อัปอยู่ใน `public/` หรือใน repo, ไฟล์ตั้งชื่อตามชื่อที่ผู้ใช้อัป, ตรวจชนิดจากนามสกุลหรือ `Content-Type`, ไฟล์ที่ผู้ใช้อัป serve แบบ inline, ดาวน์โหลดที่ตรวจแค่ login · ของเดิมแก้เมื่อแตะ (route ต้องมี redirect)

## 0.17.0

- กฎ base ใหม่ `data-protection.md` (เกณฑ์ `int:owasp-top-10` A04, OWASP ASVS 5.0 V11/V12/V14, PDPA ม.37): ระดับข้อมูล 4 ระดับ ทั่วไป / ส่วนบุคคล / อ่อนไหว / ความลับ (ระดับอ่อนไหวกว้างกว่า PDPA ม.26: รวมเลขบัตรประชาชน, passport, บัญชีธนาคาร, บัตรเครดิต), TLS 1.2+ แบบ forward secrecy, HSTS, DB `sslmode=verify-full` ใน staging/production, ระดับอ่อนไหวเข้ารหัสในแอปด้วย AES-256-GCM ผ่าน helper กลาง (key id + AAD ผูกกับแถวและคอลัมน์, ไม่ใช้ pgcrypto), ค้นด้วย blind index HMAC แยก key ต่อคอลัมน์, รหัสผ่านใช้ค่าเริ่มของ auth library หรือ Argon2id เมื่อ hash เอง, token ที่ระบบออกเก็บ SHA-256, secret ที่ต้องอ่านกลับเข้ารหัส, key อยู่ใน secret store ของ host หรือ KMS นอก DB แยกต่อ env มีเอกสาร rotate และผู้เข้าถึง, ไฟล์อยู่ใน bucket private + signed URL ≤ 300 วินาที, export/backup mask หรือเข้ารหัส
- plan TEMPLATE มีหัวข้อ `## ระดับข้อมูล` (ทุกคอลัมน์ใหม่หรือที่เปลี่ยนความหมาย) · `int.md` ข้อตรวจตอน review, `agents.md` และ `db-reviewer` ตรวจระดับข้อมูล และส่งคอลัมน์อ่อนไหว/ความลับ, crypto, key หรือ export ข้อมูลส่วนบุคคลไป `/security-review` หมวด A04
- nextjs: `stack/data-protection.md` ตัวอย่าง helper `node:crypto` (`encrypt`/`decrypt`/`blindIndex`, รูปแบบ `v1:<keyId>:<iv>:<tag>:<ciphertext>`) , test ที่ต้องมี 7 ข้อ และตาราง "ค้นหาข้อมูลที่เข้ารหัส" (ตรงตัว, บางส่วน, ช่วง, ค่าที่มีไม่กี่แบบ, full-text; ห้าม deterministic/order-preserving encryption) · supabase: `data-access.md` หัวข้อ Data protection (verify-full + CA, Supabase Vault ใช้เฉพาะ secret ที่ SQL ใช้เอง ไม่เก็บ key ของแอป, storage private + `createSignedUrl` + RLS ของ `storage.objects`) · wp-plugin: `security-pii.md` หัวข้อ เข้ารหัสข้อมูล (key เป็น constant ใน `wp-config.php` ไม่ใช่ `wp_salt`, `openssl_encrypt` aes-256-gcm, `wp_hash_password`, export mask)
- `/int:doctor` นับ `.claude/rules/data-protection.md` เป็นไฟล์บังคับ
- repo ที่ init ไว้แล้ว: รัน `/int:init` เพื่อรับกฎใหม่ แล้วตรวจจุดที่มักไม่ตรงกฎใหม่: คอลัมน์เลขบัตร, passport, บัญชี หรือข้อมูลสุขภาพที่เก็บเป็น plaintext, การเข้ารหัสด้วย pgcrypto หรือฟังก์ชันของ DB, key เข้ารหัสใน repo, `.env` ที่ commit, ตารางของแอป หรือ Supabase Vault, token ที่ระบบออกเก็บเป็นค่าจริง, bucket ที่มีข้อมูลส่วนบุคคลแต่เปิด public หรือ signed URL อายุยาว, connection string ของ production ที่ไม่มี `sslmode=verify-full` · ของเดิมไม่ต้องแก้ทันที ให้จดเป็นหนี้แล้วทำ plan แยก (ย้ายข้อมูลพร้อมเข้ารหัส) ตามหัวข้อ "ระดับข้อมูล" ของกฎ

## 0.16.0

- กฎ RBAC เหลือมาตรฐานเดียว: `stack/authz.md` (nextjs) ใช้กับทุกโปรเจกต์ Next.js ทั้งแบบ `src/domains/` และ feature folder ส่วน `stack/supabase/rbac.md` เหลือเฉพาะฝั่ง SQL และ RLS ที่อ้าง `authz.md` (ปิด OPEN-QUESTIONS เรื่อง role→permission ในโค้ดขัดกับ grant ใน DB)
- หลักของ `authz.md`: permission ประกาศในโค้ด (`PERMISSIONS`), role และ grant เป็นแถวใน DB (super admin สร้าง role ได้โดยไม่ deploy), ตรวจ `can()` ฝั่ง server ใน use-case/DAL, server action และ route handler เป็น public API, proxy และ UI ไม่นับเป็นการป้องกัน, deny by default, ตรวจ permission ไม่ใช่ชื่อ role, อ่าน grant และ status จาก DB ทุก request, scope แบบ `NOT NULL` เมื่อมีหลายหน่วยงาน, กันยกสิทธิ์ (ให้ได้เฉพาะสิทธิ์และ scope ที่ผู้ให้มี, แก้ของตัวเองไม่ได้), policy ระดับ record หลัง `can()`, ปิด user = status + revoke session, audit การเปลี่ยนสิทธิ์และ log FORBIDDEN/NOT_FOUND, maker ≠ checker เมื่อมี flow อนุมัติ, test matrix และเอกสาร permission matrix
- `supabase/rbac.md`: `authorize()` อ่านตาราง ไม่ใช่ JWT claim, กันยกสิทธิ์ใน RLS/trigger ด้วย, trigger ล็อก `status`, `REVOKE EXECUTE … FROM PUBLIC, anon, authenticated`, checklist กับดัก RLS, ปิด user ด้วย status + ban (`admin.signOut` รับ JWT ไม่ใช่ user id) · `supabase-auth.md`: ผู้ที่มีสิทธิ์จัดการ role (ไม่จำกัดแค่ super admin) เขียนตาราง role ผ่าน supabase-js, trigger ล็อก role และ `status` · `data-access.md`: นับการตรวจ `can()` + scope ใน use-case เป็นด่านของ app data ด้วย
- skill ใหม่ `int:owasp-top-10` (OWASP Top 10:2025 จาก microsoft/hve-core, CC BY-SA 4.0) `/security-review` ใช้เป็นเกณฑ์และเรียกเมื่อแก้ authz
- repo ที่ init ไว้แล้ว: รัน `/int:init` เพื่อรับกฎใหม่ แล้วตรวจจุดที่มักไม่ตรงกฎใหม่: role อยู่ในโค้ดหรือ enum (ต้องเป็นแถว DB), มีการตรวจด้วยชื่อ role, อ่าน grant ซ้ำหลายครั้งใน request เดียว หรือมี cache ข้าม request, ระบบหลายหน่วยงานที่ grant ไม่มี scope, ไม่มีการ revoke session ตอนปิด user, ไม่ log FORBIDDEN, ไม่มีกฎ "ให้ได้เฉพาะที่มี", และกฎ RBAC ของ repo เองใน `.claude/rules/` ที่ซ้ำกับกฎใหม่

## 0.15.0

- เปิด plugin `modern-web-guidance@googlechrome` ของ Google Chrome (v1.0.4) ให้ทุก repo ผ่าน `.claude/settings.json` ของ base: marketplace `googlechrome` ล็อกที่ commit `583b65a` (`ref` เป็น commit id), allow `npx -y modern-web-guidance@latest *` และ `pnpx modern-web-guidance@latest *` ได้ skill `chrome-extensions` มาด้วย
- `int.md` และ source/10: เพิ่ม modern-web-guidance ในแถว Build พร้อมกติกา ไม่มีเน็ตหรือ Node < 22 ทำงานต่อโดยไม่ใช้ guide, repo ที่ไม่มีหน้าเว็บตั้ง `false` ได้
- `/int:init` (merge-settings.sh): `extraKnownMarketplaces.googlechrome` เป็นค่าของมาตรฐานเสมอ (WARN `modern-web` เมื่อค่าเดิมต่าง) ส่วน `enabledPlugins["modern-web-guidance@googlechrome"]` ใช้ค่าของโปรเจกต์ถ้ามี
- `/int:doctor`: แสดง `modern-web=` และ `modern-web-pin=` เตือนเมื่อไม่มี key หรือล็อกต่างจากมาตรฐาน
- ความเสี่ยงที่ยอมรับ: skill รัน `modern-web-guidance@latest` จาก npm ไม่ล็อกเวอร์ชัน (README หัวข้อ modern-web-guidance)
- repo ที่ init ไว้แล้ว: รัน `/int:init` เพื่อรับ settings และ `int.md` ใหม่ ครั้งแรกที่เปิด session Claude Code อาจถามให้ติดตั้งหรือเชื่อถือ marketplace `googlechrome`

## 0.14.0

- `data-design.md` หัวข้อใหม่ "ระบบที่ส่งข้อมูลเข้า INT Database Hub": ข้อมูลหลัก (บุคคล, บริษัท, หน่วยงาน) อ้าง id ของ Hub, view ใน `reporting` มี id ของข้อมูลหลัก, `occurred_at`/`occurred_on` แยกจาก `created_at`, ตาราง `<เรื่อง>_event` แบบเพิ่มอย่างเดียวสำหรับ KPI ที่นับตามขั้นตอนหรือวัด SLA, `updated_at` สำหรับดึงเฉพาะแถวที่เปลี่ยน และ Data model ระบุ view, grain และ KPI ที่ Hub ใช้
- หัวข้อ "ไม่สร้างตารางเกินจำเป็น" ยกเว้นตารางเหตุการณ์ที่หัวข้อใหม่บังคับ
- repo ที่ init ไว้แล้ว: รัน `/int:init` เพื่อรับ `data-design.md` ใหม่ ตารางเดิมไม่ต้องรื้อตามหัวข้อ "โปรเจกต์ที่มี schema เดิม"

## 0.13.0

แก้ปัญหาที่ INT-Flow, songnoi และ INT-Gateway เจอตอนใช้ 0.12.0

- `/int:init` รันซ้ำไม่คัด `lefthook.yml` กลับมาและไม่ตั้ง `prepare` เมื่อ `AGENTS.md` มีบรรทัด `> override: lefthook`
- nextjs: กฎ stack ของ Better Auth (ห้าม NextAuth, ADFS, DEV_AUTH, ใช้ยืนยันตัวตนเท่านั้น) ย้ายไป `nextjs.md` โปรเจกต์ feature folder จึงได้กฎนี้ด้วย `authz.md` เหลือส่วน `can()`/`permissions.ts` ของ `src/domains/`
- `/int:doctor` `HOOK-UNWIRED` ไม่เตือนไฟล์ helper ที่ hook ที่ต่อแล้วอ้างถึง (เช่น `import './util.mjs'`) นับระดับเดียว
- source/10 และ README: `permissions.deny` กัน force push แบบ flag รวมได้ไม่ครบ ด่านจริงคือ guard hook ของโปรเจกต์
- README: วิธีตรวจและทางเลี่ยงเมื่อ `claude plugin update --scope project` ใน worktree ไปอัปเดต entry ของ worktree อื่น
- repo ที่ init ไว้แล้ว: เปิด session ใหม่แล้วรัน `/int:init` เพื่อรับ `nextjs.md` และ `authz.md` ใหม่ (doctor ข้อ 6 จะเห็นเป็น CHANGED จนกว่าจะรับ)

## 0.12.0

แก้ปัญหาที่ songnoi, INT-Gateway และ INT-Flow เจอตอนใช้ 0.11.0

- **ไม่ใช้ lefthook ได้**: บรรทัด `> override: lefthook <เหตุผล>` ใน `AGENTS.md` ทำให้ `/int:doctor` ไม่ขอ `lefthook.yml` (ข้อ 1) และข้ามข้อ 5 พร้อมแสดงเหตุผล
- `/int:doctor` เตือนเพิ่ม: ไฟล์ใน `.claude/hooks/` ที่ไม่มี hook ใน settings อ้างถึง (`HOOK-UNWIRED`), โฟลเดอร์ addon เช่น `stack/supabase/` ที่หัว `stack:` ไม่มี `+supabase` (`ADDON-NOT-IN-HEADER`), cache มี plugin ใหม่กว่าที่ session นี้โหลด (`NEWER-INSTALLED` ให้เปิด session ใหม่)
- `OLD-OVERRIDE` นับเฉพาะบรรทัด `> X:` ที่โปรเจกต์เพิ่ม ไม่นับ blockquote ที่ template มีอยู่แล้ว
- `skills/doctor/doctor.test.sh` (ใหม่) ตรวจผลของ `doctor.sh` ใน repo ชั่วคราว
- `/int:analyze` ส่ง `int.md` ของ plugin ให้ agent เมื่อ `int-dev:` ใน `AGENTS.md` ไม่ตรงกับ version ของ plugin (ระหว่างรับ int ไฟล์ของ repo ยังเป็นรุ่นเก่า)
- `permissions.deny` เพิ่ม `git push -fu` / `-uf` (doctor ข้อ 4 จะเตือนโปรเจกต์เดิม)
- nextjs: บรรทัด Prisma ย้ายไป `data-model.md`, Better Auth ย้ายไป `authz.md` (โหลดตาม `paths:`) `nextjs.md` ที่โหลดทุก session เหลือแค่ stack หลัก, `components.md` หัวข้อตำแหน่งใช้เฉพาะเมื่อมี `src/domains/`
- `react-hook-form.md`: library, runner และที่วางเทสต์ตามนโยบายของโปรเจกต์ หัวข้อทดสอบกำหนดแค่กรณีที่ต้องทดสอบ ตัดข้อ "เพิ่ม dependency สำหรับ test ได้โดยไม่ต้องมี ADR"
- `data-design.md`: ตัวอย่าง generator กว้างขึ้น (`drizzle-kit pull`, `kysely-codegen`), `GRANT` ของ `reporting` ชี้ไปที่ role `anon`/`authenticated` ของ Supabase
- README: หัวข้อ "รับ int ครั้งแรก" แบ่ง 3 milestone พร้อมข้อระวังเรื่อง guard เดิม, หลัง `claude plugin update` ให้เปิด session ใหม่
- repo ที่ init ไว้แล้ว: เปิด session ใหม่แล้วรัน `/int:init` เพื่อรับกฎ nextjs และ deny ใหม่ โปรเจกต์ที่ไม่ใช้ lefthook เพิ่มบรรทัด override ใน `AGENTS.md` เอง

## 0.11.0

แก้ปัญหาที่ songnoi (pnpm monorepo) และ INT-Gateway (Next.js + postgres.js) เจอตอนนำ 0.10.0 ไปใช้

- monorepo: `/int:doctor` ข้อ 10 และ `/int:init` ตรวจ `package.json` ที่ root, `apps/*` และ `packages/*`, `paths:` ของกฎ base `data-design.md`, nextjs และ supabase ขึ้นต้นด้วย `**/` จึงโหลดใน `apps/<แอป>/` ด้วย
- **override เปลี่ยนรูปแบบเป็น `> override: …`** (เดิม `> <ชื่อโปรเจกต์>: …` จับ blockquote ธรรมดาด้วย) doctor ข้อ 6 รายงานบรรทัดรูปแบบเก่าเป็น `OLD-OVERRIDE` พร้อมวิธีแก้ init ยังไม่ทับไฟล์ที่มีบรรทัดรูปแบบเก่า บรรทัด override ใช้เพิ่มกฎได้ด้วย (constitution ของโปรเจกต์, agent ที่ไม่ใช่ reviewer)
- `AGENTS.md` มีบรรทัด `- Gate 2: <คำสั่ง | ไม่มี>` init ถาม (ไม่บังคับ) `/int:verify` และ verifier อ่านบรรทัดนี้
- `.claude/prds/TEMPLATE.md` (ใหม่, แหล่งจริง `source/13-prd-template.md`): ปัญหา, ผู้ใช้, user stories, acceptance criteria, นอกขอบเขต, design analyze ตรวจว่าทุก AC มี R# doctor ข้อ 1 นับเป็นไฟล์บังคับ
- `permissions.deny` เพิ่ม `--force-with-lease`, push แบบ `+ref`, `--force`/`-f` หลัง remote, `git reset --hard` เปล่าและแบบมี flag นำหน้า (doctor ข้อ 4 จะเตือนโปรเจกต์เดิม)
- skill diff กับ `<base>` (`git config branch.<branch>.base` ไม่ตั้งคือ `main`) แทน `main` ตายตัว สำหรับโปรเจกต์ที่มีหลาย release line
- `/int:flow`: branch ที่ไม่มี plan แต่แก้ไฟล์ plan/spec/prd นอก `.claude/plans/` ได้คำเตือนแทนการเดาว่าเป็นงาน S, `rules/int.md` บอกว่า plan อยู่ที่ `.claude/plans/` ที่เดียว
- doctor ข้อ 9 ไม่เตือนบรรทัด `- [x] **<ตัวหนาภาษาไทย>**`
- nextjs `data.md`, `data-model.md` ใช้เฉพาะเมื่อใช้ Prisma, `domains.md`, `authz.md` ใช้เฉพาะเมื่อวางโค้ดแบบ `src/domains/`
- `data-design.md` หัวข้อใหม่ "โปรเจกต์ที่มี schema เดิม": ตารางเดิมไม่ต้องรื้อ, schema ที่ generate ใช้ตามที่ได้, soft delete สำหรับถังขยะ
- `rules/int.md`: marker ของเครื่องมือคัดตรงตัวห้ามแปล, รับ INT ครั้งแรกในโปรเจกต์ที่มีกระบวนการเดิม = L, รายละเอียด design ไป PRD หรือ ADR, skill ที่ไม่มี `int:` นำหน้าคือของโปรเจกต์, เหตุที่เปิด superpowers ทั้ง plugin `lefthook.yml` บอกว่าเป็นของโปรเจกต์ แก้ได้
- README: ติดตั้งระดับ project (ไม่ใช่ user) เพราะชื่อ skill ชนกับ repo อื่น, อัปเดตทุก scope, ความหมายของ `nextjs+supabase`
- repo ที่ init ไว้แล้ว: `/int:init` เพื่อรับไฟล์ใหม่ เปลี่ยนบรรทัด override เป็น `> override: …` และเพิ่มบรรทัด `- Gate 2:` ใน `AGENTS.md` เอง

## 0.10.0

แก้ปัญหาที่ INT-Flow เจอตอนอัปเกรดเป็น 0.9.0 ผ่าน Orca worker

- skill ทุกตัวเลิกตั้ง `disable-model-invocation` worker ใน Orca เรียกผ่าน Skill tool ได้ description ทุกตัวลงท้าย "เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:<ชื่อ> เท่านั้น" และ `rules/int.md` บอกว่า Claude ไม่เรียก skill เองและไม่เรียก command ถัดไปต่อเอง
- `/int:doctor`: `doctor.sh` อ่านอย่างเดียว พิมพ์ข้อมูลของทุกข้อในครั้งเดียว (เดิมราว 25 turn) ทางเดิมแบบทีละคำสั่งเหลือเป็นทางสำรอง, stack rules เทียบด้วย `diff -I` ที่ข้ามบรรทัด override, ⚠️ เมื่อ rules หรือ CLAUDE.md/AGENTS.md อ้าง skill ของ superpowers ที่ห้ามใช้ (เช่น `finishing-a-development-branch`), ตรวจรายการ deny แบบเก่า `.env.*` ไม่จับรายการ `.env.*.local` ของ template
- `/int:init overwrite=unchanged`: อัปเกรดโดยไม่ถาม ทับเฉพาะไฟล์ที่ commit init ครั้งก่อนวางเอง, ไม่ถูกแก้หลังจากนั้น และไม่มี override (ไม่ทับ `AGENTS.md` และ `DESIGN.md` เสมอ) ที่เหลือรายงานในข้อความเดียว โหมดปกติถือว่าไฟล์ที่ต่างแค่บรรทัด override เหมือนเดิม และเตือนก่อนทับไฟล์ที่มี override
- `rules/int.md` หัวข้อใหม่ "Override กฎ": บรรทัด `> <ชื่อโปรเจกต์>: …` ใต้กฎที่ทับ ตารางขนาดงานมีตัวอย่างงานอัปเกรดมาตรฐาน (S: คัด template ตรงตัว, M: ต้องตัดสิน dependency หรือ process)
- `/int:intent`: เวอร์ชันไม่ตรงแค่เตือนแล้วทำต่อ (งานอาจเป็นการอัปเกรดเอง) branch เลือก `feat/`, `fix/`, `chore/` หรือ `docs/`
- `/int:verify` และ brief verifier ใน `rules/agents.md`: รันคำสั่งตรวจก่อน Gate 2 ที่ `AGENTS.md` ของโปรเจกต์กำหนด (เช่น `pnpm ci:local`) เพิ่มจาก Check, Test, Build
- nextjs `react-hook-form.md`: โปรเจกต์ที่ยังไม่มี `react-hook-form` เสนอ dependency เป็นคำถาม Gate 1 ก่อน ระหว่างนั้นใช้ฟอร์มธรรมดา
- repo ที่ init ไว้แล้ว: `/int:init` (หรือ `overwrite=unchanged`) เพื่อรับ `int.md`, `agents.md` และ `react-hook-form.md` ฉบับใหม่

## 0.9.0

หนึ่งขั้น SDLC ต่อหนึ่ง slash command และโครง plan แบบตายตัว

- skill ใหม่ 9 ตัว ทุกตัวตั้ง `disable-model-invocation: true` (เรียกเป็น slash command เท่านั้น เพราะ repo นี้ไม่เพิ่ม commands): `/int:intent`, `/int:clarify`, `/int:plan`, `/int:analyze`, `/int:build`, `/int:converge`, `/int:verify`, `/int:pr` และ `/int:flow` ที่อ่านอย่างเดียว บอกขั้นปัจจุบันและ command ถัดไป ทุกตัวตรวจเงื่อนไขก่อนเริ่มจากไฟล์ตาม "รู้ขั้นจากไฟล์" ใน `rules/int.md` และหยุดที่ Gate 1, Gate 2 และหลังเปิด PR agent ไม่ merge และไม่ deploy
- `.claude/plans/TEMPLATE.md` (ใหม่, แหล่งจริง `source/12-plan-template.md`): Intent, Clarify, Constitution check (`rules/int.md` เป็น constitution), checklist ก่อนออกแบบ + Complexity Tracking, ผลกระทบต่อ data model (ไม่มีให้เขียน "ไม่มี"), Requirements R1…, story ที่โยง R# พร้อมวิธีทดสอบแยก, `G2-M<n>` ท้ายทุก milestone `/int:doctor` ข้อ 1 นับเป็นไฟล์บังคับ
- `rules/int.md`: clarify ไม่เกิน 5 ข้อก่อนเขียน plan, ป้าย `[NEEDS CLARIFICATION: …]` แทนการเดา, analyze ก่อน Gate 1 (CRITICAL/HIGH บล็อก, บรรทัด `Analyze: สะอาด`), converge ต่อท้าย plan ได้อย่างเดียว (`## Converge <n> (M<k>)`), `/int:pr` ติ๊ก `G2-M<n>` หลังเจ้าของผ่าน Gate 2, งาน M มีไฟล์ plan เสมอ (เลิก "plan ในแชท"), งาน L เลือก PR ทุก milestone หรือ PR เดียวตอนจบ
- `rules/agents.md`: แถว Analyze และ Converge (agent Plan อ่านอย่างเดียว), brief ตายตัวของ analyze, converge และ verifier
- ไม่ใช้ `finishing-a-development-branch` (มีตัวเลือก merge เอง) และ `executing-plans` แล้ว `/int:pr` ใช้ `git push` + `gh pr create`
- แนวคิดจาก songnoi (clarify, analyze, converge, constitution check) และ github/spec-kit (NEEDS CLARIFICATION, Complexity Tracking) แบบเบาตามขนาดงาน งาน S ข้าม clarify, plan, analyze และ converge
- repo ที่ init ไว้แล้ว: รัน `/int:init` ใหม่เพื่อรับ `int.md`, `agents.md` และ `TEMPLATE.md` ฉบับใหม่ plan เดิมไม่ต้องแก้

## 0.8.0

กฎฟอร์ม React Hook Form ของ stack nextjs และ Orca workspace

- rule ใหม่ใน nextjs `.claude/rules/stack/react-hook-form.md` (โหลดเมื่อแตะ `*-form.tsx`, `*-form.test.tsx` หรือ `application/validation/`): ใช้ RHF เมื่อมี field array, หลายขั้นตอน, ช่องที่ขึ้นกับค่าช่องอื่น, controlled component หรือต้องตรวจทันที ฟอร์มอื่นใช้ `<form action>` + `useActionState` component ฟอร์มที่ใช้ RHF ชื่อ `*-form.tsx`
- schema ตัวเดียวกับ use-case ผ่าน `zodResolver`, server เป็นแหล่งความจริง, ฟอร์ม RHF ส่งด้วย `useTransition` + เรียก action ใน `handleSubmit`, error `VALIDATION` เข้า field ด้วย `setError` รหัสอื่นไปที่ `root.server` (`role="alert"`)
- แนวทาง `defaultValues`/`reset`, field array, หลายขั้นตอน, `Controller` กับ component ของ shadcn/ui, accessibility (label, `aria-invalid`, `aria-describedby`, โฟกัสช่องแรกที่ผิด, ข้อความ error ภาษาไทย) และ test ด้วย Testing Library ที่ใช้ได้ทั้ง Vitest และ node:test
- nextjs `nextjs.md`: เพิ่ม React Hook Form + `@hookform/resolvers` ในรายการ Stack (ไม่ต้องมี ADR)
- nextjs `actions.md`: `validationError` คืน `fieldErrors: Record<string, string[]>` key เป็น path คั่นจุด (`items.0.qty`) repo ที่ใช้ `flatten().fieldErrors` อยู่ต้องปรับ `src/shared/result.ts` และ test ของมัน
- nextjs `components.md`, `testing.md` ชี้ไปที่กฎใหม่ supabase addon ได้กฎนี้ไปด้วยเพราะอยู่บน nextjs
- `a11y-reviewer` อ่าน `react-hook-form.md` (ถ้ามี) และตรวจ `aria-invalid`, `aria-describedby`, โฟกัส error และ `role="alert"` ข้อตรวจของ `/code-review` ใน `rules/int.md` เพิ่ม "โค้ดทำตาม rule ใน `.claude/rules/stack/` ที่ `paths:` ตรงกับไฟล์"
- `rules/int.md` หัวข้อคนเขียนทีละคน: ใช้ Orca workspace (git worktree ที่ Orca สร้าง) ได้ 1 repo ยังมี session หรือ worker ที่เขียนโค้ดได้ทีละหนึ่ง worker ที่อ่านอย่างเดียวทำพร้อมกันได้ ห้ามสร้าง worktree เองนอก Orca
- repo ที่ init ไว้แล้ว: รัน `/int:init` ใหม่เพื่อรับไฟล์ฉบับใหม่

## 0.7.0

กฎออกแบบตารางสำหรับทุก stack

- rule ใหม่ใน base `.claude/rules/data-design.md` (โหลดเมื่อแตะ schema, migration, SQL หรือ ADR): ตารางต้องเป็น 3NF, วิเคราะห์ entity, cardinality, FK พร้อม `ON DELETE`, unique และ CHECK ลงหัวข้อ Data model ของ plan (หรือ ADR) ก่อนเขียน migration, ค่าที่คำนวณได้ใช้ view ก่อนแล้วจึง query, JSON ใช้ได้เฉพาะการตั้งค่าของ library/ระบบ และ payload ดิบที่เก็บเป็นหลักฐาน, ตารางและ view ที่ระบบอื่นอ่านได้โดยไม่ต้องรู้ logic ของแอป
- ไม่สร้างตารางเกินจำเป็น: ไม่แตกตาราง 1:1 โดยไม่มีเหตุผล, ไม่สร้างตาราง snapshot/history/latest เป็นค่าเริ่มต้น สถานะล่าสุดได้จาก query หรือ view, ทุกตารางใหม่มีเหตุผลหนึ่งบรรทัดใน Data model
- กฎเขียนตาม PostgreSQL พร้อมทางเทียบของ MySQL/WordPress supabase `supabase-auth.md`: reporting view อ่านเฉพาะ schema ข้อมูลของแอป ไม่อ่าน `public`
- ข้อยกเว้นที่เก็บค่าซ้ำได้: snapshot ทางกฎหมาย/การเงินระบุใน plan ไม่ต้องมี ADR, cache เพื่อความเร็วต้องมี ADR ที่มีตัวเลขวัดจริง, จุดอัปเดตทางเดียว, materialized view ก่อน และ query ตรวจความตรงกัน
- nextjs `data-model.md` เหลือแค่วิธีทำใน Prisma: view เขียนใน migration (`migrate dev --create-only`) แอปอ่านด้วย `$queryRaw` ใน `composition/queries/` แล้ว parse ด้วย Zod ไม่ใช้ `previewFeatures = ["views"]` agent ยังห้ามรัน `migrate deploy`, `migrate reset` และ `db push`
- `rules/int.md` หัวข้อ Plan: งานที่แก้ตารางต้องมีหัวข้อ Data model ก่อนเขียน migration
- `db-reviewer` ตรวจการออกแบบตาราง (3NF, ค่าที่เก็บซ้ำ, JSON ที่ผิดที่, constraint ที่ขาด)
- `/int:doctor` ข้อ 1 นับ `.claude/rules/data-design.md` เป็นไฟล์บังคับ
- repo ที่ init ไว้แล้ว: รัน `/int:init` ใหม่เพื่อรับ `data-design.md` และ `data-model.md` ฉบับใหม่

## 0.6.1

แก้ตามที่ลองกับ INT-Flow

- nextjs `actions.md`: action validate ด้วย Zod ได้ โดยใช้ schema ตัวเดียวกับ use-case และ use-case ยัง `safeParse` ซ้ำทุกครั้ง
- nextjs `testing.md`: ใช้ Vitest หรือ node:test (+ sinon + c8) ได้ script `test` ต้องรันจบ ไม่ค้างแบบ watch
- DESIGN ของ int: แต่ละระบบเลือกจำนวนธีมเอง ค่าแนะนำคือ light+dark ระบบที่ใช้ light อย่างเดียวเขียนไว้ใน DESIGN.md ของระบบ Geist Mono ใช้กับรหัส, id และเลขอ้างอิง Verify เทียบ screenshot ทุกธีมที่ระบบมี
- `/int:doctor` ข้อ 7 เตือน ⚠️ พร้อมรายชื่อไฟล์เมื่อ plan ไม่มีบรรทัด `สถานะ:` (เดิมผ่านเงียบ) และเมื่อค่าสถานะไม่รู้จัก `rules/int.md` ระบุว่าบรรทัดหัวต้องขึ้นต้นด้วย `สถานะ:` ตรงตัว
- stack.json ของ nextjs และ event-landing: Test เริ่มต้นเป็น `CI=true pnpm test` (Vitest ไม่เข้า watch pre-push จึงไม่ค้าง) และ allow คำสั่งนี้
- `/int:init` เขียน `prepare: lefthook install` เฉพาะเมื่อมี `lefthook` ใน dependencies แล้ว ถ้ายังไม่มีจะข้าม และสรุปบอกลำดับ `pnpm add -D -E lefthook` แล้ว `pnpm pkg set scripts.prepare` พร้อมวิธีกับ Docker ที่ไม่มี `.git`
- `db-reviewer`, `a11y-reviewer`: ถ้าไม่มี `.claude/rules/stack/` หรือ `.claude/design/DESIGN.md` ให้อ่านไฟล์ที่ AGENTS.md หรือ CLAUDE.md ชี้แทน ถ้าไม่มีเลยให้บอกในบรรทัดแรกของผลแล้วตรวจต่อ
- OPEN-QUESTIONS #22 `STORAGE_DRIVER`, #23 migrate deploy บนฐานข้อมูลแยก (ยังไม่แก้)

## 0.6.0

- เครื่องมือตามเฟส SDLC: เปิด superpowers (`brainstorming` → `.claude/prds/`, `writing-plans` → `.claude/plans/` หัวไฟล์ตาม INT, `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `finishing-a-development-branch`) ไม่ใช้ `using-git-worktrees`, `subagent-driven-development`, `dispatching-parallel-agents`, `requesting-code-review`
- review ด้วย `/code-review` (ข้อตรวจใน `rules/int.md`) และ `/security-review` ของ Claude Code ลบ agent `int:reviewer` และ `int:security-reviewer` ระดับ findings เป็น Important / Nit
- agent ใหม่ใน `templates/base/.claude/agents/`: `db-reviewer`, `a11y-reviewer` ส่วน verifier ใช้ general-purpose ใน context ใหม่ (ใน Orca เป็น worker แยก)
- `rules/agents.md` เขียนใหม่: หลักการใช้ subagent ตามเฟสและขนาด กติกาผลลัพธ์ และ effort ตามขนาดงาน (S low, M medium, L high) คงรายการบังคับ high และห้าม `xhigh`/`max` เป็นค่าเริ่มต้น ตัดตารางคะแนน 0–8
- กฎที่เคยได้จาก ECC: `int.md` ห้ามลดความเข้มของ lint, tsconfig, coverage threshold หรือ check, nextjs ห้าม `dangerouslySetInnerHTML` กับข้อมูลที่ไม่ sanitize และ URL `javascript:`, secret ห้าม `NEXT_PUBLIC_*` ใส่ `import "server-only"`, ห้าม `any`, `@ts-ignore`, `console.log`
- `/int:init` (merge) ตั้ง superpowers เป็น `true` และเตือนเมื่อเดิมเป็น `false` `/int:doctor` ต้องการ superpowers เปิด, `.claude/agents/db-reviewer.md`, `.claude/agents/a11y-reviewer.md` และเตือน rules ที่ยังอ้าง `int:reviewer` การตรวจและย้ายของเหลือจาก ECC (`/int:init migrate`) ยังอยู่

## 0.5.2

- `settings.json` เลิก deny `Read(./.env.*)` และ `Edit(./.env.*)` ที่กัน `.env.example` ไปด้วย ใช้รายการ deny แยกชื่อแทน (`**/.env`, `**/*.env`, `**/.env.local*`, `**/.env.*.local`, `**/.env.dev*` test stag prod uat qa ci preview sit docker e2e live beta demo sandbox, ไฟล์สำรอง bak backup old orig save copy tmp temp `~`, `**/.env.secret*`, `**/.env.example.*`, `**/.env.keys`, `**/.env.vault`, `**/.env.me`, `**/.env-*`, `**/.env_*`, `**/.envrc`) ครอบโฟลเดอร์ย่อยด้วย อ่านและแก้ `.env.example` ได้ `secrets/**` ครอบโฟลเดอร์ย่อยเป็น `**/secrets/**`
- deny เพิ่ม `Bash(git diff *--output*)`, `Bash(git log *--output*)` (เขียนไฟล์ได้) และ `Bash(git diff *--no-index*)` (อ่าน `.env` ได้โดยไม่ถาม) เพราะ allow `git diff *` และ `git log *` เปิดช่องนี้
- `merge-settings.sh` ตรวจ deny ที่ห้ามเขียน `.claude/settings.json` แม่นขึ้น ไม่เตือนผิดที่ `**/.env` หรือ `**/secrets/**` และ glob ที่ jq อ่านไม่ได้ไม่ทำให้ merge ล้ม
- `/int:init` (merge) และ `/int:doctor` เตือนเมื่อยังมี deny แบบเดิมที่กัน `.env.example` ไม่ลบให้
- rules ของ nextjs เลิกอ้าง agent ของ ECC (`database-reviewer`, `a11y-architect`) ใช้ `int:reviewer` หรือให้ session หลักตรวจเองตาม `rules/agents.md` และ `authz.md` อ้าง `int:security-reviewer` เต็มชื่อ

## 0.5.1

- `/int:init` รันซ้ำใน repo ที่มี `.claude/settings.json` แล้วจะรวม (merge) แทนการทับหรือข้าม: allow/deny ของโปรเจกต์อยู่ครบตามลำดับเดิมแล้วต่อด้วยกฎของ template และ stack ที่ยังไม่มี, เปิด `int@int-dev`, `hooks` `env` และ key อื่นใช้ค่าของโปรเจกต์ เพิ่มเฉพาะ key ที่ขาด เตือนกฎที่อยู่ทั้ง allow และ deny และ key ของ ECC (ไม่ลบ) แสดง diff ถามก่อน และสำรองเป็น `.claude/settings.json.bak-int`
- ถ้าโปรเจกต์ห้าม Claude แก้ `.claude/settings.json` (deny ใน settings ของโปรเจกต์, local, user หรือ managed หรือ hook ที่กันไฟล์นี้) init แสดง JSON ที่รวมแล้วให้คนวางเอง ไม่หาทางเขียนอ้อม
- `gitignore.append` เพิ่ม `.claude/settings.json.bak-int`
- script `skills/init/merge-settings.sh` พร้อม self-check `merge-settings.test.sh`

## 0.5.0

- stack ใหม่: `wp-theme`, `wp-plugin`, `event-landing` และ addon `supabase` (`stack=nextjs addon=supabase`) แต่ละ stack มี `stack.json` บอกชั้น rules, คำสั่ง Check/Test/Build เริ่มต้น และ `permissions.allow`
- `/int:init` ตรวจชนิดโปรเจกต์เองแล้วถามยืนยัน allow ของ pnpm ย้ายจาก base ไปอยู่ใน stack
- เพิ่ม `.claude/rules/ux-writing.md` ใน base และ `data-model.md` ใน nextjs
- `/int:init migrate` ย้าย repo ที่ยังมี ECC หรือ ck ตามข้อเสนอของ doctor ทีละรายการ
- `/int:doctor` ตรวจ stack ทุกชั้น, stack ตรงกับโปรเจกต์, `int@int-dev: false`, ไฟล์ `ecc-agents.md`, โฟลเดอร์ `.claude/ck` `.claude/ecc` และไฟล์ hook ของ ck แสดงข้อเสนอการย้าย และอ่านไฟล์แทนเมื่อคำสั่งถูกบล็อก
- เพิ่ม `docs/lessons/README.md` รูปแบบบันทึกบทเรียน
- `settings.json` เลิก deny `Write(...)` เพราะ `Edit(...)` ครอบคลุมแล้ว

## 0.4.0

- เอา ECC และ ck ออกทั้งหมด template เปิดแค่ `int@int-dev` และปิด superpowers
- `source/10` เขียนใหม่: วงจร 5 ขั้น, ขนาด S/M/L, Gate 1/Gate 2, test ก่อนตามชนิดงาน, coverage 80%, กฎทำผิดสองครั้ง
- `.claude/rules/int.md` เขียนใหม่ เพิ่ม `.claude/rules/agents.md` แทน `ecc-agents.md`
- เพิ่ม agent `int:reviewer`, `int:security-reviewer`, `int:screenshot-verdict`
- `settings.json` เพิ่ม deny `Edit(./.env)`, `Edit(./.env.*)`, `Edit(./secrets/**)` และ allow `Read(./.env.example)`
- เพิ่ม `.claude/plans/completed/`
- `/int:init` ไม่คัด rules ของ ECC
- `/int:doctor` ตรวจของเหลือจาก ECC, ขนาด CLAUDE.md / AGENTS.md / plan และรูปแบบบรรทัด story เลิกตรวจ `design-quality.md`

## 0.3.0

- `.claude/rules/int.md` เพิ่ม "รูปแบบการถาม" ที่ Gate 1 และ "คนเขียนทีละคน" (1 repo เขียนได้ทีละ session, subagent ที่แก้ไฟล์ทำทีละตัว, ห้าม git worktree)
- มาตรฐานหัวข้อ "ทำงานคู่ขนาน" เลิกแนะนำ `claude --worktree` เปลี่ยนเป็นแยกงานคู่ขนานคนละ repo

## 0.2.0

- เพิ่ม `.claude/rules/ecc-agents.md`: subagent ของ ECC และ effort ในแต่ละระยะ
- `/int:doctor` ตรวจว่ามี `.claude/rules/ecc-agents.md`

## 0.1.0

- เพิ่ม marketplace `int-dev` และ plugin `int`
- เพิ่ม `/int:init` สำหรับวางไฟล์มาตรฐาน INT ลงในโปรเจกต์
- เพิ่ม `/int:doctor` สำหรับตรวจว่าโปรเจกต์ยังตรงมาตรฐาน
- เพิ่ม template ของ base, docs, stack Next.js และ design profile ของ INT
