# BUILD BRIEF — HELP AND SAFETY PAGES (LOCK 37) — 22 NOV 2026
This is a LOCKed design. Founder 22 Nov (clickable): "Help & safety pages", Decision 7 "A · 30 days to change mind", and "Lock and queue". Spec: `PRODUCT/APPROVED/HELP_SAFETY/RECORD/HELP_SAFETY_SPEC_CURRENT_VERSION_V1.md`. Masters: `HELP_SAFETY/MASTERS/h01–h13`. Prototype V304. Build in the Founder preview (planned app) on sample data, for Seeker and Guardian on both plans. Run after line 129.

## Build
| # | What | Match |
|---|---|---|
| 1 | Settings → SUPPORT gains **Contact support** (after Help & support) | h01 |
| 2 | Contact support page with its rules (topic pills, 1000-character message, optional screenshot, Send enabled only with a topic and 10+ characters) and the sent page | h02–h04, spec §2 |
| 3 | **Submit report** opens Report sent (no more toast). Done returns; Block too uses the existing block flow | h05, spec §3 |
| 4 | Settings → **Advanced** page | h06 |
| 5 | Download my data, request then requested state; the Guardian list follows spec §4 | h07–h08 |
| 6 | Delete my account (Seeker / Guardian rows), App Store subscription row, confirm sheet, closed page that signs out | h09–h11, h13, spec §5 |
| 7 | Settings → **Privacy & data** page | h12 |

## Not in this line
Server work (support inbox, report queue, export job, 30-day soft delete) and the legal page wording. These are Fable's server work (spec §7). The preview uses sample data and does not send anything.

## Checks
- h01–h13 MATCH at 430 × 932; Guardian variant checked.
- Tests: Send is disabled until valid; report → Report sent; delete confirm → closed → splash; Keep my account cancels; the iOS edge swipe goes back on every page (no on-screen Back); match h03b, h07g, h08g too. Contrast: run the existing LOCK 14 token contrast check on these pages; the V9 test (line 126) is **not** needed for this line — line 126 covers these pages when it is BUILT (corrected 24 Nov, QUESTIONS 200).
- Analyzer clean; no new failures.
- Privacy & data READ rows (QUESTIONS 203): toast only, wording as spec §6; no URL, no web view, until the approved legal pages are live.
