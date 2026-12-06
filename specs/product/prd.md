# Wazan — Product Requirements Document

Created 6 Dec 2026 · author: Syarif · living copy: https://claude.ai/artifact/A9zPoYD2CZQhMAn3v8vT1F

Translates the [BRD](https://claude.ai/artifact/8nqFWBnv26kEZPsD1P3dJE) into features, acceptance criteria and milestones. Repository: `syarivai/wazan`, exported to `specs/product/prd.md`.

## 1. Scope and milestones

v1 ships in three milestones. The first has a date because every week before it is a week the author studies nothing; the other two follow at the planning rate of \~5 productive hours a week.

| Milestone                  | Target                       | Must contain                                                                                                                                                                                                                                | Done when                                                                                                                                 |
| -------------------------- | ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| **M1 — Studyable build**   | Mid-January 2027 (4–6 weeks) | Review loop over the first 200 words; recognition + production cards; FSRS scheduling; streak counter with 48-hour make-up; single hard-coded user; deployed over HTTPS on a VPS the author provisioned; review log persisted in PostgreSQL | The author completes a qualifying 10-minute session on his phone browser against the live server, and the next day's due queue is correct |
| **M2 — Daily habit build** | +3–4 weeks                   | Audio on every card (cloud TTS, cached); daily quest on the home screen; installable PWA with offline review and sync; knowledge-based progress (words known, roots unlocked); listening card type                                          | 30 consecutive days of qualifying sessions recorded by the system, not by memory                                                          |
| **M3 — Second-user build** | +8–12 weeks after M1         | Sign-up and sign-in; interface and gloss language settings (en/id); security checklist (BR-22) passed and dated; backup restore drill performed; full 2,000-word deck; sentence and root card types                                         | A second learner signs up and studies without the author's help; `docs/how-to/security-checklist.md` has every box ticked with evidence   |

**Decisions taken for M1** (each traced to the BRD or an ADR):

- Card answering: production cards use an **in-app on-screen Arabic keyboard**; the first three productive reviews of any word use **letter tiles** (the word's letters plus 3–4 distractors) as scaffolding, then free typing. Matching ignores diacritics and is lenient on hamza/alif variants; the vowelised form is shown after every answer. Recognition cards are recall → reveal → grade (Again/Hard/Good/Easy). The phone's OS Arabic keyboard is accepted but never required. _Confirmed 6 Dec 2026._
- Streak repair: **48-hour make-up only** — a missed day is repaired by clearing both days' due reviews before the end of the following day. No freezes to bank. _Confirmed 6 Dec 2026._
- Database: **PostgreSQL on the same VPS as the API** — installed natively (not a container) as its own systemd service and OS user, listening on localhost only, with its own nightly `pg_dump` backup. A separate database server is the right call at scale (isolation, independent sizing, managed backups); for one host and a handful of learners it adds a second machine to secure and pay for and teaches less than running Postgres properly on one. Revisit at the M3 load test. Locally the database runs in docker-compose; the dev/prod asymmetry is deliberate and small. _Confirmed 6 Dec 2026._
- Stack: TypeScript end to end (ADR-0002); web client **Vite + React + TanStack Router + TanStack Query**; API **Fastify**; data access **Drizzle**; scheduler **ts-fsrs**. Details and the reasons in Section 9. _Confirmed 6 Dec 2026._

**Explicitly not in M1:** audio, quest UI, offline, sign-up, Indonesian UI, any card type beyond recognition and production. These are the first items of M2/M3, not cut features.

**Engineering sequence inside M1** (revised 6 Dec 2026). The app is built locally first; the server is provisioned as soon as there is anything to deploy, so that deploying is routine by the time it matters — a _walking skeleton_, not server-first and not big-bang-at-the-end.

| Week | Build (local, docker-compose Postgres)                                                     | Operate (the VPS)                                                                                |
| ---- | ------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------ |
| 1    | `libs/core`: FSRS wrapper, session rules, integrity rules — with tests                     | —                                                                                                |
| 2    | `apps/api`: schema, migrations, grade/queue endpoints; `apps/web`: home + recognition card | Provision and harden the VPS; reverse proxy + TLS serving a placeholder page; Postgres installed |
| 3    | Production card: tiles + Arabic keyboard; done screen; streak + make-up                    | First deploy of the real app (CI → SSH → systemd); nightly backup running                        |
| 4    | Deck v0.1.0 (200 words) loaded; settings (retention, budget); review-log export            | Restore drill on a scratch machine; `/healthz` + external monitor                                |
| 5–6  | Fix what the first real sessions reveal                                                    | —                                                                                                |

M1 is done when the author completes a qualifying session on his phone against the live server and the next day's queue is right.

## 2. Users and jobs

| Persona                                  | Who                                                                                                                                                                                 | Hires Wazan to…                                                                                                                                                    | In v1 from                           |
| ---------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------ |
| **P1 — The author (user zero)**          | Adult Indonesian engineer; reads Quranic script; \~zero MSA vocabulary; 10 min/day on a phone, mostly after Isha or on a commute; also the person building and operating the system | Not forget words he has learned; see knowledge grow in numbers he trusts; keep a daily habit without the habit becoming the goal; learn to run a production system | M1                                   |
| **P2 — Indonesian Muslim adult learner** | Same script advantage; wants to understand Quran and khutbah; may have pesantren vocabulary; Indonesian-first                                                                       | Learn MSA vocabulary that transfers to the Quran; study in Indonesian                                                                                              | M3                                   |
| **P3 — English-speaking MSA beginner**   | Cannot read the script                                                                                                                                                              | —                                                                                                                                                                  | Out of v1 (needs an alphabet module) |

**Jobs, in priority order for v1**

1. _When a word is about to slip, bring it back_ — scheduling (Section 4).
2. _When I have 10 minutes, tell me exactly what to do and when I'm done_ — session and quest (Sections 3, 5).
3. _When I answer, tell me immediately whether I was right and show me the correct form with its root_ — feedback (Section 3).
4. _When I miss a day, let me recover without starting from zero_ — streak repair (Section 5).
5. _When I wonder whether this is working, show me words known at high retention, not points_ — progress (Section 5).

**Anti-jobs** (things users may ask for that v1 deliberately refuses): cramming mode ("study everything now"), skipping due reviews to learn new words, a streak that survives without study, leaderboards against strangers.

## 3. Core study loop

A session is: due reviews first, then new words up to today's rate, then done. The learner never chooses what to study; the scheduler does. Every card demands a committed answer before it reveals, and every reveal shows the full vowelised form, root, gloss and (from M2) audio.

### 3.1 Session flow

1. **Home** shows: due count, new-words-available count, streak (with make-up status if a day was missed), today's quest (M2), and one button: _Study_.
2. **Due phase**: cards due now, oldest-overdue first, card types interleaved (recognition and production of _different_ words never adjacent for the same word).
3. **New phase**: for each of today's new words (default 5, derived from the time budget — Section 4): a **preview card** (Arabic with tashkīl, root letters, pattern name, gloss in the chosen language, example sentence; audio in M2), followed within the same session by its first recognition review and, later in the session, its first production review (tile-scaffolded).
4. **Done screen**: cards reviewed, accuracy, predicted retention of the deck, streak state. No further cards offered ("study more" is an anti-job — Section 2).
5. A session interrupted mid-way keeps every answered card; unanswered due cards remain due. Nothing is lost by closing the tab.

### 3.2 Card types in M1

| Type            | Front                                       | Learner action                                                                                                                | Reveal                                                                                                                      |
| --------------- | ------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| **Recognition** | Arabic word, vowelised                      | Recall the meaning silently → tap _Reveal_ → grade **Again / Hard / Good / Easy**                                             | Gloss (chosen language), root, pattern, example sentence                                                                    |
| **Production**  | Gloss in chosen language (+ part of speech) | Produce the Arabic: **letter tiles** for the word's first 3 productive reviews, **in-app Arabic keyboard** after; tap _Check_ | Correct/incorrect verdict, the vowelised form, root, example; on incorrect the learner's attempt is shown beside the answer |

Production answers are graded automatically (correct → Good, correct on second attempt → Hard, incorrect → Again); there is no Easy for production in M1. Recognition is self-graded; the integrity rules in Section 5 bound how fast it may be done.

**Matching rules for production** (applied in this order): strip all diacritics from both sides; normalise أ إ آ → ا, ة → ه only at word end, ى → ي; compare. A one-character difference (missing/extra/swapped) is _incorrect but close_: shown with the differing letter highlighted, one retry allowed, graded Hard if the retry succeeds.

**In-app keyboard**: 28 letters + ء أ إ آ ؤ ئ ة ى + space + backspace, in the standard Arabic (PC 101) layout so the skill transfers to a real keyboard. No diacritic keys in v1. Letter tiles: the word's letters in random order plus 3–4 distractors drawn from visually similar letters (ب/ت/ث, ج/ح/خ, س/ش, ص/ض, ط/ظ, ع/غ, ف/ق).

### 3.3 Acceptance criteria

```gherkin
Feature: Study session

  Background:
    Given a learner with a deck of 200 words
    And the learner's gloss language is Indonesian

  Scenario: Due cards come before new words
    Given 12 cards are due and 5 new words are available
    When the learner starts a session
    Then the first 12 cards shown are the due cards, oldest overdue first
    And new-word preview cards appear only after the due phase

  Scenario: A card never reveals before an answer is committed
    Given a recognition card is shown
    Then the gloss, root and example are not visible
    When the learner taps Reveal
    Then the gloss, root, pattern and example sentence are visible
    And the grade buttons Again, Hard, Good, Easy are visible

  Scenario: Production is checked without diacritics
    Given a production card for "buku" whose answer is "كِتَاب"
    When the learner submits "كتاب" via the in-app keyboard
    Then the answer is graded Good
    And the reveal shows "كِتَاب" with root ك ت ب

  Scenario: One-letter miss gets a retry and Hard
    Given a production card whose answer is "مدرسة"
    When the learner submits "مدرسه"
    Then the answer is accepted as correct because ة and ه are normalised at word end
    When instead the learner submits "مدرصة"
    Then the differing letter is highlighted and one retry is offered
    And a correct retry is graded Hard

  Scenario: Tile scaffolding ends after three productive reviews
    Given a word has had 3 productive reviews
    When its next production card is shown
    Then the in-app Arabic keyboard is shown instead of letter tiles

  Scenario: New word is previewed before it is tested
    Given a new word is introduced
    Then a preview card shows the vowelised word, root, pattern, Indonesian gloss and example
    And the word's first recognition card appears later in the same session

  Scenario: Closing mid-session loses nothing
    Given the learner has answered 7 of 12 due cards
    When the learner closes the browser and reopens it
    Then 5 cards remain due and the 7 answers are in the review log

  Scenario: Session ends when due and new are exhausted
    Given all due cards are answered and today's new words are introduced
    Then the done screen shows cards reviewed, accuracy and predicted deck retention
    And no further cards are offered
```

## 4. Scheduling

FSRS is adopted as published, not reimplemented (BRD BR-01). The learner controls two numbers — desired retention and daily time budget — and the system derives everything else.

### 4.1 Rules

- **Algorithm:** FSRS (current published version at build time; the library choice is ADR-0004). Each card carries FSRS state: stability, difficulty, due date, last review, reps, lapses. Each _card_, not each word: recognition and production of the same word are scheduled independently.
- **Desired retention:** default **0.90**, adjustable 0.80–0.95 in steps of 0.01. Shown with the plain-language explanation from the BRD ("the chance you still remember a card when it comes back").
- **Time budget → new-card rate:** the learner sets minutes per day (default **10**). The system estimates seconds per card from the learner's own last 200 reviews (fallback 9 s), predicts tomorrow's due count from current FSRS state, and sets `newPerDay = clamp(floor((budget − predictedDueSeconds) / secondsPerNewWordIncludingItsFirstReviews), 0, 20)`. Shown on the settings screen as "≈ N new words/day at your current pace". The learner may override with a fixed number; the override is shown with its predicted load.
- **Parameter optimisation:** default FSRS parameters until the learner has 1,000 reviews; then the optimiser runs weekly on the learner's own log and the fitted parameters are stored per learner with a timestamp. Never silently — the settings screen shows "parameters fitted on \<date> from \<n> reviews".
- **Overdue handling:** overdue cards are not penalised beyond what FSRS computes from elapsed time; the due phase orders by most-overdue first.
- **Leech rule:** a card with 8 lapses is flagged _leech_ and shown to the learner with its root siblings as a hint; it is not suspended (suspension hides forgetting instead of fixing it).
- **Review log is append-only:** `(card_id, reviewed_at, rating, elapsed_ms, state_before, state_after, scheduler_version)`. It is the ground truth for everything — streak, quest, progress, optimiser — and is exportable as CSV from M1.

### 4.2 Acceptance criteria

```gherkin
Feature: Scheduling

  Scenario: Recognition and production are scheduled independently
    Given the word "كتاب" has a recognition card graded Easy today
    And its production card graded Again today
    Then the recognition card is due in more than 3 days
    And the production card is due within 1 day

  Scenario: New-card rate follows the time budget
    Given the learner's budget is 10 minutes
    And the learner averages 8 seconds per review
    And 40 cards are predicted due tomorrow
    When the daily rate is computed
    Then it is between 3 and 6 new words
    And the settings screen shows the computed rate with its predicted load

  Scenario: Budget cannot be satisfied by skipping due cards
    Given predicted due reviews already exceed the budget
    When the daily rate is computed
    Then it is 0 new words
    And due cards are still all presented in the session

  Scenario: Parameters are fitted only after enough data
    Given the learner has 999 reviews
    Then the scheduler uses default FSRS parameters
    Given the learner has 1,000 reviews
    When the weekly optimisation runs
    Then fitted parameters are stored with a timestamp and review count
    And the settings screen shows that date and count

  Scenario: Review log is append-only and exportable
    When any card is graded
    Then exactly one row is appended to the review log
    And no existing row is modified or deleted
    And the learner can download the full log as CSV
```

## 5. Study integrity and motivation

The streak measures study, not attendance. A day counts only if the session _qualifies_; everything the learner sees as a reward is derived from the review log, never from app opens.

### 5.1 Qualifying session (BRD BR-20)

A calendar day (learner's timezone, default Asia/Jakarta) qualifies when all of the following hold:

1. **All due cards at session start are answered**, or at least `max(20, 50 % of due)` when the due count exceeds 60 (so one bad week does not make the streak unrecoverable).
2. **Every answer was committed before reveal** — structurally guaranteed by the UI; the API rejects a grade for a card that has no `revealed_at` or `submitted_at` timestamp.
3. **No rushed answers:** a recognition grade recorded less than **1.5 s** after the card was shown, or a production answer submitted less than **2 s** after the card was shown, is stored but marked `rushed`. A session with more than **10 %** rushed answers does not qualify. (From M2: an audio card answered before its clip has finished playing is rushed.)
4. New-word previews count toward the session but not toward the "due answered" test.

Non-qualifying activity is **still scheduled normally** (FSRS gets the data) and still visible in the log. The home screen says plainly why today did not count: "Today didn't count: 14 of 40 due cards left" or "Today didn't count: 6 answers were faster than reading allows."

### 5.2 Streak and 48-hour make-up

- The streak is the number of consecutive qualifying days ending today or yesterday.
- **Make-up:** if day _D_ did not qualify, the learner can repair it by producing a qualifying session on day _D+1_ that also clears the cards that were due on _D_. The home screen shows a visible _Make-up window: ends tonight_ state. A second consecutive miss breaks the streak.
- A broken streak shows the previous best ("Streak 0 · best 43") — the number is lost, the history is not.
- No freezes, no purchases, no retroactive repair beyond 48 hours.

### 5.3 Daily quest (M2)

One quest per day, generated from the learner's real state, always satisfiable inside the budget, always in review terms:

| Condition                | Quest                                           |
| ------------------------ | ----------------------------------------------- |
| Default                  | "Clear your N due cards" (N = due at day start) |
| Due ≤ 5                  | "Clear N due and learn M new words"             |
| A leech exists           | "Get ‹word› right twice today"                  |
| ≥ 3 production cards due | "Get 3 production cards right first try"        |

Completing the quest requires a qualifying session; the quest is the _framing_, the qualifying rule is the _test_. There is one quest, not a list — lists become chores.

### 5.4 Progress (knowledge-based)

Shown on the home screen and a progress page; all computed from FSRS state and the log, no points:

- **Words known** — words whose recognition card has predicted retention ≥ 0.85 today.
- **Words solid** — both recognition and production cards ≥ 0.85.
- **Roots unlocked** — roots with ≥ 2 known words; tapping a root lists them (the root browser, M3 as a card type, M2 as a page).
- **Predicted retention** of the whole deck, shown next to the streak so a long streak with flat knowledge is visible.
- **Coverage** (M3) — "you know X % of the words in a sample MSA news paragraph".

Levels/XP (BRD BR-15, Could) are **not** in v1. If they are ever added they are a display of the numbers above, never a separate currency.

### 5.5 Acceptance criteria

```gherkin
Feature: Study integrity

  Scenario: Streak credit requires clearing due cards
    Given 30 cards are due today
    When the learner answers 29 and closes the app
    Then today is not a qualifying day
    And the home screen says "Today didn't count: 1 of 30 due cards left"

  Scenario: Partial clearance qualifies only on heavy days
    Given 80 cards are due today
    When the learner answers 40 within the rules
    Then today is a qualifying day

  Scenario: Rushed answers do not count
    Given 20 cards are due
    When the learner grades 5 recognition cards in under 1.5 seconds each
    Then those 5 answers are stored and marked rushed
    And today is not a qualifying day because 25 % of answers were rushed

  Scenario: A grade without a reveal is rejected
    When a grade request arrives for a card with no revealed_at timestamp
    Then the API responds 422 and nothing is logged

  Scenario: Forty-eight-hour make-up preserves the streak
    Given a streak of 12 qualifying days
    And day 13 did not qualify with 25 cards left due
    When on day 14 the learner clears day 14's due cards and the 25 carried from day 13
    Then the streak is 14

  Scenario: Second consecutive miss breaks the streak
    Given day 13 and day 14 did not qualify
    Then on day 15 the streak is 0 and the best streak shown is 12

  Scenario: Progress reflects retention, not activity
    Given a learner who has opened the app daily but whose cards average 0.70 predicted retention
    Then "Words known" counts only cards at or above 0.85
    And the home screen shows deck retention next to the streak
```

## 6. Content

The deck is data produced by a pipeline in `libs/content-pipeline`, versioned, and loaded into the API; the app never edits it. A card ships complete or not at all (BRD BR-04).

### 6.1 Word record

| Field                         | Type                                   | Required            | Source (see `docs/reference/content-sources.md`)         |
| ----------------------------- | -------------------------------------- | ------------------- | -------------------------------------------------------- |
| `id`                          | stable slug, e.g. `kitab-001`          | yes                 | pipeline                                                 |
| `arabic`                      | vowelised, NFC-normalised              | yes                 | Wiktionary; CAMeL fallback                               |
| `arabic_bare`                 | diacritics stripped, used for matching | yes                 | derived                                                  |
| `root`                        | 3–4 letters, space-separated (`ك ت ب`) | yes                 | Wiktionary / CAMeL                                       |
| `pattern`                     | wazn name (`فِعَال`)                     | yes for nouns/verbs | CAMeL                                                    |
| `pos`                         | noun · verb · adj · particle · …       | yes                 | Wiktionary                                               |
| `gloss_en`, `gloss_id`        | short glosses, ≤ 5 words each          | yes                 | Wiktionary (en); author / reviewed MT (id)               |
| `example_ar`                  | one vowelised sentence using the word  | yes                 | Wiktionary or author-written                             |
| `example_en`, `example_id`    | translations                           | yes                 | author / reviewed MT                                     |
| `rank`                        | frequency rank                         | yes                 | wordfreq (lemmatised)                                    |
| `audio_word`, `audio_example` | file keys                              | M2                  | cloud TTS from vowelised text; Lingua Libre if available |
| `quran_freq`                  | occurrences in the Quran, 0 if none    | yes                 | Quranic Arabic Corpus                                    |
| `dialect_notes`               | free text                              | no (empty in v1)    | —                                                        |
| `sources`                     | map field → source id + licence        | yes                 | pipeline                                                 |

### 6.2 Deck rules

- M1 ships **words 1–200 by rank** after lemmatisation and manual cleaning (function words that cannot be glossed standalone are skipped, not forced).
- **Introduction order** is rank order with one constraint: no two words from the same semantic set (numbers, days, colours, family terms, body parts) on the same day (BRD BR-13).
- **Semantic sets** are a tag list maintained by hand for the first 2,000 words.
- Every record passes the **content acceptance checklist** before it enters a release: all required fields present; `arabic` fully vowelised (every consonant carries a mark); `arabic_bare` equals `arabic` with marks stripped; root letters all occur in `arabic_bare` (weak roots excepted and flagged); example contains the word or an inflected form; both glosses present; each field has a source with a redistributable licence; KELLY never appears as a source.
- The deck is a versioned artefact (`deck-v0.1.0.json`); the API records which deck version each card came from so a word correction does not reset FSRS state.
- **Indonesian glosses** are written by the author for the first 200 words (the baseline measurement in the BRD doubles as the first pass); machine translation plus review from 201 onward.

### 6.3 Acceptance criteria

```gherkin
Feature: Content pipeline

  Scenario: Incomplete card is rejected
    Given a word record missing example_id
    When the deck is built
    Then the build fails naming the word and the missing field

  Scenario: Unvowelised Arabic is rejected
    Given a word record whose arabic field is "كتاب"
    When the deck is built
    Then the build fails with "arabic is not fully vowelised"

  Scenario: Semantic clustering is spread across days
    Given words ranked 40 (واحد), 41 (اثنان) and 42 (ثلاثة) all tagged "number"
    When the introduction order is generated at 5 words a day
    Then no two of them are scheduled for the same day

  Scenario: Deck update keeps learner state
    Given a learner has FSRS state for card kitab-001
    When deck v0.1.1 corrects the example sentence of kitab-001
    Then the learner's FSRS state for kitab-001 is unchanged
    And the card shows the corrected example

  Scenario: Every field carries a redistributable source
    When the deck is built
    Then every field of every record maps to a source whose licence is in the allow-list
    And no source is KELLY
```

## 7. Accounts, language and settings

### 7.1 Accounts

- **M1:** one learner, created by a seed script; the web client holds a long-lived session cookie issued by the API from an environment-provided secret. No sign-up UI, no password UI. The data model is multi-user from day one (`learner_id` on every row) so M3 adds screens, not migrations.
- **M3:** email + password sign-up and sign-in, hand-built: Argon2id hashes; server-side session table (id, learner, created, last-seen, user-agent); HttpOnly, Secure, SameSite=Lax cookie; sign-out deletes the row; "sign out everywhere". Rate limits: 5 failed sign-ins per account per 15 minutes, 10 sign-ups per IP per hour. Password reset by emailed single-use token (30-minute expiry). Email verification required before the second session. All auth events in an audit table.
- Deleting an account deletes personal data and the review log after a 7-day grace period; the learner can export the log first.

### 7.2 Language

Two independent settings, both per learner:

| Setting                | Values     | Default                                   | Affects                                                                     |
| ---------------------- | ---------- | ----------------------------------------- | --------------------------------------------------------------------------- |
| **Interface language** | `id`, `en` | from browser `Accept-Language`, else `id` | every UI string                                                             |
| **Gloss language**     | `id`, `en` | same as interface at sign-up              | the meaning shown on recognition reveals and the prompt on production cards |

Rules: every UI string is an i18n key present in both catalogues (a build-time parity check fails CI on a missing key); Arabic content is never translated, only glossed; numbers and dates follow the interface locale; the Arabic text direction is RTL inside cards while the UI chrome follows the interface language (LTR for both id and en).

### 7.3 Settings screen (M1 unless noted)

- Desired retention (0.80–0.95, default 0.90) with the plain-language explanation and predicted daily load.
- Daily time budget (5 / 10 / 15 / 20 / 30 min, default 10) → computed new-words-per-day, with manual override.
- Timezone (default from device; qualifying days are computed in it).
- Interface and gloss language (M3 UI; stored from M1).
- Export review log (CSV).
- Scheduler info: FSRS version, parameters fitted on \<date> from \<n> reviews (M2).

### 7.4 Acceptance criteria

```gherkin
Feature: Language and settings

  Scenario: Interface and gloss language are independent
    Given interface language is English and gloss language is Indonesian
    When a recognition card is revealed
    Then the UI chrome is in English
    And the meaning shown is the Indonesian gloss

  Scenario: Missing translation key fails the build
    Given a UI string key exists in the English catalogue but not the Indonesian one
    When the web app is built
    Then the build fails naming the key

  Scenario: Retention setting changes predicted load before saving
    Given desired retention is 0.90 with a predicted 42 reviews tomorrow
    When the learner moves it to 0.95
    Then the screen shows the new predicted load before the learner confirms

  Scenario: Sign-in is rate limited (M3)
    Given 5 failed sign-ins for an account within 15 minutes
    When a sixth attempt arrives
    Then it is rejected with a retry-after and logged in the audit table
```

## 8. Platform

A phone-first progressive web app; desktop is the same app with more width.

- **PWA from M2:** web app manifest, home-screen install prompt after the first qualifying session, service worker that precaches the app shell and the due queue for the day (cards, glosses, audio) so a session can start and finish offline; answers are queued locally and synced on reconnect with server-side conflict rule "first answer for a card wins, later duplicates are dropped and logged".
- **M1 is online-only** but built so offline is additive: the client already computes FSRS locally via `libs/core` and sends the review to the API, rather than asking the API what to show next.
- **Phone-first UI:** one-hand reachable primary action; grade buttons in a bottom row; card text ≥ 28 px for Arabic; tap targets ≥ 44 px; no hover-only affordances. Dark mode follows the OS.
- **Arabic rendering:** a bundled Arabic webfont with full tashkīl support (Noto Naskh Arabic or Amiri) — never rely on the system font; `lang="ar" dir="rtl"` on every Arabic element; a visual regression test renders ten tashkīl-heavy words on Chromium, WebKit and Firefox and compares screenshots.
- **Performance budgets:** first interactive on a mid-range Android over 4G ≤ 2.5 s; card-to-card transition ≤ 100 ms (the scheduler runs on the client, no round trip to show the next card); audio starts ≤ 200 ms after reveal (preloaded with the card).
- **Browsers:** last two versions of Chrome Android, Safari iOS, Chrome and Firefox desktop.
- **Mobile app (post-v1):** Expo, reusing `libs/core` unchanged; added only for reliable push reminders and store presence, never as a rewrite.

```gherkin
Feature: Platform

  Scenario: Next card is shown without a network round trip
    Given a session is in progress
    When the learner grades a card
    Then the next card is displayed within 100 ms
    And the review is sent to the API asynchronously

  Scenario: Offline session syncs on reconnect (M2)
    Given the day's due queue was precached
    And the device is offline
    When the learner answers 15 cards and the device reconnects
    Then 15 rows are appended to the review log in order
    And the streak reflects the offline session

  Scenario: Tashkil renders identically across browsers
    Given the regression word set
    When rendered on Chromium, WebKit and Firefox
    Then screenshots match the baseline within tolerance
```

## 9. Technical decisions

Each row is either decided here (and gets an ADR in the repo before its code lands) or explicitly deferred to the plan that needs it.

| Decision                   | Choice                                                                                                                                                                                                                                                   | Why (one line)                                                                                                                                                                                                                                                                                                       | ADR         |
| -------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| Language                   | TypeScript end to end                                                                                                                                                                                                                                    | The scheduler must run in the browser for offline review; one implementation, not two                                                                                                                                                                                                                                | 0002 (done) |
| Hosting                    | One self-hosted Linux VPS, reverse proxy, systemd                                                                                                                                                                                                        | The server is the learning goal; no PaaS, no Kubernetes                                                                                                                                                                                                                                                              | 0003 (done) |
| Web framework              | **Vite + React + TanStack Router**, built as a PWA                                                                                                                                                                                                       | No server rendering to operate; React carries to Expo; the service worker is ours                                                                                                                                                                                                                                    | 0004        |
| Server-state on the client | **TanStack Query**                                                                                                                                                                                                                                       | Caches the due queue and progress numbers; optimistic grade-then-next-card; pauses mutations offline and replays them on reconnect (the M2 sync queue for free); retries with backoff. Rule carried from rift-chat: Query owns _server_ state only — the live session's FSRS computation stays in `libs/core` memory | 0004        |
| API framework              | **Fastify**                                                                                                                                                                                                                                              | Schema-first validation, small surface, every layer visible                                                                                                                                                                                                                                                          | 0005        |
| Database                   | **PostgreSQL** on the same VPS, native install, localhost-only; docker-compose locally                                                                                                                                                                   | Real backup/restore and role management to learn; one host is enough for v1                                                                                                                                                                                                                                          | 0006        |
| Data access                | **Drizzle ORM** with generated SQL migrations committed to the repo                                                                                                                                                                                      | Typed schema, SQL still visible, migrations reviewable                                                                                                                                                                                                                                                               | 0006        |
| Scheduler                  | **ts-fsrs** (open-spaced-repetition, MIT) wrapped in `libs/core`; FSRS version recorded in every review-log row                                                                                                                                          | Adopt, don't reimplement; the wrapper keeps it swappable                                                                                                                                                                                                                                                             | 0007        |
| Parameter optimiser (M2)   | FSRS optimiser run as a weekly job (Rust/Python binding, decided in the M2 plan)                                                                                                                                                                         | Fitting needs the learner's full log; not a request-time concern                                                                                                                                                                                                                                                     | 0007        |
| Reverse proxy + TLS        | **nginx + certbot (Let's Encrypt)**                                                                                                                                                                                                                      | What the author will meet at work; the TLS mechanics are a lesson in themselves. Caddy is the pragmatic alternative (explanation in `docs/explanation/reverse-proxy-nginx-vs-caddy.md`)                                                                                                                              | 0011        |
| Auth (M3)                  | **Email + password, hand-built sessions** (Argon2id via `@node-rs/argon2`, server-side session table, HttpOnly cookies, `@fastify/rate-limit`) behind one `auth` module; **Better Auth** is the named fallback if OAuth, passkeys or 2FA are ever wanted | Every item on the security checklist done by the author's own hands, with a bounded escape hatch                                                                                                                                                                                                                     | 0008        |
| Audio (M2)                 | Cloud TTS generated once at deck build, stored as files served by nginx                                                                                                                                                                                  | Free tier covers the deck; never synthesised at review time                                                                                                                                                                                                                                                          | 0009        |
| Offline (M2)               | Service worker precaches the day's queue; client-side FSRS; TanStack Query mutation persistence for the replay                                                                                                                                           | Follows from the client-computes-next-card rule in Section 8                                                                                                                                                                                                                                                         | 0010        |
| Deploys                    | Git push → CI builds → artefact copied to the server over SSH → systemd restart; migrations run before restart; rollback = previous artefact                                                                                                             | Simple enough to understand at 23:00 when it breaks                                                                                                                                                                                                                                                                  | 0011        |
| Observability              | Structured JSON logs to journald; uptime check from an external free monitor; a `/healthz` that checks the DB                                                                                                                                            | Enough to know it is down before the author does                                                                                                                                                                                                                                                                     | 0011        |
| Task runner                | None (npm workspaces) until the trigger in `plans/ideas.md`                                                                                                                                                                                              | Recorded there                                                                                                                                                                                                                                                                                                       | —           |
| Mobile                     | Expo, post-v1                                                                                                                                                                                                                                            | Reuses `libs/core`; added for push and store presence only                                                                                                                                                                                                                                                           | later       |

**Repository mapping:** `apps/web` (Vite PWA), `apps/api` (Fastify), `libs/core` (FSRS wrapper, card/session/integrity rules, pure functions), `libs/content-pipeline` (deck build), `infra/server` (provisioning, nginx + certbot config, systemd units, backup script), `infra/dev` (docker-compose with PostgreSQL and a mail catcher).

## 10. Non-functional requirements

| Area                 | Requirement                                                                                                                                                                                   | Verified by                                    |
| -------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------- |
| Security             | The checklist in `docs/how-to/security-checklist.md` is fully ticked with evidence before any second user (BR-22)                                                                             | Checklist review, dated                        |
| Data durability      | Review log append-only; nightly encrypted backup off-server; **restore drill performed and timed** before M3                                                                                  | Runbook entry with date and duration           |
| Availability         | Single server; target: the author never loses a study day to downtime. `/healthz` monitored every 5 min; alert to the author's phone                                                          | Monitor history                                |
| Performance          | Section 8 budgets; API p95 ≤ 150 ms for grade and queue endpoints on the VPS                                                                                                                  | Load test with 50 simulated learners before M3 |
| Privacy              | Minimum data: email, password hash, timezone, language settings, review log. No analytics SDKs, no third-party trackers. Learner can export and delete                                        | Code review; export/delete tested              |
| Accessibility        | WCAG 2.1 AA contrast; keyboard operable on desktop; screen-reader labels on grade buttons and the Arabic keyboard                                                                             | Automated axe pass + manual check              |
| Internationalisation | Two catalogues at parity, enforced in CI                                                                                                                                                      | Build check                                    |
| Testability          | `libs/core` ≥ 90 % line coverage; scheduler and integrity rules have property tests (random review histories never produce a negative interval or a qualifying day with unanswered due cards) | CI                                             |
| Cost                 | ≤ US$10/month total (VPS, domain, backup storage); TTS within free tier                                                                                                                       | Monthly note in `plans/ideas.md`               |
| Operability          | Every production procedure has a runbook; every runbook has been executed once                                                                                                                | `docs/how-to/runbooks/` frontmatter            |

## 11. Out of scope and open questions

**Out of scope for v1** (unchanged from the BRD): alphabet module, dialects and speaking, grammar instruction, native mobile apps, leaderboards, tangible rewards, levels/XP, a Quranic deck (the `quran_freq` tag is stored so it can be derived later), native-speaker audio.

**Open questions, each owned by a plan**

- [ ] **VPS provider and region** (Jakarta or Singapore; latency vs price) — decided in the M1 provisioning plan.
- [ ] **Reverse proxy:** decided 6 Dec 2026 — nginx + certbot (what the author will meet at work; the TLS mechanics are the lesson). Caddy stays the documented alternative in `docs/explanation/reverse-proxy-nginx-vs-caddy.md`.
- [ ] **Which FSRS TypeScript package** and its version policy — ADR-0007 in the `libs/core` plan.
- [ ] **Cloud TTS vendor and voice**, after listening to three MSA voices on ten words — M2 audio plan.
- [ ] **Baseline measurement:** the author's self-test on the first 500 words, done while writing the Indonesian glosses for words 1–200 — before M1 ships.
- [ ] **Semantic-set tags** for words 1–200 — content plan.
- [ ] **Seconds-per-card fallback** (9 s assumed) — replaced by measured data after the first 200 reviews.

**First plan to write:** `plans/backlog/2026-12-__studyable-build/` — the M1 milestone as a dated checklist, in the walking-skeleton order from Section 1: app and API running locally first, the server provisioned in parallel with a placeholder page, first deploy of the real app in week 3. That is the hand-off point to Claude Code.
