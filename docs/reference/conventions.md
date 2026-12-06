---
title: Conventions
description: The house rules as a checklist — naming, placement, documentation, commits. What the checker agents cite.
category: reference
---

# Conventions

## Repository layout

- `apps/<name>` is a deployable; `libs/<name>` is shared code with no entry point. Project names are short nouns
  without prefixes (`web`, `api`, `mobile`, `core`); Package names are `@wazan/<folder>`.
- One `docs/` tree at the root. Apps have a `README.md` (what it is, how to run it) and nothing else in prose.
- No new top-level folder without an ADR.

## Documentation

- Every markdown page under `docs/` starts with frontmatter: `title`, `description` (one sentence), `category`
  (`tutorial` · `how-to` · `reference` · `explanation`).
- Tutorials teach one path end to end; how-tos assume the basics; reference states facts without teaching;
  explanation argues and may have opinions. A page that does two of these is split.
- Link with relative paths. A link to a page that does not exist yet is written as plain text with "(planned)".
- Diagrams: Mermaid, vertical (`TD`) by default.
- Prose: active voice, sentences under 25 words where possible, no emoji in headings.

## Plans

- `plans/ideas.md` for one-liners. A plan is a folder `plans/backlog/YYYY-MM-DD__slug/` with `requirement.md`,
  `tech-docs.md`, `delivery.md`; it moves to `in-progress/slug/` (no date) and then `done/YYYY-MM-DD__slug/`.
- `delivery.md` is a checklist; each task carries its verification command. Tick after running it.
- Product-level BRD and PRD live once, in `specs/product/`, not inside plans.

## Decisions

- ADR file: `docs/explanation/adr/NNNN-slug.md`. Sections: Status (with date), Context, Options (table of + / −
  per option), Decision, Consequences. Superseded ADRs keep their file and gain a `Superseded by` line.

## Commits

- Conventional Commits: `type(scope): imperative summary`. Scopes are enumerated in `commitlint.config.js`.
- One logical change per commit; small commits to `main`.

## Code (TypeScript)

- `strict` plus `noUncheckedIndexedAccess`. No `any` without a comment saying why.
- Errors propagate; no custom `Result` type unless an ADR says so.
- `libs/core` has no I/O and no framework imports — it must run unchanged in web, API and mobile.
- Tests next to the code: `thing.test.ts`. The scheduler and the study-integrity rules are the two places that
  must have thorough tests; everything else stays thin.
