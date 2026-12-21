// check:server-action: "use server" only in src/domains/*/application/actions/** (.claude/rules/stack/actions.md).
import { SRC, loadConfig, read, report, sourceFiles } from "./lib.mjs";

const config = await loadConfig();
const ALLOWED = /^src\/domains\/[^/]+\/application\/actions\//;
const DIRECTIVE = /^\s*["']use server["'];?\s*$/m;

const violations = sourceFiles(SRC)
  .filter((file) => !ALLOWED.test(file) && DIRECTIVE.test(read(file)))
  .map((file) => `${file}:1 has "use server"; move it to a use-case and an action in application/actions/`);

report("check:server-action", violations, config);
