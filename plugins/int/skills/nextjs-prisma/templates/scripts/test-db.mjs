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
