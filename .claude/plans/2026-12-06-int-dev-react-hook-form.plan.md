# int-dev: React Hook Form rule for the nextjs stack

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2026-12-06 · ผู้ขอยืนยัน: หม่อน · Task: Orca task_082ef1a5a897

Size M: one area of the standard (one new rule in the nextjs stack, short pointers in 4 existing rules, one line in a11y-reviewer and int.md). No app code. Review once at the end. Session effort: medium.

## Intent

หม่อนต้องการกฎมาตรฐานการใช้ React Hook Form (RHF) ใน stack nextjs ที่:

1. ทำงานร่วมกับ Server Actions และ Zod ตาม 0.6.1: schema ตัวเดียวใช้ทั้ง client (`zodResolver`) และ server, server เป็นแหล่งความจริง (action validate ได้, use-case `safeParse` ซ้ำทุกครั้ง), error จาก server กลับเข้า field ด้วย `setError`, pending state ชัดเจน
2. บอกว่าเมื่อไรต้องใช้ RHF เมื่อไรใช้ `<form action>` + Server Action ธรรมดาพอ (ฟอร์มสั้นไม่ต้องใช้ RHF)
3. มีแนวทาง field array, ฟอร์มหลายขั้นตอน, controlled component ของ UI library ตาม DESIGN.md, ค่าเริ่มต้น, reset
4. accessibility: label, `aria-invalid`, `aria-describedby`, โฟกัส field แรกที่ error, ข้อความ error ภาษาไทยตาม `ux-writing.md`
5. วิธีทดสอบฟอร์มด้วย Testing Library ที่ใช้ได้ทั้ง Vitest และ node:test
6. reviewer (`/code-review`) และ `a11y-reviewer` ตรวจตามกฎนี้

## สิ่งที่มีอยู่แล้ว (ตรวจจากไฟล์จริง)

| ไฟล์ (source/21-rules-nextjs/) | ที่เกี่ยว | ช่องว่าง |
| --- | --- | --- |
| `nextjs.md:6-13` | รายการ Stack "ห้ามเปลี่ยนโดยไม่มี ADR" มี Zod แต่ไม่มี RHF | G1: ใช้ RHF ตอนนี้ต้องมี ADR ทุก repo (Q2) |
| `actions.md:22-29` | schema อยู่ `application/validation/` ห้าม import server-only, use-case `safeParse` ซ้ำ, `validationError(zodError)` | G2: ไม่ได้กำหนดรูปของ `fieldErrors` ใน Result `VALIDATION` จึงไม่รู้ว่า key ตรงกับชื่อ field ของ RHF (รวม field array `items.0.qty`) หรือไม่ (Q3) |
| `components.md:19` | "ฟอร์มแสดง fieldErrors ใต้ช่องที่ผิด และ message ด้านบนฟอร์ม ใช้ schema เดียวกับ use-case ตรวจฝั่ง client" | G3: ไม่มีวิธีทำ, ไม่มี a11y ของฟอร์ม, ไม่บอกว่าใช้ RHF เมื่อไร |
| `testing.md` | runner, coverage 80% รวม `ui/` | G4: ไม่มีวิธีทดสอบฟอร์ม |
| `templates/base/.claude/agents/a11y-reviewer.md:14` | อ่าน DESIGN.md + ux-writing.md | G5: ไม่อ่านกฎ a11y ของฟอร์ม |
| `templates/base/.claude/rules/int.md:58-61` | ข้อตรวจของ `/code-review` | G6: ไม่ได้บอกให้ตรวจกับ rule ใน `.claude/rules/stack/` |

stack อื่น: supabase เป็น addon ของ nextjs (`init/SKILL.md:44`) ได้กฎนี้ไปด้วยอยู่แล้ว, event-landing ห้ามมีฟอร์ม (`no-forms.md`), wp-theme/wp-plugin/wordpress ไม่ใช้ React ในกฎปัจจุบัน (Q6)

## Requirements

