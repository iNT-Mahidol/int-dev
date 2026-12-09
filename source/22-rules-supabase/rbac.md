---
paths:
  - "**/src/lib/auth/**"
  - "**/src/**/accounts/**"
  - "**/supabase/migrations/**"
---
# RBAC on Supabase (SQL and RLS)

The RBAC standard is `../authz.md` (permissions in code, roles and grants as rows, deny by default, scope, anti-escalation, audit, tests). This file adds only the Supabase side. Where they disagree, `authz.md` wins.

## Tables and `authorize()`

- Roles are rows of `public.<role_def>`; grants are rows of `public.<role_grant>` (role key, permission, and a `NOT NULL` scope when the system has more than one unit). The account's `role_key` (FK to `public.<role_def>`) is the truth.
- A database check forbids super-admin-only permissions in `public.<role_grant>`; the super admin helper (`public.account_is_super_admin()`) is the only SQL that names a role.
- SQL asks `public.authorize('<permission>')` (and passes the row's scope when there is one) in RLS policies and helper functions. `authorize()` reads the caller's account `status` and grant rows from the tables on every call. Never read the role or permissions from JWT claims (a custom access token hook): a claim stays in the access token until it expires.
- `authorize()` and other helpers are `security definer` and `set search_path = ''`. Supabase grants `EXECUTE` on new functions to `anon` and `authenticated` directly, so `REVOKE EXECUTE … FROM PUBLIC, anon, authenticated` and grant back only to the role that must call it (e.g. `authorize()` to `authenticated`). Helpers that reveal the grant matrix (e.g. `role_has_permission()`) stay revoked from both.
- The role tables are reachable through PostgREST with the user's JWT, so the anti-escalation rules of `authz.md` live in RLS and triggers too, not only in code: grant only permissions and scopes the caller holds, never change your own role, grants or `status`, keep the last super admin, deny writes to the super admin role. Triggers lock both role fields and `status` on the account and invite tables.
- Every role, grant and account-role change is written to `audit_log` by a trigger.
- Disabling a user sets `status`, which every gate and `authorize()` check. `auth.admin.signOut(jwt, scope)` takes that user's JWT, not a user id, so it cannot sign another user out. When the project has a secret key (needs the user's approval, see `supabase-auth.md`), also ban the user with `auth.admin.updateUserById(id, { ban_duration })`, which blocks sign-in and refresh. Access tokens already issued stay valid until they expire either way.

## Where RLS applies

- App data goes through the owner connection (`@/lib/db`, see `data-access.md`), so RLS does not protect it: the gate and the use-case check, including the scope filter in every query, are the barrier.
- RLS is required on every table reached through supabase-js: the account, role and grant tables and any new table in `public`. Each policy calls `authorize()` and filters by scope when the system has scope.

## RLS checklist

- `ENABLE ROW LEVEL SECURITY` and explicit policies in the same migration as the table.
- Policies say `TO authenticated` and wrap calls as `(select auth.uid())` and `(select public.authorize('<permission>'))` (when it takes no row column) so they run once per query.
- Index every column a policy filters on (user id, role key, scope).
- An UPDATE policy has both `USING` and `WITH CHECK`, and the table also has a SELECT policy.
- Views over `public` tables use `WITH (security_invoker = true)`; otherwise they bypass RLS.
- The secret / service role key bypasses RLS: server-only, never `NEXT_PUBLIC_*`, and adding one needs the user's approval (see `supabase-auth.md`).
- Never use `user_metadata` / `raw_user_meta_data` in a policy or an authorization decision: the user can edit it.

## Tests

- `authorize()`, every policy and every grant trigger have a `*.db.test.ts`: allowed and refused for each role, out-of-scope rows hidden, a user cannot change their own role, grants or `status`, a grant above the caller's permissions or scope is refused, the last super admin cannot be removed, super-admin-only permissions cannot be granted, `anon` cannot execute the helpers.
