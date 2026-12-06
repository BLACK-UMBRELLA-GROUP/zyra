# BUILD BRIEF — OFFERS (LOCK 47) — 23 NOV 2026
**Needs: none.** This is a LOCKed design (Founder 23 Nov, clickable). Spec: `PRODUCT/APPROVED/OFFERS/RECORD/OFFERS_SPEC_CURRENT_VERSION_V1.md`. Masters: `OFFERS/MASTERS/o01–o14`. Prototype reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V334.html`. Build in the Founder preview (planned app) on sample data. Run after line 141.

## Build
| # | What | Match |
|---|---|---|
| 1 | Delete my account: "Need a break instead?" card at the top (Seekers only), button to Pause My Profile | o01, spec §1 |
| 2 | Profile header: plan label only (SEEKER ONE / SEEKER BASIC / GUARDIAN ONE / GUARDIAN BASIC) | o13, o14, spec §5 |
| 3 | Membership → Cancel membership: offer sheet (Growth and Normal wording, Seeker One and Guardian One prices), Stay and Continue to cancel; not eligible or in a free trial → App Store as now | o02–o04, spec §2 |
| 4 | Eid: My ZYRA "Eid Mubarak — a gift from ZYRA" card and the Eid Mubarak page, four plan gifts; no Eid switch in the app | o05–o09, o12, spec §3 |
| 5 | Ramadan gift draw: My ZYRA card, page with How it works, Official rules, Enter and the "You’re in" state | o10, o11, spec §4 |
| 6 | Developer toggles (real behaviour, current plan and tier): offer mode Growth / Normal, Eid al-Fitr / Eid al-Adha / none, Ramadan on / off | spec §2–4 |

## Not in this line
Real App Store offers, Apple retention messages, admin member target, Eid dates, Unlock grants, Guardian Basic access and the Ramadan draw itself (server, Fable). The Ramadan draw stays switched off for members until the legal check and advisor view are recorded.

## Checks
- o01–o14 MATCH at 430 × 932, with two notes (corrected 24 Nov, Fable, QUESTIONS 217–218, no change of meaning): **o02–o04** - only the cancel sheet is judged; the dimmed page behind is the current LOCK 42 Membership page (mb01/mb03, line 136), not the older one drawn in these masters. **o10** - the Official rules end with the Apple sentence; there is no "Full terms" line and no web link (spec §4). Ignore that sentence in o10 until it is re-rendered.
- Tests: the Pause card shows for Seekers only; no offer during a free trial; Continue to cancel always reaches App Store; the Eid gift matches the plan; Enter can be tapped once; the Official rules include the Apple line.
- V9 contrast test passes on the new pages. Analyzer clean; no new failures.
