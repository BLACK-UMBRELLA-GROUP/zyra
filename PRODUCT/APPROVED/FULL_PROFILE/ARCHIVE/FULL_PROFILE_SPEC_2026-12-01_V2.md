---
id: DOC-ZYRA-FULLPROFILE-V2
type: SPEC
status: ARCHIVED (2026-12-01)
feature: FULL PROFILE (another member's profile page)
purpose: Spec for LOCK 41 V2 - the page that opens when a member taps another Seeker outside the Profiles tab, now in the Profiles card style
owner: ZYRA chat
---

# FULL PROFILE — SPEC — V2 (LOCKED 24 NOV 2026)

## Purpose
The full profile should look like the Profiles tab, so a member always recognises a profile. V1 (23 Nov, "A · Big photo first") is in `../ARCHIVE/FULL_PROFILE_SPEC_2026-11-24_V1.md`.

Founder 24 Nov (Claude chat), in order:
- Introductions → View profile showed the old full-screen page in the built app (that is the old screen this line replaces).
- "option a… we don't need the extra 25 · Nottingham since it's already in boxes… remove Noor's Journey Bio with more (whole text)"; "for introductions we leave the decline and request button since they don't swipe in this page".
- Photo style (clickable): **"B · Small round (Recommended)"**.
- "Introduction in top left like how profiles looks… tap to scroll through photos (not swipe, as that in Profiles moves to the next user)… the cards in introductions make them be in profiles also… same size… in profiles I want it to show Main Guardian and compatibility score".
- "include the profile card style in introduction and where profiles has the nav bar introductions has Decline and Request a Journey… ensure the cards are the same size… this includes the gold photo icon profiles has on top".
- Introductions stay one-way (GUARDIAN_TABS g07): "I'm ok with this" (option A).

Prototype V351, fixed copy `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-24_V351.html`.

## 1. Where it opens
- Journey → ••• → View Profile.
- Tapping a person in Journey requests (received or sent).
- Introductions → View profile (Seeker).
- Any other place that links to "profile".

## 2. Layout — the Profiles screen with a different bottom (fp01–fp07)
| Part | Rule |
|---|---|
| Title | Top left, the Profiles title style, with ••• on the right. Words by where it opened: **Introduction** (from Introductions) · **Journey request** (a request you received or sent) · **Journey** (you are in a Journey with them) · **Profile** (anywhere else). No on-screen Back: the iOS edge swipe goes back |
| Photo pages | The gold page dots under the title, exactly as Profiles (page 1 = details, then one page per photo). **Tap the card** to go to the next page; it wraps to page 1. No swiping here — on Profiles a swipe means the next person |
| Card | The **same card, same size and place** as the Profiles card (measured 388 × 693 pt on a 430 × 932 phone in both). Page 1 is the shared details card (PROFILES_DETAILS_CARD V5): round photo, name + ONE pill, four fact tiles, Main Guardian row, Compatibility score row. Other pages: the photo, full card |
| From Introductions only | Under the name, gold, people icon: "Put forward by <Guardian first name> · <relationship>" (fp06) |
| Bottom | Where Profiles has the tab bar, the action for the situation, in the same 58 pt band (no tab bar on this page) |

| Situation | Bottom action |
|---|---|
| In a Journey with them | **Continue Journey** (gold) — fp01 |
| They sent you a request | **Decline** + **Accept** — fp02 |
| You sent them a request | **Request sent** (outline, disabled) |
| Opened from Introductions (not yet answered) | **Decline** + **Request a Journey** — fp06, fp07. Decline returns to Introductions with the existing toast; Request a Journey then shows **Request sent** |
| Otherwise | **Request a Journey** (gold) — fp03 |

Because the Request button moves to the bottom band, page 1 has a little more space above the tiles than the Profiles card — accepted by the Founder.

## 3. ••• sheet (fp04, fp05)
- **Hide <first>**: hides at once, goes back, toast "Hidden. You can show them again in Settings → Hidden and blocked."
- **Report <first>**: opens the existing Report flow (LOCK 37 Report sent).
- **Block <first>** (red): blocks, goes back, toast "Blocked. They can no longer see you or contact you."
- **Cancel**.
- **In a Journey with them** (preparing or active): Hide and Block show the LOCK 16 confirm sheet first (fp05; Hide uses the same sheet with "End Journey and hide"); **Keep this Journey** does nothing; after confirming, the Journey ends, then hide or block, then the Journey tab with the LOCK 16 toast (QUESTIONS 207).

## 4. Rules
- No private data appears before a Journey: no Journey Bio, private answers or other members' Guardian names. "Put forward by …" names the member's **own** Guardian (introductions are one-way: GUARDIAN_TABS g07).
- Unverified members follow SIGN_UP V2 (first name only, town shows "Verify to see", photos blurred, Verify to request).
- Text colours follow APP_COLOURS V9; the tile and row sizes are the shared ones in PROFILES_DETAILS_CARD V5.

## 5. Masters (430 × 932 @3x, `FULL_PROFILE/MASTERS/`)
fp01_in_journey__continue · fp02_received__accept_decline · fp03_profiles__request_a_journey · fp04_options__hide_report_block · fp05_in_journey__block_confirm · fp06_introduction__put_forward · fp07_introduction__photo_page. Earlier masters: `ARCHIVE/MASTERS_2026-11-24_CARD`.

## 6. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-23 | First version (LOCK 41): big photo first |
| V2 | 2026-11-24 | Profiles card style: title by context, gold page dots, same card, tap for photos, action in the tab-bar band; no age · town line, no Journey Bio note; Introductions entry with "Put forward by" and Decline + Request a Journey; fp07 new |

## Correction 28 Nov (phone review PF-2, PF-5)
Same as PROFILES_DETAILS_CARD correction 28 Nov: the Main Guardian row has no "✓ Verified" badge and no action (a tap does nothing; it sits above the photo tap zone); ivory card surface, never white. In fp01–fp07 the badge is the only allowed difference. Reference `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V387.html`.
