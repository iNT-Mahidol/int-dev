# int-dev 0.12.0: แก้ปัญหาที่ songnoi, INT-Gateway และ INT-Flow เจอตอนใช้ int 0.11.0 (รอบ 3)

สถานะ: draft · ขนาด: L · อนุมัติโดย: <PO> <วันที่> · ผู้ขอยืนยัน: หม่อน · Task: task_42f3e8ae01c3 (backlog `ammie-2/memory/int-dev-backlog.md` 10 บรรทัด, INT-Gateway `int-dev-adoption.plan.md` หัวข้อ 8 ข้อที่ยังเปิด, songnoi `round2/int-dev-issues.md` ข้อ 15–16)

แตะ doctor, analyze, init, deny list, กฎ base และกฎ stack nextjs, source/ และ README พร้อมกัน และมีเรื่องที่เปลี่ยนมาตรฐาน (lefthook ไม่บังคับ, กฎ nextjs, เทสต์ฟอร์ม) จึงเป็น L แบ่ง 2 milestone effort ของ session: high

## Intent

ปัญหา: โปรเจกต์ที่รับ int 0.11.0 ยังเจอ 14 ข้อ (ตารางด้านล่าง) บางข้อทำให้ doctor เตือนผิดหรือเงียบ บางข้อกฎโหลดเกินจำเป็น บางข้อไม่มีทางออกให้โปรเจกต์ที่เลือกต่างจากมาตรฐาน

ผลที่ต้องการ: doctor ไม่เงียบในจุดที่ควรเตือนและไม่เตือนในจุดที่โปรเจกต์ตัดสินแล้ว, analyze ใช้ int.md รุ่นที่ถูกตอนรับ int, deny list กัน flag รวม, กฎ nextjs ไม่โหลดทุก session และมีแนวทางแบ่ง milestone ตอนรับ int ครั้งแรก

ขอบเขต: `plugins/int/` (skills, templates), `source/` ที่เกี่ยว, `README.md`, version + CHANGELOG ไม่รวม: แก้ repo songnoi, INT-Gateway หรือ INT-Flow, guard ของโปรเจกต์

### ตารางปัญหา

| # | ปัญหา | ที่มา | ตัดสิน |
| --- | --- | --- | --- |
| P1 | init เคยลบ `hooks` ของโปรเจกต์ doctor ไม่รู้ว่ามีไฟล์ hook ที่ไม่ได้ต่อ | IG2 | เอง: R1 |
| P2 | `nextjs.md` ไม่มี `paths:` (Prisma, Better Auth, Clean Architecture, `pnpm check:all` โหลดทุก session) | IG3 | **ถาม Q2** |
| P3 | `components.md` บังคับตำแหน่ง `shared/ui`/`domains` กับทุก `.tsx` | IG3 | เอง: R2 บรรทัด "ใช้เฉพาะเมื่อมี `src/domains/`" แบบเดียวกับ Q2 รอบ 2 |
| P4 | หัวข้อ "ทดสอบ" ของ `react-hook-form.md` ทับนโยบายเทสต์ของโปรเจกต์ | IG6 | **ถาม Q3** |
| P5 | "schema ที่ generate" พูดแค่ Prisma/Supabase; `GRANT` ของ `reporting` ใน `data-design.md` ไม่ชี้ไปที่ role ของ Supabase | IG7 | เอง: R3 |
| P6 | doctor ข้ามการเทียบ addon เงียบ ๆ เมื่อหัว `stack:` ไม่มี `+supabase` แต่มีไฟล์ addon | IG9 | เอง: R4 |
| P7 | `claude plugin update` อัปเดตทีละ scope | IG11 | ไม่ทำ: README บรรทัด 110 (0.11.0) บอกแล้ว เป็นพฤติกรรมของ Claude Code |
| P8 | ไม่มี override ให้ข้อ lefthook (doctor 5) และข้อ 1 ยังบังคับ `lefthook.yml` | IG13, IG14 | **ถาม Q1** |
| P9 | session ที่เปิดอยู่ใช้ skill รุ่นเก่าจน restart | IG15 | เอง: R5 |
| P10 | รับ int ครั้งแรก = L แต่ไม่มีแนวทางแบ่ง milestone | IG16 | เอง: R6 |
| P11 | deny ไม่กัน flag รวม เช่น `git push -fu` | backlog | เอง: R7 |
| P12 | doctor นับ blockquote `> X:` ที่มีอยู่แล้วใน template เป็นรูปแบบ override เก่า | backlog | เอง: R8 นับเฉพาะบรรทัดที่เพิ่มจาก template |
| P13 | analyze อ่าน `.claude/rules/int.md` ของ repo ซึ่งตอนรับ int ยังเป็นรุ่นเก่า | IG17 | เอง: R9 |
| P14 | guard ของโปรเจกต์ที่ต่อกลับ กันขั้นสร้าง `.env.e2e` ที่ `ci:local` ต้องใช้ | IG (Gate 2 ข้อ 4) | เอง: ไม่แก้ guard (เป็นของโปรเจกต์ INT-Gateway ทำใน M2 ของตัวเอง) ใส่ข้อเตือนใน R6 |
| P15 | deny ไม่กัน `--force-with-lease`, `+ref`, `reset --hard` เปล่า | sn15, sn16 | แก้แล้วใน 0.11.0 (R15 รอบ 2) ไม่ทำ |

IG = INT-Gateway หัวข้อ 8 ข้อที่, sn = songnoi ข้อที่
