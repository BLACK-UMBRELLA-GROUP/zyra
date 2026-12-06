# BUILD BRIEF — PURCHASE WORDING (LOCK 38) — 22 NOV 2026
This is a LOCKed design. Founder 22 Nov (clickable): "Purchase wording" and "Lock and queue". Spec: `PRODUCT/APPROVED/PURCHASE_WORDING/RECORD/PURCHASE_WORDING_SPEC_CURRENT_VERSION_V1.md`. Masters: `PURCHASE_WORDING/MASTERS/b01–b08`. Prototype V305. Build in the Founder preview (planned app) on sample data. Run after line 130.

## Build
| # | What | Match |
|---|---|---|
| 1 | One shared small-print widget: text from a single table (spec §1) with prices read from the membership catalogue; link row Terms of use · Privacy policy · Restore purchases (Unlocks: without Restore) | spec §1 |
| 2 | Put it under the button on Seeker One plans, Unlocks, the ZYRA Family price sheet and Guardian One plans. On the sign-up membership step it sits **directly above the pinned button**, between the card and the button, and follows the swiped card (corrected 24 Nov, QUESTIONS 213: b04, b05, prototype V305). Remove the old lines named in spec §2 | b01–b06 |
| 3 | Guardian One table: "Chat in a Journey, when your Seeker allows it". This is the only table row line 131 changes: every other row stays as LOCK 25 builds it (honest-table rule, UPGRADE_PAGES spec V4 §5; QUESTIONS 213) | b06 |
| 4 | Guardian One **Start 14 days free** (corrected 24 Nov, QUESTIONS 205) opens **Before you pay** with the required tick; Continue to Apple is disabled until ticked | b07, b08, spec §3 |
| 5 | **Founder preview (QUESTIONS 205):** Terms of use, Privacy policy, Restore purchases and Continue to Apple each show the toast in spec "Correction 24 Nov" — no URL, no billing sheet, no restore result. Real app: trial wording only when the App Store product has the offer, else **Continue** (Q122) | spec correction 24 Nov |

## Not in this line
Real purchasing, receipts, trial eligibility and restore on the server (OA-ZYRA-317 item 7). The legal wording review is Fable's and the solicitor's (OA-ZYRA-320); if words change, only the table in item 1 changes.

## Checks
- b02, b03, b04, b05, b07 and b08 MATCH at 430 × 932. **b01 and b06 (QUESTIONS 213):** match the purchase part only — the title and the line under it, the note under the table (readable when scrolled to the end), the button, small print, link row and Not now, plus the b06 Chat row label. The other table rows are LOCK 25's and stay as built; a different table height or row set from the master is not a failure.
- Tests: every buy button has its small print and links. The sign-up small print switches with the card and sits directly above the pinned button. Continue to Apple is disabled until ticked. Each catalogue price appears once.
- Analyzer clean; no new failures.
