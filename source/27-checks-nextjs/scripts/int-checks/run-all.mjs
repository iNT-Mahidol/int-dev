// check:all: runs every INT check and the project's own (int-checks.config.mjs extraChecks).
// Prints one line when everything passes and only the failing checks otherwise, so an agent reads little.
// --verbose prints every violation; by default each failing check shows at most config.maxLines lines.
import { spawnSync } from "node:child_process";
import path from "node:path";
import { ROOT, loadConfig } from "./lib.mjs";

const config = await loadConfig();
const verbose = process.argv.includes("--verbose");
const BUILT_IN = ["domain-boundary", "shared-purity", "app-purity", "server-action", "prisma-boundary", "design-tokens"];
const checks = [
  ...BUILT_IN.map((n) => [`check:${n}`, path.join(import.meta.dirname, `check-${n}.mjs`)]),
  ...Object.entries(config.extraChecks).map(([name, file]) => [name, path.join(ROOT, file)]),
];

const failed = [];
for (const [name, file] of checks) {
  const r = spawnSync(process.execPath, [file], { cwd: ROOT, encoding: "utf8" });
  if (r.status !== 0) failed.push([name, `${r.stdout}${r.stderr}`.trim().split("\n")]);
}

if (failed.length === 0) {
  console.log(`✔ check:all: ${checks.length} checks passed`);
} else {
  for (const [name, lines] of failed) {
    const shown = verbose ? lines : lines.slice(0, config.maxLines);
    console.error(shown.join("\n"));
    if (shown.length < lines.length) console.error(`  ... ${lines.length - shown.length} more lines (pnpm check:all --verbose, or pnpm ${name})`);
  }
  console.error(`✘ check:all: ${failed.length} of ${checks.length} checks failed (${failed.map(([n]) => n).join(", ")})`);
  process.exit(1);
}
