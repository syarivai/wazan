---
title: Glossary
description: Every term in this repository that is not everyday engineering vocabulary, in one place. Add a term the first time it appears in a doc.
category: reference
---

# Glossary

Alphabetical. Each entry is two or three sentences; the linked page has the depth.

## Learning science

- **Active recall / retrieval practice** — Answering from memory before seeing the answer. Produces far better retention than re-reading; the reason every card demands a committed answer before it reveals.
- **Desired retention** — The chance you can still remember a card at the moment it is shown again. 0.90 means the scheduler waits until recall probability has fallen to about 90 %; you miss roughly 1 in 10.
- **FSRS (Free Spaced Repetition Scheduler)** — An open-source algorithm (Ye, Su & Cao, 2022) that predicts, per card, how memory fades and schedules the next review for the moment recall is about to drop below the desired retention. Each card carries two numbers: **stability** (how many days until recall falls to 90 %) and **difficulty** (how hard the card is for this learner). FSRS replaced the older SM-2 algorithm as Anki's default. We use the `ts-fsrs` implementation; see the [BRD](../../specs/product/brd.md) Section 4.
- **FSRS parameters** — ~20 numbers that shape the forgetting model. Defaults work for everyone; after ~1,000 reviews they can be **optimised** (fitted) to one learner's own log.
- **Lapse** — A review graded _Again_ on a card that was previously learned. **Leech** — a card with many lapses (8 here); flagged, never hidden.
- **Semantic set / semantic clustering** — Words that belong to one meaning category: numbers, days of the week, colours, family terms, body parts. Learning a whole set at once makes the items interfere with each other (Tinkham 1993, Waring 1997), so Wazan tags each word's set and never introduces two from the same set on the same day.
- **Spaced repetition** — Reviewing at increasing intervals instead of all at once. The single most robust finding in memory research (Cepeda et al. 2006).
- **Qualifying session** — A day's study that counts toward the streak: due cards cleared, answers committed before reveal, not rushed. Defined in the PRD Section 5.

## Arabic

- **MSA (Modern Standard Arabic, Fusha)** — The written and formal register shared across the Arab world; nobody's mother tongue, everybody's newspaper. Closest to Classical/Quranic Arabic.
- **Diglossia** — Arabic's split between MSA (written, formal) and regional spoken dialects (Egyptian, Levantine, Gulf…). Why "speaking" is deferred.
- **Root (جِذْر)** — The 3–4 consonants that carry a word's core meaning: ك ت ب underlies كِتَاب (book), كَاتِب (writer), مَكْتَب (office).
- **Pattern / wazn (وَزْن)** — The vowel-and-affix template laid over a root to make a word; فِعَال, فَاعِل, مَفْعَل in the examples above. The app's name.
- **Tashkīl / diacritics / harakat** — The short-vowel marks (fatha, kasra, damma, sukūn, shadda) that native text omits and learners need. Every Wazan card is fully vowelised.
- **Hamza forms (أ إ آ ؤ ئ ء)** — Variants of the glottal-stop letter; matching treats them leniently.
- **NFC normalisation** — Unicode's canonical composed form; Arabic with diacritics can be encoded several ways, so all stored text is normalised to NFC before comparison.
- **Gloss** — A short translation of a word (Indonesian or English here), as opposed to a full dictionary definition.

## Product and process

- **BRD / PRD** — Business Requirements Document (why, for whom, what success means) and Product Requirements Document (what exactly, with acceptance criteria). Both in `specs/product/`.
- **ADR (Architecture Decision Record)** — A short document recording one decision, the options, and the consequences. `docs/explanation/adr/`.
- **Diátaxis** — The documentation framework that splits docs into tutorials, how-to guides, reference and explanation by the reader's need. `docs/README.md`.
- **Gherkin** — The `Given / When / Then` language for acceptance criteria that can be turned into tests.
- **MoSCoW** — Must / Should / Could / Won't — how requirements are prioritised in the BRD.
- **Walking skeleton** — The thinnest end-to-end slice of a system (one screen, one endpoint, one table) deployed to real infrastructure early, so integration and deployment are solved before the features are.
- **Trunk-based development** — Small commits straight to `main`; branches are short-lived or absent.
- **Conventional Commits** — Commit messages of the form `type(scope): summary`; `commitlint.config.js` enforces the scopes.
- **Monorepo / npm workspaces** — One repository holding several packages (`apps/*`, `libs/*`); npm workspaces install and link them together.
- **Task runner (Nx, Turborepo)** — Tooling that runs scripts across a monorepo with caching and "only what changed". Deliberately absent for now; trigger in `plans/ideas.md`.

