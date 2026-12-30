---
description: ออก version ใหม่จาก PR ที่ merge แล้ว เสนอเลข แก้ manifest กับ CHANGELOG รัน test เต็มชุดและ e2e หยุดให้เจ้าของยืนยัน เปิด PR และติด tag หลังเจ้าของ merge เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:release เท่านั้น
argument-hint: "[เลข version เช่น 1.4.2]"
---

# /int:release

อาร์กิวเมนต์: $ARGUMENTS

หนึ่ง release รวมทุก PR ที่ merge แล้วตั้งแต่ version ก่อน เป็นที่เดียวของขั้นตอนปกติที่รัน e2e agent ไม่ merge และไม่ deploy

`<base>` = release line ที่จะออก version: ปกติ `main` โปรเจกต์ที่มีหลายสายใช้ branch ของสายที่เจ้าของสั่ง (ไม่แน่ใจให้ถาม) บน branch `release/*` อ่านจาก `git config branch.<branch release>.base` ที่ข้อ 3 ตั้งไว้ ไม่มีค่าให้ถาม ห้ามเดาว่าเป็น `main`

## เงื่อนไขก่อนเริ่ม

- เจ้าของสั่ง release (ในแชทหรือผ่าน coordinator) ไม่แน่ใจให้ถาม ห้ามเดา
- `git status --porcelain` ว่าง
- `AGENTS.md` มีบรรทัด `- E2E:` (ค่า `ไม่มี` ได้) ไม่มีบรรทัดนี้ให้หยุดและให้เติมก่อน ห้ามข้าม e2e เงียบๆ
- อยู่บน branch `release/v<เลข>` อยู่แล้ว = ทำต่อ (เริ่มด้วย `git fetch --tags origin` แล้วดู PR ด้วย `gh pr view --json state,body`):
  - ยังไม่มี PR และ `git log HEAD..origin/<base>` ว่าง → ข้อ 4
  - ยังไม่มี PR แต่ `<base>` มี commit ใหม่ (เช่นงานแก้หลัง test ล้ม merge แล้ว) หรือ PR ถูกปิด → เริ่มใหม่จากข้อ 1
  - มี tag `v<เลข>` แล้ว → release นี้จบ `git switch <base>` แล้วเริ่มข้อ 1
  - PR ยังเปิด → รอเจ้าของ merge
  - PR merged ยังไม่มี tag → "ติด tag" ถ้า test บน merge commit เคยล้มและงานแก้ merge แล้ว → เริ่มใหม่จากข้อ 1
  - commit ที่ test แล้วอ่านจาก `ผลตรวจ:` ใน body ของ PR ไม่รู้ค่าให้ถือว่ายังไม่ได้ test

## ห้ามแก้โค้ดบน branch release

branch release แก้ได้เฉพาะบรรทัดเลข version ใน manifest และ `CHANGELOG.md` ทุกกรณี รวม feedback ใน PR release ต้องแก้อย่างอื่น: แก้เป็นงานแยก merge แล้วปิด PR release นี้และเริ่ม release ใหม่

## ขั้นตอน

1. `git fetch --tags origin` หา tag ล่าสุด: `git tag --list 'v*' --sort=-v:refname --merged origin/<base>` ดูสิ่งที่ merge ตั้งแต่นั้น: `git log --first-parent --oneline <tag>..origin/<base>` ไม่มี tag ให้ใช้เลขใน manifest เป็น version ก่อน และดู PR ที่ merge แล้วจาก `gh pr list --state merged --base <base>` ไม่มีอะไรใหม่: บอกแล้วหยุด
   - ก่อนเสนอเลข ตรวจรอบที่ค้างติด tag: `gh pr list --state merged --base <base> --search "head:release/" --json number,headRefName,mergeCommit` มี PR release ที่ merge แล้วแต่ยังไม่มี tag ของเลขนั้น → `git switch <branch นั้น>` แล้วไป "ติด tag" ห้ามเปิด release ซ้อน (ยกเว้น test บน merge commit เคยล้มและงานแก้ merge แล้ว)
