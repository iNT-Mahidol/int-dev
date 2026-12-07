---
paths:
  - "**/src/lib/supabase/**"
  - "**/src/proxy.ts"
  - "**/src/lib/auth/**"
  - "**/src/lib/db/**"
  - "**/supabase/migrations/**"
---

# Supabase (Postgres + Auth)

## Two ways into the database. Pick by schema.

| Data | Client | Why |
| --- | --- | --- |
| App data schema (`<schema>`) | `all` / `one` / `run` / `scalar` / `tx` from `@/lib/db` (postgres.js, Transaction pooler 6543) | Connects as the DB owner, so RLS does **not** apply. The guard (pages) and gate (actions / routes) in code are the only protection. |
| Account and role tables in `public` (`public.<account_table>`, `public.<role_def>`, `public.<role_grant>`) | supabase-js from `@/lib/supabase/server` with the **user's session** | RLS policies and triggers enforce account and role rules. Writes to the role tables and to the role column go only through supabase-js under the super admin's session. |
| Supabase Auth (sign-in, sign-up, sign-out) | supabase-js `auth.*` | — |

- Never call `.from()` / `.rpc()` of supabase-js on anything except the account and role tables. Never read or write the app data schema through supabase-js or PostgREST.
- Never write the role tables or the role column of the account / invite tables through `@/lib/db`: the owner connection skips RLS and the role guard triggers. Reading them with the owner connection is allowed where there is no user session or the user's RLS cannot see the rows (e.g. cron recipients: `public.role_has_permission(role_key, '<permission>')`).
- postgres.js over the Transaction pooler (6543) keeps `prepare: false`, `max: 1` on Vercel, `ssl: 'require'` (except localhost) and a one-query-at-a-time queue in `@/lib/db`, because pipelining over transaction mode can hang or return rows to the wrong query. Never set `max_pipeline`. Never run a plain `SET`; use `SET LOCAL` inside `tx`, because the pooler hands the connection to someone else.
- Never write the account table through `@/lib/db`. That bypasses RLS and the triggers that lock role fields. When `search_path` puts the app schema first, an unqualified table name can resolve to a table of the same name there: write `public.<account_table>` in full whenever you mean the real account table.

## Clients and keys

- Create Supabase clients only in `src/lib/supabase/server.ts` (server) and `src/lib/supabase/client.ts` (browser). Read the URL and key only in `src/lib/supabase/env.ts` (`src/lib/env.ts` validates them but never returns their values). Do not import `@supabase/*` anywhere else except `src/proxy.ts`.
- `src/lib/supabase/env.ts` reads each `process.env.NEXT_PUBLIC_…` name literally (Next replaces them at build time). Never loop over names or build them from strings.
- The browser gets only the publishable / anon key. A secret key, if one is ever added, is server-only and never `NEXT_PUBLIC_*`. Use the new `SUPABASE_SECRET_KEY` (`sb_secret_…`), not `service_role`, which Supabase is retiring at the end of 2026. Adding one needs the user's approval, because it bypasses RLS on the account table.
- Cookies: `getAll` / `setAll` only. `setAll` in `server.ts` stays inside `try/catch`, because Server Components cannot write cookies and `src/proxy.ts` refreshes the token instead.
- In `src/proxy.ts`, `setAll(cookies, headers)` must apply `headers` (`Cache-Control`, `Expires`, `Pragma`) to the response. Otherwise a CDN can cache a `Set-Cookie` response and sign a different user in as someone else. Every `NextResponse.redirect` in the proxy must copy the cookies that `setAll` set, or the refreshed session is lost. Put no code between `createServerClient(...)` and the auth call.
- Never cache a response or function that reads the session (`'use cache'`, `unstable_cache`, module-level variables).

## Identity and permissions

