---
paths:
  - "**/*.php"
---

# Rule: WordPress

โหลดเมื่อแตะไฟล์ PHP

- `get_template_part()` สำหรับส่วนที่ใช้ซ้ำ ส่งข้อมูลผ่าน `$args` ตั้ง default ใน partial ก่อน output
- escape ทุก output ตาม context: `esc_html()` `esc_attr()` `esc_url()` `wp_kses_post()` · sanitize ทุก input
- enqueue ที่จุดเดียว (เช่น `inc/enqueue.php`)
- ห้าม hardcode domain / production URL — ใช้ `home_url()` / `get_theme_file_uri()` (ธีม) หรือ `plugins_url()` / `plugin_dir_url()` (plugin)
- ข้อความ static ครอบ `esc_html__()` / `esc_html_e()` ด้วย text domain ของโปรเจกต์เสมอ (ใช้ตัวเดียวทั้งโปรเจกต์)
- ห้ามสร้าง CPT / taxonomy / meta ใหม่ ถ้า task ไม่ได้ขอชัดเจน
- coding style ยึด WordPress Coding Standards (`phpcs.xml.dist`) เหนือ PSR-12
- CPT / meta ของโดเมนใหม่ หรือโดเมนที่งานแตะ data model → Field Schema `inc/<domain>/fields.php` + CMB2 + `extended-cpts` · ห้ามเขียน `add_meta_box` / `save_post` ใหม่ให้ CPT · ห้ามเพิ่ม plugin หรือ library ฟิลด์ตัวอื่น · key เดิมห้าม rename
- ฟิลด์ไม่กี่ช่องบน Page เดี่ยว → custom meta box ธรรมดา (`add_meta_box` + `save_post_page` + nonce + `esc_url_raw`) ไม่ใช้ ACF/CMB2
- save handler ของ meta box บน `page` กรอง template ด้วย `get_post_meta( $post_id, '_wp_page_template', true )` เสมอ **ห้าม** `isset( $_POST['page_template'] )` — Block Editor บันทึก template ผ่าน REST แยก meta box ส่งผ่าน AJAX ที่ไม่มี `page_template` จึง fail เงียบทุกครั้งบน wp-admin จริง
