---
name: nextjs-better-auth
description: วิธีตั้งค่า Better Auth 1.7 กับ Next.js App Router และ Prisma adapter ในโปรเจกต์ INT stack nextjs ทีละขั้น (session/cookie, ADFS ผ่าน genericOAuth, mock OIDC ใน test, dev login ด้วย magic link, ปิด user แล้ว revoke session, test ด้วย testUtils) และ checklist ตรวจโปรเจกต์เดิม ใช้เมื่อตั้งหรือแก้ระบบ login, session หรือการปิด user ในโปรเจกต์ที่มี .claude/rules/stack/nextjs.md เท่านั้น
---

# Better Auth ใน stack nextjs

skill นี้บอกวิธีทำ กฎอยู่ในไฟล์ต่อไปนี้ และกฎชนะเมื่อขัดกับ skill:

- `.claude/rules/stack/nextjs.md`: Better Auth ใช้ยืนยันตัวตนเท่านั้น ห้าม NextAuth, production ใช้ ADFS, local ใช้ `DEV_AUTH_ENABLED` + `DEV_AUTH_ALLOW_EMAILS`, secret อยู่ฝั่ง server
- `.claude/rules/stack/authz.md`: ที่อยู่ของไฟล์ config, ห้ามใช้ `user.role` หรือ plugin `admin`/`organization` เป็นระบบสิทธิ์, proxy ไม่นับเป็นการป้องกัน, ปิด user แล้ว revoke session (ระบบสิทธิ์ทำตาม skill `int:nextjs-rbac`)
- `.claude/rules/stack/data-protection.md` และ `.claude/rules/data-protection.md`: ใช้ค่าเริ่มของ library, ตารางของ Better Auth ทำตาม library ห้ามเพิ่มคอลัมน์ secret ของเราเอง
- `.claude/rules/stack/data-model.md` และ skill `int:nextjs-prisma`: schema และ migration

ตรวจกับ better-auth 1.7.30 และ Prisma 7.10.1 (2026-12) เอกสาร: <https://better-auth.com/docs>

## 0. ก่อนเริ่ม

