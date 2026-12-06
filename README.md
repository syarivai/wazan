# Wazan

**وَزْن — pattern.** A spaced-retrieval platform for Modern Standard Arabic vocabulary: frequency-ordered,
root-annotated, fully vowelised cards scheduled by [FSRS](https://github.com/open-spaced-repetition/fsrs4anki/wiki),
with a forgiving streak and a daily quest on top. Indonesian and English interface and glosses.

It exists for two reasons. The author's Duolingo course introduced new words faster than old ones stuck, and no
existing tool combined real spaced retrieval with an Arabic-aware data model (roots, patterns, tashkīl) and a
motivation layer designed from the evidence rather than from habit. And the author wanted to build and run an
application end to end — code, server, deploys, security — with a real daily workload to prove it.

> **Status: pre-build.** The requirements document is written ([`specs/product/brd.md`](./specs/product/brd.md));
> the PRD and the first studyable build are next. Nothing here claims to work yet.

## For whom

Indonesian-speaking adults who already read the Arabic script (from Quran recitation) and want Modern Standard
Arabic with a path to Quranic vocabulary. A general English-speaking beginner is a later persona.

## What it will do

- Every word comes back exactly when you are about to forget it — the scheduler decides, not you.
- Four card types per word: recognition, production (type the Arabic), listening, and root (recall every known
  word sharing a root).
- Sentence cards built from words you already know, so vocabulary turns into reading.
- A daily quest defined in reviews, a streak you can repair, and progress shown as words known and roots
  unlocked — never gems.

## Repository

| Path     | What                                                                                                |
| -------- | --------------------------------------------------------------------------------------------------- |
| `apps/`  | `web` (PWA), `api`, `mobile` (later)                                                                |
| `libs/`  | `core` (scheduler, data model), `content-pipeline`                                                  |
| `specs/` | What the system does: BRD, PRD, personas, Gherkin behaviour                                         |
| `docs/`  | How to work on it — [Diátaxis](https://diataxis.fr/), index at [`docs/README.md`](./docs/README.md) |
| `plans/` | Ephemeral plans: ideas → backlog → in-progress → done                                               |
| `infra/` | Local dev compose and the single self-hosted server                                                 |

Start with [Tutorial: Getting started](./docs/tutorials/getting-started.md). Decisions are recorded as
[ADRs](./docs/explanation/adr/README.md). Standing instructions for AI assistants are in [`AGENTS.md`](./AGENTS.md).

## Licence

Code: [MIT](./LICENSE). Vocabulary content will be published separately under CC BY-SA 4.0 with per-field source
attribution — see [Reference: Content sources](./docs/reference/content-sources.md).
