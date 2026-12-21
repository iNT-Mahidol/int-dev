// check:prisma-boundary: Prisma only where .claude/rules/stack/data.md allows it. Tests are skipped: they set up the DB.
import { SRC, TEST_FILE, imports, loadConfig, report, sourceFiles } from "./lib.mjs";

const config = await loadConfig();
const PRISMA = /^@prisma\/client(\/|$)|^src\/generated\/prisma(\/|$)|^src\/shared\/db(\/|$)/;
const DRIVER = /^@prisma\/adapter-|^pg(\/|$)/;
const ALLOWED = [
  /^src\/domains\/[^/]+\/infrastructure\/db-functions\//,
  /^src\/composition\/queries\//,
  /^src\/shared\/db\//, // the one client
  /^src\/domains\/identity\/infrastructure\/auth\/better-auth\.ts$/, // hands the client to prismaAdapter
];
const extra = config.prismaAllow.map((p) => new RegExp(p));
const driverAllowed = (f) => /^src\/shared\/db\//.test(f) || extra.some((re) => re.test(f));

const violations = [];
for (const file of sourceFiles(SRC).filter((f) => !TEST_FILE.test(f))) {
  const allowed = ALLOWED.some((re) => re.test(file)) || extra.some((re) => re.test(file));
  for (const { spec, resolved, line } of imports(file)) {
    if (DRIVER.test(resolved) ? !driverAllowed(file) : PRISMA.test(resolved) && !allowed)
      violations.push(`${file}:${line} imports "${spec}"; Prisma lives in infrastructure/db-functions/ or composition/queries/`);
  }
}

report("check:prisma-boundary", violations, config);
