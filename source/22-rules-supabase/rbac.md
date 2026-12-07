---
paths:
  - "**/src/lib/auth/**"
  - "**/src/**/accounts/**"
  - "**/supabase/migrations/**"
---
# RBAC (permissions and roles)

- **Check permissions, never role names.** No new `role === '…'`, `roles.includes(…)` or `role in (…)` in TS or SQL. The only exception is the super admin helper (`isSuperAdmin` / `public.account_is_super_admin()`).
- **Permissions live in code, roles live in data.** Permission codes are declared only in one `PERMISSIONS` list in the accounts feature. Roles are rows of `public.<role_def>`; their grants are rows of `public.<role_grant>` (the full set, not overrides). A grant map in code is seed and demo data only.
- Never put a role list in an enum or a check constraint. The account's `role_key` (FK to `public.<role_def>`) is the truth.
- **SQL asks `public.authorize('<permission>')`** in RLS and helper functions (`security definer`, `search_path = ''`).
- **Deny by default.** No grant row = no permission; a failed permission read = refuse; unknown permission codes from the database are ignored. Super-admin-only permissions (e.g. managing users, granting super admin) always come from code, never from rows, and a database check forbids them in `public.<role_grant>`. Sensitive permissions are normal grant rows that the UI warns about.
- **A new permission** = add to `PERMISSIONS`, use it in a gate/guard/`can*`, seed grants with an idempotent migration (`on conflict do nothing`), update the matrix test and the docs, in the same commit. **A new role needs no code**: the super admin creates it in the roles screen. If a task asks you to add a role in code or a migration, stop and point to this rule.
- Gates and guards take the permission they require, not a list of roles. Hiding a button is not protection: the gate checks again.
- Role keys never change (labels can); a role in use by an account or invite is deactivated, never deleted. Every role, grant and account-role change is written to `audit_log` by a trigger.
- Tests: matrix snapshot and refusal cases for the permission rules, every gate refuses, `authorize()` and RLS in `*.db.test.ts`.
