# FIX BRIEF — SMALL-SCREEN FIT (LOCK 14 V9, correction 4) — 23 NOV 2026
**Needs: none.** LOCK record: `PRODUCT/APPROVED/APP_COLOURS/RECORD/LOCK_RECORD.md`, row 2026-11-23 22:30 KSA (correction 4, recorded 24 Nov).
Spec: `PRODUCT/APPROVED/APP_COLOURS/RECORD/APP_COLOURS_SPEC_CURRENT_VERSION_V9.md` → "Clearer text (V9)", row **Small-screen fit (23 Nov)**. Founder 23 Nov clickable "Small-screen check (Recommended)". Reference: fixed prototype copy `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V325.html`. Runs after line 126 (it uses the same contrast/fit test).

## Why
ZYRA Claude checked every prototype state (Seeker One, Seeker Basic, Guardian One, Guardian Basic) at 375 × 667 and 430 × 932, text scale 1.0 and 1.3. These were the only places that cut text, spilled off screen or fell under 4.5 : 1.

## Change
1. **Reading text is never cut with "…".** Names in Journey request cards, the Profile tab header name (Seeker and Guardian) and the Guardian card Journey access stage line wrap at word boundaries instead. Only one-line email previews in a list may end in "…".
2. **Guardian card, Journey access rows:** the stage line shows on two lines, `Stage 4 of 8` then the stage name (`Faith & Values`). Below 400 pt wide, the View and Chat pills stack (View above Chat). Rows grow with their text; the access list scrolls inside the card if it needs to. Masters `GUARDIAN_CARD/MASTERS/k02, k03, k06, k10, k13–k16, k18` re-rendered 23 Nov show this.
3. **Quick-access tiles (My ZYRA, Seeker and Guardian):** the four columns are always equal (a long word never widens its tile). "Introductions" and "Notifications" break only at their syllable (`Intro-` / `ductions`, `Notifi-` / `cations`) when they don't fit, per Q179–Q181.
4. **Profile tab buttons** (Preview · Edit · Switch): wrap onto a second line when they don't fit; never off screen.
5. **"No sound" badge** on video pages: white text on espresso at 78 % (`rgba(20,14,10,.78)`). It was dark text on a light-dark badge.
6. **Gold "Open Journey" button** on the Guardian Journeys card: espresso `#2B2420` text on the gold fill (V4 rule; it was white, 3.0 : 1). Masters `GUARDIAN_TABS/MASTERS/g09, g09b, g09c` re-rendered 23 Nov.
7. **Scan page caption** "Tap to scan their code": `#4F443A` (step-darker rule).
8. **Reference codes** (ZV-20817, ZS-48213) never break at their hyphen.
9. **Profiles card name - 12 pt above the fact tiles** (LOCK 4 V5; added 27 Nov by the question check, QUESTIONS 240). On the shared Profiles / full-profile card a fixed **12 pt** gap sits between the bottom of the name block (the name, or the "Put forward by" line under it when shown) and the top of the fact tiles, at every size and text scale. The gap never shrinks and no tile covers any part of the name, descenders included. Spec `PRODUCT/APPROVED/PROFILES_DETAILS_CARD/RECORD/PROFILES_DETAILS_CARD_SPEC_CURRENT_VERSION_V5.md` row Name; prototype V351 `pcDetails` (same in V378) draws it as `height:12px; flex:none`. Photo size rule, card scrolling, ink `#2B2420`, 28 pt light, ONE pill, tiles and the 3 : 1 threshold are unchanged. Today the build leaves 0 pt at 375 × 667, so the "y" of the name runs under the 85 % ivory AGE tile (Q238 proof, `PRODUCT/APPROVED/APP_COLOURS/BUILT/LINE141/Q238_POST145_2026-11-27/`).

## Not changed
Anything not listed in items 1–9. At 430 × 932, text scale 1.0, the visible changes are items **2, 5, 6 and 7** (item 5 changes the "No sound" badge colours and opacity; item 7 the Scan caption colour). Items 1, 3, 4 and 8 only show where text does not fit, mainly at 375 wide or text scale 1.3. *(Corrected 24 Nov, Fable, Codex pre-flight: the earlier sentence named only items 2 and 6. No change of meaning - items 5 and 7 were always part of the LOCK.)* *(27 Nov, question check, QUESTIONS 240: item 9 added from LOCK 4 V5. At 430 × 932 it can move the Profiles card's centred photo and name up to 6 pt; its masters already include the gap.)*

## Checks
- **Focused rendered-text replay (protected route; corrected 24 Nov, Fable).** The four every-screen drivers are opt-in and on hosted CI (line 143), so they are not this line's gate in full. From `SOURCE`, run only the groups for the changed screens through the protected driver, one command:
  `node tooling/no_git_driver.mjs flutter test --no-pub --dart-define=ZYRA_FULL_TEXT_AUDIT=true --name "^(Seeker|Basic plans|Guardian One|Family|Seekers|Safety|Phone) " test/zyra_clearer_text_contrast_test.dart test/zyra_clearer_text_contrast_430_test.dart test/zyra_clearer_text_contrast_large_375_test.dart test/zyra_clearer_text_contrast_large_430_test.dart`
  The four files are 375 × 667 / 1.0, 430 × 932 / 1.0, 375 × 667 / 1.3 and 430 × 932 / 1.3. If a changed screen sits in another group, add that group name to `--name`; if a group has no changed screen, it may be dropped. A filtered run gets no whole-app coverage credit (as line 126). Never the plain `flutter` command; if the driver refuses, QUESTION with the exact command and error line.
- Ordinary gate as every line: protected analyzer and ordinary regression (`node tooling/no_git_driver.mjs flutter analyze --no-pub` and `node tooling/no_git_driver.mjs flutter test --no-pub`).
- Compare with the re-rendered masters above at 430 × 932 @3x.
- **Item 9 (added 27 Nov, QUESTIONS 240):** the 3 Q238 frames at 375 × 667, scale 1.0, show no part of the name under a tile and the strict replay has 0 findings for it; the Profiles card at 430 × 932 is compared with `PRODUCT/APPROVED/PROFILES_DETAILS_CARD/MASTERS/profiles_tab__details_card_photo.png` and `profiles_tab__details_card_no_photo.png`.
- List files changed in the as-built record. Analyzer clean; no new failures.
