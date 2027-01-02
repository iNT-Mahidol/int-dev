# Checklist ตรวจโปรเจกต์เดิม (Better Auth)

ตอบทีละข้อพร้อม `file:line` ข้อที่ไม่ผ่านให้จดเป็นหนี้แล้วทำ plan แยก

- [ ] ใช้ Better Auth ไม่ใช่ NextAuth ไฟล์ config อยู่ในตำแหน่งตาม `authz.md` และมี `import "server-only"`
- [ ] `BETTER_AUTH_SECRET` และ secret ของ ADFS มาจาก env ไม่มีค่าใน repo และไม่ได้ตั้งชื่อเป็น `NEXT_PUBLIC_*`
- [ ] `nextCookies()` เป็น plugin ตัวสุดท้าย
- [ ] production ใช้ `useSecureCookies` (cookie ขึ้นต้นด้วย `__Secure-`)
- [ ] `cookieCache` ปิดอยู่ หรือมีเหตุผลใน plan และ `maxAge` สั้น
- [ ] ไม่เปิด plugin `admin` หรือ `organization` เพื่อตรวจสิทธิ์ และไม่มีโค้ดอ่าน `user.role`
- [ ] production ไม่ลงทะเบียน plugin magic link และ dev login จำกัดด้วย `DEV_AUTH_ALLOW_EMAILS` มี test ครบทุกกรณี
- [ ] production ไม่มี `BETTER_AUTH_URL` แล้วแอปไม่ start
- [ ] มี `databaseHooks.session.create.before` ที่กัน user ที่ปิดแล้ว
- [ ] ADFS ใช้ `genericOAuth` แบบ `discoveryUrl` และเปิด PKCE ลงทะเบียน callback เป็น `/api/auth/callback/adfs`
- [ ] proxy ทำแค่ redirect ทุก page, action และ route ตรวจ session และสิทธิ์ฝั่ง server
- [ ] อ่าน session ผ่าน DAL ตัวเดียวที่ใช้ `disableCookieCache: true` ตรวจ `status` และ cache ได้แค่ต่อ request
- [ ] ปิด user ตั้ง `status = disabled` และลบ session ใน transaction เดียวกัน และมี test
- [ ] ตาราง `user`, `session`, `account`, `verification` map เป็น snake_case และไม่มีคอลัมน์ secret ของเราเองเพิ่มเข้าไป
- [ ] test ใช้ `testUtils` กับ instance เฉพาะ test และ e2e ใช้ mock OIDC ไม่ใช่ ADFS จริง
