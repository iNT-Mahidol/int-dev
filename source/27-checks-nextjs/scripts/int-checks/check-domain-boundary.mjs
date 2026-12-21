// check:domain-boundary: the layer table, cross-domain doors, domain directions and cycles of
// .claude/rules/stack/domains.md. A domain without domain/ (a CRUD domain) is not an error.
import { existsSync, readdirSync, statSync } from "node:fs";
import path from "node:path";
import { SRC, TEST_FILE, imports, loadConfig, report, sourceFiles } from "./lib.mjs";

const config = await loadConfig();
const LAYERS = ["domain", "application", "infrastructure", "ui"];
// domains.md "ทิศทาง dependency": what a file in a layer may import inside its own domain
const SAME_DOMAIN = {
  domain: ["domain"],
  application: ["domain", "infrastructure", "application"],
  infrastructure: ["domain", "infrastructure"],
  ui: ["application", "domain", "ui"],
};
// domain/ is pure: no framework, Prisma or I/O
// domains.md: infrastructure/ may import the port file that it implements; the port file is a contract only
const PORT = /^application\/use-cases\/ports(\.tsx?$|\/|$)/;
const IMPURE = /^(next|react|react-dom)(\/|$)|^@prisma\/|^src\/generated\/|^src\/shared\/(db|storage)(\/|$)|^(node:)?(fs|net|http|https|http2|child_process|dns|tls|dgram|worker_threads)(\/|$)/;
const DOMAIN = /^src\/domains\/([^/]+)(?:\/(.*))?$/;
const doors = new RegExp(`^(${config.doors.join("|")})(\\.tsx?)?$`);
const isDoor = (rest) => rest === undefined || doors.test(rest);

const violations = [];
const edges = new Map(); // domain -> Set(domain) actually imported, for the cycle check

for (const file of sourceFiles(SRC)) {
  if (file.startsWith("src/app/")) continue; // check:app-purity owns src/app/
  const own = file.match(DOMAIN);
  const ownDomain = own?.[1];
  // Tests may wire layers together and read fixtures; the layer table and domain/ purity apply to shipped code only
  const ownLayer = TEST_FILE.test(file) ? undefined : own?.[2]?.split("/")[0];

  for (const { spec, resolved, line, typeOnly } of imports(file)) {
    const at = `${file}:${line}`;
    if (ownDomain && resolved.startsWith("src/composition/")) violations.push(`${at} domains/ may not import composition/ ("${spec}")`);
    if (ownLayer === "domain" && IMPURE.test(resolved)) violations.push(`${at} domain/ must stay pure: no framework, Prisma or I/O ("${spec}")`);

    const target = resolved.match(DOMAIN);
    if (!target) continue;
    const [, domain, rest] = target;

    if (domain === ownDomain) {
      const layer = rest?.split("/")[0];
      if (!LAYERS.includes(ownLayer) || !LAYERS.includes(layer)) continue;
      const ownRest = own[2];
      if (PORT.test(ownRest) && (layer === "infrastructure" || layer === "ui")) violations.push(`${at} a port file may not import ${layer}/ ("${spec}")`);
      else if (ownLayer === "infrastructure" && layer === "application" && PORT.test(rest)) continue;
      else if (!SAME_DOMAIN[ownLayer].includes(layer)) violations.push(`${at} ${ownLayer}/ may not import ${layer}/ ("${spec}")`);
      // ui/ takes actions, validation and types from application/; a use-case value would pull server code
      else if (ownLayer === "ui" && layer === "application" && /^application\/use-cases\//.test(rest) && !typeOnly)
        violations.push(`${at} ui/ imports a use-case value; use "import type" or an action ("${spec}")`);
      continue;
    }

    if (!isDoor(rest)) violations.push(`${at} deep import "${spec}"; go through @/domains/${domain}`);
    if (!ownDomain) continue;
    if (!edges.has(ownDomain)) edges.set(ownDomain, new Set());
    edges.get(ownDomain).add(domain);
    if (ownDomain === "identity") violations.push(`${at} identity may not import another domain (${domain})`);
    else if (Object.keys(config.domains).length > 0 && !(config.domains[ownDomain] ?? []).includes(domain))
      violations.push(`${at} ${ownDomain} may not import ${domain} (int-checks.config.mjs domains)`);
  }
}

// Cycles between domains, from the imports that actually exist
const seen = new Set();
const stack = [];
function visit(node) {
  if (stack.includes(node)) {
    const cycle = [...stack.slice(stack.indexOf(node)), node];
    violations.push(`src/domains/${node}: cycle ${cycle.join(" -> ")}`);
    return;
  }
  if (seen.has(node)) return;
  stack.push(node);
  for (const next of edges.get(node) ?? []) visit(next);
  stack.pop();
  seen.add(node);
}
for (const node of edges.keys()) visit(node);

// No empty layer folders kept "just in case"
const domainsDir = path.join(SRC, "domains");
const isDir = (p) => existsSync(p) && statSync(p).isDirectory();
for (const domain of isDir(domainsDir) ? readdirSync(domainsDir) : []) {
  for (const layer of LAYERS) {
    const dir = path.join(domainsDir, domain, layer);
    if (isDir(dir) && sourceFiles(dir).length === 0) violations.push(`src/domains/${domain}/${layer}: empty layer folder`);
  }
}

report("check:domain-boundary", violations, config);
