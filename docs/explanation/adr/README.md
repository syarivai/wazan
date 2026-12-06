---
title: Architecture decision records
description: Index of decisions that shape the system, each with the options considered and why one was chosen.
category: explanation
---

# Architecture decision records

A decision gets an ADR when reversing it would take more than a day. Format in
[ADR-0001](./0001-record-architecture-decisions.md). Numbers are never reused; a superseded ADR stays and points
forward.

| ADR                                             | Title                                   | Status   |
| ----------------------------------------------- | --------------------------------------- | -------- |
| [0001](./0001-record-architecture-decisions.md) | Record architecture decisions           | Accepted |
| [0002](./0002-typescript-end-to-end.md)         | TypeScript end to end                   | Accepted |
| [0003](./0003-self-hosted-single-server.md)     | One self-hosted server, no orchestrator | Accepted |

Upcoming: scheduler library (FSRS port vs `ts-fsrs`), web framework, database, auth approach, PWA offline
strategy — each decided when its plan starts, not before.
