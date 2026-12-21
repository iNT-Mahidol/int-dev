// Project values for scripts/int-checks/ (INT standard). This file belongs to the project: /int:init creates it
// once and never replaces it. scripts/int-checks/ belongs to the int-dev plugin: do not edit it here.
export default {
  // Which domains each domain may import (through @/domains/<x>), from the project's ADRs.
  // Empty = only the no-cycle rule and "identity imports nobody" apply. Example: { identity: [], project: ["identity"] }
  domains: {},

  // Cross-domain doors besides index.ts, without extension. Add "server" only with an ADR for a server-only door.
  doors: ["index"],

  // Files in src/app/ that are not route files but are allowed, each with its reason.
  appFiles: [
    "src/app/globals.css", // Tailwind entry stylesheet; the shadcn CLI writes theme variables into it
  ],

  // Extra files (regex source) that may import Prisma or its driver, each with its reason. data.md already allows
  // infrastructure/db-functions/, composition/queries/, src/shared/db/ and the Better Auth config.
  prismaAllow: [],

  // check:design-tokens skips paths that start with these (shadcn output, the stylesheet that defines tokens).
  designTokens: { skip: ["src/shared/ui/primitives/", "src/app/globals.css"] },

  // Known debt: files whose violations a check skips, per check name (without "check:"). Write the reason and the
  // task that removes each line. The list may only shrink. Example: { "domain-boundary": ["src/domains/x/ui/y.tsx"] }
  baseline: {},

  // The project's own checks that check:all also runs: { "check:audit-coverage": "scripts/checks/audit-coverage.mjs" }
  extraChecks: {},

  // Lines shown per failing check in check:all (pnpm check:all --verbose shows all).
  maxLines: 40,
};
