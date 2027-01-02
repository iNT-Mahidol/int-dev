---
name: nextjs-prisma
description: วิธีตั้งค่าและใช้ Prisma 7 ในโปรเจกต์ INT stack nextjs ทีละขั้น (prisma.config.ts, schema หลายไฟล์, migration, seed, query ใน db-functions, transaction, test กับ DB จริงผ่าน pnpm test:db) และ checklist ตรวจโปรเจกต์เดิม ใช้เมื่อตั้ง Prisma, เพิ่มหรือแก้ model/migration/seed, เขียน db-function หรือ test กับ DB ในโปรเจกต์ที่มี .claude/rules/stack/nextjs.md เท่านั้น
---

# Prisma 7 ใน stack nextjs

skill นี้บอกวิธีทำ กฎอยู่ในไฟล์ต่อไปนี้ และกฎชนะเมื่อขัดกับ skill:

- `.claude/rules/data-design.md`: 3NF, การตั้งชื่อ, lookup, JSON, หัวข้อ Data model ใน plan
- `.claude/rules/stack/data-model.md`: วิธีเขียน schema, migration และ view ใน Prisma
- `.claude/rules/stack/data.md`: Prisma อยู่ที่ไหนได้, single write gateway, แปลง error, คำสั่งที่ห้ามรัน และข้อยกเว้น `pnpm test:db`
- `.claude/rules/stack/data-protection.md`: ระดับข้อมูลของคอลัมน์ใหม่
- `.claude/rules/stack/testing.md`: test runner และ coverage

ตรวจกับ Prisma ORM 7.10.1 (2026-12) เอกสาร: <https://www.prisma.io/docs/orm>

## 0. ก่อนเริ่ม

- ไม่มี `.claude/rules/stack/nextjs.md` = ไม่ใช่โปรเจกต์ stack nextjs ให้หยุด
- งานที่เพิ่มหรือแก้ตารางต้องมีหัวข้อ "ผลกระทบต่อ data model" และ "ระดับข้อมูล" ใน plan ก่อน (`data-design.md`)
- ดูเวอร์ชัน: `pnpm ls prisma @prisma/client`
  - ไม่ใช่ 7.x ให้ถามคนก่อน
  - ณ วันที่ตรวจ npm tag `latest` ของ `prisma` ชี้ 8.0.0-rc ซึ่งเป็นรุ่นที่ยังไม่ออกจริง ติดตั้งด้วย `@7` เสมอ

## 1. ติดตั้ง (โปรเจกต์ใหม่)

```bash
pnpm add @prisma/client@7 @prisma/adapter-pg pg
pnpm add -D prisma@7 tsx @types/pg
```

- pnpm 10 ขึ้นไปไม่รัน build script ของ dependency เอง ให้รัน `pnpm approve-builds @prisma/engines prisma esbuild` (เพิ่ม `allowBuilds` ใน `pnpm-workspace.yaml`)
- `package.json` มี `"postinstall": "prisma generate"` เพราะ `data.md` ห้ามแก้ `src/generated/prisma/` ด้วยมือ
- ใส่ `src/generated/` ใน `.gitignore`

## 2. `prisma.config.ts`

Prisma 7 ไม่โหลด `.env` เอง ใช้ `process.loadEnvFile` ของ Node (20.12 ขึ้นไป) แทนการเพิ่ม `dotenv`:

```ts
import { existsSync } from "node:fs";
import { defineConfig, env } from "prisma/config";

const envFile = process.env.ENV_FILE ?? ".env";
if (existsSync(envFile)) process.loadEnvFile(envFile);

export default defineConfig({
  schema: "prisma/schema",
  migrations: { path: "prisma/migrations", seed: "tsx prisma/seed.ts" },
  datasource: { url: env("DATABASE_URL") },
});
```

- `env()` throw เมื่อไม่มีตัวแปร แม้ตอน `prisma generate` ใน CI ต้องตั้ง `DATABASE_URL` (ค่าปลอมได้) ก่อน `pnpm install`
- agent ไม่อ่านหรือแก้ `.env` ดูชื่อตัวแปรจาก `.env.example`

## 3. schema หลายไฟล์

โครงตาม `data.md`:

```
prisma/
  schema/
    schema.prisma    # generator + datasource เท่านั้น
    _shared.prisma   # enum ที่ใช้ข้ามโดเมน
    identity.prisma  # 1 ไฟล์ต่อ 1 โดเมน ชื่อตรงกับโดเมน
    project.prisma
  migrations/
  seed.ts
```

`schema.prisma`:

