---
id: DOC-ZYRA-PURCHASEWORDING-V2
type: SPEC
status: CURRENT
feature: PURCHASE WORDING
purpose: Spec for LOCK 38 - what every buy screen says (price, trial, renewal, cancelling, Terms/Privacy/Restore) and the Guardian One "Before you pay" step
owner: ZYRA chat
---

# PURCHASE WORDING — SPEC — V2 (LOCKED 22 NOV 2026)

V1 is in `../ARCHIVE/PURCHASE_WORDING_SPEC_2026-12-01_V1.md`. **What changed (V2):** nothing in the design. The corrections of 24 Nov (QUESTIONS 205 and 213) are written into the sections below and the sentences they overruled are removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is now stated once.

## Purpose
Every buy screen tells the member, next to the button, what they pay, when it renews and how to cancel. It also links to the Terms of use and the Privacy policy, and offers Restore purchases. Apple reviews these screens for this (App Review 3.1.2), and OA-ZYRA-320 requires every purchase screen to state what payment does and does not give. Founder 22 Nov (Claude chat, clickable): "Purchase wording (Recommended)", then "Lock and queue (Recommended)". Prototype V305 at `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ZYRA_PROTOTYPE_CURRENT_VERSION_V305.html`. The Guardian One wording A1 and A3 is the Founder-approved wording from 29 Oct (ZYRA chat note).

## Scope
These screens are built in the Founder preview (the planned app) on sample data. Prices are the current catalogue. Real purchases, receipts and restore logic belong to the server work (OA-ZYRA-317 item 7). The wording is subject to the solicitor's review of the member terms (OA-ZYRA-320). A legal change later is a word change only, made in one shared place.

## 1. Shared small print (one component)
Under the buy button, centred, 11.5 pt, `#6E6257` (sign-up membership step: directly above its pinned button, see §2):

| Key | Text |
|---|---|
| Seeker One | "14 days free, then £29.99 a month, renewing monthly until you cancel. Cancel at least 24 hours before it renews, in Apple settings. One free trial per person." |
| Guardian One | "14 days free, then £19.99 a month, renewing monthly until you cancel. Cancel at least 24 hours before it renews, in Apple settings. One free trial per person." |
| Seeker Basic | "One payment of £4.99, charged to your Apple ID. Not a subscription." |
| Compatibility Unlocks | "Charged once to your Apple ID. Not a subscription." |
| ZYRA Family | "<new monthly price> a month, renewing monthly until you cancel. Cancel at least 24 hours before it renews, in Apple settings." |

Under the small print is a link row in `#845F24`, 12 pt: **Terms of use · Privacy policy · Restore purchases**. Unlocks show only Terms · Privacy. Terms and Privacy open the hosted pages. Restore purchases checks the Apple ID for earlier purchases and confirms the result.

## 2. Where it appears
| Screen | Button | Small print | Master |
|---|---|---|---|
| Seeker One plans (upgrade) | Start 14 days free | Seeker One. The old "Cancel any time in Apple settings" line goes; "You keep everything you have now." stays above the table's end | b01 |
| Compatibility Unlocks | Continue | Unlocks (replaces "Purchase terms · Purchasing isn't available yet") | b02 |
| ZYRA Family price sheet (Guardian card) | Continue with Apple | ZYRA Family | b03 |
| Sign-up "Choose your membership" | Pay £4.99 for Seeker Basic / Start 14 days free, then £29.99 a month | Follows the card swiped to: Basic / Seeker One (replaces "Checkout is not available in this preview."). Sits **directly above the pinned button**, between the card and the button (QUESTIONS 213) | b04, b05 |
| Guardian One plans | Start 14 days free, which opens Before you pay (§3) | Guardian One. The old cancel line goes; "A Seeker can also cover you with a ZYRA Family place." stays | b06 |

The Guardian One table row "Chat in a Journey" now reads **"Chat in a Journey, when your Seeker allows it"** (A1). It is the only table row this LOCK changes: every other row stays LOCK 25's (UPGRADE_PAGES spec V4, honest-table rule §5; QUESTIONS 213).

## 3. Before you pay (Guardian One, A3) — b07, b08
- Title "Before you pay" (no on-screen Back (Founder 30 Oct: "not one in app just prototype"): going back is the iOS edge swipe; the prototype's ‹ Back pill sits outside the phone (correction 24 Nov, QUESTIONS 200)). One ivory card with three blocks, separated by thin lines:
  - "Guardian One makes chat possible. It does not guarantee it."
  - "**<Seeker> decides.** <Seeker> chooses a Main Guardian and switches chat on or off for every other Guardian, Journey by Journey."
  - "**Chat follows the Journey.** It opens at the stages that allow it, and stops if the Journey ends or either family blocks."
- Tick box row: "I understand <Seeker> decides." This is required. Ticked: gold fill `#C08A3A` with an espresso tick.
- **Continue to Apple** (gold) stays disabled (faded) until the box is ticked, then opens Apple's subscription sheet. The Guardian One small print and link row sit under it. No tab bar on this page.
- <Seeker> is the linked Seeker's first name.

## 3b. Real app and Founder preview
- **Guardian One trial is 14 days**, like Seeker One; one free trial per verified person (Founder 12 Nov, QUESTIONS 118/122/205).
- **Real app:** trial wording and the "Start 14 days free" button show only when the App Store product carries that introductory offer; otherwise **Continue**, with no price or trial claim (QUESTIONS 122).
- **Founder preview (no store products):** shows the designed wording on sample data, and these actions show a toast, as in the prototype: Terms of use → "The terms of use open here." · Privacy policy → "The privacy policy opens here." · Restore purchases → "ZYRA checks your Apple ID for earlier purchases." · Continue to Apple (and Seeker One "Start 14 days free") → "Apple's subscription sheet opens here." No URL, no billing sheet, no restore result.

## 4. Rules
- The small print always sits next to its button. It is never hidden behind a "more" link.
- Prices come from the catalogue, never hard-coded twice.
- Text colours follow APP_COLOURS V9.

## 5. Masters
`PURCHASE_WORDING/MASTERS/b01–b08` at 430 × 932 @3x (§2, §3). b06–b08 re-rendered 24 Nov with the 14-day trial (prototype V336; old in `../ARCHIVE/MASTERS_2026-11-24_7DAY/`). b01 and b06 show the prototype's full plan table as background only: their check covers the title and the line under it, the note under the table (readable when scrolled to the end), the button, the small print, the link row and Not now, plus the b06 Chat row label. Which table rows show is decided by the UPGRADE_PAGES spec (honest-table rule).

## 6. Risks and dependencies
- The solicitor's review may change words (OA-ZYRA-320, Fable). The terms and the privacy policy pages must exist before purchases open.
- Restore purchases and the trial-once-per-person rule need the server and the purchases service (OA-ZYRA-317).

## 7. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-22 | First version (LOCK 38) |
| V1 correction | 2026-11-24 | QUESTIONS 205: Guardian One trial 14 days (the first text said 7 in error); real-app and Founder-preview rules |
| V1 correction | 2026-11-24 | QUESTIONS 213: on the sign-up membership step the small print sits directly above the pinned button (as b04, b05); this LOCK changes only the purchase wording and the Guardian One Chat row |
| V2 | 2026-12-01 | Both corrections written into §1–§3b and §5. No change of meaning |