| # | ที่ | เปลี่ยน |
| --- | --- | --- |
| R1 | `source/21-rules-nextjs/react-hook-form.md` (ใหม่) | กฎ RHF ไม่เกิน 70 บรรทัด หัวข้อ: เมื่อไรใช้ RHF (Q1), schema และ resolver, ส่งไป Server Action + pending (Q4), error จาก server (Q3), ค่าเริ่มต้นและ reset, field array, หลายขั้นตอน, controlled component, accessibility, ทดสอบ `paths:` ตาม Q5 |
| R2 | `nextjs.md` | เพิ่ม `react-hook-form` + `@hookform/resolvers` ในรายการ Stack ตาม Q2 |
| R3 | `actions.md` หัวข้อ Validation | กำหนดรูป `VALIDATION`: `fieldErrors` key เป็นชื่อ field ตาม Q3 และ action คืน Result ให้ฟอร์ม (ไม่ throw, ไม่ redirect ก่อนรู้ผล) บรรทัดชี้ `react-hook-form.md` |
| R4 | `components.md:19` | แทนบรรทัดฟอร์มด้วย: ฟอร์มทำตาม `.claude/rules/stack/react-hook-form.md` (ทั้งฟอร์มที่ใช้และไม่ใช้ RHF) components.md โหลดกับทุก `.tsx` จึงเป็นตัวชี้ให้ไฟล์ฟอร์มที่ชื่อไม่ตรง `paths:` |
| R5 | `testing.md` | หนึ่งบรรทัด: test ฟอร์มตาม `react-hook-form.md` หัวข้อทดสอบ |
| R6 | `templates/base/.claude/agents/a11y-reviewer.md` | อ่าน `.claude/rules/stack/react-hook-form.md` ด้วยถ้ามี และเพิ่มข้อตรวจ: `aria-invalid`, `aria-describedby` ชี้ข้อความ error, โฟกัส field แรกที่ผิดหลัง submit (รวม error จาก server), error รวมด้านบนเป็น `role="alert"` |
| R7 | `templates/base/.claude/rules/int.md` ข้อตรวจ review + `source/10:368` | หนึ่งบรรทัด: โค้ดที่แก้ทำตาม rule ใน `.claude/rules/stack/` ที่ `paths:` ตรงกับไฟล์นั้น (ใช้กับทุก stack) |
| R8 | คัด `source/21-rules-nextjs/` → `templates/stacks/nextjs/.claude/rules/stack/` | init และ doctor glob ทั้งโฟลเดอร์อยู่แล้ว (`doctor/SKILL.md:121`) ไม่ต้องแก้ skill |
| R9 | `plugin.json`, `CHANGELOG.md` | 0.8.0 + รายการ changelog (repo ที่ init แล้วรัน `/int:init` ใหม่เพื่อรับไฟล์) รวม R10 |
| R10 | `templates/base/.claude/rules/int.md:51-53` หัวข้อ "คนเขียนทีละคน" + `source/10:74` และ `:465` | หม่อนตัดสินแล้ว (ผ่าน coordinator 6 Dec 2026, ไม่ต้องถามใน Gate 1): Orca workspace (git worktree ที่ Orca สร้าง) ใช้ได้ กฎที่คงไว้คือ 1 repo มี session หรือ worker ที่เขียนโค้ดได้ทีละหนึ่ง (นับรวมทุก worktree ของ repo), worker ที่อ่านอย่างเดียว (ค้น, รีวิว) ทำพร้อมกันได้, ห้ามสร้าง worktree เองนอก Orca (`git worktree add`, skill `using-git-worktrees`, `EnterWorktree`) `source/10:465` ตัดเหตุผล "ไม่ใช้ git worktree เพื่อให้โฟลเดอร์และ dev server แสดง branch" ออก, `source/10:74` เปลี่ยน "ห้าม worktree" เป็น "ห้ามสร้าง worktree เองนอก Orca" `int.md:20` (ไม่ใช้ `using-git-worktrees`) คงไว้ |

