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

## Learning backlog (after M3, not before)

- **PaaS** — deploy a copy of Wazan to Fly.io or Railway to see what a platform does for you, after having done it by hand. Compare the runbooks.
- **Kubernetes** — k3s on a second cheap VPS, running the same containers; only after the single-server setup has survived a restore drill. A learning exercise, not a migration target.
- **Caddy** — swap nginx for Caddy for one week after M1 to see what it abstracts (see `docs/explanation/reverse-proxy-nginx-vs-caddy.md`).
- **Nx or Turborepo** — see the trigger above.

## Tooling to adopt, in order

- Security: GitHub Dependabot + secret scanning + push protection (free on public repos) → CodeQL code scanning → `gitleaks` as a pre-commit hook → Trivy on the server image → OWASP ZAP baseline scan against staging before M3.
- Design: `DESIGN.md` written before the first screen (M1 week 2), then the anti-slop skill set (`npx antislop-ai`) reviewed and installed; `@axe-core/playwright` for accessibility; Lighthouse CI for the PWA and performance budgets.
