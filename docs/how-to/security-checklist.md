---
title: Security checklist
description: The baseline wazan must meet before a second user is invited (BRD BR-22). Verify by doing, not by reading.
category: how-to
---

# Security checklist

Requirement [BR-22](../../specs/product/brd.md) in the BRD. Every item is verified by an action with visible
output; tick it only after performing that action on the live server. Re-run the whole list before each release
that touches auth, storage or infrastructure.

## Every layer, 1 to 7

The rule is defence in depth: no single control is trusted, and every OSI layer has an owner and at least one
verified control. The sections below are grouped by layer.

| Layer          | Owner    | Control in Wazan                                                                 | Section              |
| -------------- | -------- | -------------------------------------------------------------------------------- | -------------------- |
| 1 Physical     | provider | Rented VPS in a provider data centre; nothing to do but choose a reputable one   | —                    |
| 2 Data link    | provider | Provider's virtual switch; tenant isolation is theirs                            | —                    |
| 3 Network      | us       | Host firewall (only 22/80/443), database bound to localhost, provider firewall   | Transport and host   |
| 4 Transport    | us       | TLS 1.2+ only, HSTS, SSH key-only, fail2ban                                      | Transport and host   |
| 5 Session      | us       | Server-side sessions, HttpOnly/Secure/SameSite cookies, logout invalidates       | Application          |
| 6 Presentation | us       | Strict JSON schemas at the API boundary, NFC-normalised input, no HTML injection | Application          |
| 7 Application  | us       | Argon2id, rate limits, ASVS L1, security headers, audit log, dependency checks   | Application; Secrets |

Layers 1–2 are bought, not built (BRD Section 9); the checklist records that choice rather than pretending to
verify it.

## Transport and host (layers 3–4)

- [ ] TLS on every endpoint; HTTP redirects to HTTPS; certificate auto-renews (`curl -I http://…` → 301;
      `openssl s_client` shows a valid chain).
- [ ] SSH: key-only, root login disabled, non-default user; `fail2ban` or equivalent on.
- [ ] Firewall allows only 22, 80, 443; database port not reachable from outside.
- [ ] OS unattended security updates enabled; a dated log of the last manual patch.

## Application (layers 5–7)

- [ ] Passwords hashed with Argon2id (or bcrypt, cost ≥ 12); never logged.
- [ ] Sessions or tokens: HttpOnly + Secure + SameSite cookies, or short-lived tokens with rotation; logout
      invalidates server-side.
- [ ] Rate limit on sign-in, sign-up and password reset; verified by hitting the limit.
- [ ] Input validated at the API boundary; parameterised queries only.
- [ ] Every [OWASP ASVS](https://owasp.org/www-project-application-security-verification-standard/) **Level 1**
      requirement that applies is met, with one line of evidence each; the [OWASP Cheat Sheet
      Series](https://cheatsheetseries.owasp.org/) (Password Storage, Session Management, Authentication) is the
      implementation guide. The [Top 10](https://owasp.org/www-project-top-ten/) is reading, not a checklist.
- [ ] Error responses never leak stack traces, SQL or file paths (verified by forcing a 500).
- [ ] Security headers set at the proxy: HSTS, Content-Security-Policy, X-Content-Type-Options, Referrer-Policy
      (verified with `curl -I` against the live domain).
- [ ] Audit log of auth events (sign-in, failed sign-in, password change) with timestamps.

## Secrets and data

- [ ] No secret in the repository history (`git log -p | grep -i` for keys; a secret scanner in CI).
- [ ] Every environment variable documented in `.env.example`; production secrets live outside the repo.
- [ ] Minimum personal data stored: email, password hash, review log. Nothing else without an ADR.
- [ ] Learner data export works (the review log is the most valuable data in the system).

## Backups

- [ ] Automated nightly backup, encrypted, stored off the server.
- [ ] **Restore drill performed** on a clean machine, with the date and duration recorded in the runbook.

## Dependencies and build

- [ ] `npm audit` clean or every finding waived in `docs/reference/security-waivers.md` with a reason and a date.
- [ ] Lockfile committed; CI installs with `npm ci`.
