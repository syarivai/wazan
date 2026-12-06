# Contributing

Wazan is a one-person project for now, so this file is mostly the author's contract with himself. Read
[`AGENTS.md`](./AGENTS.md) for the rules; this page covers the mechanics.

## Setup

```bash
npm install          # installs tooling and git hooks (Volta pins Node 24)
npm run check        # format check · markdown lint · instruction-size budget
```

## Workflow

- Trunk-based: small commits straight to `main`. Branch only for something you want to throw away.
- [Conventional Commits](https://www.conventionalcommits.org/) with a scope from `commitlint.config.js`:
  `feat(core): add FSRS scheduler`, `docs(adr): record stack decision`.
- Take the next unchecked task in the active plan's `delivery.md`; tick it in the same commit, after running its
  verification.
- A decision that would take a day to reverse gets an ADR first.

## Where a new thing goes

| It is…                         | Put it in                               |
| ------------------------------ | --------------------------------------- |
| A one-line idea                | `plans/ideas.md`                        |
| Work with deliverables         | `plans/backlog/YYYY-MM-DD__slug/`       |
| How to do a task               | `docs/how-to/`                          |
| How to operate the server      | `docs/how-to/runbooks/`                 |
| A fact to look up              | `docs/reference/`                       |
| Why something is the way it is | `docs/explanation/` (ADR if a decision) |
| What the product must do       | `specs/product/` or `specs/behavior/`   |