### เนื้อหาหลักของ R1 (ร่าง, เขียนจริงใน S1)

- **เมื่อไรใช้ RHF** (Q1=A): ใช้เมื่อมีอย่างน้อยหนึ่งข้อ: field array, หลายขั้นตอน, ช่องที่ขึ้นกับค่าช่องอื่น, controlled component (date picker, combobox, select ของ shadcn), ต้องตรวจทันทีระหว่างกรอก นอกนั้นใช้ `<form action={formAction}>` + `useActionState` + Server Action (ทำงานได้แม้ JS ยังไม่โหลด) และยังแสดง `fieldErrors` ตามหัวข้อ a11y เดียวกัน
- **schema**: `useForm({ resolver: zodResolver(schema), defaultValues })` schema import จาก `application/validation/` เท่านั้น ห้ามเขียน schema ใน component ใช้ type `z.input`/`z.output` ของ schema เมื่อมี `coerce`/`transform` การตรวจฝั่ง client เป็นแค่ UX ห้ามข้ามการตรวจฝั่ง server ห้ามเชื่อช่อง `disabled`/hidden
- **ส่งไป Server Action** (Q4=A): `handleSubmit(values => startTransition(async () => { const result = await action(values); ... }))` ใช้ `useTransition` (`isPending`) คุมปุ่ม submit (`disabled` + ข้อความ "กำลังบันทึก…") action รับ `unknown` อยู่แล้ว (`actions.md`) จึงรับ object ได้ ฟอร์มที่มีไฟล์แนบส่ง `FormData` (สร้างจาก values) ไม่ใช้ `formState.isSubmitting` คู่กับ transition
- **error จาก server**: `VALIDATION` → `setError(path, { type: "server", message })` ทุก key ใน `fieldErrors` แล้วโฟกัสช่องแรก (`shouldFocus: true` เฉพาะตัวแรก) key ที่ไม่ตรง field ใดและรหัสอื่น (`CONFLICT`, `INVARIANT`, `FORBIDDEN`...) → `setError("root.server", { message })` แสดงด้านบนฟอร์มใน `role="alert"` ห้ามแสดง message ดิบจาก exception
- **ค่าเริ่มต้นและ reset**: `defaultValues` ครบทุก field (string ว่าง `""` ไม่ใช่ `undefined`) ฟอร์มแก้ไขรับค่าจาก DTO ที่ Server Component โหลดส่งเป็น props ข้อมูลเปลี่ยน (เช่นหลัง revalidate) ใช้ `key` remount หรือ `reset(values)` สำเร็จแล้วอยู่หน้าเดิมให้ `reset(ค่าที่บันทึก)` ให้ `isDirty` กลับเป็น false ฟอร์มยาวที่ยังไม่บันทึกเตือนก่อนออกจากหน้าเมื่อ `isDirty`
- **field array**: `useFieldArray` ใช้ `key={field.id}` ห้ามใช้ index schema ใช้ `z.array(...).min/max` พร้อมข้อความไทย error ระดับ array (`errors.items.root`/`errors.items.message`) แสดงเหนือรายการ ปุ่มลบมีชื่อที่อ่านได้ ("ลบรายการที่ 2") เพิ่มแถวแล้วโฟกัสช่องแรกของแถวใหม่
- **หลายขั้นตอน**: `useForm` ตัวเดียวทั้งฟอร์ม แต่ละขั้น `trigger([...ชื่อ field ของขั้น])` ก่อนไปขั้นถัดไป schema ของขั้นได้จาก `schema.pick()` ของ schema เดียวกัน เรียก Server Action ครั้งเดียวตอนขั้นสุดท้าย error จาก server ของ field ในขั้นก่อนหน้าพาผู้ใช้กลับไปขั้นนั้น บอกขั้นปัจจุบัน ("ขั้นที่ 2 จาก 3") และย้ายโฟกัสไปหัวข้อของขั้นเมื่อเปลี่ยนขั้น การเก็บร่างลง server ระหว่างขั้นทำเมื่อ story ระบุเท่านั้น
- **controlled component**: ช่อง native ใช้ `register` component ของ shadcn/ui ตาม DESIGN.md ที่ไม่ใช่ native input ใช้ `Controller` (หรือ Form/Field component ของ shadcn ที่ DESIGN.md กำหนด) ส่ง `field.ref` ให้ element ที่โฟกัสได้ (ไม่อย่างนั้นโฟกัส error ไม่ทำงาน) ส่ง `field.onBlur` ด้วย ห้ามคัด component เป็น `useState` คู่ขนานกับ RHF
- **accessibility**: ทุกช่องมี `<label htmlFor>` (หรือ `FormLabel`) placeholder ไม่ใช่ label, ช่องที่ผิด `aria-invalid="true"` และ `aria-describedby` ชี้ id ของข้อความ error (และ helper ถ้ามี), ข้อความ error อยู่ใต้ช่อง, ช่องบังคับบอกด้วยข้อความไม่ใช่สีหรือ `*` อย่างเดียว, `shouldFocusError` เปิดไว้ (ค่าเริ่มต้น), ข้อความ error ภาษาไทยเขียนใน schema ทุกข้อตาม `ux-writing.md` (บอกว่าผิดอะไรและแก้อย่างไร) ห้ามปล่อยข้อความเริ่มต้นภาษาอังกฤษของ Zod
- **ทดสอบ**: `@testing-library/react` + `@testing-library/user-event` บน jsdom ใช้ได้ทั้ง Vitest และ node:test (node:test ใช้ `global-jsdom`) assert ด้วย `node:assert` หรือ `expect` ของ runner ไม่ผูก jest-dom หา element ด้วย `getByRole`/`getByLabelText` (พิสูจน์ว่า label ผูกถูก) ทุกฟอร์มมี test อย่างน้อย: submit ค่าว่างแล้วเห็นข้อความไทย + `aria-invalid` + โฟกัสช่องแรก, error `VALIDATION` จาก action (stub) ไปอยู่ที่ช่องถูก, error รหัสอื่นไปที่ `role="alert"`, ปุ่ม submit `disabled` ระหว่างรอ, ส่งค่าถูกแล้ว action ได้ค่าที่ parse ผ่าน schema ตัว schema มี unit test แยก (ไฟล์ `application/validation/*.test.ts`)

