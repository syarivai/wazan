---
title: Commands
description: Every root script and what it does. Updated whenever package.json scripts change.
category: reference
---

# Commands

| Command                | What it does                                                                     |
| ---------------------- | -------------------------------------------------------------------------------- |
| `npm install`          | Install tooling and git hooks                                                    |
| `npm run check`        | Full local gate: `format:check` → `lint:md` → `check:budget` (also runs on push) |
| `npm run format`       | Prettier, write mode                                                             |
| `npm run format:check` | Prettier, check mode                                                             |
| `npm run lint:md`      | markdownlint over every `.md`                                                    |
| `npm run lint:md:fix`  | Same, auto-fix                                                                   |
| `npm run check:budget` | Fails if `AGENTS.md`, `CLAUDE.md` or an agent file exceeds its size budget       |
| `npm run graph`        | Nx dependency graph (empty until the first project)                              |

Planned once `apps/` exist: `nx affected -t typecheck lint test:quick`, `nx dev web`, `nx dev api`.
