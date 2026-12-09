# Permission matrix

ตารางเดียวของระบบ (`authz.md`) แก้ใน commit เดียวกับที่เพิ่มหรือเปลี่ยน permission ใน `PERMISSIONS` และ `DEFAULT_ROLES`

role ตั้งต้นเป็นค่า seed เท่านั้น หลังติดตั้งแล้วผู้มี `role:manage` แก้ grant ในหน้าจัดการ role ได้ ตารางนี้จึงบอกค่าเริ่ม ไม่ใช่ค่าปัจจุบันใน DB

| permission | คำอธิบาย | super-admin-only | super_admin | admin | viewer |
| --- | --- | --- | --- | --- | --- |
| `project:read` | ดูโครงการ | | ✓ | ✓ | ✓ |
| `project:write` | สร้างและแก้โครงการ | | ✓ | ✓ | |
| `role:manage` | สร้าง role และแก้ grant | | ✓ | | |
| `role:assign` | มอบและถอน role ให้ user | | ✓ | ✓ | |
| `user:manage` | ปิด user | ✓ | ✓ | | |

- super_admin ได้ทุก permission จากโค้ด (`isSuperAdmin`) ไม่มีแถว grant
- scope: role มีผลใน scope ของแถว `user_role` (`all` = ทั้งองค์กร)
