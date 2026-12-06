---
id: DOC-ZYRA-0529
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 4 V5 - page 1 of the Profiles card, shared with the full profile (same photo, name, tiles, Main Guardian row and Compatibility row)
links: [DR-ZYRA-276, DOC-ZYRA-0292, DOC-ZYRA-0314]
owner: ZYRA chat
---

# PROFILES DETAILS CARD — SPEC — V6 (LOCKED 24 NOV 2026)

V5 is in `../ARCHIVE/PROFILES_DETAILS_CARD_SPEC_2026-12-01_V5.md`. **What changed (V6):** nothing in the design. The corrections of 28 Nov (PF-2, PF-5, PF-10, PF-18) are written into the sections below and the sentences they overruled are removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is now stated once.

**V5 (24 Nov, prototype V351):** Founder: "the cards in introductions make them be in profiles also meaning i want same size and in profiles i want it to show main guardian and compatibility score button also". Page 1 of the Profiles card and page 1 of the full profile (FULL_PROFILE spec) are now **one shared card**. V4 (design 2 · big photo + tiles) is in `../ARCHIVE/PROFILES_DETAILS_CARD_SPEC_2026-11-24_V4.md`; its masters in `../ARCHIVE/MASTERS_2026-11-24_V4/`.

## Page 1, top to bottom (card padding 20 top, 16 sides and bottom)
| Part | Rule |
|---|---|
| Photo | First profile photo in a **150 pt circle** (shrinks to no less than 72 pt before anything else gives way), centred in the free space above the tiles; cover crop centred 15 % from the top. **Seeker One:** 1.5 pt gold ring `rgba(169,121,46,.75)` with a 3 pt gap. **Seeker Basic:** no ring. No photo: the warm gradient (no-photo master) |
| Name | "<first> <surname>", 28 pt light, 12 pt under the photo, centred on its own; long names wrap as before. **Seeker One:** the **ONE** pill sits **below the name**, centred, 7 pt under it (11 pt, letter-spacing 1, gold text, 1 pt gold border at 60 %, padding 3 × 8, fully round) — never beside the name. This placement applies everywhere a ONE pill goes with a name: Profiles card, Preview / Journey card, Network card and the Guardian Seekers cards. **12 pt above the fact tiles** (under the "Put forward by" line when it shows): a fixed gap that never shrinks, so no tile covers the name, descenders included (prototype V351 `pcDetails`; QUESTIONS 240). Unverified viewers: first name only (SIGN_UP V2) |
| Fact tiles | **AGE · LOCATION · NATIONALITY · ETHNICITY**, 2 × 2, 10 pt gaps; each tile radius 16, ivory `rgba(250,245,236,.85)`, soft shadow, padding 12 / 14; label 11 pt with 1 pt tracking `#6E6257`; value 15 pt `#2B2420`. Unverified viewers: LOCATION shows "Verify to see" |
| Main Guardian row | Group icon (gold), "Main Guardian · <relationship>" / "Walks every Journey with <first name>" only — **no "✓ Verified" badge** (everyone shown is verified). **Information only:** a tap on it does nothing (it sits above the photo tap zone and takes the tap). Same tile style, 10 pt above |
| Compatibility score row | Graph icon (gold), "Compatibility score", "See how your answers match", chevron; opens the existing Compatibility page (this row keeps its action); same tile style, 10 pt above |
| Colour | Both rows, and every card, use the shared ivory card surface — never plain white |
| Request a Journey | **Profiles tab only:** the request pill at the bottom of the card, 12 pt above (unchanged action and Sent state). The full profile puts its action in the tab-bar band instead (FULL_PROFILE spec) |

## Rules kept
- Tapping the card (outside the buttons) goes to the photo pages; the gold page dots show where you are. Swiping goes to the next person (Profiles tab only).
- Own profile Preview shows the same card; its Compatibility row only explains what others see.
- The Profiles **•••** bar holds Scan · Hide profile · Filters · Report (no item highlighted). It has **no Compatibility score item**: Compatibility score is reached only from the card's Compatibility score row.
- Larger Text: tiles grow taller and values wrap; the photo shrinks first. Fact labels and values wrap at word boundaries and are never split; a word wider than its half-width tile makes that tile take the full row (APP_COLOURS V9 row Label fit, Fact tiles - Q191; QUESTIONS 221). The 2 × 2 is the 430 × 932, text scale 1.0 layout.

## Masters (430 × 932 @3x)
`../MASTERS/profiles_tab__details_card_photo.png` (Seeker One, photo) · `../MASTERS/profiles_tab__details_card_no_photo.png` (no photo) · `../MASTERS/profiles_tab__options_bar.png` (the ••• bar). Allowed differences from the build until the masters are re-rendered: a "✓ Verified" badge on the Main Guardian row, and the ONE pill drawn beside the name.

## Change log
| Date | Version | Change |
|---|---|---|
| 2026-10-29 | V1 | LOCKed by the Founder |
| 2026-11-11 | V2–V4 | Gold ring = Seeker One; design 2; tile sizes |
| 2026-11-24 | V5 | One card with the full profile: 150 pt photo, name on one line with ONE pill, shared tiles, Main Guardian and Compatibility rows |
| 2026-11-24 | V5 | Question check (QUESTIONS 221): the Larger Text rule names the APP_COLOURS V9 fact-tile fit rule (Q191); locks nothing new |
| 2026-11-27 | V5 | Question check (QUESTIONS 240): the Name row states the fixed 12 pt gap above the fact tiles that prototype V351 already draws (`height:12px; flex:none`); locks nothing new |
| 2026-11-28 | V5 corrections | PF-2, PF-5: Main Guardian row without the Verified badge and without an action; ivory, never white (prototype V387) · PF-10: Compatibility score removed from the ••• bar (Founder: "since we have compatibility wcore in profile card noe we can remove it from 3 dots in profiles"; prototype V392) · PF-18: ONE pill below the name (Founder: "put it below the name as long as it doesnt effect a person wit ha long name"; prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V400.html`) |
| 2026-12-01 | V6 | The three corrections written into the table and rules above. No change of meaning |
