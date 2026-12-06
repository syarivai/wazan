# Ideas

One line each. Promote to a `backlog/` folder when it earns one.

- Root browser as a standalone page before it is a card type — cheap, and it shows the data model working.
- Lingua Libre coverage check: how many of the first 2,000 words have a human recording?
- "Predicted retention" number shown next to the streak, so an empty streak is visible.

## Deferred decisions with triggers

- **Task runner (Nx / Turborepo / wireit) — dropped 2026-12-06, re-add when any of these is true:** a third
  workspace project exists; `npm run check` on pre-push takes over 2 minutes; a build-order bug appears
  (`api` built before `core`); or CI runs every project's tests on a one-line docs change. Until then npm
  workspaces (`npm run -ws`) are enough.
