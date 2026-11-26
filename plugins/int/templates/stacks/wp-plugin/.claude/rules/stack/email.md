---
paths:
  - "**/*.php"
---

# Rule: อีเมล (plugin)

- ส่งด้วย `wp_mail()` เท่านั้น · ค่า SMTP ของ plugin ใส่ให้ PHPMailer เฉพาะช่วง `wp_mail()` ของ plugin เอง แล้วถอดออก เพื่อให้ธีมและ plugin อื่นส่งเหมือนเดิม
- อีเมลทดสอบดูใน Mailpit: UI `http://127.0.0.1:8025` · SMTP `mailpit:1025` จากใน container
- รหัสผ่าน SMTP ห้ามเก็บในฐานข้อมูลหรือพิมพ์ในหน้า admin · ใส่เป็น constant ใน `wp-config.php` บน server เท่านั้น · หน้า admin แสดงแค่ "Set / Not set" · ส่งรหัสผ่านผ่าน TLS / SSL และไปเฉพาะ host ใน allowlist ที่กำหนดใน `wp-config.php` เท่านั้น (admin ที่เปลี่ยน host จะเก็บรหัสผ่านไม่ได้) · host ไม่อยู่ใน allowlist = ไม่ส่ง
- ห้ามใส่รหัสผ่าน / secret ใน repo หรือ log
- mail log: `last_error` มาจาก `wp_mail_failed` โดยไม่มีเนื้อหาอีเมล · payload เก็บแค่ reference (id, template) ไม่ใช่ข้อมูลที่ผู้ใช้กรอก · ข้อความ error ของ mail server ไม่แสดงในหน้า (อาจมีข้อมูล) แสดงแค่รหัสสั้น เช่น `failed:smtp_auth`
- ที่อยู่ BCC ไม่ถูกเขียนลงข้อมูลการลงทะเบียน, log หรือ `last_error`
- ส่งอีเมลล้มเหลวห้าม undo ข้อมูลที่บันทึกแล้ว · เก็บสถานะการส่งไว้ให้ส่งใหม่ได้
