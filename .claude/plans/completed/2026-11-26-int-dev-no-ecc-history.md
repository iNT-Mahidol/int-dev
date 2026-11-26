# int-dev no-ECC: finished story bodies

Moved verbatim from `.claude/plans/2026-11-26-int-dev-no-ecc.plan.md`.

- [x] **S1 Standard part 1: principles, cycle, steps, sizes, gates** (M)
  - Rewrite `source/10` :1-115:
    - Drop principle 5 and the ECC-per-phase table.
    - Write the 5 steps + S/M/L + Gate 1/Gate 2/merge.
    - Add test-first per kind of work (a generic table; stacks refine it).
    - Rewrite Build (:81-87) without ck.
    - Replace Maintain §6 (:109-114) with a 3-line version (lessons + two-mistakes rule, detailed in S16).
  - Done when: these lines have no `ecc`/`ck` and the cycle table names the 5 steps.
  - Check: `sed -n 1,130p source/10-claude-project-standard.md | grep -ci 'ecc\|/ck'` → 0.

- [x] **S2 Standard part 2: quality gate, layout, install, continuity, subagents, tokens** (M)
  - Rewrite `source/10` :116-end:
    - Remove the ECC-hook row, `rules/ecc/` in the tree, the ECC install steps, "Plugin ที่ซ้อนกับ ECC" and the ck section.
    - Add: plan-as-hand-off, compaction list, the subagent section (areas 4–5), the token-rules split with `~/.claude/CLAUDE.md`, the Writer/Reviewer line using `int:reviewer`, and the metric without `instinct-status`.
    - End with a 2-line "ประวัติ" note saying ECC was removed in 0.4.0.
  - Done when: whole-file grep shows ECC only in that note.
  - Check: `grep -ni 'ecc\|/ck' source/10-claude-project-standard.md` → only the ประวัติ lines; `wc -c` < 30 KB.

- [x] **S3 rules/int.md + rules/agents.md** (M)
  - Rewrite `templates/base/.claude/rules/int.md` from S1–S2:
    - Gates, the 5 steps, sizes without `/ecc:*`, plan format + story line format + ticking.
    - Keep "รูปแบบการถาม" and "คนเขียนทีละคน".
    - Keep "ผลจาก subagent", pointing to `agents.md`.
    - In the Corporate Identity rules, drop the `design-quality.md` line.
  - `git rm` `ecc-agents.md`. Add `rules/agents.md` (when-table + model/effort rubric), < 3 KB.
  - Check: `grep -rni 'ecc' plugins/int/templates` → 0; `wc -c` int.md < 7 KB.

- [x] **S4 Plugin agents** (M)
  - Add `plugins/int/agents/reviewer.md`:
    - tools Read, Grep, Glob, `Bash(git diff *)`, `Bash(git log *)`; no Edit/Write/Agent.
    - Brief text exactly as area 4.
    - Severity CRITICAL/HIGH/MEDIUM/LOW.
  - Add `security-reviewer.md` (same scope rules; trigger = diff touches auth/PII/external input/secrets/uploads).
  - Add `screenshot-verdict.md` (Read on images only; returns one line per page/viewport). The main session never Reads `.png`.
  - Check: `claude plugin validate --strict plugins/int` green; `grep -L '^model:' plugins/int/agents/*.md` → empty.

- [x] **S5 Base templates: settings, CLAUDE.md, AGENTS.md, plans** (S)
  - settings.json per area 2.
  - CLAUDE.md:
    - `@AGENTS.md`
    - Subagents (point to `rules/agents.md`)
    - Session: plan = hand-off, the compaction list, `BLOCKED:`
    - < 1.2 KB
  - AGENTS.md: drop the `ecc:` header line; Workflow points to `rules/int.md` + the tick rule.
  - Add `.claude/plans/completed/.gitkeep`.
  - Check: `jq -e '.enabledPlugins|has("ecc@ecc")|not' plugins/int/templates/base/.claude/settings.json`; `jq -r '.permissions.deny[]' … | grep -c 'Edit\|Write'` ≥ 6; `wc -c` CLAUDE.md < 1200.

- [x] **S6 /int:init without ECC** (M)
  - Delete §5 and every `ECC`/`ECC_VERSION` mention (:16, :58-85, :126-127).
  - Drop summary steps 4–5 (:192-193).
  - Copy `templates/base/.claude/plans/completed/`.
  - The agents come with the plugin, so nothing is copied for them.
  - Check: validate green; grep `ecc` in init SKILL → 0. Dry run:
    - `mkdir -p ~/.hermes/cache/scratch/int-init-m1 && cd $_ && git init -q && echo '{"name":"x","dependencies":{"next":"15"}}' > package.json`
    - `timeout 600 claude -p --plugin-dir /home/patipat/Projects/int-dev/plugins/int --permission-mode acceptEdits "/int:init stack=nextjs design=int — use the suggested Check/Test/Build defaults"`
    - Then `test ! -e .claude/rules/ecc && ! grep -rqi ecc .claude CLAUDE.md AGENTS.md`.

