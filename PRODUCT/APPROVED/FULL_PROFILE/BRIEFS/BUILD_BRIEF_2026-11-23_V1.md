# BUILD BRIEF — FULL PROFILE PAGE (LOCK 41) — 23 NOV 2026
This is a LOCKed design (Founder 23 Nov, clickable). Spec: `PRODUCT/APPROVED/FULL_PROFILE/RECORD/FULL_PROFILE_SPEC_CURRENT_VERSION_V1.md`. Masters: `FULL_PROFILE/MASTERS/fp01–fp04`. Prototype V313 (`BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V313.html`). Build in the Founder preview (planned app) on sample data. Run after line 134.

## Build
| # | What | Match |
|---|---|---|
| 1 | Replace the old profile page with the new layout: photo with tap-to-step and dots, name + ONE, four fact tiles, Main Guardian row, Compatibility row, Journey Bio note | fp01, spec §2 |
| 2 | Bottom action by situation: Continue Journey / Accept + Decline / Request sent / Request a Journey, using the existing actions | fp01–fp03, spec §2.8 |
| 3 | ••• sheet: Hide, Report, Block, Cancel, using the existing hide, report and block flows and their toasts (in a Journey with them, the LOCK 16 confirm sheet comes first - spec §3, QUESTIONS 207) | fp04, spec §3 |
| 4 | Every entry point (Journey → View Profile, request rows, other "profile" links) opens this page | spec §1 |

## Not in this line
The Profiles swipe cards (unchanged) and the Journey Bio page (unchanged).

## Checks
- fp01–fp04 MATCH at 430 × 932.
- Tests: the right action shows for each situation; hide and block return to the previous page; no Journey Bio content before a Journey; the unverified view follows SIGN_UP V2.
- Analyzer clean; no new failures.
- QUESTIONS 207 (24 Nov): the confirm sheet over the full profile in a Journey is pictured in `fp05_in_journey__block_confirm.png` (prototype V337). Match fp01–fp05.
- **Correction 24 Nov (Founder):** follow the spec's 24 Nov correction — no age · town line under the name, no Journey Bio note, photo takes the freed height (all states); Introductions → View profile opens this page with "Put forward by <Guardian> · <relationship>" and Decline + Request a Journey (fp06), replacing the old full-screen page and its "Suggested by" line in `seeker_profile_screen.dart`. Match **fp01–fp06** (re-rendered 24 Nov, prototype V340). Test: no Journey Bio content before a Journey still holds.
