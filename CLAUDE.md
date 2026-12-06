# CLAUDE.md

@AGENTS.md

## Claude Code binding

Everything above the heading comes from `AGENTS.md`, the vendor-neutral instruction file. Only Claude-Code-specific
details belong under this heading; keep this file under 6 KB (`npm run check:budget`).

- **Agents** live in `.claude/agents/*.md` — thin role files that link to `docs/`. Skills live in
  `.claude/skills/<name>/SKILL.md` and are read natively by other harnesses (OpenCode, Codex); do not duplicate them.
- **Task tracking:** use the task list for anything with three or more steps; tick `plans/*/delivery.md` in the
  same commit as the work.
- **Before finishing any task:** `npm run check`, then `git status` — never leave generated files unstaged or
  secrets staged.
- **Sub-agent use:** prefer the checker agents (`code-checker`, `docs-checker`, `delivery-checker`,
  `content-checker`) for review passes with a fresh context; do not spawn agents for work the main session can
  do in one step.