- [x] **S7 /int:doctor without ECC + new checks** (M)
  - Required files: replace `ecc-agents.md` with `agents.md`.
  - Replace §3 with "ECC leftovers" (❌ each):
    - `.claude/rules/ecc/`
    - `enabledPlugins["ecc@ecc"]`, `extraKnownMarketplaces.ecc`, `env.ECC_HOOK_PROFILE`
    - hook commands containing `ck-` or `ecc`
    - `ecc`/`/ck` lines in CLAUDE.md/AGENTS.md (show `file:line`, max 10)
    - fix = "see the migration proposal" (filled in S15)
  - Keep the superpowers check per Gate 1 Q1.
  - Delete §6 design-quality.
  - Add: plan files over 40 KB ⚠️; CLAUDE.md over 2 KB / AGENTS.md over 8 KB ⚠️; ticked stories not in `- [x] **<ID>` form ⚠️.
  - Allowed-tools: add `Bash(wc *)` and `Bash(grep *)`.
  - Check: validate green. Run doctor (`claude -p --plugin-dir …`) in the S6 scratch dir (no ECC ❌) and in a scratch copy `cp -R ~/projects/int-system-template/{.claude,CLAUDE.md,AGENTS.md}` (lists the ECC leftovers). Never run it inside the real repo.

- [x] **S8 Housekeeping M1: OPEN-QUESTIONS, README, CLAUDE.md, version** (S)
  - Fix `source/21-rules-nextjs/nextjs.md:4` first (drop the `rules/ecc/` line), then re-copy to the template.
  - OPEN-QUESTIONS:
    - close: #1, #2, #6, #7, #8, #10, #11, #12, #13
    - rewrite: #9 (per-stack allow, M2), #14 (lefthook per stack), #15 (grep allowlist = doctor/init migrate sections, `source/10` ประวัติ, CHANGELOG, `int-dev-source-2026-11-09/`)
    - keep: #3, #4, #5, #16, #17
    - Closed rows move to a "ปิดแล้ว" table with a one-line reason.
  - README without ECC/ck.
  - Repo `CLAUDE.md:22` becomes: "Do not add hooks or commands; agents only when a standard rule needs them."
  - Bump `plugin.json` to 0.4.0 + a CHANGELOG entry.
  - Check: validate both; `diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack` empty; `grep -rnIi 'ecc\|/ck\b' --exclude-dir=.git . | grep -v -e CHANGELOG -e OPEN-QUESTIONS -e int-dev-source- -e skills/doctor -e skills/init` → only `source/10` ประวัติ.

