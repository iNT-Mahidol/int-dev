# int-dev: fixes from the INT-Flow 0.6.0 trial

สถานะ: approved · ขนาด: M · อนุมัติโดย: หม่อน 2026-12-06 · ผู้ขอยืนยัน: หม่อน · Task: Orca task_f7ff61d64752

Size M: one domain (standard text, templates and the two skills). No app code, no data. Review once at the end. Session effort: medium.

## Intent

Running int 0.6.0 on INT-Flow showed 3 rules that are too strict for a real INT system and 4 bugs in the plugin. Fix them in `source/` first, re-copy into `plugins/int/`, and ship 0.6.1. INT-Flow keeps validating with Zod in its actions (หม่อน's call). int-dev changes to allow it.

Sources: `~/.orca/bots/int-flow/memory/reports/int-0.6.0-doctor-{before,after}.md` and INT-Flow's plan `2026-12-06-int-dev-0.6.0-alignment.plan.md` (rows C1, C2, C5, C6, C8, C9, C10).

## Requirements

| # | Where | Today | Change |
| --- | --- | --- | --- |
| R1 | `source/21-rules-nextjs/actions.md:8,25` | The action must not validate. The use-case always runs `safeParse` first | The action may validate with Zod (`requireActor() → safeParse → use-case`). The use-case always runs `safeParse` again (Q1=B) |
| R2 | `source/21-rules-nextjs/testing.md:9` | Node built-in test runner + sinon + c8 | "Vitest or node:test (+ sinon + c8)". Keep the 80% gate. Add: the `test` script must exit, with no watch mode |
| R3 | `source/30-design-int/DESIGN.md:5-6,15,93-95,118` + `source/10:122` | Light and dark are required: "ไม่มีระบบไหนเลือกมีธีมเดียว". Geist Mono "for code" | Each system picks its theme count. Light and dark is the recommended default. A light-only system records it in its own DESIGN.md (Q2=A). Geist Mono for codes, ids and reference numbers. Verify compares screenshots for each theme the system has |
| R4 | `templates/base/.claude/rules/int.md:40`, `source/10:87`, `skills/doctor/SKILL.md:129-135` | A plan without a `สถานะ:` line passes item 7 silently (INT-Flow uses `**Status**:`). Doctor also accepts `อนุมัติ`, which int.md does not list | Doctor reports plans that have no `สถานะ:` line (Q3). Warn on values other than `draft`, `approved`, `done` and `อนุมัติ` (kept, see OPEN-QUESTIONS #12). int.md says the header is the first line that starts with `สถานะ:` |
| R5 | `templates/stacks/nextjs/stack.json:4` | `"test": "pnpm test"`. Vitest watches on a TTY and the pre-push hook hangs | `"test": "CI=true pnpm test"` plus allow `Bash(CI=true pnpm test*)`. Same fix in `event-landing/stack.json` (same bug) |
| R6 | `skills/init/SKILL.md:231-255`, `source/10:183` | init writes `prepare: lefthook install` before lefthook is a dependency. `pnpm install --frozen-lockfile` (CI, Docker) breaks | init writes `prepare` only if `lefthook` is already in `devDependencies`. Otherwise it skips and the summary gives the steps in order: `pnpm add -D -E lefthook --allow-build=lefthook`, then `pnpm pkg set scripts.prepare="lefthook install"`, in one commit. Add a note that a Docker build without `.git` needs `--ignore-scripts` or a guard |
| R7 | `templates/base/.claude/agents/db-reviewer.md:13`, `a11y-reviewer.md:12` | They read `.claude/rules/stack/` and `.claude/design/DESIGN.md`. A repo that skips those files during init (because they clash with its own rules) gives the reviewers nothing to read | Fallback: if the file is missing, read the data rules or DESIGN.md that AGENTS.md or CLAUDE.md points to. If there are none, say so at the top of the findings and do not stop |
| R8 | `plugins/int/.claude-plugin/plugin.json`, `CHANGELOG.md` | 0.6.0 | 0.6.1 + a changelog entry |

Unchanged: `data.md` still forbids agents from running `migrate deploy`. The auth path in `nextjs.md` stays as it is.

## ตัดสินใจเอง (technical, decided)

- R5 uses `CI=true` because Vitest turns watch off when `CI` is set, and node:test and Jest ignore it. The command still passes init's rule about values (no `'`, `: ` or ` #`).
- R6: skip plus ordered steps, rather than `lefthook install || true`, which would hide a broken hook.
- Version 0.6.1: the changes loosen rules and fix bugs, with no new files.
- Out of scope, even though INT-Flow marked them "int-dev change? Yes": `STORAGE_DRIVER` "at least one of" (C3b), clarifying "เอง" in migrate deploy (C4), the auth path (C3a). Add one line to OPEN-QUESTIONS.md for each.

## Milestone M1

- [x] **S1 source/** (M): R1, R2, R3, plus the plan header line and prepare text in `source/10` (R4, R6). Done: grep shows no "ไม่มีระบบไหนเลือกมีธีมเดียว" and no "validate เอง" in `source/`.
- [x] **S2 templates** (S): re-copy `source/21` and `source/30` into `plugins/int/`. Apply R4 to `int.md`, R5 to both stack.json files, R7 to the two agents. Done: the 7 diffs in CLAUDE.md come back empty; `jq . stack.json` passes.
- [x] **S3 skills** (S): doctor item 7 (R4), init prepare and summary (R6). Done: the text of doctor 7 lists all three cases (missing line, unknown value, missing approver).
- [x] **S4 housekeeping** (S): version 0.6.1, CHANGELOG, OPEN-QUESTIONS lines for C3b and C4. Done: validate ×2 passes.
- [ ] **G2-M1** Gate 2: `/code-review` in a new context on `git diff main...HEAD`, fix the Important findings, then push the branch and open a PR to main whose body has the real check output. หม่อน merges.

## Risks

| Risk | Handling |
| --- | --- |
| Validating twice means two schemas that can drift | Both import the same schema from `application/validation/<use-case>.ts` |
| `CI=true` changes the output of other tools (e.g. no colour, Next telemetry off) | Only for the Test command. Next build does not use it |
| Doctor 7 starts warning on old repos that have done plans without the header | ⚠️, not ❌ (Q3=A). It shows the file list and the fix |

## Gate 1 questions (สำหรับหม่อน)

**Q1. Where Zod validation runs (R1)**
- A: Pick one place per repo. The use-case is the default. Validating in the action is allowed when AGENTS.md says so. Then the action runs `requireActor() → safeParse → use-case`, and the use-case takes the typed input. A use-case that anything else calls with raw input still validates itself.
- B: The action may validate, and the use-case always validates as well. Twice per call, more code, but nothing is missed.
- C: Switch the default to the action for every repo. Existing repos that validate in the use-case become non-compliant.
- **Recommend A.** INT-Flow passes without rewriting 38 actions, other repos stay as they are, and the rule still has one clear place to check.

**Q2. Number of themes (R3)**
- A: Each system chooses. Light and dark is the recommended default. A light-only system writes that in its own DESIGN.md and has no `ThemeToggle`. A system with dark follows the dark table unchanged.
- B: Light-only only for internal back-office systems. Systems that outside users use must have both themes.
- C: No default at all. Each system picks without guidance.
- **Recommend A.** It is the smallest change, keeps the dark table for whoever uses it, and the system records its choice where the next person will see it.

**Q3. Plan without a `สถานะ:` line (R4)**
- A: ⚠️ with the file list and the fix "add the header line from int.md". Done plans from before the standard do not turn the whole doctor run red.
- B: ❌ for every plan without the line. Strict, but an old repo fails until it edits every past plan.
- C: Also accept `**Status**:` as an equivalent header. Fewer warnings, but two formats live on.
- **Recommend A.** You see the problem now, and repos move to one format without being blocked.

### คำตอบ Gate 1 (หม่อน ผ่าน coordinator, 6 Dec 2026)

- Q1: **B** (not the recommendation). An action may validate with Zod, and the use-case always validates again.
- Q2: **A**. Each system picks its theme count. The recommended default is light+dark. A light-only system records it in its DESIGN.md.
- Q3: **A**. Doctor reports ⚠️ with the file list for plans that have no `สถานะ:` line.