- ไม่มี `.claude/rules/stack/nextjs.md` ให้หยุด
- ดูเวอร์ชัน: `pnpm ls better-auth`
  - ไม่ใช่ 1.7.x ให้เปิดเอกสารของรุ่นนั้น (เช่น <https://better-auth.com/docs/1.6>) เทียบ snippet ก่อนใช้
- Prisma adapter ของ Better Auth ยังไม่รองรับ Prisma 8 (หน้า Prisma adapter ของ docs) ใช้ Prisma 7 ตาม `data-model.md`
- งานนี้แตะ auth: review ต้องเรียก `/security-review` (`authz.md`)

## 1. ติดตั้ง

```bash
pnpm add better-auth@1.7
```

env ที่ต้องมี (เพิ่มชื่อใน `.env.example` ห้ามใส่ค่าจริง):

| ตัวแปร | ใช้ทำอะไร |
| --- | --- |
| `BETTER_AUTH_URL` | URL ของแอป เช่น `https://app.example.go.th` |
| `BETTER_AUTH_SECRET` | ค่าสุ่มอย่างน้อย 32 ตัว แยกต่อ env (`openssl rand -base64 32`) |
| `ADFS_CLIENT_ID`, `ADFS_CLIENT_SECRET`, `ADFS_DISCOVERY_URL` | OIDC ของ ADFS (`https://<adfs>/adfs/.well-known/openid-configuration`) |
| `DEV_AUTH_ENABLED`, `DEV_AUTH_ALLOW_EMAILS` | dev login (local เท่านั้น) |

## 2. config

แบบ `src/domains/` วาง config ที่ `src/domains/identity/infrastructure/auth/better-auth.ts` (`authz.md`) แบบ feature folder วางที่ `src/lib/auth/better-auth.ts`

```ts
import "server-only";
import { betterAuth, type BetterAuthOptions } from "better-auth";
import { prismaAdapter } from "better-auth/adapters/prisma";
import { nextCookies } from "better-auth/next-js";
import { genericOAuth, magicLink } from "better-auth/plugins";
import { prisma } from "@/shared/db/prisma";
import { isDevLoginAllowed } from "./dev-auth";

export const authOptions = {
  baseURL: process.env.BETTER_AUTH_URL,
  secret: process.env.BETTER_AUTH_SECRET,
  database: prismaAdapter(prisma, { provider: "postgresql" }),
  emailAndPassword: { enabled: false },
  user: {
    additionalFields: {
      status: { type: "string", input: false, defaultValue: "active" },
    },
  },
  session: { expiresIn: 60 * 60 * 8, updateAge: 60 * 60 },
  advanced: { useSecureCookies: process.env.NODE_ENV === "production" },
  plugins: [
    genericOAuth({
      config: [
        {
          providerId: "adfs",
          clientId: process.env.ADFS_CLIENT_ID!,
          clientSecret: process.env.ADFS_CLIENT_SECRET!,
          discoveryUrl: process.env.ADFS_DISCOVERY_URL!,
          scopes: ["openid", "profile", "email"],
          pkce: true,
        },
      ],
    }),
    magicLink({
      async sendMagicLink({ email, url }) {
        if (!isDevLoginAllowed(email)) throw new Error("dev login ปิดอยู่");
        console.info(`[dev-auth] magic link for ${email}: ${url}`);
      },
    }),
    nextCookies(), // ต้องเป็น plugin ตัวสุดท้าย
  ],
} satisfies BetterAuthOptions;

export const auth = betterAuth(authOptions);
```

- `emailAndPassword` ปิดไว้ เพราะ login มีแค่ ADFS และ dev login ถ้า plan ของโปรเจกต์ให้ใช้รหัสผ่าน ต้องใช้ค่า hash เริ่มของ Better Auth (`data-protection.md`)
- `user.additionalFields.status` ตั้ง `input: false` เพื่อให้ผู้ใช้ส่งค่านี้ตอนสมัครเองไม่ได้ ใน Prisma คอลัมน์นี้เป็น enum `user_status` (ขั้น 3)
- ห้ามเปิด plugin `admin` เพื่อ ban หรือ revoke: endpoint ของ plugin นี้ตรวจ `user.role` หรือ `adminUserIds` ของผู้เรียก ซึ่ง `authz.md` ห้ามใช้ (การ revoke ดูขั้น 7)
- ห้ามเปิด `session.cookieCache` ถ้ายังไม่มีเหตุผลใน plan เพราะ session ที่ revoke แล้วจะยังใช้ได้จน `maxAge` หมด (หน้า session-management ของ docs) ถ้าเปิด ให้ตั้ง `maxAge` สั้นๆ และพึ่ง status ทุก request ตาม `authz.md`
- ระบบที่มี IdP เดียว (ADFS) ใช้ `genericOAuth` ส่วน plugin `sso` ใช้เมื่อแต่ละ org มี IdP ของตัวเองหรือต้องใช้ SAML (หน้า generic-oauth ของ docs)
- callback URL ที่ต้องลงทะเบียนกับ ADFS คือ `<BETTER_AUTH_URL>/api/auth/callback/adfs`

`dev-auth.ts` เป็นฟังก์ชัน pure และต้องมี unit test:

```ts
export function isDevLoginAllowed(email: string, env: NodeJS.ProcessEnv = process.env): boolean {
  if (env.NODE_ENV === "production" || env.DEV_AUTH_ENABLED !== "true") return false;
  const allow = (env.DEV_AUTH_ALLOW_EMAILS ?? "").split(",").map((e) => e.trim().toLowerCase()).filter(Boolean);
  return allow.includes(email.trim().toLowerCase());
}
```

- magic link ที่ส่งอีเมลจริงให้ผู้ใช้ภายนอกทำได้เมื่อ plan ของโปรเจกต์ระบุเท่านั้น ตอนนั้นให้แยก `sendMagicLink` ออกเป็น dev log กับอีเมลจริง และคง `isDevLoginAllowed` ไว้กับฝั่ง dev log
- link มีอายุตามค่าเริ่ม 300 วินาที

## 3. schema

Better Auth ใช้ชื่อ field ของ Prisma model จึง map เป็น snake_case ด้วย `@map` ได้ตาม `data-model.md`

1. comment บรรทัด `import "server-only"` ใน config ชั่วคราว เพราะ CLI โหลดไฟล์ที่มีบรรทัดนี้ไม่ได้
2. รัน `pnpm dlx auth@<รุ่นเดียวกับ better-auth> generate --config <path ของ config> --output /tmp/auth.prisma --yes` แล้วคืนบรรทัด `server-only`
3. คัด model จากไฟล์ที่ได้ลง `prisma/schema/identity.prisma` ไฟล์ที่ได้มี generator และ datasource ของมันเองด้วย ห้ามคัดสองส่วนนี้มา
4. เติม `@map`/`@@map` เป็น snake_case, `@db.Timestamptz` และ `///` comment ให้ `status` เป็น enum
5. ทำ migration ตาม skill `int:nextjs-prisma`

โปรเจกต์ที่ใช้ skill `int:nextjs-rbac` ใช้ `identity.prisma` ของ template นั้นได้เลย เพราะมี model ของ Better Auth ที่ map แล้ว เพิ่ม plugin ที่เพิ่มคอลัมน์ทีหลังค่อยรัน CLI แล้วเทียบเฉพาะส่วนที่เพิ่ม

```prisma
model User {
  id            String     @id
  name          String
  email         String     @unique
  emailVerified Boolean    @default(false) @map("email_verified")
  image         String?
  status        UserStatus @default(active)
  createdAt     DateTime   @default(now()) @map("created_at") @db.Timestamptz
  updatedAt     DateTime   @updatedAt @map("updated_at") @db.Timestamptz
  sessions      Session[]
  accounts      Account[]

  @@map("user")
}
```

`Session`, `Account` และ `Verification` ทำแบบเดียวกัน ตัวอย่างเต็มอยู่ใน `templates/prisma/schema/identity.prisma` ของ skill `int:nextjs-rbac`

## 4. route และการอ่าน session

`src/app/api/auth/[...all]/route.ts`:

```ts
import { toNextJsHandler } from "better-auth/next-js";
import { auth } from "@/domains/identity/infrastructure/auth/better-auth";

export const { GET, POST } = toNextJsHandler(auth);
```

อ่าน session ฝั่ง server ใน DAL ที่เดียว (`authz.md`):

```ts
import "server-only";
import { headers } from "next/headers";
import { cache } from "react";
import { auth } from "./better-auth";

export const getSessionUser = cache(async () => {
  const session = await auth.api.getSession({ headers: await headers() });
  if (!session || session.user.status !== "active") return null;
  return { id: session.user.id, email: session.user.email, name: session.user.name };
});
```

- `requireActor()` ของ action (`actions.md`) เรียกฟังก์ชันนี้ ส่วนสิทธิ์อ่านจาก DB ทุก request ตามขั้นใน skill `int:nextjs-rbac`
- `cache()` ของ React ใช้ได้แค่ภายใน request เดียว ห้ามใช้ `'use cache'` หรือ `unstable_cache` กับ session

`src/proxy.ts` (Next.js 16) ใช้ redirect แบบ optimistic อย่างเดียว:

```ts
import { getSessionCookie } from "better-auth/cookies";
import { NextResponse, type NextRequest } from "next/server";

export function proxy(request: NextRequest) {
  if (!getSessionCookie(request)) return NextResponse.redirect(new URL("/login", request.url));
  return NextResponse.next();
}

export const config = { matcher: ["/((?!api/auth|login|_next/static|_next/image|favicon.ico).*)"] };
```

`getSessionCookie` ดูแค่ว่ามี cookie หรือไม่ จึงไม่นับเป็นการป้องกัน (`authz.md`)

## 5. client

```ts
import { magicLinkClient } from "better-auth/client/plugins";
import { createAuthClient } from "better-auth/react";

export const authClient = createAuthClient({ plugins: [magicLinkClient()] });

export const signInWithAdfs = () => authClient.signIn.social({ provider: "adfs", callbackURL: "/" });
export const signInWithDevLink = (email: string) => authClient.signIn.magicLink({ email, callbackURL: "/" });
```

`genericOAuth` ใน 1.7 ใช้ endpoint `sign-in/social` กลาง จึงไม่มี client plugin ของตัวเอง (`better-auth/client/plugins` ไม่มี `genericOAuthClient`)

## 6. session และ cookie

- `useSecureCookies` ทำให้ชื่อ cookie เป็น `__Secure-better-auth.session_token` แบบ `HttpOnly`, `Secure`, `SameSite=Lax` เปิดใน production เสมอ และ local ที่เป็น http ปิดไว้
- `expiresIn` กับ `updateAge` ตั้งตาม plan ของโปรเจกต์ ตัวอย่างใช้ 8 ชั่วโมงและต่ออายุทุก 1 ชั่วโมง ค่าเริ่มของ library คือ 7 วัน
- ห้ามเก็บ role หรือ permission ใน session, JWT หรือ `additionalFields` (`authz.md`)
- การ logout ใช้ `authClient.signOut()`

## 7. ปิด user และ revoke session

ตาม `authz.md` ให้ทำ 2 อย่างใน transaction เดียวกัน: ตั้ง `status = disabled` ซึ่งเป็นด่านหลักที่ทุก request ตรวจ แล้วลบแถว `session` ทั้งหมดของ user นั้น:

```ts
import "server-only";
import { prisma } from "@/shared/db/prisma";
import { err, ok } from "@/shared/result";

export async function disableUser(userId: string) {
  return prisma.$transaction(async (tx) => {
    const r = await tx.user.updateMany({ where: { id: userId }, data: { status: "disabled" } });
    if (r.count === 0) return err("NOT_FOUND");
    const { count } = await tx.session.deleteMany({ where: { userId } });
    return ok({ revokedSessions: count });
  });
}
```

- use-case ที่เรียกฟังก์ชันนี้ตรวจสิทธิ์ ป้องกันการปิดตัวเอง ป้องกันการปิด super admin คนสุดท้าย และลง audit ตาม `templates/` ของ skill `int:nextjs-rbac`
- ถ้าโปรเจกต์ตั้ง `secondaryStorage` (เช่น Redis) session อยู่ที่นั่นด้วย ต้องลบ key ของ user นั้นใน use-case เดียวกัน
- เปลี่ยน role ไม่ต้อง revoke เพราะสิทธิ์อ่านจาก DB ทุก request

## 8. mock OIDC สำหรับ test และ e2e

ใช้ `ghcr.io/navikt/mock-oauth2-server` (MIT, ฟรี) ใน compose ของ test เป็น code path เดียวกับ ADFS:

```yaml
services:
  oidc-test:
    image: ghcr.io/navikt/mock-oauth2-server:8.0.1
    ports: ["55480:8080"]
    environment:
      JSON_CONFIG: >-
        {"interactiveLogin":false,"tokenCallbacks":[{"issuerId":"default","requestMappings":[{"requestParam":"grant_type","match":"authorization_code","claims":{"sub":"u1","email":"staff@example.com","email_verified":true,"name":"Staff"}}]}]}
```

- `.env.test`: `ADFS_DISCOVERY_URL=http://localhost:55480/default/.well-known/openid-configuration` และ `ADFS_CLIENT_ID`/`ADFS_CLIENT_SECRET` เป็นค่าอะไรก็ได้
- `interactiveLogin: false` ทำให้ mock ตอบ 302 กลับ callback ทันที ถ้าไม่ตั้งไว้ mock จะแสดงหน้า login แบบ HTML
- claims ใส่ที่ `grant_type=authorization_code` เพราะ request ไปที่ token endpoint ไม่มี `scope` ถ้าไม่มี `email`, callback จะ redirect ไป `/api/auth/error?error=unable_to_get_user_info`
- e2e ด้วย Playwright ชี้ไปที่ mock ตัวเดียวกัน ห้ามชี้ไปที่ ADFS จริง

## 9. test

ใช้ plugin `testUtils` กับ instance ที่ใช้เฉพาะ test เท่านั้น (หน้า test-utils ของ docs ห้ามเปิดใน production) วางที่ `src/test-utils/auth.ts`:

```ts
import { betterAuth } from "better-auth";
import { testUtils } from "better-auth/plugins";
import { authOptions } from "@/domains/identity/infrastructure/auth/better-auth";

export const testAuth = betterAuth({
  ...authOptions,
  plugins: [...authOptions.plugins.filter((p) => p.id !== "next-cookies"), testUtils()],
});
```

test ที่ต้องมี (`*.db.test.ts` รันด้วย `pnpm test:db` ตาม skill `int:nextjs-prisma`):

```ts
const t = (await testAuth.$context).test;

it("ปิด user แล้ว session เดิมใช้ไม่ได้", async () => {
  const user = await t.saveUser(t.createUser({ email: "a@example.com", name: "A" }));
  const headers = await t.getAuthHeaders({ userId: user.id });
  expect((await testAuth.api.getSession({ headers }))?.user.id).toBe(user.id);
  expect(await disableUser(user.id)).toMatchObject({ ok: true });
  expect(await testAuth.api.getSession({ headers })).toBeNull();
});
```

- ปิด user: session หาย, `status` เป็น `disabled` และ user ที่ไม่มีอยู่คืน `NOT_FOUND`
- dev login (unit test ของ `isDevLoginAllowed`): ใช้ได้เมื่ออีเมลอยู่ใน allowlist และใช้ไม่ได้เมื่อ `NODE_ENV=production`, เมื่อไม่ตั้ง `DEV_AUTH_ENABLED`, เมื่ออีเมลอยู่นอก allowlist หรือเมื่อ allowlist ว่าง
- magic link: `testAuth.api.signInMagicLink({ body: { email }, headers: new Headers() })` ใช้อีเมลนอก allowlist แล้ว reject ใช้อีเมลใน allowlist แล้วได้ `{ status: true }`
- ADFS ผ่าน mock OIDC: เรียก `testAuth.handler` ที่ `POST /api/auth/sign-in/social` ด้วย `{ provider: "adfs" }` และ header `origin` เท่ากับ `BETTER_AUTH_URL` แล้ว `fetch(url, { redirect: "manual" })` ไปที่ mock จากนั้นส่ง `location` กลับเข้า `testAuth.handler` พร้อม cookie state จะได้ 302 ที่มี cookie `session_token` และ `getSession` ด้วย cookie นั้นได้อีเมลจาก mock
- cookie: `(await betterAuth({ ...authOptions, advanced: { useSecureCookies: true } }).$context).authCookies.sessionToken.name` เท่ากับ `__Secure-better-auth.session_token`
- ล้างตาราง `"user", session, account, verification` ด้วย `TRUNCATE … CASCADE` ใน `beforeEach`

## Checklist ตรวจโปรเจกต์เดิม

ตอบทีละข้อพร้อม `file:line` ข้อที่ไม่ผ่านให้จดเป็นหนี้แล้วทำ plan แยก

- [ ] ใช้ Better Auth ไม่ใช่ NextAuth ไฟล์ config อยู่ในตำแหน่งตาม `authz.md` และมี `import "server-only"`
- [ ] `BETTER_AUTH_SECRET` และ secret ของ ADFS มาจาก env ไม่มีค่าใน repo และไม่ได้ตั้งชื่อเป็น `NEXT_PUBLIC_*`
- [ ] `nextCookies()` เป็น plugin ตัวสุดท้าย
- [ ] production ใช้ `useSecureCookies` (cookie ขึ้นต้นด้วย `__Secure-`)
- [ ] `cookieCache` ปิดอยู่ หรือมีเหตุผลใน plan และ `maxAge` สั้น
- [ ] ไม่เปิด plugin `admin` หรือ `organization` เพื่อตรวจสิทธิ์ และไม่มีโค้ดอ่าน `user.role`
- [ ] dev login ปิดเมื่อ `NODE_ENV=production` และจำกัดด้วย `DEV_AUTH_ALLOW_EMAILS` มี unit test ครบทุกกรณี
- [ ] ADFS ใช้ `genericOAuth` แบบ `discoveryUrl` และเปิด PKCE ลงทะเบียน callback เป็น `/api/auth/callback/adfs`
- [ ] proxy ทำแค่ redirect ทุก page, action และ route ตรวจ session และสิทธิ์ฝั่ง server
- [ ] อ่าน session ผ่าน DAL ตัวเดียวที่ตรวจ `status` และ cache ได้แค่ต่อ request
- [ ] ปิด user ตั้ง `status = disabled` และลบ session ใน transaction เดียวกัน และมี test
- [ ] ตาราง `user`, `session`, `account`, `verification` map เป็น snake_case และไม่มีคอลัมน์ secret ของเราเองเพิ่มเข้าไป
- [ ] test ใช้ `testUtils` กับ instance เฉพาะ test และ e2e ใช้ mock OIDC ไม่ใช่ ADFS จริง
