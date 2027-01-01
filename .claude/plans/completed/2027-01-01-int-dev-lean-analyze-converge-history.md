# ประกอบ plan: int-dev ลดรอบตรวจของ analyze และรวม converge เข้า verify

## วัดผลกับงานจริง 1 งาน

ทำหลัง Gate 2 กับงานขนาด M งานถัดไปที่เจ้าของเลือก เปิด session ของงานนั้นด้วย `claude --plugin-dir <repo int-dev>/plugins/int` จึงไม่ต้องรอ release (เช็กก่อนเริ่มว่า `/int:analyze` ที่โหลดเป็นตัวใหม่)

นับจาก transcript ของ session นั้น คำสั่งนี้พิมพ์ลำดับคำสั่ง `/int:*` และ agent ที่เรียกใต้แต่ละคำสั่ง:

`jq -r 'select(.isSidechain|not)|.message.content[]?|select(.type=="tool_use")|if .name=="Skill" then .input.skill elif .name=="Agent" then "  agent "+(.input.subagent_type//"-")+" | "+(.input.description//"") else empty end' <transcript.jsonl>`

| วัด | ก่อน (transcript ในเครื่องนี้ที่แก้ภายใน 21 วัน นับ 2027-01-01) | ผ่านเมื่อ |
| --- | --- | --- |
| agent ต่อ `/int:analyze` | 344 ÷ 73 ≈ 4.7 | 1 (บวก 1 ต่อครั้งที่เจ้าของเปลี่ยน requirement หรือ data model) |
| agent ของ `/int:converge` | 145 ÷ 49 ≈ 3.0 | 0 |
| verifier ต่อ `/int:verify` | ไม่ได้แยกนับ | 1 ต่อรอบ |
| งานขาดหรือข้อผิดใน plan ที่เจ้าของเจอเอง | ไม่ได้วัด | 0 ข้อ |

ตัวเลขก่อนนับ agent ทุกตัวระหว่างคำสั่งนั้นกับ `/int:*` ถัดไป จึงรวมงานอื่นที่แทรกอยู่ด้วย ข้อสุดท้ายไม่ผ่านแม้ agent ลดลง ให้ถือว่าไม่ผ่านและเปิดงานแก้

## plan เก่าและ repo ที่ยังใช้กฎเก่า

| สภาพ | ใช้ต่ออย่างไร |
| --- | --- |
| `draft` ที่มี `Analyze: สะอาด` แล้ว | รอ Gate 1 ต่อได้ ไม่ตรวจใหม่ |
| `draft` ที่ยังไม่ analyze | สคริปต์บอกหัวข้อที่ขาด เติมตาม `TEMPLATE.md` แล้วไปต่อ |
| `approved` ที่ story หรือ `C<n>` ค้าง | `/int:build` เหมือนเดิม สคริปต์ไม่ตรวจย้อนหลัง |
| `T-M<n>` ติ๊กแล้ว ไม่มี `## Converge` | `/int:verify` ได้เลย |
| มี `## Converge` ที่เขียนว่า `ครบ` | `/int:verify` ได้เลย บรรทัด `ครบ` ไม่มีผลแล้ว ไม่ต้องลบ |
| story ที่ย้ายไป history (`- [x] **S1 …** → history`) | สคริปต์ข้ามการตรวจ R# และวิธีทดสอบของ story นั้น และ R# ที่หา story ไม่เจอเป็น `WARN` |
| repo ที่ plugin ใหม่ แต่ `int.md`/`agents.md` เก่า | `analyze` และ `verify` อ่าน brief จาก `${CLAUDE_PLUGIN_ROOT}/templates/base/.claude/rules/agents.md` **เสมอ** ไม่เทียบเลข version เพราะเลขเท่ากันแต่เนื้อหาต่างกันได้ (เช่นตอนวัดผลก่อนออก version) แล้วส่งบรรทัด `> override:` ใน `agents.md` ของ repo ไปด้วย ส่วน `int.md` ที่ใช้เป็น constitution เลือกแบบเดิม (`K/analyze/SKILL.md:23`) `flow` ที่อ่าน `int.md` เก่าแล้วได้ขั้น converge ให้ตอบ `/int:verify` |
| repo ที่กฎใหม่ แต่เครื่องยังเป็น plugin เก่า | `/int:verify` เก่าส่งไป `/int:converge` เก่าซึ่งยังทำงานครบ ไม่ติดค้าง |
