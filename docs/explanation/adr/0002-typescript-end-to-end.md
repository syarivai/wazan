---
title: ADR 0002 — TypeScript end to end
description: One language for web, API, mobile and the shared core, and why Java/Spring on the backend lost.
category: explanation
---

# ADR 0002 — TypeScript end to end

**Status:** Accepted · 2026-12-06

## Context

The platform has three surfaces — web (PWA, first), API, and mobile (Expo, later) — that must share the
scheduler (FSRS), the data model and the study-integrity rules exactly. The author's primary languages are
TypeScript and Java; Java/Spring Boot is what he uses at work, so a Java backend would deepen that skill.

## Options

### A. TypeScript everywhere _(chosen)_

| +                                                                                                     | −                                                                     |
| ----------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------- |
| `libs/core` runs unchanged in web, API and mobile — one implementation of the scheduler and the rules | Less practice in the language used at work                            |
| One toolchain, one test runner, one lint config                                                       | Node backend conventions are less opinionated; more decisions to make |
| Offline review in the PWA needs the scheduler in the browser anyway                                   |                                                                       |

### B. Java / Spring Boot backend, TypeScript clients

| +                                                          | −                                                                                                |
| ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| Deepens the work skill set; mature auth/security ecosystem | The scheduler and rules exist twice (Java on the server, TS in the client for offline) and drift |
| Strong typing of the data layer                            | Two toolchains, two test stacks, slower feedback for a solo developer with ~5 h/week             |

## Decision

Option A. The deciding fact is offline review: the browser must run the scheduler without the server, so the
scheduler is TypeScript regardless; a Java backend would be a second copy of the most important logic.

## Consequences

- `libs/core` is framework-free and I/O-free so it is importable from all three apps.
- Backend framework, ORM/query layer and auth library are separate ADRs.
- Java practice, if wanted, can come from a bounded side tool later (e.g. a batch job in the content pipeline),
  never from the core.
