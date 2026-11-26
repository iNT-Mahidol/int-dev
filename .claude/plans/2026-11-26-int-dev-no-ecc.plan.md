# int-dev: remove ECC and adopt the house workflow
- [x] **PLAN** plan + Gate 1 questions written

สถานะ: approved · ขนาด: L · อนุมัติโดย: หม่อน (ผ่านแอมมี่) 26 Nov 2026 · ผู้ขอยืนยัน: หม่อน · Task: kanban t_9b4a6b61

## Overview

หม่อน (PO): "ฉันมี claude plugin project ชื่อว่า int-dev อยากปรับปรุงใหม่ ใช้วิธีการที่คุยกับแอมมี่มา มีเรื่องอะไรบ้างที่ต้องปรับปรุงจากเดิมที่ใช้ ecc" = "Rework int-dev using the way of working Ammy and I agreed; what must change compared with the old ECC-based version." He approved 9 areas ("โอเค"), and on 25 Nov: "เอา ECC ออกเลย" = "Remove ECC completely".

Target: plugin `int` stops installing, copying or depending on ECC (Everything Claude Code) and ck. It encodes the house workflow instead:
- 5 steps: Plan → TDD → Review → Verify → Commit.
- Sizes S/M/L.
- Gate 1 after the plan. Gate 2 after review and verify. Merge only when the PO says "merge".
- Plan file as the hand-off, with lean subagents and token rules.
- 4 project types.

Every story keeps `claude plugin validate --strict plugins/int` green.