## ตัดสินใจเอง (technical, decided)

- ชื่อไฟล์ `react-hook-form.md` วางใน `rules/stack/` ระดับเดียวกับไฟล์อื่น
- ไม่มี check script ใหม่ (ไม่เพิ่ม hook/command ตาม CLAUDE.md) ใช้ review + test บังคับ
- ไม่เพิ่ม agent ใหม่ ใช้ `/code-review` (R7) และ `a11y-reviewer` (R6)
- 0.8.0 (minor) เพราะ repo nextjs ได้ไฟล์กฎใหม่และ `actions.md` เพิ่มสัญญารูปของ `fieldErrors`
- ไม่แตะ doctor, init: ทั้งสอง glob โฟลเดอร์ stack อยู่แล้ว
- R10 ตรวจแล้วว่าไม่มีไฟล์อื่นที่ถือว่าไม่มี worktree: doctor ใช้ `git rev-parse --show-toplevel` และ `--git-path hooks/...` (ถูกต้องใน worktree), init ใช้ `--show-toplevel` และ `--abbrev-ref HEAD`, `lefthook.yml` ใช้ `--abbrev-ref HEAD`, AGENTS.md/CLAUDE.md template, agents และ README ไม่พูดถึง worktree `gitignore.append` มี `.claude/worktrees/` (ที่เก็บ worktree ของ Claude Code) คงไว้ เพราะกันไม่ให้ commit โฟลเดอร์นั้นถ้ามีคนเผลอสร้าง

## Milestone M1

