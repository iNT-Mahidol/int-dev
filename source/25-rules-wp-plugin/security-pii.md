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

## เข้ารหัสข้อมูล

ทำตาม `.claude/rules/data-protection.md` (เกณฑ์ `int:owasp-top-10` A04) ส่วนนี้คือวิธีใน plugin

- รหัสผ่านของผู้ใช้ WordPress ผ่าน `wp_hash_password()` / `wp_check_password()` เท่านั้น (bcrypt ตั้งแต่ 6.8) ห้าม hash เอง
- key อยู่ใน constant ของ plugin ใน `wp-config.php` บน server: `<PREFIX>_DATA_KEYS` (`<keyId>:<base64 32 byte>` คั่นจุลภาค ตัวแรกเข้ารหัส) และ `<PREFIX>_BIDX_KEY` (คนละตัว) สร้างด้วย `openssl rand -base64 32` ห้ามเก็บใน option, ตารางของ plugin หรือ repo และห้ามใช้ `wp_salt()` เป็น key เข้ารหัส เพราะถ้าไม่มี constant WordPress สุ่มแล้วเก็บใน DB (`wp_salt` ใช้กับ hash IP ข้างบนได้ตามเดิม) ไม่มี constant ให้ plugin ไม่รับข้อมูลระดับอ่อนไหวและแสดงคำเตือนในหน้า admin
- ข้อมูลระดับอ่อนไหวเข้ารหัสด้วย helper ไฟล์เดียวของ plugin (AES-256-GCM ผ่าน `openssl_encrypt`, AAD = key id + ตาราง.คอลัมน์ + id ของแถว) ค้นแบบตรงตัวด้วยคอลัมน์ `<col>_bidx` จาก `prefix_blind_index()` (normalize รุ่น `w1` ของ plugin ไม่ใช่ `n1` ของ nextjs) ห้ามใช้ `AES_ENCRYPT()` ของ MySQL
- token ที่ plugin ออกเอง (ลิงก์ยืนยัน, API key) สุ่มด้วย `random_bytes( 32 )` เก็บ `hash( 'sha256', $token )`
- export ของ plugin (CSV, หน้า admin, privacy exporter) mask ข้อมูลอ่อนไหว เว้นแต่ capability ของ plugin อนุญาตให้เห็นเต็ม
- ตัวอย่าง (เปลี่ยน `prefix_` / `PREFIX_` เป็น prefix ของ plugin) test ของ helper ต้องครบ: round-trip, ciphertext ต่างกันทุกครั้ง, แก้ ciphertext/tag แล้ว throw, ถอดด้วยแถวหรือคอลัมน์อื่นแล้ว throw, ถอด key เก่าได้หลัง rotate, blind index คงที่และต่างกันต่อคอลัมน์

```php
// PREFIX_DATA_KEYS = 'k2:<base64 32 byte>,k1:<base64 32 byte>' ใน wp-config.php (ตัวแรกเข้ารหัส)
function prefix_keyring(): array {
	if ( ! defined( 'PREFIX_DATA_KEYS' ) ) {
		throw new RuntimeException( 'ไม่มี PREFIX_DATA_KEYS' );
	}
	$keys = array();
	foreach ( array_filter( array_map( 'trim', explode( ',', PREFIX_DATA_KEYS ) ) ) as $part ) {
		list( $id, $b64 ) = array_pad( explode( ':', $part, 2 ), 2, '' );
		$key = base64_decode( $b64, true );
		if ( ! preg_match( '/^[A-Za-z0-9_-]+$/', $id ) || false === $key || 32 !== strlen( $key ) ) {
			throw new RuntimeException( 'PREFIX_DATA_KEYS ไม่ถูกต้อง' );
		}
		$keys[ $id ] = $key;
	}
	if ( ! $keys ) {
		throw new RuntimeException( 'ไม่มี PREFIX_DATA_KEYS' );
	}
	return $keys;
}

// AAD ผูก ciphertext กับ key id, '<ตาราง>.<คอลัมน์>' และ id ของแถว
function prefix_aad( string $key_id, string $column, string $row_id ): string {
	return wp_json_encode( array( $key_id, $column, $row_id ) );
}

function prefix_encrypt( string $plain, string $column, string $row_id ): string {
	$keys   = prefix_keyring();
	$key_id = array_key_first( $keys );
	$iv     = random_bytes( 12 );
	$tag    = '';
	$ct     = openssl_encrypt( $plain, 'aes-256-gcm', $keys[ $key_id ], OPENSSL_RAW_DATA, $iv, $tag, prefix_aad( $key_id, $column, $row_id ), 16 );
	if ( false === $ct ) {
		throw new RuntimeException( 'เข้ารหัสไม่ได้' );
	}
	return implode( ':', array( 'v1', $key_id, base64_encode( $iv ), base64_encode( $tag ), base64_encode( $ct ) ) );
}

function prefix_decrypt( string $value, string $column, string $row_id ): string {
	$keys = prefix_keyring();
	$p    = explode( ':', $value );
	if ( 5 !== count( $p ) || 'v1' !== $p[0] || ! isset( $keys[ $p[1] ] ) ) {
		throw new RuntimeException( 'ถอดรหัสไม่ได้' );
	}
	$iv  = base64_decode( $p[2], true );
	$tag = base64_decode( $p[3], true );
	$ct  = base64_decode( $p[4], true );
	if ( false === $iv || 12 !== strlen( $iv ) || false === $tag || 16 !== strlen( $tag ) || false === $ct ) {
		throw new RuntimeException( 'ถอดรหัสไม่ได้' );
	}
	$plain = openssl_decrypt( $ct, 'aes-256-gcm', $keys[ $p[1] ], OPENSSL_RAW_DATA, $iv, $tag, prefix_aad( $p[1], $column, $row_id ) );
	if ( false === $plain ) {
		throw new RuntimeException( 'ถอดรหัสไม่ได้' );
	}
	return $plain;
}

// PREFIX_BIDX_KEY คนละตัวกับ DATA_KEYS · key ต่อคอลัมน์ด้วย HKDF info = '<ตาราง>.<คอลัมน์>|w1'
// normalize รุ่น w1 (ไม่ใช่ n1 ของ nextjs): ตัดช่องว่าง, ขีดทุกแบบ, อักขระความกว้างศูนย์ แล้วตัวเล็กเฉพาะ ASCII
function prefix_blind_index( string $plain, string $column ): string {
	$key = defined( 'PREFIX_BIDX_KEY' ) ? base64_decode( PREFIX_BIDX_KEY, true ) : false;
	if ( false === $key || 32 !== strlen( $key ) ) {
		throw new RuntimeException( 'PREFIX_BIDX_KEY ไม่ถูกต้อง' );
	}
	$n = preg_replace( '/[\s\-\x{2010}-\x{2015}\x{200B}-\x{200D}\x{FEFF}]+/u', '', $plain );
	if ( null === $n ) {
		throw new RuntimeException( 'ค่าไม่ใช่ UTF-8' ); // ไม่ให้ค่าเสียทุกค่าได้ index เดียวกัน
	}
	return hash_hmac( 'sha256', strtolower( $n ), hash_hkdf( 'sha256', $key, 32, "$column|w1" ) );
}
```
