---
paths:
  - "**/src/lib/auth/**"
  - "**/src/**/accounts/**"
  - "**/supabase/migrations/**"
---
# RBAC on Supabase (SQL and RLS)

The RBAC standard is `../authz.md` (permissions in code, roles and grants as rows, deny by default, scope, anti-escalation, audit, tests). This file adds only the Supabase side. Where they disagree, `authz.md` wins.

## Tables and `authorize()`

- Roles are rows of `public.<role_def>`; grants are rows of `public.<role_grant>` (role key, permission, and scope when the system has more than one unit). The account's `role_key` (FK to `public.<role_def>`) is the truth.
- A database check forbids super-admin-only permissions in `public.<role_grant>`; the super admin helper (`public.account_is_super_admin()`) is the only SQL that names a role.
- SQL asks `public.authorize('<permission>')` (and passes the row's scope when there is one) in RLS policies and helper functions. `authorize()` reads the caller's account `status` and grant rows from the tables on every call. Never read the role or permissions from JWT claims (a custom access token hook): a claim stays in the access token until it expires.
- `authorize()` and other helpers are `security definer`, `set search_path = ''`, and `REVOKE EXECUTE … FROM PUBLIC` unless `authenticated` must call them.
- Every role, grant and account-role change is written to `audit_log` by a trigger.
- Disabling a user also calls the admin `signOut` with scope `global` for that user. Revoked access tokens stay valid until they expire, so gates and `authorize()` must still check `status`.

## Where RLS applies

- App data goes through the owner connection (`@/lib/db`, see `data-access.md`), so RLS does not protect it: the gate and the use-case check, including the scope filter in every query, are the barrier.
- RLS is required on every table reached through supabase-js: the account, role and grant tables and any new table in `public`. Each policy calls `authorize()` and filters by scope when the system has scope.

## RLS checklist

- `ENABLE ROW LEVEL SECURITY` and explicit policies in the same migration as the table.
- Policies say `TO authenticated` and wrap calls as `(select auth.uid())` so they run once per query.
- Index every column a policy filters on (user id, role key, scope).
- An UPDATE policy has both `USING` and `WITH CHECK`, and the table also has a SELECT policy.
- Views over `public` tables use `WITH (security_invoker = true)`; otherwise they bypass RLS.
- The secret / service role key bypasses RLS: server-only, never `NEXT_PUBLIC_*`, and adding one needs the user's approval (see `supabase-auth.md`).
- Never use `user_metadata` / `raw_user_meta_data` in a policy or an authorization decision: the user can edit it.

## Tests

- `authorize()`, every policy and every grant trigger have a `*.db.test.ts`: allowed and refused for each role, out-of-scope rows hidden, a user cannot change their own role or grants, super-admin-only permissions cannot be granted.
