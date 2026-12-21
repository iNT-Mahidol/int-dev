// check:app-purity: src/app/ holds route files only, and they import only what the "app/ บาง" section of
// .claude/rules/stack/app-router.md allows. Business conditions in a file are checked at review.
import path from "node:path";
import { SRC, TEST_FILE, imports, lineAt, loadConfig, read, report, sourceFiles, walk } from "./lib.mjs";

const config = await loadConfig();
const CODE = "(t|j)sx?";
const IMAGE = "(ico|jpe?g|png|gif|svg)";
const ROUTE_FILES = [
  new RegExp(`^(page|layout|loading|error|global-error|not-found|global-not-found|forbidden|unauthorized|template|default|route)\\.${CODE}$`),
  new RegExp(`^(favicon\\.ico|(icon|apple-icon|opengraph-image|twitter-image)\\d*\\.(${IMAGE}|${CODE})|(opengraph-image|twitter-image)\\d*\\.alt\\.txt)$`),
  new RegExp(`^(sitemap\\.(xml|${CODE})|robots\\.(txt|${CODE})|manifest\\.(json|webmanifest|${CODE}))$`),
];
const AUTH_ROUTE = "src/app/api/auth/[...all]/route.ts";

// Repo-relative targets an app/ file may import. Bare packages (next, react, UI libraries) are allowed except Prisma.
function allowedImport(file, resolved) {
  if (/^@prisma\//.test(resolved)) return false;
  if (!resolved.startsWith("src/")) return true;
  const d = resolved.match(/^src\/domains\/([^/]+)(?:\/(.*))?$/);
  if (d) {
    const rest = d[2];
    if (rest === undefined || new RegExp(`^(${config.doors.join("|")})(\\.tsx?)?$`).test(rest)) return true;
    if (/^(application|ui)(\/|$)/.test(rest)) return true;
    if (d[1] === "identity" && /^infrastructure\/auth\/require-actor(\.tsx?)?$/.test(rest)) return true;
    if (d[1] === "identity" && file === AUTH_ROUTE && /^infrastructure\/auth\//.test(rest)) return true;
    return false;
  }
  if (/^src\/composition\/(queries|ui)(\/|$)/.test(resolved)) return true;
  if (/^src\/shared\/(db|storage)(\/|$)/.test(resolved)) return false;
  if (/^src\/(shared|components)(\/|$)/.test(resolved)) return true;
  return resolved.startsWith("src/app/"); // a route file may import a sibling route file (e.g. a layout's metadata)
}
// Deciding permissions in app/ (authz.md): the use-case returns what a page shows or hides
const PERMISSION_CALL = /\b(can|scopesFor|hasScope)\s*\(/g;

const violations = [];
for (const file of walk(path.join(SRC, "app"))) {
  if (config.appFiles.includes(file) || TEST_FILE.test(file)) continue;
  if (!ROUTE_FILES.some((re) => re.test(path.posix.basename(file)))) violations.push(`${file}:1 is not a route file; move it to domains/, composition/ or shared/`);
}
for (const file of sourceFiles(path.join(SRC, "app")).filter((f) => !TEST_FILE.test(f))) {
  for (const { spec, resolved, line } of imports(file)) {
    if (!allowedImport(file, resolved)) violations.push(`${file}:${line} imports "${spec}"; app/ calls use-cases, composition/queries and ui only`);
  }
  const text = read(file);
  for (const m of text.matchAll(PERMISSION_CALL)) violations.push(`${file}:${lineAt(text, m.index)} ${m[1]}() in app/; let the use-case return it`);
}

report("check:app-purity", violations, config);
