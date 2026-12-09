---
paths:
  - "**/src/shared/crypto/**"
  - "**/src/lib/crypto/**"
  - "**/src/domains/**/infrastructure/**"
  - "**/src/lib/db/**"
  - "**/prisma/**"
  - "**/next.config.*"
  - "**/src/domains/**/application/**"
  - "**/src/**/actions.ts"
  - "**/src/app/**/route.ts"
---
# การเข้ารหัสข้อมูลใน Next.js

ทำตาม `.claude/rules/data-protection.md` ไฟล์นี้บอกวิธีใน Next.js เท่านั้น เกณฑ์ตรวจคือ `int:owasp-top-10` หมวด A04

## helper กลาง

- ไฟล์เดียวต่อโปรเจกต์: `src/shared/crypto/` (แบบ `src/domains/`) หรือ `src/lib/crypto/` (feature folder) ขึ้นต้นด้วย `import "server-only"` ห้าม import `node:crypto` เพื่อเข้ารหัสข้อมูลจากไฟล์อื่น
- เรียก `encrypt`/`decrypt`/`blindIndex` เฉพาะใน infrastructure/DAL (แบบ `src/domains/` อยู่ใน `infrastructure/db-functions/`) use-case และ UI ได้ค่าที่ถอดแล้วหรือค่าที่ mask แล้วเท่านั้น ห้ามส่ง ciphertext ไป client
- key: `DATA_KEYS` (รายการ `<keyId>:<base64 32 byte>` คั่นจุลภาค ตัวแรกเข้ารหัส ตัวที่เหลือถอดของเก่า) และ `BIDX_KEY` (base64 32 byte คนละตัว) ใน secret store ของ host ตาม `nextjs.md` (ไม่มี `NEXT_PUBLIC_`) สร้างด้วย `openssl rand -base64 32` ต่อ env
- primary key ของแถวที่มีคอลัมน์เข้ารหัสสร้างในแอปก่อน insert (เช่น UUID) เพราะใช้เป็น AAD
- คอลัมน์ ciphertext เป็น `text` ชื่อเดิมของข้อมูล (เช่น `national_id`) คอลัมน์ blind index `<col>_bidx` เป็น `text` มี unique หรือ index ตามการค้น
- ตัวอย่าง (`node:crypto` ไม่เพิ่ม dependency) รูปแบบค่า `v1:<keyId>:<iv>:<tag>:<ciphertext>` base64url:

```ts
import "server-only";
import { createCipheriv, createDecipheriv, createHmac, hkdfSync, randomBytes } from "node:crypto";

type Keyring = { current: string; keys: Map<string, Buffer> };

// DATA_KEYS="k2:<base64 32 byte>,k1:<base64 32 byte>" ตัวแรกคือ key ที่ใช้เข้ารหัส ตัวที่เหลือใช้ถอดของเก่า
export function parseKeyring(raw: string | undefined): Keyring {
  const keys = new Map<string, Buffer>();
  for (const part of (raw ?? "").split(",").map((p) => p.trim()).filter(Boolean)) {
    const [id, b64 = ""] = part.split(":");
    const key = Buffer.from(b64, "base64");
    if (!id || !/^[A-Za-z0-9_-]+$/.test(id) || key.length !== 32 || key.toString("base64") !== b64) {
      throw new Error("DATA_KEYS ไม่ถูกต้อง");
    }
    keys.set(id, key);
  }
  const current = keys.keys().next().value;
  if (!current) throw new Error("ไม่มี DATA_KEYS");
  return { current, keys };
}

// AAD ผูก ciphertext กับ key id, "<ตาราง>.<คอลัมน์>" และ primary key ของแถว (JSON กันค่าที่มีตัวคั่นปน)
const aad = (keyId: string, column: string, rowId: string) => Buffer.from(JSON.stringify([keyId, column, rowId]));

export function encrypt(ring: Keyring, plain: string, column: string, rowId: string): string {
  const keyId = ring.current;
  const iv = randomBytes(12);
  const c = createCipheriv("aes-256-gcm", ring.keys.get(keyId)!, iv, { authTagLength: 16 });
  c.setAAD(aad(keyId, column, rowId));
  const ct = Buffer.concat([c.update(plain, "utf8"), c.final()]);
  return ["v1", keyId, iv.toString("base64url"), c.getAuthTag().toString("base64url"), ct.toString("base64url")].join(":");
}

export function decrypt(ring: Keyring, value: string, column: string, rowId: string): string {
  const parts = value.split(":");
  const [v, keyId = "", ivB64 = "", tagB64 = "", ctB64 = ""] = parts;
  const key = ring.keys.get(keyId);
  const iv = Buffer.from(ivB64, "base64url");
  const tag = Buffer.from(tagB64, "base64url");
  if (parts.length !== 5 || v !== "v1" || !key || iv.length !== 12 || tag.length !== 16) throw new Error("ถอดรหัสไม่ได้");
  try {
    // authTagLength: 16 กัน tag ที่ถูกตัดสั้น (Node ยอมรับ tag 4–15 byte ถ้าไม่ระบุ)
    const d = createDecipheriv("aes-256-gcm", key, iv, { authTagLength: 16 });
    d.setAAD(aad(keyId, column, rowId));
    d.setAuthTag(tag);
    return Buffer.concat([d.update(Buffer.from(ctB64, "base64url")), d.final()]).toString("utf8");
  } catch {
    throw new Error("ถอดรหัสไม่ได้"); // ไม่บอกสาเหตุ
  }
}

// normalize รุ่น n1: NFKC, ตัดช่องว่าง, ขีดทุกแบบ และอักขระความกว้างศูนย์, ตัวเล็ก เปลี่ยนวิธีต้องเปลี่ยนรุ่นและคำนวณ _bidx ใหม่ทุกแถว
const normalize = (s: string) => s.normalize("NFKC").replace(/[\s\-‐-―​-‍﻿]/g, "").toLowerCase();

// BIDX_KEY คนละตัวกับ DATA_KEYS · key ต่อคอลัมน์ derive ด้วย HKDF info = "<ตาราง>.<คอลัมน์>|n1"
export function blindIndex(bidxKey: Buffer, plain: string, column: string): string {
  if (bidxKey.length !== 32) throw new Error("BIDX_KEY ไม่ถูกต้อง");
  const k = Buffer.from(hkdfSync("sha256", bidxKey, Buffer.alloc(0), `${column}|n1`, 32));
  return createHmac("sha256", k).update(normalize(plain)).digest("base64url");
}
```

