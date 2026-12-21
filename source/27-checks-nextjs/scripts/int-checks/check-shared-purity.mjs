// check:shared-purity: src/shared/ never imports domains/ or composition/ (.claude/rules/stack/domains.md).
import path from "node:path";
import { SRC, imports, loadConfig, report, sourceFiles } from "./lib.mjs";

const config = await loadConfig();
const FORBIDDEN = /^src\/(domains|composition)(\/|$)/;

const violations = [];
for (const file of sourceFiles(path.join(SRC, "shared"))) {
  for (const { spec, resolved, line } of imports(file)) {
    if (FORBIDDEN.test(resolved)) violations.push(`${file}:${line} shared/ imports "${spec}"`);
  }
}

report("check:shared-purity", violations, config);
