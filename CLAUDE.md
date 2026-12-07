# int-dev

Claude Code plugin marketplace with one plugin, `int`. It does two things: `/int:init` copies the INT standard files into a project, and `/int:doctor` checks that the project still follows the standard. The repo has no build or package manager. It is Markdown and JSON only.

## Layout

- `source/`: source of truth for the INT standard. Do not edit it to fit the templates. Change the source first, then re-copy.
- `plugins/int/templates/`, `plugins/int/design-profiles/`: what gets shipped to target projects, copied from `source/`.
- `plugins/int/skills/{init,doctor}/SKILL.md`: the two skills.
- `OPEN-QUESTIONS.md`: unresolved questions about the standard.

## Verify

```bash
claude plugin validate --strict plugins/int
claude plugin validate --strict .
diff source/20-rules-base/ux-writing.md plugins/int/templates/base/.claude/rules/ux-writing.md
diff source/20-rules-base/data-design.md plugins/int/templates/base/.claude/rules/data-design.md
diff source/12-plan-template.md plugins/int/templates/base/.claude/plans/TEMPLATE.md
diff -r source/21-rules-nextjs plugins/int/templates/stacks/nextjs/.claude/rules/stack
diff -r source/22-rules-supabase plugins/int/templates/stacks/supabase/.claude/rules/stack/supabase
diff -r source/23-rules-wordpress plugins/int/templates/stacks/wordpress/.claude/rules/stack
diff -r source/24-rules-wp-theme plugins/int/templates/stacks/wp-theme/.claude/rules/stack
diff -r source/25-rules-wp-plugin plugins/int/templates/stacks/wp-plugin/.claude/rules/stack
diff -r source/26-rules-event-landing plugins/int/templates/stacks/event-landing/.claude/rules/stack
```

## Rules

- Do not add hooks or commands; agents only when a standard rule needs them.
- The plugin version lives only in `plugins/int/.claude-plugin/plugin.json`. Do not add it to `marketplace.json`.
- When you bump the version, also add an entry to `CHANGELOG.md`.
- The repo is public. Do not commit secrets or internal-only content.
