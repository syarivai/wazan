---
title: ADR 0001 — Record architecture decisions
description: Why decisions are written down as ADRs and what an ADR must contain.
category: explanation
---

# ADR 0001 — Record architecture decisions

**Status:** Accepted · 2026-12-06

## Context

Wazan is an engineering-learning project as much as a product. The value of a decision is partly in the decision
and partly in remembering why it was made, which options lost, and what it cost. Without a record, a solo
developer six months later argues with a past self who left no notes.

## Decision

Any decision that would take more than a day to reverse is written as
`docs/explanation/adr/NNNN-slug.md` before or alongside the code that implements it. Each ADR has:

- **Status** with a date: Proposed · Accepted · Superseded by NNNN.
- **Context** — the facts that force a choice, with sources where there are any.
- **Options** — at least two, each with a `+ / −` table.
- **Decision** — one paragraph, and which option it is.
- **Consequences** — what becomes easier, what becomes harder, what must be revisited and when.

## Consequences

- Slower first commit for any structural change; faster every later discussion.
- The ADR index is the first thing a reader opens to understand the system, so it must stay current.
