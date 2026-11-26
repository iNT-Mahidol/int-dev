---
paths:
  - "src/**"
---

# No forms, no personal data

- The page never collects personal data: no `<form>`, `<input>`, `<select>`, `<textarea>`, no `fetch`/`POST`, no localStorage of anything a visitor typed. The artifact's sign-up form is replaced by one link to the external form (`EVENT.registerUrl`).
- While `registerUrl` is `null`, every register control renders as non-link status text ("เปิดลงทะเบียนเร็ว ๆ นี้ / Registration opens soon"). A smoke test asserts there is no `a.register` and no `<form>` on the built page.
