---
title: Runbooks
description: Step-by-step operating procedures for the single self-hosted server. Each runbook is written the first time the procedure is performed and tested on the next.
category: how-to
---

# Runbooks

Operating procedures for the one server wazan runs on. Each runbook has the same shape: _when to use it_, _what
you need_, _steps_, _how to verify it worked_, _how to undo it_.

Planned, in the order they will be needed:

- [ ] `provision-server.md` — from a fresh VPS to a hardened host with the reverse proxy and TLS.
- [ ] `deploy.md` — ship a build; `rollback.md` — undo it.
- [ ] `backup-and-restore.md` — the nightly encrypted off-server backup and the restore drill (do the drill, not
      just the backup).
- [ ] `rotate-a-secret.md`.
- [ ] `patch-os-and-dependencies.md`.
- [ ] `incident.md` — what to look at first when the app is down.

A runbook that has never been followed end to end is marked `untested` in its frontmatter.