```prisma
generator client {
  provider = "prisma-client"
  output   = "../../src/generated/prisma"
}

datasource db {
  provider = "postgresql"
}
```

ไฟล์ของโดเมน: การตั้งชื่อเป็นไปตาม `data-design.md` และวิธีเขียนเป็นไปตาม `data-model.md`

```prisma
/// โครงการ
model Project {
  id        String        @id @default(uuid(7)) @db.Uuid
  code      String        @unique
  nameTh    String        @map("name_th")
  status    ProjectStatus @default(draft)
  budget    Decimal       @db.Decimal(14, 2)
  startOn   DateTime?     @map("start_on") @db.Date
  createdAt DateTime      @default(now()) @map("created_at") @db.Timestamptz
  updatedAt DateTime      @updatedAt @map("updated_at") @db.Timestamptz

  @@map("project")
}
```

- ชื่อ model เป็น PascalCase เอกพจน์ ฝั่ง field เป็น camelCase ชื่อในฐานข้อมูลเป็น snake_case ผ่าน `@map` และ `@@map`
- enum ใส่ `@@map("<snake_case>")`
- ตรวจด้วย `pnpm exec prisma validate`

## 4. client

ไฟล์ `src/shared/db/prisma.ts` มีได้ instance เดียว ไฟล์นี้ config ของ Better Auth และ `prisma/seed.ts` เป็นข้อยกเว้นใน `data.md` ที่ import client ได้ เพราะไม่ใช่ที่ query:

```ts
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "../../generated/prisma/client";

const globalForPrisma = globalThis as unknown as { prisma?: PrismaClient };

export const prisma =
  globalForPrisma.prisma ?? new PrismaClient({ adapter: new PrismaPg({ connectionString: process.env.DATABASE_URL }) });
if (process.env.NODE_ENV !== "production") globalForPrisma.prisma = prisma;
```

- ใน Prisma 7 driver adapter เป็นค่าเริ่ม และ `output` ต้องระบุเสมอ import จาก `<output>/client`
- staging และ production ใช้ `sslmode=verify-full` ตาม `data-protection.md`

## 5. migration

ทำตาม `data-model.md`:

1. แก้ไฟล์ใน `prisma/schema/`
2. `pnpm exec prisma migrate dev --create-only --name <สิ่งที่เปลี่ยน>` ใช้กับ DB dev ของตัวเองเท่านั้น
3. แก้ `migration.sql` ที่ได้ เพิ่ม CHECK, COMMENT ON TABLE/COLUMN, view และ GRANT ที่ Prisma ไม่สร้าง
4. ให้คนรัน `prisma migrate dev` เพื่อ apply กับ DB dev หรือรัน `pnpm test:db` กับ DB ทดสอบ (ขั้น 9)

- Prisma ขอ reset, แจ้ง drift หรือ CLI ขอ consent (`PRISMA_USER_CONSENT_FOR_DANGEROUS_AI_ACTION`): หยุดแล้วบอกคน ห้ามสร้างข้อความยินยอมเอง
- agent ไม่รัน `migrate reset` หรือ `db push` เลย และไม่รัน `migrate deploy` นอก `pnpm test:db` (`data.md`)
- `migrate dev` ใน Prisma 7 ไม่รัน seed ให้แล้ว

## 6. seed

seed ต้อง idempotent คือรันซ้ำแล้วได้ผลเท่าเดิม ใช้ `upsert` ด้วย natural key และห้ามลบแล้วสร้างใหม่:

```ts
import { prisma } from "../src/shared/db/prisma";

async function main() {
  for (const p of [{ code: "DEMO", nameTh: "โครงการตัวอย่าง", budget: "0.00" }]) {
    await prisma.project.upsert({ where: { code: p.code }, create: p, update: { nameTh: p.nameTh } });
  }
}

main().finally(() => prisma.$disconnect());
```

- รันด้วย `pnpm exec prisma db seed`
- seed ใช้แค่ข้อมูลตั้งต้นหรือ demo ห้ามมีข้อมูลส่วนบุคคลจริงหรือ secret ค่าที่ต้องลับ (เช่น อีเมล super admin คนแรก) อ่านจาก env

## 7. query และ db-function

Prisma อยู่ได้เฉพาะ `infrastructure/db-functions/` และ `composition/queries/` (`data.md`) use-case เรียก db-function ห้าม import Prisma

