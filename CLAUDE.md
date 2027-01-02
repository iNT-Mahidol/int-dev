# int-dev

Claude Code plugin marketplace with one plugin, `int`. `/int:init` copies the INT standard files into a project, `/int:doctor` checks that the project still follows the standard, and one skill per SDLC step (`/int:intent`, `/int:clarify`, `/int:plan`, `/int:analyze`, `/int:build`, `/int:verify`, `/int:pr`, `/int:release` (versioned release, run only when the owner asks), plus the read-only `/int:flow`, the signpost `/int:converge` → `/int:verify`, and the optional `/int:ui-brief` that collects UI requirements) walks a task through the INT process. The repo has no build or package manager. It is Markdown and JSON only.

## Layout

- `source/`: source of truth for the INT standard. Do not edit it to fit the templates. Change the source first, then re-copy.
- `plugins/int/templates/`, `plugins/int/design-profiles/`: what gets shipped to target projects, copied from `source/`.
- `plugins/int/skills/*/SKILL.md`: the skills. Skills do not set `disable-model-invocation` (Orca workers call them through the Skill tool). Each description ends with "เรียกเมื่อผู้ใช้หรือ coordinator สั่ง /int:<name> เท่านั้น". Exception: the how-to skills `nextjs-better-auth`, `nextjs-prisma` and `nextjs-rbac` are not SDLC steps. Claude may call them when the task matches, so their descriptions say what they do and end with "ในโปรเจกต์ที่มี .claude/rules/stack/nextjs.md เท่านั้น". They reference the rules in `source/21-rules-nextjs/` and must not restate or contradict them.
- `plugins/int/skills/ui-designer/` and `plugins/int/skills/int-ux-writing/`: the design skills, the same kind of exception as the how-to skills but for any stack. They hold the way of working only and read the rules from INT System Standard (linked in each file), so do not copy its rules into them. Inside `/int:plan` the `mockup-builder` agent preloads both through `skills:` in its frontmatter, so keep that list in step with the skill names. `/int:ui-brief` writes `docs/mockups/<slug>/brief.md`; `intent`, `clarify`, `plan`, `ui-designer` and `mockup-builder` read it, so change that path in all of them together.
- `plugins/int/skills/flow/plan-step.sh`: finds the step of a plan and writes `ผลตรวจ:` from runs it did itself; `flow`, `clarify`, `plan`, `analyze`, `build`, `verify` and `pr` call it. It never ticks a gate and takes commands only from `AGENTS.md` when they match the one on the merged main (`origin/main`, or local `main` without an origin), whatever `<base>` is. `where` mirrors "รู้ขั้นจากไฟล์" in `source/20-rules-base/int-plan.md`, so change both together.
- `plugins/int/skills/owasp-top-10/`: vendored from `microsoft/hve-core` (CC BY-SA 4.0), copied unchanged at the commit in its `ATTRIBUTION.md`. It is also an exception to the description rule above: it is `user-invocable: false` and keeps the upstream description. Update it only by re-copying from a new commit (see README).
- `plugins/int/skills/web-design-guidelines/`: vendored from `vercel-labs/agent-skills` (MIT), copied unchanged at the commit in its `ATTRIBUTION.md`. Same exception as `owasp-top-10`: it keeps the upstream frontmatter and description. Update it only by re-copying from a new commit (see README).
- `source/27-checks-nextjs/`: the shared check scripts (`scripts/int-checks/`, plugin-owned, replaced by `/int:init`) and the `int-checks.config.mjs` template (project-owned, created once). Plain Node, no dependencies. Copied to `plugins/int/templates/stacks/nextjs/files/`.
- `plugins/int/skills/init/int-guard.sh`: PreToolUse guard script copied by `/int:init tool=both` to `.agents/scripts/int-guard.sh` and wired from `.agents/hooks.json` in target repos.
- `OPEN-QUESTIONS.md`: unresolved questions about the standard.

## Verify

```bash
claude plugin validate --strict plugins/int
claude plugin validate --strict .
diff source/20-rules-base/ux-writing.md plugins/int/templates/base/.claude/rules/ux-writing.md
diff source/20-rules-base/data-design.md plugins/int/templates/base/.claude/rules/data-design.md
diff source/20-rules-base/data-protection.md plugins/int/templates/base/.claude/rules/data-protection.md
diff source/20-rules-base/int-plan.md plugins/int/templates/base/.claude/rules/int-plan.md
diff source/20-rules-base/int-local.md plugins/int/templates/base/.claude/rules/int-local.md
diff source/20-rules-base/int-override.md plugins/int/templates/base/.claude/rules/int-override.md
diff source/12-plan-template.md plugins/int/templates/base/.claude/plans/TEMPLATE.md
diff source/13-prd-template.md plugins/int/templates/base/.claude/prds/TEMPLATE.md
diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack
diff -r source/22-rules-supabase plugins/int/templates/stacks/supabase/.claude/rules/stack/supabase
diff -r source/23-rules-wordpress plugins/int/templates/stacks/wordpress/.claude/rules/stack
diff -r source/24-rules-wp-theme plugins/int/templates/stacks/wp-theme/.claude/rules/stack
diff -r source/25-rules-wp-plugin plugins/int/templates/stacks/wp-plugin/.claude/rules/stack
diff -r source/26-rules-event-landing plugins/int/templates/stacks/event-landing/.claude/rules/stack
diff -r source/27-checks-nextjs plugins/int/templates/stacks/nextjs/files
node --test plugins/int/skills/init/int-checks.test.mjs
bash plugins/int/skills/analyze/plan-check.test.sh
bash plugins/int/skills/doctor/doctor.test.sh
bash plugins/int/skills/flow/plan-step.test.sh
bash plugins/int/skills/init/antigravity.test.sh
bash plugins/int/skills/init/deny.test.sh
bash plugins/int/skills/init/int-rules.test.sh
bash plugins/int/skills/init/int-guard.test.sh
bash plugins/int/skills/init/merge-settings.test.sh
```

## Rules

- Do not add hooks or commands to the plugin; agents only when a standard rule needs them. Exception: `/int:init tool=both` generates `.agents/hooks.json` (calling `.agents/scripts/int-guard.sh`) in target repos for Antigravity.
- The plugin version lives only in `plugins/int/.claude-plugin/plugin.json`. Do not add it to `marketplace.json`.
- When you bump the version, also add an entry to `CHANGELOG.md`.
- The repo is public. Do not commit secrets or internal-only content.
