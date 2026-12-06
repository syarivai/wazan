---
title: Security checklist
description: The baseline wazan must meet before a second user is invited (BRD BR-22). Verify by doing, not by reading.
category: how-to
---

# Security checklist

Requirement [BR-22](../../specs/product/brd.md) in the BRD. Every item is verified by an action with visible
output; tick it only after performing that action on the live server. Re-run the whole list before each release
that touches auth, storage or infrastructure.

## Transport and host

- [ ] TLS on every endpoint; HTTP redirects to HTTPS; certificate auto-renews (`curl -I http://…` → 301;
      `openssl s_client` shows a valid chain).
- [ ] SSH: key-only, root login disabled, non-default user; `fail2ban` or equivalent on.
- [ ] Firewall allows only 22, 80, 443; database port not reachable from outside.
- [ ] OS unattended security updates enabled; a dated log of the last manual patch.

## Application

- [ ] Passwords hashed with Argon2id (or bcrypt, cost ≥ 12); never logged.
- [ ] Sessions or tokens: HttpOnly + Secure + SameSite cookies, or short-lived tokens with rotation; logout
      invalidates server-side.
- [ ] Rate limit on sign-in, sign-up and password reset; verified by hitting the limit.
- [ ] Input validated at the API boundary; parameterised queries only.
- [ ] Reviewed against the [OWASP Top 10](https://owasp.org/www-project-top-ten/) with one line of evidence per
      item.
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