- On the server, never use `auth.getSession()` to decide access, because it trusts the cookie unverified. Use `supabase.auth.getUser()`, which checks the token with the Auth server on every call. Supabase now recommends `getClaims()`, but only after asymmetric JWT signing keys are turned on. Without them it still calls the Auth server. Switching is a separate change: keep `getUser()` until then.
- Read the account once per request (React `cache()`), including `status` from the database, so revoking access takes effect at once. Never cache identity or roles across requests (`"use cache"`, module-level variables).
- `src/proxy.ts` refreshes the token and redirects to `/login` and nothing else. It is not a security boundary. Every protected page calls a guard from `src/lib/auth/guard.ts` first. Every `'use server'` export calls a gate from `src/lib/auth/gates.ts` first. Changing the list of public routes needs the user's approval.
- Decide access from the role's permissions: the account's role key + `status` and the rows of the grant table, read once per request (see `rbac.md`). Never use `user_metadata` for authorization, because the user can edit it.
- Deleting or suspending a user does not revoke tokens that were already issued. Code must check `status` from the account table, not just "has a session".

## SQL, RLS and functions (migrations)

- A new migration takes the next number in `supabase/migrations/`, is idempotent (`IF NOT EXISTS`, `CREATE OR REPLACE`, `DROP POLICY IF EXISTS` then `CREATE POLICY`) and is run by hand in the Supabase SQL Editor. Tell the user whenever you add one. Adding or changing one needs the user's approval first.
- Never put a secret (e.g. `CRON_SECRET`) in a migration; store it in Supabase Vault by hand.
- Do **not** use the Supabase CLI migration workflow (`supabase migration new`, `db pull`, `db diff`, declarative `supabase/schemas/`), even if a skill suggests it. The one allowed CLI use is the read-only `supabase db dump --linked --data-only`, run outside the repo.
- Never change schema in Studio, only through `supabase/migrations/`. Enabling any Postgres extension is a migration and needs the user's approval.
- Every new table in `public` gets `ENABLE ROW LEVEL SECURITY` and explicit policies in the same migration.
- Policies use `TO authenticated` (not `auth.role()`), and wrap calls as `(select auth.uid())` so they run once per query. Index the columns that policies filter on.
- An UPDATE policy has both `USING` and `WITH CHECK`, and the table needs a SELECT policy too.
- Views over `public` tables use `WITH (security_invoker = true)`, otherwise they bypass RLS.
- `reporting` views (see `data-design.md`) read the app data schema only, never `public` tables, so they stay owner views and the reporting role needs `SELECT` on `reporting` only. Keep `anon` and `authenticated` without `USAGE` on `reporting`.
- `SECURITY DEFINER` functions set `search_path = ''` (schema-qualify everything inside) and `REVOKE EXECUTE … FROM PUBLIC` unless anon/authenticated must call them. Never use one just to get around a permission error. The pattern for what such a function may do: read only the caller's own row.
- A trigger on `auth.users` that raises an error blocks sign-up. Keep it small, and test domain and invitation rules when you change it.
- The app data schema is not meant for the Data API. When a migration touches grants, keep `anon` and `authenticated` without `USAGE` on it. This is a second layer, because the app never reads it through PostgREST. On self-hosted Supabase, keep it out of `PGRST_DB_SCHEMAS`.
- Never use Realtime Postgres Changes on the app data schema: it has no RLS, so every subscriber would get the rows.
- For schema design, indexes, RLS performance and slow queries, load the `supabase-postgres-best-practices` skill. Where it conflicts with this file (migration workflow, data access path), this file wins.

## Local Supabase (Docker)

- `docker/supabase/` is the official self-hosting set. Never edit it. Dumps of real production data stay outside the repo.
- 5432 is Supavisor in session mode and 6543 is transaction mode. Neither is Postgres directly, and both need the username `postgres.<POOLER_TENANT_ID>`.
- Its ports (5432, 6543, 8000) listen on every interface. Use it only on a machine that is not on a public network. Its keys are random and local, so never copy them to Vercel or the cloud project.
- `*.db.test.ts` run against this Docker Postgres, each in a rolled-back transaction, refuse non-localhost URLs, and test RLS with `set local role authenticated` + `request.jwt.claims`. A new trigger, policy or `public` function needs a `*.db.test.ts`.
