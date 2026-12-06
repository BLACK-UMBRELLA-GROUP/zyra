---
id: DOC-ZYRA-0572
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 13 - Seeker Journey tab (swipe cards, one per Journey place)
links: [DOC-ZYRA-0283, DR-ZYRA-277, AD-AIOS-115, DOC-ZYRA-0362, DOC-ZYRA-0530]
owner: ZYRA chat
---

# JOURNEY TAB — SPEC — V5 (LOCK 13 · LOCKED 31 OCT 2026 · DESIGN B LOCKED 1 DEC 2026)

V4 is in `../ARCHIVE/JOURNEY_TAB_SPEC_2026-12-01_V4.md`. **What changed (V5):** the Founder's decisions in the 1 Dec design review (DV-7 No Journey in the dashed card; the 1 Dec Begin Journey decisions; DR-ZYRA-433, DR-ZYRA-434, DR-ZYRA-435, DESIGN_RULES §12) are written into the sections below, and the sentences they replaced are removed. The app-wide rules (text sizes, buttons, corners, labels, tabs, sheets) are in the DESIGN_RULES spec (LOCK 52).

V3 is in `../ARCHIVE/JOURNEY_TAB_SPEC_2026-12-01_V3.md`. **What changed (V4):** nothing in the design. The corrections of 29 Nov (PF-21, four designs to try) and 1 Dec (PF-21 decided: **B · Profiles card only**; PF-25 button wording) are written into the table below; the full-bleed photo card, the bottom pill bar with arrows, and the dropped designs G, I and E are removed from this text (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is stated once. Founder's words are in `LOCK_RECORD.md` and in the version history at the end.

Masters (430 × 932 @3x) in `../MASTERS/`: j01 `one__no_journey`, j02 `one__journey_sara`, j03 `one__journey_aisha` (stage 1, "Begin Journey"), j04 `one__free_place`, j05 `one__three_journeys_maryam`, j06 `basic__no_journey`, j07 `basic__journey_sara`, j10–j12 `journey_options__sara / aisha / basic`. j02–j05 and j07 are design B (prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V406.html`; j03 from V416). Older pictures: `../ARCHIVE/MASTERS_2026-12-01_PF21/`, `../ARCHIVE/MASTERS_2026-12-01_PF25/`, `../ARCHIVE/MASTERS_V2/`.
The Journey page that the card's button opens is **not** changed by this spec.

| Item | Rule |
|---|---|
| Header | Title "Journey". Gold **•••** top-right (same as Profiles) **only while the card shown is a Journey** → opens the **Journey options page** (below) for that Journey |
| Dots | Under the title, one dot per **place**: Seeker One 3, Seeker Basic 1. Current = long gold pill (as Profiles) |
| Journey card — **design B · Profiles card** (one Journey per page) | The Profiles card surface, filling the space between the dots and the tab bar (**no dead space**; the photo area takes the spare height). Top to bottom: the other person's round photo 150 (gold ring when they are Seeker One); full name; the **ONE** pill below the name when they are Seeker One (PROFILES_DETAILS_CARD spec); gold caps "STAGE n OF 8 · <STAGE>" (11 pt, letter-spacing 1.2, `#845F24`); 8-segment progress bar, 70 % wide (4 pt high, 3 pt gaps; done `#C08A3A`, to come `rgba(62,46,30,.12)`); tiles **AGE · LOCATION**, then **NEXT STEP** full width; the button, full width, at the bottom of the card. Tiles as the Profiles card: ivory `rgba(250,245,236,.85)`, radius 16, shadow `0 4px 14px rgba(62,46,30,.06)`, label 11 pt caps letter-spacing 1 `#6E6257`, value 15 pt `#2B2420` |
| The card's button | The default button style (no solid gold). Both Seekers must tap Begin Journey before the Journey starts; it starts at Salam (DR-ZYRA-433; BLUEPRINT_2 JOURNEY_RULES V4 §4: "Begin: only when both are ready; starts at Salam"). Three states: **Begin Journey** (accepted, you have not begun — tapping it is your "ready to begin"; it does **not** send Salam) · **Waiting for <name> to begin Journey** (you have begun, they have not — disabled, the label stays readable, APP_COLOURS disabled rule) · **Continue Journey** (both have begun: the Journey is at Salam or later). Continue Journey opens today's Journey page at its current stage. Before both begin there is no other page: every accept lands here, on the new Journey's card (DR-ZYRA-435, REQUESTS_AND_GUARDIANS spec). The Guardian's card keeps "Open Journey" (GUARDIAN_TABS spec) |
| Main Guardian check (DR-ZYRA-434) | Meet the Guardians stays stage 3; the check sits on the card. Accepted and **you** have no Main Guardian: label "ACCEPTED · MAIN GUARDIAN NEEDED", Next step "Add your Main Guardian to begin", button **Add your Main Guardian** (opens the Guardian tab); it comes before the three button states, and once you have one the card returns to Begin Journey. The **other** person has none: no change on your card (you can begin and then see "Waiting for <name> to begin Journey"); they cannot begin until they have one. Begun, then a Main Guardian leaves: the button stays **Continue Journey**; Next step "Add your Main Guardian" / "Waiting for <name>'s Main Guardian"; the Journey page shows the hold at whatever stage it is at (DR-ZYRA-236) |
| Waiting for the Founder (not approved) | The card wording before both begin: label "ACCEPTED · READY TO BEGIN" / "WAITING TO BEGIN", the 8-step bar empty, Next step "You both choose to begin" / "<name> has begun. Your turn." / "<name> chooses to begin" (prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V423.html`), and the Main Guardian card wording above (prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V435.html`). Master j03 stays as it is until he approves; then it is re-rendered |
| Build and server | The one-tap start built in `connections_screen.dart` (DR-ZYRA-172/174) is replaced. The server today has no "ready" step and one tap starts the Journey (OA-ZYRA-317), so the Waiting state cannot be built until that server piece exists |
| Next-step line (the NEXT STEP tile) | Family Review open → "Family Review · N hours left"; this member's move → "Your turn: <action>" (Salam Exchange: send Salam · Compatibility reveal: choose to reveal · Guardian gate: add your Main Guardian · question stages: answer <stage name> · Family stage: answer Family Compatibility · Conversation: open the conversation); otherwise "Waiting for <first name>" |
| Order | Journeys first (most recent activity first), then free places |
| Free place card | Same size, dashed ivory card, centred: dashed gold circle with +, "Free place", "Find someone in Profiles". Tapping it opens the Profiles tab. No button and no ••• on this card |
| Moving | Swipe left / right for the next place — the same swipe as Profiles. No loop. There are no arrows and no bottom pill bar; the tab bar sits under the card |
| No Journey (j01, j06) | The **same dashed ivory card as Free place**, same size (DV-7, DESIGN_RULES §12). Inside, centred: Journey icon (the tab's two-person icon) in a 64 gold ring, "No Journey yet" (22 light), "You have 3 places. Send a Journey request from Profiles to begin." (Basic: "You have 1 place."), small gold-outline **Browse profiles** pill (40 high, LOCK 22 V3 empty-state style; Founder 22 Nov Decision 3, OA-ZYRA-397 g). No dots. The new master is dr26 `journey__no_journey` (DESIGN_RULES §14); j01 and j06 are replaced once it exists |
| **Seeker Basic** (j06, j07) | One place (one dot). Under the card / empty state: dashed upsell card — lock icon, "More Journeys come with Seeker One", "Up to 3 at once.", gold "See Seeker One ›" → Plans. The Journey card shrinks to leave room for it |
| **Journey options page** (j10–j12) | Pushed page inside the Journey tab (tab bar shown, Journey selected). Title "Journey". Head: 88 pt round photo with the gold ring; "<First> <Surname>" 24 light; gold small caps "STAGE n OF 8 · <STAGE>"; muted "<age> · <city> · <nationality>"; full-width gold **Continue Journey** — **no ••• button**. Then three floating cards filling the height to the tab bar (grow 4 : 1 : 2; rows share the card height, at least 46 each; thin dividers; gold icons): (**View Profile** → their profile · **Timeline** → the Journey Timeline · **Journey Bio** (locked until both share — muted, lock) · **Compatibility score** (locked until revealed — muted, lock)) · (**Guardians** → the Journey's Guardians page) · (**Report** → Report with this person · **End Journey** in red `#B84A42`, no chevron → today's End Journey confirmation). Unlocked Bio / Compatibility show a chevron and open the shared pages. All destination pages are today's pages, unchanged |
| Short screens | The photo sits beside the text when the photo area is too short (same rule as Profiles) |
| Never | No hearts anywhere; no counts of other members; no distances |
| Accessibility | Card announced "Journey with Sara, stage 4 of 8, Faith & Values, Family Review 41 hours left, 1 of 3"; Larger Text wraps the text block, never clips |
| Data | Preview: the existing sample Journeys and their stages (Sara / Aisha / Maryam in the masters are samples). Server: Journeys, stages, Family Review timers as built (DOC-ZYRA-0329 for the gaps) |

## Version history

| Date | Version | Change |
|---|---|---|
| 2026-10-30 | V1 | First version: full-bleed photo Journey card, dots, bottom pill |
| 2026-10-30 | V2 | Journey options becomes its own page, without the inner ••• (Founder: "why odes this page have 3 dots in it … its not needed also ensure for this page all buttons work") |
| 2026-10-31 | V3 | Journey options page: Monogram head + floating cards (Founder, Unity review 5 of 9: "After B · Monogram + cards"); masters j10–j12 replace j08 |
| 2026-11-22 | V3 | Founder Decision 3 (OA-ZYRA-397 g): no-Journey button is the small outlined pill (LOCK 22 V3); masters j01, j06 re-rendered |
| 2026-11-29 | V3 correction | PF-21: Founder "i feel this page is outdated ... take inpiration from profiles pagr"; "i dont want the big photo which takes up whole card"; four designs B, G, I, E to try in the Founder preview (queue line 154; QUESTIONS 247: ONE pill in B and I only) |
| 2026-12-01 | V3 correction | PF-21 decided: Founder "but im thinking just lock in b - profiel cards instead please" → **B only**; no preview switch; G, I, E dropped (DR-ZYRA-411; built by queue line 155) |
| 2026-12-01 | V3 correction | PF-25: "Begin Journey" at stage 1, "Continue Journey" after (DR-ZYRA-172/174); j03 re-rendered |
| 2026-12-01 | V4 | One clean text: design B written in; full-bleed card, bottom pill, arrows and the dropped designs removed. No change of meaning |
| 2026-12-01 | V5 | Both must begin: Begin Journey → Waiting for <name> → Continue Journey (DR-ZYRA-433); Main Guardian check on the card (DR-ZYRA-434); every accept lands on the card (DR-ZYRA-435); No Journey sits in the dashed Free place card (DV-7) |
