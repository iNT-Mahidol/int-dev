// Self-check for scripts/int-checks/ that /int:init places in Next.js projects.
// Run in int-dev: node --test plugins/int/skills/init/int-checks.test.mjs (not run during /int:init).
// Each case copies the scripts and the default config next to a throwaway src/ tree.
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { cpSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { test } from "node:test";

const FILES = path.resolve(import.meta.dirname, "../../templates/stacks/nextjs/files");

function run(script, files, configPatch = "") {
  const root = mkdtempSync(path.join(tmpdir(), "int-checks-"));
  try {
    cpSync(FILES, root, { recursive: true });
    if (configPatch) writeFileSync(path.join(root, "int-checks.config.mjs"), `export default { ${configPatch} };\n`);
    for (const [file, text] of Object.entries(files)) {
      mkdirSync(path.dirname(path.join(root, file)), { recursive: true });
      if (text !== null) writeFileSync(path.join(root, file), text);
    }
    const r = spawnSync(process.execPath, [path.join(root, "scripts/int-checks", script)], { encoding: "utf8" });
    return { status: r.status, out: r.stdout + r.stderr };
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
}
const ok = (r) => assert.equal(r.status, 0, r.out);
const fails = (r, text) => {
  assert.equal(r.status, 1, r.out);
  assert.match(r.out, new RegExp(text.replace(/[.*+?^${}()|[\]\\/]/g, "\\$&")));
};
const DB = "check-domain-boundary.mjs";
const APP = "check-app-purity.mjs";

test("a CRUD domain without domain/ passes", () => {
  ok(run(DB, {
    "src/domains/project/index.ts": 'export * from "./application/use-cases/list-projects"\n',
    "src/domains/project/application/use-cases/list-projects.ts": 'import { findProjects } from "../../infrastructure/db-functions/projects"\nexport const listProjects = findProjects\n',
    "src/domains/project/infrastructure/db-functions/projects.ts": "export const findProjects = () => []\n",
    "src/domains/project/ui/projects/list.tsx": 'import type { ProjectList } from "../../application/use-cases/list-projects"\nexport const x = 1\n',
  }));
});

test("infrastructure/ may not import application/", () => {
  fails(run(DB, {
    "src/domains/project/application/validation/p.ts": "export const s = 1\n",
    "src/domains/project/infrastructure/db-functions/p.ts": 'import { s } from "../../application/validation/p"\n',
  }), "infrastructure/ may not import application/");
});

test("infrastructure/ may import the port file it implements, and a port file stays a contract", () => {
  ok(run(DB, {
    "src/domains/project/application/use-cases/ports.ts": "export type ProjectRepository = { find(): number }\nexport class ProjectTaken extends Error {}\n",
    "src/domains/project/infrastructure/db-functions/p.ts":
      'import { ProjectTaken, type ProjectRepository } from "../../application/use-cases/ports"\nexport const r = ProjectTaken\n',
  }));
  fails(run(DB, {
    "src/domains/project/application/use-cases/ports.ts": 'import { db } from "../../infrastructure/db-functions/p"\nexport type R = number\n',
    "src/domains/project/infrastructure/db-functions/p.ts": "export const db = 1\n",
  }), "a port file may not import infrastructure/");
  fails(run(DB, {
    "src/domains/project/application/use-cases/list.ts": "export type ListInput = number\n",
    "src/domains/project/infrastructure/db-functions/p.ts": 'import type { ListInput } from "../../application/use-cases/list"\n',
  }), "infrastructure/ may not import application/");
});

test("ui/ may import a use-case type but not its value", () => {
  const files = (imp) => ({
    "src/domains/project/application/use-cases/list.ts": "export type L = number\nexport const list = 1\n",
    "src/domains/project/ui/p/a.tsx": `${imp} from "../../application/use-cases/list"\n`,
  });
  ok(run(DB, files("import type { L }")));
  fails(run(DB, files("import { list }")), "ui/ imports a use-case value");
});

test("domain/ stays pure, tests may read files", () => {
  fails(run(DB, { "src/domains/order/domain/types.ts": 'import { cache } from "react"\n' }), "domain/ must stay pure");
  ok(run(DB, { "src/domains/order/domain/doc.test.ts": 'import { readFileSync } from "node:fs"\n' }));
});

test("cross-domain imports go through index.ts and follow the configured directions", () => {
  const files = {
    "src/domains/identity/index.ts": "export const actor = 1\n",
    "src/domains/identity/application/use-cases/a.ts": "export const a = 1\n",
    "src/domains/project/application/use-cases/p.ts": 'import { actor } from "@/domains/identity"\n',
  };
  ok(run(DB, files));
  fails(run(DB, { ...files, "src/domains/project/application/use-cases/q.ts": 'import { a } from "@/domains/identity/application/use-cases/a"\n' }), "deep import");
  fails(run(DB, files, "domains: { identity: [], project: [] }"), "project may not import identity");
});

test("identity imports nobody, and cycles are reported", () => {
  fails(run(DB, {
    "src/domains/identity/application/use-cases/a.ts": 'import { p } from "@/domains/project"\n',
    "src/domains/project/index.ts": "export const p = 1\n",
  }), "identity may not import another domain");
  fails(run(DB, {
    "src/domains/a/application/use-cases/x.ts": 'import { b } from "@/domains/b"\n',
    "src/domains/b/application/use-cases/y.ts": 'import { a } from "@/domains/a"\n',
  }), "cycle a -> b -> a");
});

test("an empty layer folder fails", () => {
  fails(run(DB, { "src/domains/project/application/use-cases/a.ts": "export const a = 1\n", "src/domains/project/domain/.keep": "" }), "src/domains/project/domain: empty layer folder");
});

test("baseline skips listed files only", () => {
  const files = {
    "src/domains/project/application/validation/p.ts": "export const s = 1\n",
    "src/domains/project/infrastructure/db-functions/p.ts": 'import { s } from "../../application/validation/p"\n',
  };
  ok(run(DB, files, 'baseline: { "domain-boundary": ["src/domains/project/infrastructure/db-functions/p.ts"] }'));
});

test("app/ holds route files that import only what app-router.md allows", () => {
  ok(run(APP, {
    "src/app/(admin)/admin/users/page.tsx":
      'import { requireActor } from "@/domains/identity/infrastructure/auth/require-actor"\nimport { listUsers } from "@/domains/identity/application/use-cases/admin-queries"\nimport { UsersTable } from "@/domains/identity/ui/users/users-table"\n',
  }));
  fails(run(APP, { "src/app/users/utils.ts": "export const x = 1\n" }), "is not a route file");
  fails(run(APP, { "src/app/users/page.tsx": 'import { findUsers } from "@/domains/identity/infrastructure/db-functions/users"\n' }), 'imports "@/domains/identity/infrastructure/db-functions/users"');
  fails(run(APP, { "src/app/users/page.tsx": 'import { prisma } from "@/shared/db/prisma"\n' }), 'imports "@/shared/db/prisma"');
  fails(run(APP, { "src/app/users/page.tsx": "const show = can(actor, \"user:manage\")\n" }), "can() in app/");
});

test("check:all prints one line when everything passes", () => {
  const r = run("run-all.mjs", { "src/domains/project/application/use-cases/a.ts": "export const a = 1\n" });
  ok(r);
  assert.equal(r.out.trim(), "✔ check:all: 6 checks passed");
});

test("check:all names the failing checks and caps their output", () => {
  const files = { "src/app/a.ts": "", "src/app/b.ts": "", "src/app/c.ts": "" };
  const r = run("run-all.mjs", files, "maxLines: 2");
  assert.equal(r.status, 1, r.out);
  assert.match(r.out, /2 more lines/);
  assert.match(r.out, /1 of 6 checks failed \(check:app-purity\)/);
});

test("a missing config stops with a pointer to /int:init", () => {
  const root = mkdtempSync(path.join(tmpdir(), "int-checks-"));
  try {
    cpSync(path.join(FILES, "scripts"), path.join(root, "scripts"), { recursive: true });
    const r = spawnSync(process.execPath, [path.join(root, "scripts/int-checks/run-all.mjs")], { encoding: "utf8" });
    assert.equal(r.status, 1);
    assert.match(r.stderr, /Run \/int:init/);
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
});
