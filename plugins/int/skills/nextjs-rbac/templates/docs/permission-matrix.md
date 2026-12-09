# Permission matrix

ตารางเดียวของระบบ (`authz.md`) แก้ใน commit เดียวกับที่เพิ่มหรือเปลี่ยน permission ใน `PERMISSIONS` และ `DEFAULT_ROLES`

role ตั้งต้นเป็นค่า seed เท่านั้น หลังติดตั้งแล้วผู้มี `role:manage` แก้ grant ในหน้าบทบาทและสิทธิ์ได้ ตารางนี้จึงบอกค่าเริ่ม ไม่ใช่ค่าปัจจุบันใน DB

| permission | ชื่อในหน้าจอ | อ่อนไหว | super-admin-only | super_admin | admin | viewer |
| --- | --- | --- | --- | --- | --- | --- |
| `project:read` | ดูโครงการ | | | ✓ | ✓ | ✓ |
| `project:write` | สร้างและแก้โครงการ | | | ✓ | ✓ | |
| `user:read` | ดูผู้ใช้ | | | ✓ | ✓ | |
| `user:manage` | ปิดและเปิดใช้บัญชี | | ✓ | ✓ | | |
| `role:assign` | มอบและเพิกถอนบทบาท | ✓ | | ✓ | ✓ | |
| `role:manage` | จัดการบทบาทและสิทธิ์ | ✓ | | ✓ | | |
| `audit:read` | ดูประวัติการเปลี่ยนสิทธิ์ | ✓ | | ✓ | | |

- super_admin ได้ทุก permission จากโค้ด (`isSuperAdmin`) ไม่มีแถว grant
- scope: role มีผลในหน่วยงานของแถว `user_role` (`unit_code`, `all` = ทั้งองค์กร) `role:manage` และ `audit:read` ใช้ได้เฉพาะ scope `all`
- อ่อนไหว: หน้าบทบาทและสิทธิ์เตือนก่อนให้ และ `updateRoleGrants` ปฏิเสธถ้ายังไม่ยืนยัน
