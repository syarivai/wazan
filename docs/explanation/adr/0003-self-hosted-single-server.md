---
title: ADR 0003 — One self-hosted server, no orchestrator
description: Where wazan runs and the boundary between what the author builds and runs himself versus buys.
category: explanation
---

# ADR 0003 — One self-hosted server, no orchestrator

**Status:** Accepted · 2026-12-06

## Context

The BRD's primary objective (O6) is for the author to build and operate the platform end to end, including the
server, deploys and security. The audience is one user for months, then a handful. Budget is near zero.

## Options

### A. One Linux VPS (or home machine), reverse proxy, systemd, Postgres, scripted deploys _(chosen)_

| +                                                                             | −                                                   |
| ----------------------------------------------------------------------------- | --------------------------------------------------- |
| Every layer is visible and the author's to learn: OS, proxy, TLS, DB, backups | A single point of failure; acceptable at this scale |
| Cheapest possible; boring and observable                                      | Manual scaling if it ever matters (it won't in v1)  |

### B. Managed PaaS (Fly, Railway, Render…)

| +                        | −                                                  |
| ------------------------ | -------------------------------------------------- |
| Fastest to a running app | Hides exactly the layers the author wants to learn |

### C. Kubernetes (k3s) on a VPS

| +                       | −                                                                                |
| ----------------------- | -------------------------------------------------------------------------------- |
| Industry-relevant skill | Weeks of orchestration before a single card is reviewed; wrong order of learning |

## Decision

Option A. Build: client, API, scheduler, content pipeline, auth, data layer. Run: the Linux host, reverse proxy
and TLS, database, backups and restore drills, deploy pipeline, logs and uptime, patching. Buy without guilt:
domain, DNS, certificate authority, cloud TTS within its free tier, transactional email. Explicitly not in v1:
Kubernetes, microservices, multi-region.

## Consequences

- `infra/server/` holds provisioning and unit files; every operation gets a runbook the first time it is done.
- The security checklist (BR-22) gates the second user; until then the server is single-user.
- Revisit when there are more than ~50 active learners or when the restore drill shows the single box is the risk.
