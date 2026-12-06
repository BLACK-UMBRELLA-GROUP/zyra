# BUILD BRIEF — SIGN UP V2 · LOOK AROUND BEFORE VERIFYING (DECISION 5b) — 22 NOV 2026
Founder design decisions, 22 Nov (Claude chat, clickable): Decision 5b **"B, but first name only"** and Guardians **"Yes, verified only"**. Design-100% pass (roadmap DOC-BUG-0067 §0, which lifts AD-AIOS-149 item 3 for design work). Spec: `PRODUCT/APPROVED/SIGN_UP/RECORD/SIGN_UP_SPEC_CURRENT_VERSION_V2.md` §1 (Verified only · Guardians verified only), §3.9, §6. Prototype V298. Build in the Founder preview on sample data, like the rest of the planned app. Run after lines 125 and 126.

## Build
| # | What | Make it match |
|---|---|---|
| 1 | **Retire the unverified gate page** on Profiles (Seeker) and Network (Guardian) | Unverified members see the normal Profiles / Network pages, changed as items 2–4 |
| 2 | **Profiles before verifying** | First name only (no surname line), age, nationality, ethnicity; Location value "Verify to see"; every photo blurred (all photo pages, the details-card circle, any face elsewhere) — Gaussian blur 14 pt, clipped to the photo frame, no overlay (QUESTIONS 198) — with the pill "Verify your identity to see photos" at the top of the card on every page (masters s31 details card, s35 photo page); request button reads **Verify to request a Journey** and opens the identity check — `SIGN_UP/MASTERS/s31_unverified__profiles.png` |
| 3 | **Guardian Network before verifying** | Initial and age as now; town line reads "Verify to see the town"; photos blurred; buttons **Verify to introduce** and **Verify to connect**, each opening the identity check — `s34_unverified__guardian_network.png` |
| 4 | **Guardians verified only** | Unverified Seeker: Guardian tab shows no Guardians, only the Add a Guardian card with "Verify your identity first. Guardians only link to verified members."; the card and the + button open the identity check — `s32_unverified__guardian_tab.png`. Setup step 3 Add a Guardian shows the verify card with **Verify now** instead of the ZYRA Code — `s33_unverified__setup_add_guardian.png`. Unverified Guardian: "Add your Seeker" stays in sign-up; the link request is held and sent only after their identity check passes |
| 5 | **Not shown** | An unverified member never appears in anyone's Profiles or Network (unchanged rule; add a test) |

## Not in this line
- Server side: the server must never send a surname, town or unblurred photo to an unverified account, and must refuse Journey requests and Guardian links from one. That is Fable's server work (OA-ZYRA-381 photo rule), not this line. The preview hides them on sample data only.

## Checks
- s31–s34 MATCH on 430 × 932.
- Tests: unverified sees no surname / town / clear photo; request, introduce, connect, Add a Guardian and + all route to the identity check; unverified member absent from others' lists; the old gate page is gone with its tests.
- Tests updated; no new failures; analyzer clean.
