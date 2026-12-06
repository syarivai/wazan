---
name: docs-diataxis
description: Where a documentation page belongs in wazan and what it must contain. Load before creating, moving or reviewing anything under docs/.
---

# Diátaxis placement for wazan

Pick the quadrant by the reader's need at that moment, not by the topic.

| Reader needs         | Quadrant    | Folder              | Shape                                                       |
| -------------------- | ----------- | ------------------- | ----------------------------------------------------------- |
| To learn by doing    | Tutorial    | `docs/tutorials/`   | One guaranteed path, numbered steps, visible result at each |
| To get a task done   | How-to      | `docs/how-to/`      | Goal in the title, prerequisites, steps, verify, undo       |
| To look something up | Reference   | `docs/reference/`   | Tables and lists; states facts; teaches nothing             |
| To understand why    | Explanation | `docs/explanation/` | Argument, context, alternatives; ADRs live in `adr/`        |

Rules:

- Frontmatter on every page: `title`, `description` (one sentence saying when to read it), `category`.
- Operating procedures for the server are how-tos under `docs/how-to/runbooks/`, each with `untested` in the
  frontmatter until followed end to end.
- Requirements go to `specs/`, work-in-progress to `plans/`. `docs/` holds only what stays true after the plan
  closes.
- A page that does two jobs is split. A fact that appears in two places is moved to reference and linked.
- Relative links only; planned pages are plain text with "(planned)".
