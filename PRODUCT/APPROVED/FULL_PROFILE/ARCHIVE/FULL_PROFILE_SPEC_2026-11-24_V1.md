---
id: DOC-ZYRA-FULLPROFILE-V1
type: SPEC
status: CURRENT
feature: FULL PROFILE (another member's profile page)
purpose: Spec for LOCK 41 - the page that opens when a member taps another Seeker outside the Profiles tab; replaces the old dark r_profile page
owner: ZYRA chat
---

# FULL PROFILE — SPEC — V1 (LOCKED 23 NOV 2026)

## Purpose
This page replaces the last old dark-Plum profile page. It is what opens when a member taps another Seeker outside the Profiles tab. The Profiles swipe cards are unchanged.

The 23 Nov walkthrough found this page still in the old style. Founder decisions that day (Claude chat, clickable):

| Decision | Founder's choice |
|---|---|
| Which old screen to redesign first | "Someone's full profile (Recommended)" |
| Layout | **"A · Big photo first (Recommended)"** |
| Lock | "Lock and queue now (Recommended)" |

Prototype V313, fixed reference copy `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V313.html`.

## 1. Where it opens
- Journey → ••• → View Profile.
- Tapping a person in Journey requests (received or sent).
- Introductions → View profile (Seeker; fp06).
- Any other place that links to "profile".

## 2. Layout, top to bottom (fp01)
1. Header: ••• on the right; no on-screen Back (Founder 30 Oct: "not one in app just prototype"): going back is the iOS edge swipe; the prototype's ‹ Back pill sits outside the phone (correction 24 Nov, QUESTIONS 200).
2. **Photo**: full width, at least 340 pt high and growing to take the free height so nothing is left empty at the bottom (correction 24 Nov), 22 pt corners. Tapping steps to the next photo. Page dots sit below (active dot 18 pt gold, others 6 pt). A Seeker One member gets the gold inner ring. With no photo, the first-name initial shows on the warm gradient.
3. **Name**: "<first> <surname>" in 28 pt light, with a small **ONE** outline pill for Seeker One. No age and town line under the name — they are already in the fact tiles (Founder 24 Nov). **From Introductions only:** a gold line under the name, people icon, "Put forward by <Guardian first name> · <relationship>" (fp06).
4. **Facts**: four ivory tiles, two by two: AGE · LOCATION · NATIONALITY · ETHNICITY.
5. **Main Guardian row**: group icon, "Main Guardian · <relationship>", "Walks every Journey with <first>", and green "✓ Verified" on the right.
6. **Compatibility score row**: opens the existing Compatibility page.
7. **Bottom action**, sticky over a soft fade:

| Situation | Action |
|---|---|
| In a Journey with them | **Continue Journey** (gold) — fp01 |
| They sent you a request | **Decline** (outline) + **Accept** (gold) — fp02 |
| Opened from Introductions (not yet answered) | **Decline** (outline) + **Request a Journey** (gold), the same two actions as the Introductions row — fp06. Decline goes back to Introductions with the existing toast; Request a Journey then shows **Request sent** |
| You sent them a request | **Request sent** (outline, disabled) |
| Otherwise | **Request a Journey** (gold) — fp03 |

## 3. ••• sheet (fp04)
- **Hide <first>**: hides at once, goes back, toast "Hidden. You can show them again in Settings → Hidden and blocked."
- **Report <first>**: opens the existing Report flow (LOCK 37 Report sent).
- **Block <first>** (red): blocks, goes back, toast "Blocked. They can no longer see you or contact you."
- **Cancel**.
- **In a Journey with them** (fp04 over fp01; preparing or active, as the app works today): Hide and Block keep the LOCK 16 rule (JOURNEY_BLOCK_HIDE V2) - its confirm sheet first; **Keep this Journey** does nothing; after confirming, the Journey ends, then hide or block, then the Journey tab with the LOCK 16 toast. The Hide and Block lines above are for someone you are not in a Journey with (correction 24 Nov, QUESTIONS 207).

## Correction 24 Nov (Founder, Introductions → View profile)
Founder 24 Nov (clickable "A", then: "we don't need the extra 25 · Nottingham since it's already in boxes… remove Noor's Journey Bio with more (whole text)… for introductions we leave the decline and request button since they don't swipe in this page"). For every full profile: no age · town line under the name, no Journey Bio note, the photo takes the freed height. From Introductions: the "Put forward by" line and Decline + Request a Journey. Masters fp01–fp05 re-rendered and fp06 added (old in `FULL_PROFILE/ARCHIVE/MASTERS_2026-11-24_INTRO`). Prototype V340.

## 4. Rules
- No private data appears before a Journey: no Journey Bio, private answers or Guardian names. One exception: on an introduction, the introducing Guardian's first name and relationship ("Put forward by …"), which the Introductions list already shows because that Guardian chose to put the person forward.
- Unverified members follow SIGN_UP V2 (first name only, town hidden, photos blurred, Verify to request).
- Text colours follow APP_COLOURS V9.

## 5. Masters
`FULL_PROFILE/MASTERS/fp01–fp06` at 430 × 932 @3x (re-rendered 24 Nov). Sample photos show initials only.

## 6. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-23 | First version (LOCK 41) |

## Correction 24 Nov (QUESTIONS 207)
- In a Journey (preparing or active), Hide and Block from ••• first show the LOCK 16 confirm sheet over the full profile — `fp05_in_journey__block_confirm.png` (Hide uses the same sheet with "End Journey and hide"). The toast appears only after confirming. Not in a Journey: Hide and Block act at once with their toasts, as §3. Prototype V337.
- `fp02_received__accept_decline.png` is not clipped (QUESTIONS 207); it was re-rendered on 24 Nov only for the Founder's correction above.