## ค้นหาข้อมูลที่เข้ารหัส

| แบบการค้น | ตัวอย่าง | วิธี |
| --- | --- | --- |
| ตรงตัว | เลขบัตร, อีเมล, เบอร์โทร | `<col>_bidx` จาก `blindIndex` แล้ว `WHERE <col>_bidx = ?` |
| บางส่วน | 4 ตัวท้ายของเลขบัตรหรือบัญชี | คอลัมน์ masked แยก (เช่น `national_id_last4`) จัดเป็นระดับส่วนบุคคล หรือ blind index ของส่วนนั้น (`blindIndex(last4, "<ตาราง>.<คอลัมน์>_last4")`) ห้ามค้นด้วย `LIKE` บน ciphertext |
| ช่วงหรือเรียงลำดับ | วันเกิด | เก็บค่าหยาบแยก (ปีเกิด, ช่วงอายุ) ไว้กรองและเรียง ค่าเต็มยังเข้ารหัส |
| ค่าที่มีไม่กี่แบบ | ศาสนา, กรุ๊ปเลือด | ห้าม blind index (นับความถี่แล้วเดาค่าได้) กรองด้วยเงื่อนไขอื่นก่อน (หน่วยงาน, ช่วงเวลา) แล้วถอดรหัสกรองในแอป |
| ข้อความอิสระ, full-text | หมายเหตุ, ประวัติการรักษา | ทำไม่ได้กับคอลัมน์ที่เข้ารหัส ถ้าต้องค้นให้ทบทวนระดับข้อมูลหรือเขียน ADR |

ห้ามใช้ deterministic encryption หรือ order-preserving encryption เพื่อให้ค้นหรือเรียงได้ เพราะเปิดเผยค่าที่ซ้ำและลำดับของข้อมูล

## test ที่ต้องมี

ไฟล์ test ข้าง helper (ตาม `testing.md`) ครบทุกข้อ:

- round-trip: `decrypt(encrypt(x))` ได้ `x`
- เข้ารหัสค่าเดิมสองครั้งได้ ciphertext ต่างกัน (IV ไม่ซ้ำ)
- แก้ ciphertext หรือ tag หนึ่งตัวอักษรแล้ว `decrypt` throw
- tag ที่ตัดสั้นกว่า 16 byte หรือค่าที่มีส่วนเกินแล้ว throw
- ถอดด้วยแถวหรือคอลัมน์อื่นแล้ว throw (AAD)
- หลัง rotate (เพิ่ม key ใหม่หน้ารายการ) ถอดค่าที่เข้ารหัสด้วย key เก่าได้ และค่าใหม่ใช้ key id ใหม่
- `blindIndex` ได้ค่าเดิมเมื่อรูปแบบต่างกัน (มีขีด, en dash, ช่องว่าง, zero-width space หรือตัวเลขเต็มความกว้าง) และได้ค่าต่างกันเมื่อเป็นคนละคอลัมน์

## รหัสผ่าน, token และ HTTPS

- รหัสผ่านใช้ Better Auth (`nextjs.md`) ค่าเริ่ม scrypt ห้ามเขียน hash เอง ตาราง `session`, `account`, `verification` ของ Better Auth ทำตาม library
- token ที่ระบบออกเอง (API key, invite, reset link หรือ magic link ที่เขียนเองนอก Better Auth): `randomBytes(32).toString("base64url")` แสดงครั้งเดียว เก็บ `createHash("sha256").update(token).digest("base64url")` ค้นด้วย hash
- secret ที่แอปต้องอ่านกลับ (OAuth token ของบริการภายนอกที่เก็บเอง, webhook secret) เข้ารหัสด้วย `encrypt` เหมือนระดับอ่อนไหว
- HSTS: ตรวจด้วย `curl -sI https://<โดเมน> | grep -i strict-transport` ถ้า host ไม่ได้ใส่ให้ ตั้งใน `headers()` ของ `next.config` ค่าตาม `.claude/rules/data-protection.md`
- connection string ของ DB ใน staging/production มี `sslmode=verify-full` และ `sslrootcert=<ไฟล์ CA ของผู้ให้บริการ>`