```ts
import "server-only";
import { Prisma } from "@/generated/prisma/client";
import { prisma } from "@/shared/db/prisma";
import { err, ok, type Result } from "@/shared/result";

function mapKnown(e: unknown): Result<never> {
  if (e instanceof Prisma.PrismaClientKnownRequestError) {
    if (e.code === "P2002") return err("CONFLICT");
    if (e.code === "P2025") return err("NOT_FOUND");
  }
  throw e;
}

export async function archiveProject(id: string) {
  try {
    return ok(await prisma.project.update({ where: { id }, data: { status: "archived" }, select: { id: true } }));
  } catch (e) {
    return mapKnown(e);
  }
}
```

- ใช้ `select` เฉพาะคอลัมน์ที่ต้องใช้ ห้ามคืน row ทั้งแถวออกนอก infrastructure เพราะอาจหลุดคอลัมน์ระดับอ่อนไหว
- กรองตาม scope และสิทธิ์ใน `where` ตาม `authz.md` ไม่กรองหลัง query
- view อ่านด้วย `$queryRaw` แบบ tagged template ใน `composition/queries/` แล้ว parse ด้วย Zod (`data-model.md`)

## 8. transaction

- เขียนหลายแถวที่ต้องสำเร็จพร้อมกัน ใช้ `prisma.$transaction(async (tx) => …)`
- db-function ที่ต้องร่วม transaction เดียวกับ db-function อื่นรับ `tx: Prisma.TransactionClient` เป็นพารามิเตอร์
- transaction ต้องสั้น ห้ามเรียก HTTP, ส่งอีเมลหรือรอ I/O อื่นข้างใน เพราะค่าเริ่ม `timeout` คือ 5000 ms และ `maxWait` คือ 2000 ms
- ต้องการ isolation สูงกว่าค่าเริ่มของ DB ให้ระบุ `isolationLevel: Prisma.TransactionIsolationLevel.Serializable` และรับมือ error ที่เกิดจากการชนกันเอง
- audit ของการเปลี่ยนสิทธิ์อยู่ใน transaction เดียวกับการเปลี่ยน (`authz.md`)

## 9. test กับ DB จริง (`pnpm test:db`)

โปรเจกต์มี `compose.yaml` ทั้งระบบชุดเดียว (`int.md` หัวข้อ "เปิดระบบบนเครื่อง" ขั้นตอนใน `int-local.md`) DB สำหรับลองระบบ, บริการ `migrate` และ DB ทดสอบอยู่ในไฟล์เดียวกัน DB ทดสอบชื่อ `<app>_test` อยู่ใน `profiles: [test]` และใช้ port ที่ไม่ชนกับ DB อื่นในเครื่อง ตัวอย่างส่วนของ DB (บริการแอปเป็นของโปรเจกต์):

```yaml
# compose.yaml
name: myapp # ชื่อตายตัวของโปรเจกต์ ห้ามใช้ตัวแปร
services:
  db:
    image: postgres:17-alpine
    environment: { POSTGRES_USER: app, POSTGRES_PASSWORD: app, POSTGRES_DB: app }
    ports: ["127.0.0.1:55431:5432"]
    volumes: [db-data:/var/lib/postgresql/data]
    healthcheck: { test: ["CMD-SHELL", "pg_isready -U app -d app"], interval: 1s, retries: 20 }
  migrate:
    build: { context: ., target: migrate } # stage ใน Dockerfile ของโปรเจกต์ที่มี prisma CLI, prisma.config.ts และ prisma/
    command: pnpm exec prisma migrate deploy
    environment: { DATABASE_URL: "postgresql://app:app@db:5432/app" }
    depends_on: { db: { condition: service_healthy } }
  db-test:
    profiles: [test]
    image: postgres:17-alpine
    environment: { POSTGRES_USER: app, POSTGRES_PASSWORD: app, POSTGRES_DB: app_test }
    ports: ["127.0.0.1:55432:5432"]
    tmpfs: [/var/lib/postgresql/data]
    healthcheck: { test: ["CMD-SHELL", "pg_isready -U app -d app_test"], interval: 1s, retries: 20 }
volumes:
  db-data:
```

