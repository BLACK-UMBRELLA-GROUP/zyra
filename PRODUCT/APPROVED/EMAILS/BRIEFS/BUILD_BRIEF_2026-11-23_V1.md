# BUILD BRIEF — EMAILS AND NOTIFICATIONS & EMAILS SETTINGS (LOCK 39) — 23 NOV 2026
This is a LOCKed design. Founder 23 Nov (clickable): Decision 8 B, then "Lock and queue". Spec: `PRODUCT/APPROVED/EMAILS/RECORD/EMAILS_SPEC_CURRENT_VERSION_V1.md`. LOCK record: `PRODUCT/APPROVED/EMAILS/RECORD/LOCK_RECORD.md`. Masters: `EMAILS/MASTERS/em00–em15, em04b, em90`. Prototype V307: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V307.html` (its `MAILS` table holds the exact email words); em04b is in V339: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-24_V339.html`. Run after line 131 (order only; nothing here needs 131).

**Needs: none** — preview page, template files and tests only; no phone, server, sending, download or install (added 24 Nov, question-check pre-flight).

## Build
| # | What | Match |
|---|---|---|
| 1 | Settings → Notifications & emails page: four phone switches, the Journey emails switch, and two "Always on" rows with the note. Values are kept per member in the preview (sample data) | em90, spec §3 |
| 2 | Email templates as one shared template (spec §1) with the 16 emails' words (em01–em15 and em04b, QUESTIONS 210), kept in the repo as source for the email service (HTML + plain text), each with a preview test that renders it | em01–em15, em04b, spec §2 |
| 3 | Journey emails (em04, em04b, em05, em06) carry the turn-off footer line, and are skipped when the member's Journey emails switch is off (in the preview's send decision, a pure function with tests) | spec §2, §4 — no master: logic, proved by tests |

**Pages (added 24 Nov, pre-flight):** em90 is one page for Seekers and Guardians (the prototype draws one page; a Main Guardian's Journey emails switch controls em05 for them, spec §4). The Settings page itself is unchanged: its NOTIFICATIONS & HAPTICS → Notifications & emails row already exists (PROFILE_TAB spec V5) and now opens em90, which replaces today's information page.

## Not in this line
Actually sending email (email service, server triggers, the buttons' real links, unsubscribe link handling). These are Fable's server work. Inactivity emails stay as LOCK 32.

## Checks
- em90 MATCH at 430 × 932. Each template preview matches its master's words and order.
- Tests: switch states persist; the send decision skips Journey emails when off and never skips Always-on emails; no surname, town or photo field exists in any template.
- Analyzer clean; no new failures. **Test route (added 24 Nov, pre-flight):** run analysis and tests only through the protected driver named in `SOURCE/README.md` - `node tooling/no_git_driver.mjs flutter analyze` and `node tooling/no_git_driver.mjs flutter test --no-pub` - never the plain `flutter` command. The gate is the README's "Rendered text audit" route: whole-project analyzer, ordinary regression, this line's own tests and the focused rendered-text replay for em90. The four full-screen corpus drivers are opt-in and are not this line's gate (lesson S44). If the driver itself is refused, stop as QUESTION and quote the exact command and the exact error line.
- **States and sizes (added 24 Nov, pre-flight):** em90 has fixed rows, so it has no empty state; its loading and error states are the shared ones and do not change in this line. em90 is compared at 430 × 932, text scale 1.0; at 375 pt and with Larger Text the LOCK 14 V9 rules apply unchanged (reading text wraps, never "…"). The email templates are checked by words and order only, so screen sizes do not apply to them.
- QUESTIONS 210 (24 Nov): 16 templates, not 15 — em04b is the restart-request version of em04 (30-day expiry). The expiry sentence comes from the request's own expiry (7 days ordinary, 30 days restart), never one fixed number. Match em00 (re-rendered) and em04b. em00 shows all 16 emails in order (subject, recipient, first line): check the template set against it. It is not an app page (pre-flight 24 Nov).
