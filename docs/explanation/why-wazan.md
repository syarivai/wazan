---
title: Why Wazan exists
description: The two motivations behind the project — the learning problem and the engineering exercise — and how they shape what gets built and what does not.
category: explanation
---

# Why Wazan exists

The README states the product reason. This page states the second reason, which belongs to contributors rather
than users, because it explains several decisions that would otherwise look like mistakes.

## The learning problem

The author studied Arabic with a mainstream app and found that it introduced new vocabulary faster than old
vocabulary stuck. The literature review in the [BRD](../../specs/product/brd.md) (Section 3) found no tool that
combined genuine spaced retrieval, an Arabic-aware data model (roots, patterns, full tashkīl) and a motivation
layer designed from evidence rather than habit. Wazan is that tool, built first for its author and then for
anyone.

## The engineering exercise

Wazan is also a deliberate from-scratch exercise: the author builds and runs the whole application — client,
API, scheduler, content pipeline, auth, database, server, TLS, backups, deploys, monitoring — rather than
assembling it from managed services. The boundary is drawn in the BRD (Section 9): bought in are the domain,
DNS, the certificate authority, cloud text-to-speech and transactional email; everything else is built or
operated by hand.

This is why the repository has:

- a hand-written auth layer instead of a hosted identity provider ([ADR-0004](./adr/README.md), when written);
- one Linux server with nginx and a native PostgreSQL instead of a platform-as-a-service;
- no Kubernetes, no microservices, no multi-region in v1 — they are on the
  [learning backlog](../../plans/ideas.md), after the product is in daily use;
- a security checklist verified by doing ([How-to: Security checklist](../how-to/security-checklist.md)) rather
  than inherited from a vendor.

The name follows the same logic. _Wazan_ (وَزْن) is the morphological pattern that, laid over a three-letter
root, forms an Arabic word. The app teaches learners to see patterns; the project is the author learning the
pattern of a whole system.

## What this does not mean

The exercise never overrides the product. The first user studies ten minutes a day on a phone and the app must
work for that person before any part of it is interesting as engineering. When the two motivations conflict, the
[BRD](../../specs/product/brd.md) decides, and the working agreement in `AGENTS.md` protects the daily study
session over build time.
