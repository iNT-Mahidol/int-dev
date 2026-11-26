# Subagent, model และ effort

## เรียกเมื่อไร
| Subagent | เรียกเมื่อ |
| --- | --- |
| `int:reviewer` | งาน M ตอนจบ, งาน L ทุก milestone |
| `int:security-reviewer` | diff แตะ auth, ข้อมูลส่วนบุคคล, input จากภายนอก, secret, upload |
| `int:screenshot-verdict` | ต้องดูภาพ (session หลักห้ามเปิด `.png` เอง) |
| Explore | ค้น codebase |

- model อยู่ใน frontmatter ของ agent
- reviewer ของ stack เป็นของ repo อยู่ใน `.claude/agents/` และต้องประกาศเพิ่มในตารางนี้
- ห้ามเรียก subagent นอกตาราง

## Session หลัก
1. ข้อบังคับ opus/high: plan, design, schema/migration, auth/security, ข้อมูลส่วนบุคคล, integration ภายนอก, refactor หลายชั้น, release
2. นอกนั้นให้คะแนน 0–2: ความเสียหายถ้าผิด, ความชัดของ spec, ความกว้าง, ความลึกของ logic
3. รวม 0–2 sonnet/medium, 3–5 sonnet/high, 6–8 opus/high ทำซ้ำ 3 รอบไม่ผ่าน opus/xhigh

- หลาย story ใช้ขั้นสูงสุด ห้าม `xhigh`/`max` เป็นค่าเริ่มต้น
- ยกขึ้นหนึ่งขั้นเมื่อ CRITICAL/HIGH แก้ไม่ได้หรือวนซ้ำ ห้ามลดกลาง story บันทึกใน plan
