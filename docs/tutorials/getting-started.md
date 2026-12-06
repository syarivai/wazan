---
title: Getting started
description: Clone the repository, install the tooling, and run the quality checks. Updated when the first app exists.
category: tutorial
---

# Getting started

By the end of this tutorial you will have the repository running locally and the quality gate passing.

## Prerequisites

- [Volta](https://docs.volta.sh/guide/getting-started) — pins Node 24 and npm from `package.json` automatically.
- Git.

## 1. Clone and install

```bash
git clone git@github.com:<your-user>/wazan.git
cd wazan
npm install
```

`npm install` also installs the git hooks (Husky). You should see no errors.

## 2. Run the quality gate

```bash
npm run check
```

Three things run: Prettier in check mode, markdownlint over every `.md` file, and the instruction-size budget. All
three must pass; this is also what the `pre-push` hook runs.

## 3. Make a change and commit it

Edit any markdown file, then:

```bash
git add -A
git commit -m "docs: try the workflow"
```

The commit hook formats what you staged and rejects a message that is not a Conventional Commit with a known scope.

## Next

- Read [Reference: Conventions](../reference/conventions.md) before writing code.
- When `apps/web` exists this tutorial gains a step 4: run the app.
