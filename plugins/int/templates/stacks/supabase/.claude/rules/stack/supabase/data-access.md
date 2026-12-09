---
paths:
  - "**/src/**/queries.ts"
  - "**/src/**/mutations.ts"
  - "**/src/lib/db/**"
  - "**/src/lib/supabase/**"
---

# Data access

Details of the Supabase side (clients, keys, cookies, RLS, migrations) are in `supabase-auth.md`; this file is the short rule for feature code.

- `queries.ts` and `mutations.ts` start with `import 'server-only'`.
- Reads live in `queries.ts` only; pages and Server Components call them. Writes live in `mutations.ts`, take the transaction handle from `actions.ts`, and write their log (audit rows) in the same transaction. They are not exported from a `'use server'` file.
- Reach the database only through `all` / `one` / `run` / `scalar` / `tx` from `@/lib/db` (postgres.js, Transaction pooler). SQL uses `?` placeholders; never interpolate a value into the string.
- Client files (`'use client'` and everything they import) never import `@/lib/db`.
- The app data schema is read and written with `@/lib/db` only. **Never** use supabase-js (`.from()` / `.rpc()`) on it. supabase-js is for Auth and the account and role tables in `public` only, with the user's session so RLS and triggers apply; those calls live in `queries.ts` / `mutations.ts` of the accounts feature (and `src/lib/supabase/`).
- The app connects as the DB owner: RLS does not protect app data. The guard (pages), gate (actions, routes) and the use-case check with its scope filter (`../authz.md`) are the only barrier. Never write the account table through `@/lib/db`.
- Dates are stored in UTC; "today" is Thai time, computed in one shared helper.