- [x] **S18 M1 review fixes** (S)
  - doctor §3 hook regex `ck-|ecc` → word-bounded (`\bck-|\becc\b`) so `check-types` is not flagged.
  - doctor §3 also flags a leftover `.claude/rules/ecc-agents.md` (repos init'ed with 0.3.0).
  - `CHANGELOG.md` 0.4.0: drop the denies that already existed in 0.3.0.
  - `rules/agents.md:8,11`: split run-on sentences so each rule reads alone.
  - Remove `Write(./.env)`, `Write(./.env.*)`, `Write(./secrets/**)` from `source/10` and the template (Edit rules cover every file-edit tool); keep Read and Edit denies. Keep `Read(./.env.*)` even though it shadows the `.env.example` allow; note in OPEN-QUESTIONS.
  - `int.md` ≤ 7000 bytes.
  - Decided by แอมมี่ (technical). Check: validate both; `wc -c` int.md ≤ 7000; `jq -e` settings.

- [x] **S9 Base lift + nextjs gains data-model** (M)
  - `source/20-rules-base/ux-writing.md` comes from `int-system-template/.claude/rules/stack/ux-writing.md`, minus Next.js specifics, plus "never invent intro/help/marketing text; use the approved copy or leave it empty and ask".
  - `source/21-rules-nextjs/data-model.md` comes from int-system-template.
  - Copy both to the templates.
  - Doctor §7 compares every file in the stack folder (drop the hard-coded "8 files").
  - Check: `diff -r` per source↔template pair; validate.

- [x] **S10 supabase add-on** (M)
  - `source/22-rules-supabase/`:
    - `supabase-auth.md` (clients, keys, cookies, RLS, local Docker)
    - `data-access.md` (owner connection bypasses RLS; supabase-js only for auth/role tables)
    - `rbac.md` (check permissions, not role names)
  - All taken from INT-Gateway with project names removed.
  - init: `addon=supabase` (detected from `@supabase/supabase-js`), installed into `.claude/rules/stack/supabase/`.
  - Check: diff -r; dry run in scratch with a supabase package.json → files present.

- [x] **S11 wordpress + wp-theme stacks** (M)
  - `source/23-rules-wordpress/` holds wordpress (escaping, i18n, `get_template_part` args), accessibility (WCAG 2.2 P0) and testing (PHPUnit + Brain Monkey, Playwright, 3 viewports 1440/768/390).
  - `source/24-rules-wp-theme/` holds scss-bootstrap.
  - Sources: INT-Classic-Theme-WP `.claude/rules/`, with ECC lines removed (e.g. `rules/wordpress.md:16`).
  - Stack defaults: Check `composer checkpoint`, Test `pnpm e2e:quiet`, Build `pnpm build`; lefthook without eslint; allow `Bash(composer *)`.
  - Check: diff -r; scratch dry run with `style.css` `Theme Name: x` → stack wp-theme detected.

- [x] **S12 wp-plugin stack** (M)
  - `source/25-rules-wp-plugin/`:
    - `security-pii.md`: ABSPATH guard, nonce + `current_user_can`, REST `permission_callback`, `$wpdb->prepare` with `%i`, column allowlist, PII never in `error_log`, hashed IPs, uninstall deletes data only behind opt-in
    - `email.md`: Mailpit in tests, no secrets in logs
  - Sources: int-forms + int-registration.
  - Uses the wordpress layer from S11.
  - Check: diff -r; scratch with `Plugin Name: x` → wp-plugin.

- [x] **S13 event-landing stack** (M)
  - `source/26-rules-event-landing/`: i18n (TH+EN in the same change, BE/CE dates, never guess titles), wordpress-export (one CSS + one IIFE JS, `BASE_URL`), content-source (every fact traceable to the brief, no lorem), no-forms (smoke test asserts no form/fetch).
  - Source: mahidol-longevity-frontier-2027, with event names removed.
  - Check: diff -r; scratch with `astro.config.mjs` → event-landing.

- [x] **S14 init detection + per-stack defaults, doctor wrong-stack** (M)
  - init: detect per area 7 and confirm with one AskUserQuestion. `stack=` accepts `nextjs|wp-theme|wp-plugin|event-landing|none` + `addon=supabase`. Defaults (Check/Test/Build, lefthook globs, `permissions.allow`) come from `templates/stacks/<s>/stack.json`, merged into settings with `jq`.
  - doctor: ⚠️ when the detected type ≠ `stack:` in AGENTS.md.
  - Check: validate; 5 scratch dry runs (one per type) each print the right stack in AGENTS.md; `jq -e` that settings.json is valid in each.

- [x] **S15 Safe migration for existing ECC repos** (L)
  - doctor: a "Migration proposal" block (read-only) listing exact actions:
    - `git rm -r .claude/rules/ecc`
    - settings keys to remove
    - hook entries and files (`ck-*`, `ecc`)
    - CLAUDE.md/AGENTS.md lines (`file:line`)
    - `ecc-agents.md` → `agents.md`
    - project-owned rules that mention ECC (listed, not auto-edited)
  - init `migrate`: refuses on `main` (asks the human to create `chore/int-no-ecc` first), applies each action with diff + ask, never deletes non-ECC files, ends with the doctor table.
  - Check: on scratch **copies** (`cp -a`) of int-system-template and INT-Gateway: doctor → proposal; `init migrate` → afterwards doctor shows 0 ECC ❌ and `git -C <copy> status` lists only expected paths. Real repos untouched (`git -C <real> status --porcelain` unchanged before/after).

- [x] **S16 Maintain: lessons** (S)
  - `templates/docs/lessons/README.md` (format per area 8, ≤ 15 lines).
  - `source/10` §6 expanded.
  - Add the two-mistakes rule to `rules/int.md` as Gate 1 Q3 decides.
  - Check: validate; grep `learn\|evolve\|refactor-clean` → 0 outside history.

- [x] **S17 Housekeeping M2** (S)
  - Add a stacks table to README.
  - Update OPEN-QUESTIONS #9, #14.
  - Bump `plugin.json` to 0.5.0 + CHANGELOG.
  - Repo `CLAUDE.md` Verify: one `diff -r` line per stack.
  - Check: validate both; every `diff -r` empty; the plan file is slimmed (finished bodies → `.claude/plans/completed/2026-11-26-int-dev-no-ecc-history.md`).
