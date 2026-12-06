---
id: DOC-ZYRA-OFFERS-V1
type: SPEC
status: CURRENT
feature: OFFERS
purpose: Spec for LOCK 47 - Delete page "Need a break instead?" card, cancel offer (Growth / Normal), Eid gifts, Ramadan gift draw, and the Profile header plan label
owner: ZYRA chat
---

# OFFERS — SPEC — V1 (LOCKED 23 NOV 2026)

## Purpose
These ideas come from the Founder on 23 Nov (Claude chat): offer Pause before someone deletes their account; offer a discount when a One member cancels; Eid gifts; and a Ramadan gift draw. Each choice was made by clickable question, then "Lock and queue (Recommended)". Fixed prototype reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V334.html`. All pages use the Settings style (LOCK 37) and the V9 clearer-text rules (LOCK 14).

## Decisions
| Item | Founder choice |
|---|---|
| Delete → Pause | "A · Card on Delete page (Recommended)". Seekers only (Guardians have no Pause) |
| Cancel offer | Growth (below an admin member target): 3 months half price, the same person again **once every 6 months** (clickable). Normal (target reached): 1 month half price, **once a year** |
| Eid gifts | Seeker One: Eid al-Fitr 3 Compatibility Unlocks, Eid al-Adha 25% off the next month. Guardian One: 25% off the next month at both Eids. Seeker Basic: 1 Unlock at each Eid (clickable). Guardian Basic: 3 days of Guardian One at each Eid (clickable, after the fairness table) |
| Ramadan | "B · Fixed draw" (one tap to enter, free, no daily logins) |
| Profile header | Plan name only: "SEEKER ONE" / "SEEKER BASIC" / "GUARDIAN ONE" / "GUARDIAN BASIC" (Founder prototype comment: "seeker" was said twice) |

## Fairness (a year, at today's prices)
| Plan | Gifts | Worth |
|---|---|---|
| Seeker One | 3 Unlocks + 25% off one month, plus the cancel offer | ≈ £14.49 |
| Seeker Basic | 1 Unlock at each Eid | ≈ £5.98 |
| Guardian One | 25% off one month at each Eid, plus the cancel offer | ≈ £10.00 |
| Guardian Basic | 3 days of Guardian One at each Eid | ≈ £4.00 |

Each One plan gets about 2½ times what the matching Basic plan gets, and only One plans get the cancel offer. The Ramadan draw is open to everyone because it must be free to enter.

## 1. Delete my account — "Need a break instead?" (o01)
At the top of the Delete page (Seekers only), above WHAT HAPPENS, a gold-edged card:
- Pause icon · "Need a break instead?"
- "Pause My Profile hides you and keeps everything as it is. Come back whenever you’re ready."
- "If you delete and come back later, you start again: a new identity check, and the £4.99 joining fee if you choose Seeker Basic."
- Outline button **Pause my profile** → the Pause My Profile page (LOCK 44).

No extra step: the Delete flow is otherwise unchanged (Apple requires deleting to stay easy). Members never pay for the identity check itself; the £4.99 Seeker Basic joining fee covers it, and the record that someone paid goes with the deleted account (pricing V6).

## 2. Cancel offer (o02–o04)
Membership → **Cancel membership** (LOCK 42) opens a sheet before App Store:
- Gift icon. Growth: "Half price for 3 months?" / "£14.99 a month for the next 3 months. After that it’s £29.99 a month, as now." Normal: "Stay for half price?" / "Your next month is £14.99 instead of £29.99. After that it’s £29.99 a month, as now." Guardian One: £9.99 instead of £19.99.
- Small text: "A thank-you for being with us. Offered once every 6 months." (Normal: "once a year".) "Charged to your Apple ID; cancel any time in App Store."
- Gold **Stay for £14.99 a month** (Normal: **Stay for £14.99**) → offer applied; toast "Thank you for staying. Your offer starts at your next renewal."
- **Continue to cancel** → App Store subscriptions, as now.
- Who: paid Seeker One and Guardian One only; never during a free trial; at least 2 paid months; one discount at a time (no stacking with an Eid discount; the bigger one applies). Not eligible → straight to App Store as now.
- Admin setting: **member target** (a number only the Founder sets). Below it = Growth, at or above it = Normal.
- The same offer is set up for Apple's own cancel screen (Apple Retention Messaging), so people who cancel in iPhone Settings see it too.

## 3. Eid gifts (o05–o09, o12)
- On Eid day a My ZYRA "Needs you" card: "Eid Mubarak — a gift from ZYRA" · "Open to see your Eid gift." · **See my gift**.
- Page **Eid Mubarak**: gift icon; "Eid Mubarak, <first name>"; "Thank you for being part of ZYRA. May Allah accept from you and your family."; card YOUR EID GIFT with the gift for that plan and Eid (Decisions table); gold **Thank you**.
- Gift wording: "3 Compatibility Unlocks" / "Added to your account. Use them on any Journey, any time." · "25% off your next month" / "Your next <plan> payment is £22.49 instead of £29.99 (Guardian One £14.99 instead of £19.99). Nothing to do — it applies by itself." · "1 Compatibility Unlock" / "A small Eid gift. Use it on your Journey — see how you match on one topic." · "3 days of Guardian One" / "For 3 days from Eid day you can chat in your Seekers’ Journeys and write in the Guardian Circle. It stops by itself — nothing to pay."
- The Eid al-Fitr / Eid al-Adha switch at the top is **prototype only**; the app shows the current Eid.
- Paid members only for One gifts (not during a free trial). Admin sets each Eid's date every year.

## 4. Ramadan gift draw (o10–o11)
- My ZYRA card during Ramadan: "Ramadan gift draw" · "Enter once for a chance to win 6 months of ZYRA One. Free to enter." · **Enter**.
- Page: "Ramadan Mubarak" · "Enter once for a chance to win 6 months of ZYRA One. Free to enter — no payment and nothing to buy." HOW IT WORKS: Tap Enter once (one entry per person, any member can enter) · Winners chosen after Ramadan (at random, told in the app on Eid al-Fitr) · Win 6 months of ZYRA One (Seeker One or Guardian One; it doesn’t renew by itself).
- **Official rules** (in the app, Apple 5.3): run by ZYRA (Black Umbrella Group); free; one entry per person; 18+; winners chosen at random and must have a verified account to claim; prize 6 months with no renewal charge; "Apple is not a sponsor of this draw and is not involved in it in any way." Nothing follows it: no "Full terms" line and no web link (corrected 24 Nov, QUESTIONS 218 - the prototype's "Full terms: zyra.app/ramadan-draw" was sample text; a web rules page is legal work, parked).
- **Enter the draw** → "You’re in. We’ll tell you on Eid al-Fitr if you’ve won. Ramadan Mubarak."
- Any signed-in member can enter, including unverified, so entry is genuinely free (UK Gambling Act free draw).
- **Not live until** Fable's UK legal check and a faith advisor's view are recorded. The number of prizes is set by the admin.

## 5. Profile header (o13–o14)
Under the name, the plan label alone: SEEKER ONE / SEEKER BASIC / GUARDIAN ONE / GUARDIAN BASIC (was "SEEKER ONE · SEEKER").

## Masters
`../MASTERS/o01–o14` (430 × 932 @3x, prototype V334, placeholder photos).

## Server (Fable)
App Store promotional and retention offers (half price, Growth 3 months / Normal 1 month), eligibility (paid time, wait between offers, no stacking), admin member target, Eid dates and gifts, Unlock grants, Guardian Basic 3-day access, Ramadan entries and winner draw. The app screens are built first on sample data; real offers switch on only when App Store payments are live.