- บริการแอปตั้ง `depends_on: { migrate: { condition: service_completed_successfully } }` `up --wait` จะล้มเมื่อ migration ล้ม
- แยก DB ตอนเขียนโค้ดต่อ worktree ใน Postgres ตัวเดิม: สร้างด้วย `docker compose exec db createdb -U app <app>_<งาน>` เจ้าของตั้ง `DATABASE_URL` และพอร์ต dev server ใน `.env` ครั้งหนึ่งต่อ worktree แล้วเป็นคนรัน `prisma migrate dev` (ไม่แก้ `compose.yaml`, `.env.test` หรือด่านกันของ `pnpm test:db`)
- DB ของ compose ที่เปิดให้เจ้าของลองนับเป็น DB กลาง: งานที่มี migration ใหม่ต้องขอคิวจากผู้ประสานงานก่อนเปิดระบบ และยังต้องตรวจด้วย `docker compose run --rm --build migrate pnpm exec prisma migrate status` ก่อน `up` (ต้องมี `--build` ไม่อย่างนั้นได้ image ของงานก่อน) มี migration ใน DB ที่ branch นี้ไม่มีให้หยุดถามเจ้าของ ห้าม reset หรือลบ volume เอง
- คิวของ `db-test`: DB ทดสอบใช้ร่วมกันทุก worktree จึงรัน `pnpm test:db` ทีละ worktree และเริ่มใหม่ให้สะอาดก่อนรัน (`docker compose --profile test up -d --force-recreate --wait db-test`) เพื่อไม่ให้ migration จากงานก่อนค้างใน tmpfs

`.env.test` (commit ได้เพราะเป็นค่าของ DB ทดสอบในเครื่อง ไม่ใช่ secret): `DATABASE_URL=postgresql://app:app@localhost:55432/app_test`

`scripts/test-db.mjs` มีด่านกันตาม `data.md`: ตรวจ URL ก่อนแตะ DB แล้วจึง apply migration และรัน test

```js
import { spawnSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { pathToFileURL } from "node:url";
import { parseEnv } from "node:util";

// host ของ DB ทดสอบ: เครื่องตัวเอง และชื่อ service ของ test ใน compose.yaml (แก้ที่นี่ ไม่รับจาก env)
const ALLOWED_HOSTS = new Set(["localhost", "127.0.0.1", "db-test"]);

export function assertTestDatabase(url, expectedUrl) {
  if (!url) throw new Error("ไม่มี DATABASE_URL");
  if (expectedUrl && url !== expectedUrl) throw new Error("DATABASE_URL ไม่ตรงกับ .env.test");
  const u = new URL(url);
  if (u.search) throw new Error("DATABASE_URL ของ test ห้ามมี query string"); // ?host= เปลี่ยน host ได้
  const db = decodeURIComponent(u.pathname.replace(/^\//, ""));
  if (!db.endsWith("_test")) throw new Error(`DB "${db}" ไม่ลงท้าย _test`);
  if (!ALLOWED_HOSTS.has(u.hostname)) throw new Error(`host "${u.hostname}" ไม่ใช่ DB ทดสอบ`);
}

function run(cmd, args, env) {
  const r = spawnSync(cmd, args, { stdio: "inherit", env });
  if (r.status !== 0) process.exit(r.status ?? 1);
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const expected = existsSync(".env.test") ? parseEnv(readFileSync(".env.test", "utf8")) : {};
  const url = process.env.DATABASE_URL ?? expected.DATABASE_URL;
  try {
    assertTestDatabase(url, expected.DATABASE_URL);
  } catch (e) {
    console.error(`test:db หยุด: ${e.message}`);
    process.exit(2);
  }
  const env = { ...expected, ...process.env, DATABASE_URL: url };
  run("pnpm", ["exec", "prisma", "migrate", "deploy"], env);
  run("pnpm", ["exec", "vitest", "run", "--config", "vitest.db.config.ts", ...process.argv.slice(2)], env);
}
```

- ด่านกันหยุดเมื่อ `DATABASE_URL` ใน shell ไม่ตรงกับ `.env.test` (เช่นค้างจาก DB อื่นหรือคนละ port), เมื่อมี query string (`?host=` เปลี่ยน host ที่ driver ต่อได้) และเมื่อ host ไม่อยู่ในรายการที่เขียนตายตัวในไฟล์
- CI ที่ไม่มี `.env.test` ตั้ง `DATABASE_URL` ชี้ service `db-test` ของ compose ชื่อ service อื่นให้แก้ `ALLOWED_HOSTS` ในไฟล์ ห้ามรับจาก env
- `package.json`: `"test:db": "node scripts/test-db.mjs"` แยกจาก `"test": "vitest run"` ที่ `/int:verify` เรียก
- บรรทัด `- Gate 2:` ของ `AGENTS.md` ต้องรัน `pnpm test:db` ด้วย (เช่น `docker compose --profile test up -d --wait db-test && pnpm test:db`) เพื่อให้รอบเต็มของ `/int:verify` และ `/int:release` รัน test ที่แตะ DB จริง ไม่อย่างนั้นโค้ดที่แก้หลังรอบ test ของ `/int:build` จะไม่มี db test รันซ้ำ
- ไฟล์ test ชื่อ `*.db.test.ts` ส่วน `vitest.config.ts` ใส่ `exclude: ["src/**/*.db.test.ts"]`
- coverage 80% ของ `testing.md` วัดรวมทั้งสองชุด: db-functions ส่วนใหญ่มีแค่ db test จึงต้องรัน `pnpm test:db -- --coverage` ด้วย และรวมรายงานตามที่ repo ตั้งไว้ (เช่น `vitest --merge-reports`) ห้ามตัด `infrastructure/` ออกจาก coverage เพื่อให้ผ่าน