Branch: `feat/int-no-ecc` in this folder. No worktree, no push, no merge (merge on หม่อน's "merge" only).

## Current state (what is ECC-bound)

| File | ECC / ck coupling |
| --- | --- |
| `source/10-claude-project-standard.md` | 71 lines. Principle 5 "ใช้ของ ECC ก่อนเสมอ" (:11). ECC-per-phase table (:32-43). ck in Build (:83, :85). Maintain via `/ecc:learn`/`evolve`/`refactor-clean` (:111-114). `ECC_HOOK_PROFILE` quality gate (:124). Folder tree `rules/ecc/` (:166-180). Install steps with marketplace/plugin/ck hook (:206-231). "Plugin ที่ซ้อนกับ ECC" (:233-241). ck section (:243-254). Agent/token section built on ECC reviewers (:323-372). Writer/Reviewer `/ecc:code-review` (:395). Metric `/ecc:instinct-status` (:416). References (:428-430). |
| `source/21-rules-nextjs/nextjs.md:4` | "กฎใน .claude/rules/stack/ ชนะ .claude/rules/ecc/" (copied to the template) |
| `plugins/int/templates/base/.claude/settings.json:3,7,11` | `ecc` marketplace, `ecc@ecc: true`, `env.ECC_HOOK_PROFILE`. The deny list has Read only for `.env*`; Edit/Write are missing (OPEN-QUESTIONS #8). |
| `plugins/int/templates/base/.claude/rules/int.md:3,29,30,36,38,51,61` | "use ECC first". The size table uses `/ecc:plan` and `/ecc:code-review`. Reviewers are ECC agents. |
| `plugins/int/templates/base/.claude/rules/ecc-agents.md` | The whole file: an ECC agent/effort table. |
| `plugins/int/templates/base/CLAUDE.md:9` | `/ecc:ck resume` / `/ecc:ck save` |
| `plugins/int/templates/base/AGENTS.md:4` | `ecc: {{ECC_VERSION}}` |
| `plugins/int/skills/init/SKILL.md:16,58-85,126-127,192-193` | `$ECC` path var. §5 copies ECC rules from `installed_plugins.json`. `ECC_VERSION` placeholder. Summary steps `/ecc:ck init` and "check `ecc@ecc` is on". |
| `plugins/int/skills/doctor/SKILL.md:27,42-52,70` | Requires `ecc-agents.md`. §3 requires `ecc@ecc` on and installed and `ECC_HOOK_PROFILE`. §6 `rules/ecc/web/design-quality.md`. |
| `README.md:5,14,24,36,37`, `CLAUDE.md:22`, `OPEN-QUESTIONS.md` #7 #13 #15 | ECC wording and rules |

The plugin supports only `stack=nextjs|none`. It lacks the `data-model.md` and `ux-writing.md` that `int-system-template` has. It has no WordPress or Astro stacks.

Repos already on ECC that need migrating:
- `int-system-template`: vendored `rules/ecc/` (26 files), `ecc@ecc`, `ECC_HOOK_PROFILE`, ECC lines in `rules/int.md`/`CLAUDE.md`/`AGENTS.md`.
- `INT-Flow`: `rules/ecc`, `int-overrides.md`, `ck-after-commit` hook, 27 ECC lines in CLAUDE.md.
- `INT-Gateway`: `rules/ecc`, `ecc-agents.md`, `VENDORED.md`, `ck/`, ECC lines in AGENTS.md/CLAUDE.md.
- `ra-tracking-nextjs`: a near-full ECC install under `.claude/` (210 files, `ecc/install-state.json`, commands, agents, skills).

## Target structure

```
source/                                  # source of truth; change first, then copy
  10-claude-project-standard.md          # rewritten: 5 steps, S/M/L, Gates, no ECC
  20-rules-base/ux-writing.md            # stack-neutral, lifted from int-system-template
  21-rules-nextjs/  (+ data-model.md)
  22-rules-supabase/                     # add-on to nextjs: supabase-auth, data-access, rbac
  23-rules-wordpress/                    # shared by wp-theme and wp-plugin: wordpress, accessibility, testing
  24-rules-wp-theme/                     # scss-bootstrap, template parts
  25-rules-wp-plugin/                    # security-pii, email
  26-rules-event-landing/                # i18n, wordpress-export, content-source, no-forms
plugins/int/
  .claude-plugin/plugin.json             # 0.4.0 after M1, 0.5.0 after M2
  agents/reviewer.md                     # lean diff-scoped reviewer (read-only)
  agents/security-reviewer.md            # only for auth/PII/external input
  agents/screenshot-verdict.md           # opens images, returns a text verdict
  skills/init/SKILL.md                   # no ECC; detects the project type; `migrate` mode
  skills/doctor/SKILL.md                 # no ECC checks; flags ECC leftovers, sizes, wrong stack
  templates/base/
    CLAUDE.md                            # short: @AGENTS.md + Session/compaction
    AGENTS.md                            # header (int-dev/stack/design) + Commands + Workflow + Things Claude gets wrong
    .claude/settings.json                # no ECC; deny Read/Edit/Write .env* + secrets
    .claude/rules/int.md                 # 5 steps, sizes, gates, plan format, questions, single writer
    .claude/rules/agents.md              # replaces ecc-agents.md: which subagent, when, model/effort
    .claude/rules/ux-writing.md
    .claude/plans/completed/.gitkeep
  templates/docs/lessons/README.md       # lesson format + "two mistakes → rule"
  templates/stacks/{nextjs,supabase,wordpress,wp-theme,wp-plugin,event-landing}/
```

## Decisions per area (applied by the stories)

1. **Standard.** Principle 5 becomes "each project keeps only its own standards and follows Claude Code best practice".
   - Steps: Plan → TDD → Review → Verify → Commit.
   - Size S: no plan file, no review, Verify only.
   - Size M: a plan in chat or a file, Gate 1, one review at the end.
   - Size L: a plan file, Gate 1, one milestone per session, one review per milestone.
   - Gate 1 = PO approves the plan. Gate 2 = PO reads the review findings and the real check output. Commit per story on the branch; merge only on "merge". The release rules stay as they are (:97-107).
   - Test-first per kind of work, as a table in each stack rule (pattern from INT-Classic-Theme-WP AGENTS.md §1).
2. **settings.json.**
   - Remove `extraKnownMarketplaces.ecc`, `enabledPlugins["ecc@ecc"]` and `env`.
   - Add `Edit(./.env)`, `Edit(./.env.*)`, `Write(./.env)`, `Write(./.env.*)`, `Edit(./secrets/**)`, `Write(./secrets/**)`.
   - Allow `Read(./.env.example)`.
   - Per-stack `allow` lists come in M2.
3. **Continuity.** No ck: the plan file in the repo is the hand-off, and 1 milestone = 1 fresh session.
   - Story lines: `- [ ] **S1 <title>**` (the sync matches `^\s*- \[x\] \*\*<ID>\b`).
   - Tick a story right after its commit, with the story id in the commit subject.
   - On compaction keep: the plan path, the current story id, the changed files, the check command and its last result.
4. **Subagents.** Plugin agents (`int:reviewer`, `int:security-reviewer`, `int:screenshot-verdict`) carry `model` in their frontmatter.
   - The reviewer is read-only. It reads only the story's plan section (`grep -n`) plus `git diff <base>...HEAD`, never re-runs checks the brief quotes green, and reports findings only, under 400 words, each with `file:line`, keeping its severity levels.
   - `rules/agents.md` holds the when-table and the model/effort rubric, in short form from `model-effort-rubric.md`.
   - Stack reviewers (e.g. wp-reviewer) stay project-owned.
5. **Tokens.** The plugin carries only rules tied to repo artifacts:
   - plan slimming (`completed/<plan>-history.md`, < 40 KB)
   - CLAUDE.md < 2 KB, AGENTS.md < 8 KB (doctor warns)
   - a one-call quiet check per stack (`checkpoint`)
   - read `.env.example`, never `.env`
   - cite commits only from real `git log --oneline`
   - on a denied command write `BLOCKED: <reason>` and stop

   Session habits stay in `~/.claude/CLAUDE.md` and are not copied: batch shell work, `grep -n` before reading, full e2e once per milestone. The standard names that file once.
6. **Stacks.** Lift only what 3+ repos share into base: secret denies, git-safety denies, the plan location, TDD and "fix code, not the test", quoting real output, Thai UX copy, and "never invent intro/help text". Everything else stays in its stack.
7. **init/doctor.**
   - init detects the type:
     - `next` in package.json → nextjs
     - `@supabase/supabase-js` → + supabase
     - `style.css` with `Theme Name:` → wp-theme
     - a PHP file with `Plugin Name:` → wp-plugin
     - `astro.config.*` → event-landing
   - init confirms the type with one question.
   - doctor flags:
     - ECC leftovers
     - a plan over 40 KB, CLAUDE.md over 2 KB, AGENTS.md over 8 KB
     - a stack that doesn't match the detection
     - story lines in the wrong format
   - Migration: doctor stays read-only and prints a proposal. `/int:init migrate` applies it on a branch the human created, using init's existing per-file diff + ask.
8. **Maintain.**
   - `docs/lessons/<YYYY-MM-DD>-<slug>.md`: what happened, cause, fix, the rule if any.
   - The same mistake twice → a one-line rule under `## Things Claude gets wrong`.
   - Monthly dead-code cleanup becomes an ordinary S/M plan.
9. **Housekeeping.** OPEN-QUESTIONS disposition is in S8. Bump to 0.4.0 + CHANGELOG at the end of M1, 0.5.0 at the end of M2.

## Milestone M1: remove ECC, encode the workflow (areas 1–5, 7 ECC parts, 9)

Session: one fresh session, opus/high (plan/standard override in the rubric). Review once at the end of M1 with `int:reviewer` scope = M1 diff.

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
- [ ] **G2-M1** Gate 2: หม่อน reads the reviewer findings + quoted check output.

## Milestone M2: project types, migration, maintain (areas 6, 7 migration, 8)

Session: one fresh session after the M1 merge (or after a Gate 2 approval to continue on the branch). Opus/high for S10, S12, S15 (auth/PII/migration); sonnet/high for the rest. Split the brief if the tiers differ. Review once at the end.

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
- [ ] **S10 supabase add-on** (M)
  - `source/22-rules-supabase/`:
    - `supabase-auth.md` (clients, keys, cookies, RLS, local Docker)
    - `data-access.md` (owner connection bypasses RLS; supabase-js only for auth/role tables)
    - `rbac.md` (check permissions, not role names)
  - All taken from INT-Gateway with project names removed.
  - init: `addon=supabase` (detected from `@supabase/supabase-js`), installed into `.claude/rules/stack/supabase/`.
  - Check: diff -r; dry run in scratch with a supabase package.json → files present.
- [ ] **S11 wordpress + wp-theme stacks** (M)
  - `source/23-rules-wordpress/` holds wordpress (escaping, i18n, `get_template_part` args), accessibility (WCAG 2.2 P0) and testing (PHPUnit + Brain Monkey, Playwright, 3 viewports 1440/768/390).
  - `source/24-rules-wp-theme/` holds scss-bootstrap.
  - Sources: INT-Classic-Theme-WP `.claude/rules/`, with ECC lines removed (e.g. `rules/wordpress.md:16`).
  - Stack defaults: Check `composer checkpoint`, Test `pnpm e2e:quiet`, Build `pnpm build`; lefthook without eslint; allow `Bash(composer *)`.
  - Check: diff -r; scratch dry run with `style.css` `Theme Name: x` → stack wp-theme detected.
- [ ] **S12 wp-plugin stack** (M)
  - `source/25-rules-wp-plugin/`:
    - `security-pii.md`: ABSPATH guard, nonce + `current_user_can`, REST `permission_callback`, `$wpdb->prepare` with `%i`, column allowlist, PII never in `error_log`, hashed IPs, uninstall deletes data only behind opt-in
    - `email.md`: Mailpit in tests, no secrets in logs
  - Sources: int-forms + int-registration.
  - Uses the wordpress layer from S11.
  - Check: diff -r; scratch with `Plugin Name: x` → wp-plugin.
- [ ] **S13 event-landing stack** (M)
  - `source/26-rules-event-landing/`: i18n (TH+EN in the same change, BE/CE dates, never guess titles), wordpress-export (one CSS + one IIFE JS, `BASE_URL`), content-source (every fact traceable to the brief, no lorem), no-forms (smoke test asserts no form/fetch).
  - Source: mahidol-longevity-frontier-2027, with event names removed.
  - Check: diff -r; scratch with `astro.config.mjs` → event-landing.
- [ ] **S14 init detection + per-stack defaults, doctor wrong-stack** (M)
  - init: detect per area 7 and confirm with one AskUserQuestion. `stack=` accepts `nextjs|wp-theme|wp-plugin|event-landing|none` + `addon=supabase`. Defaults (Check/Test/Build, lefthook globs, `permissions.allow`) come from `templates/stacks/<s>/stack.json`, merged into settings with `jq`.
  - doctor: ⚠️ when the detected type ≠ `stack:` in AGENTS.md.
  - Check: validate; 5 scratch dry runs (one per type) each print the right stack in AGENTS.md; `jq -e` that settings.json is valid in each.
- [ ] **S15 Safe migration for existing ECC repos** (L)
  - doctor: a "Migration proposal" block (read-only) listing exact actions:
    - `git rm -r .claude/rules/ecc`
    - settings keys to remove
    - hook entries and files (`ck-*`, `ecc`)
    - CLAUDE.md/AGENTS.md lines (`file:line`)
    - `ecc-agents.md` → `agents.md`
    - project-owned rules that mention ECC (listed, not auto-edited)
  - init `migrate`: refuses on `main` (asks the human to create `chore/int-no-ecc` first), applies each action with diff + ask, never deletes non-ECC files, ends with the doctor table.
  - Check: on scratch **copies** (`cp -a`) of int-system-template and INT-Gateway: doctor → proposal; `init migrate` → afterwards doctor shows 0 ECC ❌ and `git -C <copy> status` lists only expected paths. Real repos untouched (`git -C <real> status --porcelain` unchanged before/after).
- [ ] **S16 Maintain: lessons** (S)
  - `templates/docs/lessons/README.md` (format per area 8, ≤ 15 lines).
  - `source/10` §6 expanded.
  - Add the two-mistakes rule to `rules/int.md` as Gate 1 Q3 decides.
  - Check: validate; grep `learn\|evolve\|refactor-clean` → 0 outside history.
- [ ] **S17 Housekeeping M2** (S)
  - Add a stacks table to README.
  - Update OPEN-QUESTIONS #9, #14.
  - Bump `plugin.json` to 0.5.0 + CHANGELOG.
  - Repo `CLAUDE.md` Verify: one `diff -r` line per stack.
  - Check: validate both; every `diff -r` empty; the plan file is slimmed (finished bodies → `.claude/plans/completed/2026-11-26-int-dev-no-ecc-history.md`).
- [ ] **G2-M2** Gate 2: หม่อน reads the findings + the dry-run output; then "merge".

## ตัดสินใจเอง (technical, decided)

- Agents ship as plugin agents (`plugins/int/agents/`). They update with the plugin, with no copies to drift and no doctor diff needed.
- No hooks in the plugin. Deny list + lefthook are enough, which keeps ECC-style hook sprawl out. Project hooks such as bash-guard stay project-owned.
- WordPress uses a shared `wordpress` layer + `wp-theme`/`wp-plugin` overlays, so the core rules aren't duplicated.
- Supabase is an add-on to nextjs, not a separate stack.
- Migration = doctor proposes (read-only), `init migrate` applies on a human-made branch, and the per-file ask is reused from init.
- Versions: 0.4.0 (M1), 0.5.0 (M2). Pre-1.0 semver allows breaking minors.
- Size limits warned by doctor: plan 40 KB, CLAUDE.md 2 KB, AGENTS.md 8 KB.
- Story ids S1…S17 belong to this plan's file; the sync matches per plan path.
- `int-dev-source-2026-11-09/` stays as history; grep excludes it.

## Gate 1 questions (สำหรับหม่อน)

1. **โปรเจกต์ INT ควรเปิด plugin อะไรได้บ้าง** (ตอนนี้ปิด superpowers เพราะเคยชนกับ ECC)
   - A (แนะนำ) เปิดแค่ `int` และยังปิด superpowers ไว้ เพราะ superpowers มีขั้นตอนวางแผน/เทส/รีวิวของมันเอง จะแย่งกับ 5 ขั้นของเรา ข้อเสียคือคนที่ชอบ superpowers ต้องเปิดเองในเครื่อง
   - B เปิดแค่ `int` ไม่ยุ่งกับ plugin อื่น ให้แต่ละคนเลือกเอง ง่ายกว่า แต่ Claude อาจหยิบขั้นตอนของ plugin อื่นมาใช้
2. **ย้ายโปรเจกต์เดิมที่ใช้ ECC รอบนี้กี่ตัว**
   - A (แนะนำ) รอบนี้สร้างเครื่องมือย้าย แล้วลองจริงกับ int-system-template ตัวเดียว ส่วน INT-Flow, INT-Gateway, ra-tracking ทำทีละตัวคนละการ์ด ช้ากว่า แต่ถ้าพลาดจะเสียหายแค่ตัวเดียว
   - B ย้ายทั้ง 4 ตัวใน M2 เลย เร็วกว่า แต่ M2 ใหญ่เกิน 1 session และเสี่ยงพร้อมกันหลายระบบ
3. **กฎ "ผิดซ้ำสองครั้ง" ใครเป็นคนเพิ่ม**
   - A (แนะนำ) Claude เขียนกฎหนึ่งบรรทัดมาเสนอในรายงานท้ายงาน หม่อนตอบโอเคแล้วค่อยเพิ่ม AGENTS.md จะสั้นและมีแต่กฎที่หม่อนเห็นด้วย ข้อเสียคือหม่อนต้องตอบเพิ่มหนึ่งครั้ง
   - B Claude เพิ่มเองเลยแล้วบอกใน commit เร็วกว่า แต่ไฟล์อาจยาวขึ้นเรื่อยๆ
4. **เกณฑ์ test coverage**
   - A (แนะนำ) โค้ดที่แก้ต้องมี test ครอบ 80% ถ้าวัดไม่ได้ (เช่นงาน SCSS หรือข้อความ) ให้เขียนว่า "ไม่ได้วัด" พร้อมเหตุผล ตรงกับที่ theme ใช้อยู่ ไม่มีเทสหลอก
   - B ทั้งโปรเจกต์ต้องได้ 80% เสมอ เข้มกว่า แต่บังคับโปรเจกต์เก่าที่ coverage ต่ำให้เขียนเทสย้อนหลัง
5. **ถ้าไม่แน่ใจว่างานขนาด S, M หรือ L** (กฎเดิม 2 ที่ขัดกัน: int-dev บอกให้ถาม ส่วน theme บอกให้เลือกขนาดใหญ่กว่า)
   - A (แนะนำ) Claude เลือกขนาดที่ใหญ่กว่า แล้วเขียนเหตุผลบรรทัดเดียวใน plan หม่อนไม่ต้องตอบเพิ่ม แต่เปลือง token กับรีวิวมากขึ้นเล็กน้อย
   - B ถามหม่อนทุกครั้ง ได้ขนาดตรงใจ แต่งานต้องรอคำตอบ
6. **ภาษาของไฟล์กฎที่ส่งให้โปรเจกต์** (ตอนนี้เป็นไทย)
   - A (แนะนำ) คงภาษาไทยไว้ ทีมอ่านและแก้เองได้ ข้อเสียคือภาษาไทยใช้ token มากกว่าอังกฤษ แต่ไฟล์กฎสั้นจึงต่างไม่มาก
   - B เปลี่ยนไฟล์ที่ Claude อ่าน (rules, agents) เป็นอังกฤษ ส่วนเอกสารสำหรับคนเป็นไทย ประหยัด token กว่า แต่มีสองภาษาให้ดูแล

### คำตอบ Gate 1 (หม่อน ผ่านแอมมี่, 26 Nov 2026)

1. "A เปิดแค่ int และปิด superpowers ไว้" = templates enable only `int`; keep `superpowers@claude-plugins-official: false`; doctor keeps the superpowers check.
2. "ตามแนะนำข้อที่เหลือทั้งหมด" (ข้อ 2–6 = A ทั้งหมด) = the migration tool is built in M2 and tried only on scratch copies; the real int-system-template migration is a separate later card (not in this plan). INT-Flow, INT-Gateway, ra-tracking later, one card each.
3. A = "two mistakes" rule: Claude proposes a one-line rule in its final report; it is added only after หม่อน says OK.
4. A = changed code must reach 80% coverage; where it can't be measured (SCSS, copy) write "ไม่ได้วัด" + reason.
5. A = unsure between S/M/L → pick the bigger size and write a one-line reason in the plan.
6. A = rule files shipped to projects stay in Thai.