- [ ] **S1 source/** (M): R1 (เนื้อหาตามร่างและคำตอบ Gate 1), R2, R3, R4, R5 Done: `react-hook-form.md` ≤ 70 บรรทัด, `grep -n "react-hook-form.md"` เจอใน actions.md, components.md, testing.md
- [ ] **S2 templates + reviewers** (S): R8 คัด source, R6, R7 Done: diff ทั้ง 8 รายการใน README ว่าง
- [ ] **S4 worktree rule** (S): R10 Done: `grep -rn "ห้ามสร้าง git worktree\|ไม่ใช้ git worktree" source plugins` ไม่เจอ, int.md และ source/10 มีคำว่า Orca workspace
- [ ] **S3 version** (S): R9 (ทำหลัง S4 เพื่อให้ changelog รวม R10) Done: `claude plugin validate --strict plugins/int` และ `.` ผ่าน
- [ ] **G2-M1** Gate 2: `/code-review` ใน context ใหม่บน `git diff main...HEAD` แก้ Important แล้ว push branch และเปิด PR เข้า main พร้อมผลตรวจจริงใน body หม่อน merge เอง

## Risks

| ความเสี่ยง | ลด |
| --- | --- |
| RHF ส่ง object ไม่ใช่ FormData จึงไม่ทำงานถ้า JS ยังไม่โหลด | Q1=A จำกัด RHF ไว้กับฟอร์มที่ต้องใช้ JS อยู่แล้ว ฟอร์มสั้นยังเป็น `<form action>` |
| repo ที่มีอยู่ (INT-Flow) อาจมี `validationError` คืน `flatten().fieldErrors` (key ชั้นเดียว) | Q3=A ระบุใน CHANGELOG ว่าต้องปรับ `src/shared/result.ts` และ test ของมัน |
| `paths:` ตามชื่อไฟล์จับฟอร์มที่ตั้งชื่ออื่นไม่ได้ | components.md (โหลดกับทุก `.tsx`) ชี้ไปที่กฎนี้ (R4) |
| API ของ shadcn ฟอร์มเปลี่ยน (Form → Field) | กฎพูดถึงพฤติกรรม (`field.ref`, aria) ไม่ผูกชื่อ component ชี้ DESIGN.md ของ repo |

## Gate 1 questions (สำหรับหม่อน ตอบทีละข้อ)

**Q1. เมื่อไรต้องใช้ RHF**
- A (แนะนำ): ใช้เมื่อมี field array, หลายขั้นตอน, ช่องที่ขึ้นกับค่าช่องอื่น, controlled component หรือต้องตรวจทันทีระหว่างกรอก นอกนั้นใช้ `<form action>` + `useActionState` (ทำงานแม้ JS ยังไม่โหลด, โค้ดน้อยกว่า)
- B: นับจำนวนช่อง เช่น 5 ช่องขึ้นไปใช้ RHF (ง่ายต่อการตัดสิน แต่ฟอร์ม 3 ช่องที่มี date picker จะไม่ได้ RHF)
- C: ทุกฟอร์มใช้ RHF (เหมือนกันหมด แต่ฟอร์มค้นหาหรือฟอร์มช่องเดียวมีโค้ดเกินจำเป็น)

**Q2. สถานะของ RHF ใน stack**
- A (แนะนำ): เพิ่ม `react-hook-form` + `@hookform/resolvers` ในรายการ Stack ของ `nextjs.md` เป็นมาตรฐาน ไม่ต้องมี ADR ต่อ repo
- B: เป็นตัวเลือก repo ที่จะใช้ต้องมี ADR (กฎนี้ใช้เมื่อมี ADR แล้ว)

**Q3. รูปของ `fieldErrors` ที่ action คืนให้ฟอร์ม**
- A (แนะนำ): `fieldErrors: Record<string, string[]>` key เป็น path คั่นจุด (`issue.path.join(".")` เช่น `items.0.qty`) ตรงกับชื่อ field ของ RHF จึง `setError` ได้ทุกช่องรวม field array (repo เดิมที่ใช้ `flatten()` ต้องปรับ `validationError`)
- B: ใช้ `z.flattenError().fieldErrors` (key ชั้นเดียว) error ของช่องซ้อนหรือ field array ไปแสดงด้านบนฟอร์มแทน (ไม่ต้องแก้ repo เดิม แต่ผู้ใช้ไม่รู้ว่าแถวไหนผิด)
- C: action คืน `ZodIssue[]` ดิบให้ client แปลงเอง (ยืดหยุ่น แต่ส่งรายละเอียด schema ไป client และแต่ละฟอร์มแปลงต่างกัน)

**Q4. pending state ของฟอร์ม RHF**
- A (แนะนำ): `useTransition` + เรียก action ตรงใน `handleSubmit` แล้วจัดการ Result ใน callback (`setError`, `reset`) ส่วนฟอร์มที่ไม่ใช้ RHF ใช้ `useActionState` (โค้ดตรงไปตรงมา ได้ Result ที่จุดเดียวกับที่เรียก `setError`)
- B: ทุกฟอร์มใช้ `useActionState` ฟอร์ม RHF เรียก `formAction(values)` ใน `startTransition` แล้วใช้ `useEffect` จับ `state` เพื่อ `setError` (รูปเดียวทุกฟอร์ม แต่ต้องมี effect และระวัง state เก่า)

**Q5. `paths:` ของ `react-hook-form.md`**
- A (แนะนำ): `src/**/*form*.tsx`, `src/**/*Form*.tsx`, `src/**/application/validation/**` และ components.md (โหลดกับทุก `.tsx`) มีบรรทัดชี้มาที่กฎนี้ (ไม่บังคับชื่อไฟล์ เพราะ naming ยังไม่ได้ตัดสินใน `nextjs.md`)
- B: เหมือน A และบังคับให้ component ฟอร์มชื่อ `*-form.tsx` (โหลดแม่นขึ้น แต่เป็นการตัดสิน naming ที่ยังเปิดอยู่)
- C: `src/**/*.tsx` (โหลดทุกครั้งที่แตะ component เปลือง context)

**Q6. stack อื่นที่ใช้ React**
- A (แนะนำ): nextjs เท่านั้น supabase addon ได้ไปด้วยเพราะอยู่บน nextjs, event-landing ห้ามมีฟอร์ม, WordPress ใช้ React เฉพาะใน block editor ซึ่งใช้ `@wordpress/components` ไม่ใช่ RHF
- B: ทำกฎส่วนกลางที่ไม่ผูก Server Action ใน base (โหลดตาม `*.tsx`) ให้ทุก stack ที่มี React (เพิ่มงานและยังไม่มี repo ที่ต้องใช้)

### คำตอบ Gate 1 (หม่อน ผ่าน coordinator, 6 Dec 2026)

- Q1: **A**. ใช้ RHF เมื่อมี field array, หลายขั้นตอน, ช่องที่ขึ้นกับค่าช่องอื่น, controlled component หรือตรวจทันทีระหว่างกรอก นอกนั้น `<form action>` + `useActionState`
- Q2: **A**. เพิ่ม `react-hook-form` + `@hookform/resolvers` ในรายการ Stack ไม่ต้องมี ADR
- Q3: **A**. `fieldErrors` key เป็น path คั่นจุด (`items.0.qty`) ตรงกับชื่อ field ของ RHF
- Q4: **A**. ฟอร์ม RHF ใช้ `useTransition` + เรียก action ใน `handleSubmit` ฟอร์มอื่นใช้ `useActionState`
- Q5: **B** (ไม่ตรงกับที่แนะนำ). component ฟอร์มที่ใช้ RHF ต้องชื่อ `*-form.tsx` และ `paths:` ใช้ชื่อนั้น: `src/**/*-form.tsx`, `src/**/*-form.test.tsx`, `src/**/application/validation/**` (ไม่ใช้ `*Form*.tsx`)
- Q6: **A**. nextjs เท่านั้น supabase addon ได้ไปด้วย
- S4 (worktree ของ Orca) คงไว้
