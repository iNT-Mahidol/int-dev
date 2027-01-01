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
