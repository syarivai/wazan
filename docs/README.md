---
title: Documentation
description: Index of the wazan documentation, organised with the Diátaxis framework.
category: explanation
---

# Documentation

Organised by [Diátaxis](https://diataxis.fr/): four kinds of document, chosen by what the reader needs right now,
not by topic.

| Quadrant          | Need             | Question it answers       | Folder                          |
| ----------------- | ---------------- | ------------------------- | ------------------------------- |
| **Tutorials**     | Learning         | "Teach me, step by step." | [`tutorials/`](./tutorials)     |
| **How-to guides** | A task done      | "How do I _do_ X?"        | [`how-to/`](./how-to)           |
| **Reference**     | Facts to look up | "What exactly is X?"      | [`reference/`](./reference)     |
| **Explanation**   | Understanding    | "Why is it like this?"    | [`explanation/`](./explanation) |

A tutorial that stops to explain theory, or a reference page that tries to teach, serves neither reader. Pick the
quadrant by the reader's need. Every page carries frontmatter (`title`, `description`, `category`).

## Start here

- **New to the project?** → [Tutorial: Getting started](./tutorials/getting-started.md)
- **About to write code or docs?** → [Reference: Conventions](./reference/conventions.md)
- **Why these choices?** → [Decision records](./explanation/adr/README.md)
- **Operating the server?** → [Runbooks](./how-to/runbooks/README.md)

## Map

### Tutorials (learning-oriented)

- [Getting started](./tutorials/getting-started.md) — clone, install, run the checks, run the app.

### How-to guides (task-oriented)

- [Security checklist](./how-to/security-checklist.md) — the gate before a second user (BR-22).
- [Runbooks](./how-to/runbooks/README.md) — restore, rotate, patch, roll back.

### Reference (information-oriented)

- [Conventions](./reference/conventions.md) — naming, placement, commits, the rules as a checklist.
- [Commands](./reference/commands.md) — every script and what it does.
- [Content sources](./reference/content-sources.md) — each open source feeding the deck and its licence.
- [Glossary](./reference/glossary.md) — every uncommon term, from FSRS to tashkīl to systemd.

### Explanation (understanding-oriented)

- [Architecture decision records](./explanation/adr/README.md)
- [Why Wazan exists](./explanation/why-wazan.md) — the learning problem and the engineering exercise, and the decisions they explain.
- [Reverse proxy: nginx vs Caddy](./explanation/reverse-proxy-nginx-vs-caddy.md) — what the proxy does and why nginx for M1.

## What does not go here

Requirements and behaviour specs live in [`specs/`](../specs/README.md). Work in progress lives in
[`plans/`](../plans/README.md) and is moved here only when it becomes durable knowledge.