## Web and platform

- **PWA (Progressive Web App)** — A web app with a manifest and a **service worker** (a script the browser runs in the background) so it can be installed on the home screen and work offline.
- **SPA** — Single-page application: the browser loads one HTML page and JavaScript renders every screen. Wazan's web client is a SPA served as static files.
- **Server state vs client state** — Data owned by the API (the due queue, the review log) versus data that only exists in the browser (the current session's position). TanStack Query manages the first; it must never hold the second.
- **Optimistic update** — Showing the result of an action (the next card) before the server confirms it, and rolling back if the server rejects it.
- **i18n** — Internationalisation: every user-facing string lives in a per-language catalogue (`en`, `id`). **RTL** — right-to-left text direction, used inside Arabic elements.
- **WCAG 2.1 AA** — The accessibility standard the UI targets (contrast, keyboard operation, labels).
- **Volta** — Pins the Node and npm versions per project. **Husky / lint-staged** — git hooks that format and lint staged files before a commit.

## Infrastructure and security

- **VPS (Virtual Private Server)** — A rented virtual machine with a public IP; "one self-hosted server" in ADR-0003. A VPS _is_ a VM, so "a separate VM" means a second server.
- **Reverse proxy** — The program that accepts public HTTPS connections and forwards them to the app process on localhost; also serves static files and terminates TLS. **nginx** and **Caddy** are the two candidates; see [Reverse proxy: nginx vs Caddy](../explanation/reverse-proxy-nginx-vs-caddy.md).
- **TLS / HTTPS / Let's Encrypt / certbot** — TLS is the encryption under HTTPS; Let's Encrypt issues free certificates; certbot is the tool that obtains and renews them for nginx.
- **systemd** — Linux's service manager: starts the API and Postgres at boot, restarts them if they crash, holds their logs (**journald**).
- **ORM / Drizzle / migration** — An ORM maps database tables to typed code; Drizzle is ours. A migration is a versioned SQL change to the schema, committed to the repo and applied in order.
- **Argon2id** — The current recommended password-hashing function (memory-hard, resists GPU cracking). **bcrypt** is the older acceptable one.
- **Session (server-side)** — A row in a `sessions` table keyed by a random id that the browser presents in an **HttpOnly cookie** (readable by the server, invisible to JavaScript). Signing out deletes the row.
- **Rate limiting** — Rejecting requests past a threshold (5 failed sign-ins per 15 minutes) to blunt brute force.
- **OWASP Top 10 / ASVS** — The Open Worldwide Application Security Project's list of the ten most common web vulnerabilities, and its fuller Application Security Verification Standard; the security checklist is derived from them.
- **CI/CD** — Continuous integration (every push runs the checks) and continuous delivery (a passing build can be deployed automatically).
- **PaaS** — Platform as a Service (Fly.io, Railway, Render): you give it code, it runs it; hides the server. **Kubernetes** — a container orchestrator for many servers. Both on the learning backlog, both out of v1.
- **Docker / docker-compose** — Containers package a program with its dependencies; compose runs several (Postgres, a mail catcher) locally with one command.
- **TTS (text-to-speech)** — Synthetic audio; Wazan generates clips once from the vowelised text and stores them.
- **CC BY-SA 4.0 / MIT** — The content licence (share and adapt with attribution, same licence) and the code licence (do anything, keep the notice).
- **p95** — The 95th-percentile value; "API p95 ≤ 150 ms" means 95 % of requests finish within 150 ms.
