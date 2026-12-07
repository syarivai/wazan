# AGENTS.md

Working instructions for any AI assistant in the **wazan** repository. This file is vendor-neutral and is the
single source of standing instructions; `CLAUDE.md` and any other harness file only import it. `docs/` is the
source of truth for everything else — a rule stated here is a pointer, not the full text.

## What this is

Wazan (وَزْن, _pattern_) is a spaced-retrieval platform for Modern Standard Arabic vocabulary — frequency-ordered,
root-annotated, fully vowelised cards scheduled by FSRS, with a forgiving streak on top. It is also a deliberate
from-scratch engineering exercise: the author builds and runs the whole thing, including the server.

- Requirements: [`specs/product/brd.md`](./specs/product/brd.md) · PRD: [`specs/product/prd.md`](./specs/product/prd.md)
- Decisions: [`docs/explanation/adr/`](./docs/explanation/adr/README.md)
- Stack: TypeScript end to end (ADR-0002). Web PWA, Node API, Expo mobile later; `libs/core` holds the scheduler
  and data model shared by all three.

## Rules that must not be broken

1. **One `docs/` tree, Diátaxis quadrants, every doc has frontmatter.** No per-app `docs/` folders, no third
   place beside `docs/` and `plans/`. Placement rules: [Reference: Conventions](./docs/reference/conventions.md).
2. **Decisions are ADRs, with options and a status.** Any choice that would take a day to reverse gets
   `docs/explanation/adr/NNNN-slug.md` before the code. Format: [ADR-0001](./docs/explanation/adr/0001-record-architecture-decisions.md).
3. **Plans are ephemeral, docs are permanent.** Work lives in `plans/backlog|in-progress|done/` as
   `requirement.md` · `tech-docs.md` · `delivery.md`; durable knowledge is moved into `docs/` when the plan closes.
   Never tick a `delivery.md` task on intent — run its verification first.
4. **Study integrity is a product rule, not a nice-to-have.** Nothing may count toward the streak or the daily
   quest unless the session qualifies (BRD BR-20). Do not add shortcuts "for testing".
5. **Content cards are complete or not published.** Full tashkīl, root, pattern, example sentence, audio, both
   glosses, part of speech, frequency rank, and the licence of each field's source
   ([Reference: Content sources](./docs/reference/content-sources.md)).
6. **Security is defence in depth: every layer, 1 to 7.** Nothing relies on one control. Layers 1–2 are the
   provider's; 3–7 (network, transport, session, application) are ours and each has its own checklist section.
   Secrets never enter the repo: `.env` is gitignored; every variable is documented in `.env.example`. The
   baseline (BRD BR-22) is a gate before a second user: [How-to: Security checklist](./docs/how-to/security-checklist.md).
7. **`npm run check` passes before every push. Never `--no-verify`.** Prettier, markdownlint, instruction-size
   budget; per-workspace `typecheck`, `lint`, `test` once apps exist (task runner decided then — see `plans/ideas.md`).
8. **Conventional Commits with a scope** from `commitlint.config.js` (`web`, `api`, `mobile`, `core`, `content`,
   `infra`, `docs`, `specs`, `plans`, `ci`, `repo`, `agents`). Trunk-based: small commits to `main`.
9. **Instruction files stay small.** `AGENTS.md` ≤ 24 KB, `CLAUDE.md` ≤ 6 KB, any agent file ≤ 4 KB
   (`scripts/check-instruction-budget.sh`). Knowledge goes in `docs/`; these files link to it.
10. **Evidence before claims.** Never report a command, test or build as passing without running it and reading
    the output. Never invent a citation, a number, or a file that was not checked.

## Where things live

| Path                    | Contents                                                                            |
| ----------------------- | ----------------------------------------------------------------------------------- |
| `apps/web`              | PWA — the first studyable build lives here                                          |
| `apps/api`              | Node API                                                                            |
| `apps/mobile`           | Expo app (later; inside the same workspace and Node version from day one)           |
| `libs/core`             | FSRS scheduling, data model, review logic — shared, no UI, no I/O                   |
| `libs/content-pipeline` | wordfreq → CAMeL → Wiktionary → TTS; produces the deck as data                      |
| `specs/`                | WHAT the system does: `product/` (BRD, PRD, personas), `behavior/` (Gherkin)        |
| `docs/`                 | HOW to work on it: tutorials · how-to (incl. `runbooks/`) · reference · explanation |
| `plans/`                | `ideas.md`, then `backlog/` → `in-progress/` → `done/`                              |
| `infra/dev`             | docker-compose for local dependencies                                               |
| `infra/server`          | provisioning, reverse proxy, systemd units, backup scripts for the one server       |
| `.claude/`              | harness binding: agents (thin), skills (`SKILL.md`, portable), settings             |

## Working agreement

- **The author is user zero.** The studyable build (bare review loop, 200 words, phone-usable, on the author's
  server) is the first milestone; everything else waits for it. Protect the author's 10-minute daily study
  session over build time.
- **Planning budget:** ~5 productive hours a week. Plans that assume more are wrong.
- **Engineering depth wins over speed, within the "from scratch" boundary in the BRD (Section 9):** build the
  client, API, scheduler, content pipeline, auth and data layer; run the Linux server, reverse proxy, TLS,
  database, backups, deploys and monitoring; buy the domain, DNS, certificate authority, cloud TTS and email.
  No Kubernetes, no microservices, no multi-region in v1.
- **Laziest rung that works.** No abstraction nobody asked for, no port with one implementation, no barrel files.
  Deletion over addition.
- **Agents are checkers first.** Makers are the human and the main assistant; agent files review, they do not
  invent. An agent nobody ran is a claim, not a tool.

## Documentation map

Index: [`docs/README.md`](./docs/README.md).

- **Learning** → [Tutorial: Getting started](./docs/tutorials/getting-started.md)
- **Doing** → [How-to index](./docs/how-to/README.md) · [Runbooks](./docs/how-to/runbooks/README.md)
- **Looking up** → [Conventions](./docs/reference/conventions.md) · [Commands](./docs/reference/commands.md) ·
  [Content sources](./docs/reference/content-sources.md)
- **Understanding** → [ADRs](./docs/explanation/adr/README.md)
