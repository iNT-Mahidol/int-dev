# int-dev: no ECC anywhere + tools per SDLC phase

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2026-12-06 · ผู้ขอยืนยัน: หม่อน · Task: Orca task_0b07baa9f489

Size M: one domain (the plugin's standard text, templates and two skills). No app code, no data. Review once at the end. Session effort: medium.

## Intent

- **Problem.** On `main` (0.5.2), ECC is already gone from the templates. 0.4.0 removed `ecc@ecc`, `ECC_HOOK_PROFILE`, `/ecc:*`, `/ecc:ck`, `ecc-agents.md`, `{{ECC_VERSION}}` and `rules/ecc` (see `completed/2026-11-26-int-dev-no-ecc-history.md`). What is left of ECC is migration code only: `/int:doctor` §3 finds ECC leftovers, `/int:init migrate` removes them, and `merge-settings.sh` warns about them. The real gap is the tooling. The standard still turns superpowers **off** ("it competes with the 5 steps"). Review runs through two plugin agents (`int:reviewer`, `int:security-reviewer`) instead of the approved per-phase tools.
- **Outcome.** Every INT repo runs one tool set per SDLC phase (table below). superpowers is on, with its outputs pinned to INT paths and the INT plan header. Claude Code's `/code-review` and `/security-review` do the review. Only two self-written repo agents ship in `templates/base/.claude/agents/` (`db-reviewer`, `a11y-reviewer`); everything else is a Claude Code built-in. Subagent use follows the approved policy below. Nothing in `plugins/int` or `source/` tells anyone to install or use ECC.
- **Scope.** `source/10`, `source/21-rules-nextjs` (and the copied templates), `templates/base`, `plugins/int/agents`, `skills/init`, `skills/doctor`, `merge-settings.sh` + its test, README, OPEN-QUESTIONS, version + CHANGELOG. Out of scope: migrating the 5 local repos that still have `rules/ecc`, and the WordPress/Astro stack rules (ECC had no rules for them).

## Requirements: tools per phase (approved by หม่อน)

| Phase | Tool | Output |
| --- | --- | --- |
| Requirement | `superpowers:brainstorming` | `.claude/prds/<name>.prd.md` (not `docs/superpowers/specs/`) |
| Design | ADR + repo agent `a11y-reviewer` | `docs/adr/NNNN-*.md` |
| Plan (Gate 1) | `superpowers:writing-plans` | `.claude/plans/<YYYY-MM-DD>-<slug>.plan.md` with the INT header line (not `docs/superpowers/plans/`) |
| Build | `superpowers:test-driven-development`, `superpowers:systematic-debugging` | commits per story |
| Test/Review (Gate 2) | `/code-review` (checklist = `rules/int.md` "ข้อตรวจตอน review"), `/security-review`, repo agent `db-reviewer`, `superpowers:verification-before-completion` + verifier (built-in general-purpose subagent with a fixed brief, fresh context; an Orca worker when run in Orca) | findings + real command output |
| Deploy | `superpowers:finishing-a-development-branch` → PR; a human merges | PR |
| Maintain | no agent; Orca automation opens a new task → new plan | — |
| Session | `/ecc:ck` stays dropped (already gone since 0.4.0); the plan is the hand-off | — |

Kept as they are: the 5 steps, Gate 1/Gate 2/"merge", S/M/L, every ห้าม line in `int.md`, the `.env` deny list, `int:screenshot-verdict` (the token rule needs it), Explore.

## ตัดสินใจเอง (technical, decided)

- Keep the file name `.claude/rules/agents.md` and don't rename it to `sdlc-agents.md`. Every repo from 0.4.0 on already has it, so a rename would add a migration step to init/doctor for no gain.
- The two new agents go in `templates/base/.claude/agents/`. `cp -R templates/base/.` in init already copies them, so init needs no new step. `db-reviewer` ships to every stack and is called only when the diff touches schema, migrations or queries.
- superpowers skills that clash with INT rules are not used. `using-git-worktrees` breaks the no-worktree rule. `subagent-driven-development` and `dispatching-parallel-agents` break one-writer-per-repo. `requesting-code-review` would call an agent outside `agents.md`, so `/code-review` replaces it. `int.md` says so in one line. User rules beat skills, so a rule is enough and no config is needed.
- `merge-settings.sh` sets `superpowers@claude-plugins-official` to `true` and prints `WARN superpowers` when the project had `false`, the same way it already handles `int@int-dev`. Doctor shows ❌ when superpowers is not `true` and gives the fix text.
- Version 0.6.0 (minor), because superpowers flips and the agents change for every repo.

## Subagent policy (approved by หม่อน, 6 Dec 2026) → `rules/agents.md`

The task calls this file `sdlc-agents.md`; it stays `agents.md` (see decision above), the content below is what goes in it.

Principle: use a subagent when it reads a lot but returns little, or when a fresh, unbiased view is needed. Work that needs the conversation context or edits files continuously stays in the main session.

| Phase | Subagent |
| --- | --- |
| Requirement | none |
| Design | assess: architect (built-in Plan agent) for a structural decision / ADR; `a11y-reviewer` for a new screen |
| Plan | S no plan; M main session writes it; L Explore first |
| Build | none, except a broken build → build-error-resolver (built-in general-purpose with a fixed brief) |
| Review | every M/L, by `/code-review` (the reviewer is never the writer) |
| Specialist review | by diff: `/security-review` (auth/API/PII), `db-reviewer` (prisma / db-functions), `a11y-reviewer` (interactive UI) |
| Verify before Gate 2 | every M/L: verifier in a fresh context, checks against prd/plan with evidence (in Orca: a separate worker) |
| E2E | assess (L or touches a main flow): a subagent filters the log down to failures only |
| Deploy / Docs | none |
| Maintain | assess: read-only diagnosis |

| Size | Subagents |
| --- | --- |
| S | 0 (lefthook is enough) |
| M | reviewer + verifier (+ specialist when its condition matches) |
| L | Explore + reviewer + specialist + verifier + e2e |

Rules:
- No chained delegation: a subagent never calls another subagent.
- Result: ≤ 10 items, each with `file:line`, split Important / Nit; no pasted code or log.
- Brief: only the code + prd/plan; never the conclusion you want confirmed.
- Reviewer finds nothing → don't call a second one to re-check.
- Self-written agents kept to a minimum: `db-reviewer`, `a11y-reviewer`. Everything else uses `/code-review`, `/security-review` and built-in agents (Explore, Plan, general-purpose). Role names like architect / build-error-resolver / verifier are roles with a brief in `agents.md`, not agent files In `agents.md` they are written as plain roles (e.g. "แก้ build พัง"), never the ECC agent names, so the S21 grep (`database-reviewer|a11y-architect|tdd-guide|code-reviewer|build-error-resolver|…` over `source plugins/int/templates`) stays empty.
- `int:screenshot-verdict` stays (images only inside a subagent).

## ECC gap check (rules/common, typescript, react, web + hooks at ECC_HOOK_PROFILE=standard)

Add only these 4. INT stack rules and lefthook don't cover them today:

| # | Lost from ECC | Add to |
| --- | --- | --- |
| G1 | hook `config-protection`: blocks weakening lint, tsconfig or test config to get green | `int.md` ห้าม: "ห้ามลดความเข้มของ lint, tsconfig, coverage threshold หรือ check เพื่อให้ผ่าน" (all stacks) |
| G2 | react/security: XSS via `dangerouslySetInnerHTML`, `javascript:` URLs | `source/21-rules-nextjs/components.md`: one line |
| G3 | react/security: secrets in `NEXT_PUBLIC_*` (only the supabase add-on says this today) | `source/21-rules-nextjs/nextjs.md`: one line (secret stays server-side, never `NEXT_PUBLIC_*`, `import "server-only"`) |
| G4 | typescript/coding-style `any` + hooks `check-console-log` / `post-edit-console-warn` (lint is still "ยังไม่ได้ตัดสิน" in nextjs.md) | `nextjs.md`: "ห้าม `any` และ `@ts-ignore` ใช้ `unknown` + Zod, ห้ามทิ้ง `console.log` ใน `src/`" |

Not added, because something already covers it or it would be too much:
- immutability, KISS/DRY, naming: style only, and `/code-review` grades it LOW.
- server action validation: `actions.md` (Zod). authz: `authz.md`. 80% coverage: `testing.md` + `int.md`.
- React Testing Library query priority: INT uses the Node test runner.
- web perf / Core Web Vitals, CSP: these are per-system decisions → ADR when needed.
- `design-quality`: `DESIGN.md` + Nielsen already cover it.
- hooks `stop-format-typecheck`, `pre-bash-commit-quality`: lefthook runs Check on commit.
- `block-no-verify`, `git-push-reminder`: the deny list + `int.md`.
- session, cost, observe and compact hooks: CLAUDE.md compact rule, and plugin hooks are banned.

## Milestone M1

- [ ] **S1 source/10 standard** (M)
  - New per-phase tool table (Requirements above) under "รายละเอียดแต่ละขั้น". Steps 1–5 + Deploy + Maintain name their tools. Step 4 replaces `int:reviewer`/`int:security-reviewer` with `/code-review`, `/security-review`, `db-reviewer` and `verifier`.
  - In "Plugin อื่นใน repo INT", superpowers changes from ปิด to เปิด, with the not-used skills listed. The settings sample (:230) and the tree (:189) also say superpowers is on, and the tree gets `.claude/agents/`.
  - "Subagent และ token" §1: rewritten from the subagent policy section (principle, per phase, per size, rules). §2 effort per Q3.
  - History line 0.6.0. ECC lines :468-469 per Q1.
  - Check: `grep -nE 'int:(reviewer|security-reviewer)|superpowers \| ปิด' source/10-claude-project-standard.md` → empty
- [ ] **S2 base templates** (M)
  - `settings.json`: `superpowers@claude-plugins-official: true`.
  - `int.md`: the 5-step line names the tools. Add the superpowers path/header rule and the not-used skills line. The "ข้อตรวจตอน review" heading says `/code-review` uses it. Add G1 under ห้าม. Every ห้าม line stays.
  - `agents.md`: the subagent policy section below, as tables (when / phase / size / rules), + effort per Q3. ≤ 40 lines.
  - `CLAUDE.md` unchanged unless it names a removed agent.
  - New `.claude/agents/a11y-reviewer.md`, `db-reviewer.md`. Each is read-only, uses `model: sonnet`, follows the result contract (≤ 10 items, `file:line`, Important/Nit, no code/log; brief = code + prd/plan only) and stays ≤ 30 lines. No `verifier.md`: the verifier brief lives in `agents.md` (rerun Check/Test/Build, check against prd/plan, report pass/fail with evidence).
  - Check: `claude plugin validate --strict plugins/int` green. `jq -e '.enabledPlugins["superpowers@claude-plugins-official"]==true' plugins/int/templates/base/.claude/settings.json`
- [ ] **S3 plugin agents + nextjs rules** (S)
  - Per Q2, `git rm plugins/int/agents/{reviewer,security-reviewer}.md` and keep `screenshot-verdict.md`.
  - `source/21-rules-nextjs/{authz,components,data-model,data}.md`: replace `int:reviewer`/`int:security-reviewer` with `/security-review`, `a11y-reviewer` and `db-reviewer`. Add G2–G4, then re-copy to `templates/stacks/nextjs`.
  - Check: `grep -rnE 'int:(reviewer|security-reviewer)' source plugins` → empty. `diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack` → empty
- [ ] **S4 /int:init + merge-settings** (S)
  - `merge-settings.sh`: superpowers → `true` + WARN. The test changes `project superpowers=true not flipped` into a check for false → true + WARN.
  - `init/SKILL.md`: the summary/WARN text mentions superpowers. ECC parts per Q1.
  - Check: `bash plugins/int/skills/init/merge-settings.test.sh` → ALL OK
- [ ] **S5 /int:doctor** (S)
  - Required files add `.claude/agents/{a11y-reviewer,db-reviewer}.md`. The superpowers row flips to "not `true` → ❌". §3 title and ECC rows per Q1.
  - Check: `grep -n 'superpowers' plugins/int/skills/doctor/SKILL.md` shows the `true` rule only
- [ ] **S6 housekeeping** (S)
  - README (:38 migrate per Q1, :56 superpowers). OPEN-QUESTIONS gets a row if anything stays open. Version 0.6.0 in `plugin.json` + a CHANGELOG entry.
  - Check: every command in "Verify" of `CLAUDE.md`. Per Q1, `grep -rniE '\becc\b|ECC_' plugins/int source` → empty (Q1=A) or only the migration lines (Q1=B/C).
- [ ] **G2-M1** Gate 2: one `/code-review` of `git diff main...HEAD` plus the real outputs of validate ×2, diff ×7 and the merge test. Stop before push/PR.

## Risks

- `/code-review` and `/security-review` are Claude Code built-ins, so their behaviour can change between CLI versions. The INT checklist stays in `int.md`, which loads for every session, so the command only has to read the repo rules.
- Turning superpowers on in repos that were set up with 0.4.0–0.5.2: its skills may write to `docs/superpowers/` or offer worktrees. The `int.md` rule is the only guard, so watch the first plan in each repo.
- 5 local repos still have `rules/ecc` (INT-Flow, courses-registration-system, ra-tracking-nextjs, int-gateway, INT-Gateway). Q1=A would leave them with no tool to clean up.

## Gate 1 questions (สำหรับหม่อน)

**Q1 ECC migration code (doctor §3 ECC rows, `/int:init migrate`, ECC WARN in merge-settings).** These don't install ECC. They only find and remove leftovers.
- A: delete all of it. `plugins/int` and `source/` then have no ECC text at all. The 5 repos above get cleaned by hand.
- **B (แนะนำ)**: keep it. It is cleanup, not an "ECC option", and 5 repos still need it. Remove it in a later version once those repos are clean.
- C: keep doctor detection, delete `migrate`. Doctor lists what to delete, and the human deletes it.

**Q2 Plugin agents `int:reviewer` and `int:security-reviewer`**
- **A (แนะนำ)**: delete both. `/code-review` + `/security-review` replace them (approved table). This keeps one review path.
- B: keep them as a fallback when the slash commands aren't available. That means two ways to review, and Claude may pick either one.

**Q3 Effort rule.** The task says "keep S low / M medium / L high", but on `main` the rule is: a mandatory opus/high list + a 0–8 score (sonnet/medium … opus/high) + no `xhigh`/`max` by default. There is no per-size line today.
- **A (แนะนำ)**: size sets the default effort (S low, M medium, L high). The mandatory high list and the no-`xhigh`/`max` rule stay. Drop the 0–8 score. This is simpler and matches how work is dispatched.
- B: add the size default and keep the 0–8 score as a way to raise the effort.
- C: leave the current rule as it is.

### คำตอบ Gate 1 (หม่อน ผ่านแอมมี่, 6 Dec 2026)
- Q1 B: keep ECC leftover detection + `/int:init migrate`.
- Q2 A: delete `int:reviewer` and `int:security-reviewer`.
- Q3 A: size sets the default effort (S low, M medium, L high); keep the mandatory high list and no `xhigh`/`max` by default; drop the 0–8 score.
- Subagent policy section above goes into `rules/agents.md`.
