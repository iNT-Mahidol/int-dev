---
description: ป้ายบอกทางไป /int:verify (การตรวจงานที่ขาดย้ายเข้า verifier ใน /int:verify แล้ว) เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:converge เท่านั้น
argument-hint: "[path หรือ slug ของ plan]"
---

# /int:converge

การตรวจงานที่ขาดย้ายไปอยู่ใน verifier ของ `/int:verify` แล้ว

บอกผู้ใช้หรือ coordinator ว่า "การตรวจงานที่ขาดย้ายไปอยู่ใน `/int:verify` แล้ว ให้เรียก `/int:verify` แทน" แล้ว**หยุดทันที**

- ไม่อ่านไฟล์ plan
- ไม่เรียก agent หรือ subagent
- ไม่แก้หรือ commit ไฟล์ใดๆ
- ไม่เรียก `/int:verify` หรือ command ถัดไปเอง