2. เสนอเลข `MAJOR.MINOR.PATCH` (อาร์กิวเมนต์มีเลขให้ใช้เลขนั้น): เปลี่ยนใหญ่หรือใช้ของเดิมไม่ได้ = MAJOR, เพิ่มความสามารถ = MINOR, แก้บั๊กอย่างเดียว = PATCH
3. `git switch -C release/v<เลข> origin/<base>` (มี branch ค้างจากรอบก่อนที่ไม่ได้ออก ให้ทับได้ เพราะมีแค่เลข version กับ CHANGELOG ถ้าชื่อนี้มีบน origin แล้วใช้ `release/v<เลข>-2` นับต่อ) แล้ว `git config branch.<branch release>.base <base>` แก้เลขใน manifest (`package.json`; WordPress แก้ `Version:` ใน `style.css` หรือไฟล์ PHP หลัก และ `Stable tag` ใน `readme.txt` ถ้ามี) เพิ่มหัวข้อ `## <เลข> - <วันที่>` บนสุดของ `CHANGELOG.md` (ไม่มีไฟล์ให้สร้าง) หนึ่งบรรทัดต่อ PR ด้วยภาษาที่ผู้ใช้อ่านรู้เรื่อง แล้ว commit (`chore(release): v<เลข>`)
4. รันครบทุกคำสั่งจาก `AGENTS.md` บนโค้ดที่ commit แล้ว: Check, Build, Test, `- Gate 2:` และ `- E2E:` (ที่เป็น `ไม่มี` ข้ามและบอกในรายงาน) e2e ต้องมีระบบเปิดอยู่ให้เปิดด้วย `- Local:` ก่อน จด commit ที่รัน (`git rev-parse --short HEAD`) ล้มข้อใดข้อหนึ่ง: **หยุดรายงาน** ห้ามแก้โค้ดบน branch release และห้ามแก้ test ให้ผ่าน แก้เป็นงานแยก (`/int:intent`) merge แล้วเริ่ม release ใหม่จากข้อ 1 (เลขเดิมใช้ได้เพราะยังไม่มี tag manifest หรือ `CHANGELOG.md` มีเลขนั้นอยู่แล้วให้เติมในหัวข้อเดิม)
5. **หยุดให้เจ้าของยืนยันเลขและผล** แสดง: เลขที่เสนอ, รายการ PR, ผลจริงของทุกคำสั่งพร้อม commit และไฟล์ที่แก้ ยังไม่ push เจ้าของเปลี่ยนเลข: แก้เลขใน manifest และ `CHANGELOG.md` แล้ว commit
6. เจ้าของยืนยันแล้ว: อ่าน `git diff <commit ที่รันในข้อ 4>..HEAD` ทุกบรรทัด เปลี่ยนได้เฉพาะบรรทัดเลข version ใน manifest และ `CHANGELOG.md` มีอย่างอื่นให้รันข้อ 4 ใหม่ทั้งหมด แล้วจึง `git push -u origin <branch release>` แล้ว `gh pr create --base <base>` body มีเลข version, รายการ PR และ `ผลตรวจ: <คำสั่ง> → <ยอดรวม> (<commit ที่รัน>)` **หยุด** เจ้าของเป็นคน merge ห้ามรัน `gh pr merge` หรือ merge เอง

## ติด tag (หลังเจ้าของ merge)

ยืนบน branch release ต่อ (อยู่บน main hook `no-main` จะกัน)

1. `git fetch origin` หา merge commit ของ PR นี้: `gh pr view --json state,mergeCommit` (`state` ต้องเป็น `MERGED`)
2. tag ต้องชี้โค้ดที่ test แล้ว: `git diff <commit ใน ผลตรวจ: ของ PR body> <merge commit> -- . ':!.claude/plans'` อ่านทุกบรรทัด ต้องมีแต่บรรทัดเลข version ใน manifest และ `CHANGELOG.md` มีบรรทัดอื่น (รวมที่อยู่ในไฟล์ manifest เอง เช่น script ใน `package.json` หรือโค้ดใน PHP หลักของ plugin และ `style.css`) หรือไม่รู้ commit: ห้ามติด tag บอกเจ้าของ แล้วรันคำสั่งทั้งชุดของขั้นตอนข้อ 4 บน merge commit (`git switch --detach <merge commit>` เสร็จแล้ว `git switch <branch release>`) ผ่านครบจึงติด tag ล้มให้หยุด ไม่ติด tag แก้เป็นงานแยกแล้วเริ่ม release ใหม่จากข้อ 1 PR ที่ merge แทรกเข้ามาใส่ใน `CHANGELOG.md` ของ release ถัดไป
3. ดูก่อนว่า push tag ทำให้ deploy ไหม (`.github/workflows`, ไฟล์ CI อื่นเช่น `.gitlab-ci.yml` หรือ `Jenkinsfile`, webhook ของ repo) แล้วถามเจ้าของยืนยันว่าไม่มีระบบใด deploy จาก tag เจ้าของยังไม่ยืนยัน หรือมีการ deploy: พิมพ์คำสั่งติด tag ของข้อถัดไปให้เจ้าของรันเอง ห้าม push tag เอง
4. `git tag -a v<เลข> <merge commit> -m "v<เลข>"` แล้ว `git push origin v<เลข>`

deploy production เป็นหน้าที่ของเจ้าของ ไม่สร้าง GitHub Release

## จบ

รายงานเลข version, commit ที่ติด tag และผลจริง งานใหม่หรือปัญหาหลัง release เริ่ม `/int:intent`