`vitest.db.config.ts`:

```ts
import { fileURLToPath } from "node:url";
import { defineConfig } from "vitest/config";

export default defineConfig({
  resolve: {
    alias: {
      "@": fileURLToPath(new URL("./src", import.meta.url)),
      "server-only": fileURLToPath(new URL("./src/test-utils/server-only.ts", import.meta.url)),
    },
  },
  test: { include: ["src/**/*.db.test.ts"], fileParallelism: false },
});
```

- `src/test-utils/server-only.ts` มีบรรทัดเดียวคือ `export {};` เพราะ package `server-only` throw เมื่อ import นอก React Server Component
- ล้างข้อมูลใน `beforeEach` ด้วย `TRUNCATE TABLE … RESTART IDENTITY CASCADE` ไม่ reset schema และปิด connection ใน `afterAll(() => prisma.$disconnect())`
- ทุก db-function ที่แปลง error มี test ของ CONFLICT และ NOT_FOUND ส่วน transaction มี test ว่าแถวหนึ่งพังแล้วทั้งชุดไม่ถูกเขียน
- test ของด่านกันเอง (`scripts/test-db.test.mjs`) ต้องครอบกรณี DB ไม่ลงท้าย `_test`, host ภายนอก, `?host=`, URL ไม่ตรง `.env.test` และไม่มี URL
- คำสั่งเริ่ม DB ทดสอบ: `docker compose --profile test up -d --wait db-test`

## Checklist ตรวจโปรเจกต์เดิม

ตอบทีละข้อพร้อม `file:line` ข้อที่ไม่ผ่านให้จดเป็นหนี้แล้วทำ plan แยก ไม่แก้ในงานอื่น

- [ ] Prisma เป็นรุ่น 7.x มี `prisma.config.ts` และไม่มี `url = env(...)` ค้างใน `datasource`
- [ ] โครง `prisma/schema/` มี `schema.prisma` (generator + datasource), `_shared.prisma` และไฟล์ต่อโดเมน ตาม `data.md`
- [ ] generator เป็น `prisma-client` มี `output` ไปที่ `src/generated/prisma` มี postinstall และ `src/generated/` อยู่ใน `.gitignore`
- [ ] client มี instance เดียว และใช้ `@prisma/adapter-pg`
- [ ] ทุก model และ enum มี `@@map` เป็น snake_case เอกพจน์ คอลัมน์มี `@map` เวลาเป็น `@db.Timestamptz` เงินเป็น `Decimal @db.Decimal(14, 2)` ตาม `data-model.md`
- [ ] ไม่มี `Json` หรือ `String[]` เก็บข้อมูลธุรกิจนอกกรณีที่ `data-design.md` อนุญาต
- [ ] import Prisma อยู่แค่ใน `infrastructure/db-functions/`, `composition/queries/` และข้อยกเว้นใน `data.md` (client, config ของ Better Auth, seed) ตรวจด้วย `pnpm check:prisma-boundary` หรือ grep `generated/prisma` และ `shared/db/prisma`
- [ ] db-function แปลง P2002 เป็น CONFLICT และ P2025 เป็น NOT_FOUND ที่เหลือ throw
- [ ] transaction ไม่มี I/O ภายนอกข้างใน
- [ ] migration มี COMMENT ON และ CHECK ที่ plan ระบุ และไม่มีไฟล์ migration ที่ถูกแก้หลัง apply แล้ว
- [ ] seed idempotent (รัน 2 ครั้งแล้วจำนวนแถวเท่าเดิม) ไม่มีข้อมูลส่วนบุคคลจริง
- [ ] มี `pnpm test:db` พร้อมด่านกัน (`_test`, host ตายตัว, ไม่มี query string, ตรง `.env.test`) และมี test ของด่านกัน
- [ ] ไม่มี script หรือ CI step ที่รัน `migrate reset` หรือ `db push` และ `migrate deploy` อยู่เฉพาะใน `test:db` หรือขั้น deploy ที่คนกด
