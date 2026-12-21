// Shared helpers for scripts/int-checks/ (INT standard, shipped by the int-dev plugin).
// Do not edit this folder in a project: /int:init replaces it. Project values live in int-checks.config.mjs.
// Zero dependencies on purpose: checks must run before `pnpm install` finishes in CI.
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import path from "node:path";
import { pathToFileURL } from "node:url";

export const ROOT = path.resolve(import.meta.dirname, "../..");
export const SRC = path.join(ROOT, "src");
export const CONFIG_FILE = "int-checks.config.mjs";

const SOURCE_EXT = /\.(c|m)?(t|j)sx?$/;
const SKIP_DIRS = new Set(["node_modules", ".next", "generated"]);
export const TEST_FILE = /\.(db\.)?test\.(c|m)?(t|j)sx?$|\.integration\.(t|j)sx?$/;

const DEFAULTS = {
  domains: {},
  doors: ["index"],
  appFiles: ["src/app/globals.css"],
  prismaAllow: [],
  designTokens: { skip: ["src/shared/ui/primitives/", "src/app/globals.css"] },
  baseline: {},
  extraChecks: {},
  maxLines: 40,
};

/** Project config merged over the defaults. A missing config is an error: /int:init creates it. */
export async function loadConfig() {
  const file = path.join(ROOT, CONFIG_FILE);
  if (!existsSync(file)) {
    console.error(`✘ ${CONFIG_FILE} not found at the repo root. Run /int:init to create it.`);
    process.exit(1);
  }
  const user = (await import(pathToFileURL(file).href)).default ?? {};
  return { ...DEFAULTS, ...user, designTokens: { ...DEFAULTS.designTokens, ...(user.designTokens ?? {}) } };
}

/** Every file under `dir` (repo-relative, posix separators). */
export function walk(dir) {
  const out = [];
  let entries;
  try {
    entries = readdirSync(dir);
  } catch {
    return out;
  }
  for (const name of entries) {
    const full = path.join(dir, name);
    if (statSync(full).isDirectory()) {
      if (!SKIP_DIRS.has(name)) out.push(...walk(full));
    } else {
      out.push(rel(full));
    }
  }
  return out;
}

export const rel = (full) => path.relative(ROOT, full).split(path.sep).join("/");
export const read = (file) => readFileSync(path.join(ROOT, file), "utf8");
export const sourceFiles = (dir) => walk(dir).filter((f) => SOURCE_EXT.test(f));
export const lineAt = (text, index) => text.slice(0, index).split("\n").length;

const IMPORT_RE =
  /(?:import|export)\s([^'"]*?)from\s*['"]([^'"]+)['"]|import\s*['"]([^'"]+)['"]|import\(\s*['"]([^'"]+)['"]\s*\)|require\(\s*['"]([^'"]+)['"]\s*\)/g;

/**
 * Import specifiers of a file, with `@/` and relative paths resolved to repo-relative form
 * (e.g. "src/domains/identity"). Bare packages stay as-is. `typeOnly` is true for `import type` / `export type`.
 */
export function imports(file) {
  const text = read(file);
  const found = [];
  for (const m of text.matchAll(IMPORT_RE)) {
    const spec = m[2] ?? m[3] ?? m[4] ?? m[5];
    const typeOnly = m[1] !== undefined && /^type\s/.test(m[1]);
    found.push({ spec, resolved: resolveSpec(file, spec), line: lineAt(text, m.index), typeOnly });
  }
  return found;
}

function resolveSpec(file, spec) {
  if (spec.startsWith("@/")) return `src/${spec.slice(2)}`;
  if (spec.startsWith(".")) return rel(path.resolve(ROOT, path.dirname(file), spec));
  return spec;
}

/**
 * Print violations and exit non-zero if there are any. Each violation starts with "<file>:"; files listed in
 * config.baseline[<check>] are known debt and skipped (the list may only shrink).
 */
export function report(name, violations, config) {
  const debt = new Set(config?.baseline?.[name.replace(/^check:/, "")] ?? []);
  const left = violations.filter((v) => !debt.has(v.split(":")[0]));
  if (left.length === 0) {
    console.log(`✔ ${name}`);
    return;
  }
  console.error(`✘ ${name}: ${left.length} violation(s)`);
  for (const v of left) console.error(`  ${v}`);
  process.exit(1);
}
