---
paths:
  - "**/*.php"
---

# Rule: ความปลอดภัยและข้อมูลส่วนบุคคล (plugin)

- ทุกไฟล์ PHP เริ่มด้วย `defined( 'ABSPATH' ) || exit;` (ยกเว้น `uninstall.php` ที่ใช้ `WP_UNINSTALL_PLUGIN`)
- global ทุกตัว (function, constant, option, transient, meta key, hook name, ชื่อตาราง) ขึ้นต้นด้วย `<prefix>_`
- ทุก handler ที่เปลี่ยนข้อมูล: nonce + `current_user_can()` ด้วย capability ของ plugin · REST route ต้องมี `permission_callback` เสมอ · handler ของผู้ใช้ที่ไม่ได้ login (nopriv) ต้องมี nonce + กันสแปม และ validate จาก schema ฝั่ง server
- ใช้ API ของ WordPress core ทุกจุดที่มี (nonce, capability, REST, `wp_mail`, upload, `wp_kses`, privacy tools, `dbDelta`) ห้ามเขียนเอง
- SQL ที่มีตัวแปรผ่าน `$wpdb->prepare()` เสมอ ห้าม SQL ต่อสตริง · ชื่อตารางมาจาก class schema ของ plugin ที่เดียว และส่งด้วย placeholder `%i` · คอลัมน์ / ORDER BY จาก allowlist เท่านั้น · write ที่มีข้อมูลส่วนบุคคลปิด `suppress_errors` ระหว่างทำ (ไม่ให้ query ลง error log)
- ข้อมูลที่ผู้ใช้กรอกเป็นข้อมูลส่วนบุคคล (PDPA): ห้ามลง `error_log` / mail log ทั้งก้อน · log ได้แค่ id และชื่อ class ของ exception ไม่ใช่คำตอบ · IP เก็บแบบ hash (`hash_hmac( 'sha256', '<prefix>_ip|' . REMOTE_ADDR, wp_salt( 'auth' ) )`)
- ห้ามใส่รหัสผ่าน / secret ใน repo หรือ log
- deactivate ห้ามลบข้อมูล · uninstall ลบเฉพาะเมื่อ option `<prefix>_delete_data_on_uninstall` เป็น `1` (ผู้ใช้เปิดเอง) · multisite: uninstall ลบเฉพาะ site ที่เปิด option นี้
- ห้ามสร้าง CPT / taxonomy / ตาราง / option / capability ใหม่ ถ้า story ไม่ได้ขอ
