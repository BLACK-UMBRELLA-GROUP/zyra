---
id: DOC-ZYRA-0530
type: SPEC
status: ARCHIVED (2026-12-01)
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 13 - Seeker Journey tab (swipe cards, one per Journey place)
links: [DOC-ZYRA-0283, DR-ZYRA-277, AD-AIOS-115, DOC-ZYRA-0362]
owner: ZYRA chat
---

# JOURNEY TAB — SPEC — V4 (LOCK 13 · LOCKED 31 OCT 2026 · DESIGN B LOCKED 1 DEC 2026)

V3 is in `../ARCHIVE/JOURNEY_TAB_SPEC_2026-12-01_V3.md`. **What changed (V4):** nothing in the design. The corrections of 29 Nov (PF-21, four designs to try) and 1 Dec (PF-21 decided: **B · Profiles card only**; PF-25 button wording) are written into the table below; the full-bleed photo card, the bottom pill bar with arrows, and the dropped designs G, I and E are removed from this text (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is stated once. Founder's words are in `LOCK_RECORD.md` and in the version history at the end.

Masters (430 × 932 @3x) in `../MASTERS/`: j01 `one__no_journey`, j02 `one__journey_sara`, j03 `one__journey_aisha` (stage 1, "Begin Journey"), j04 `one__free_place`, j05 `one__three_journeys_maryam`, j06 `basic__no_journey`, j07 `basic__journey_sara`, j10–j12 `journey_options__sara / aisha / basic`. j02–j05 and j07 are design B (prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V406.html`; j03 from V416). Older pictures: `../ARCHIVE/MASTERS_2026-12-01_PF21/`, `../ARCHIVE/MASTERS_2026-12-01_PF25/`, `../ARCHIVE/MASTERS_V2/`.
The Journey page that the card's button opens is **not** changed by this spec.

| Item | Rule |
|---|---|
| Header | Title "Journey". Gold **•••** top-right (same as Profiles) **only while the card shown is a Journey** → opens the **Journey options page** (below) for that Journey |
| Dots | Under the title, one dot per **place**: Seeker One 3, Seeker Basic 1. Current = long gold pill (as Profiles) |
| Journey card — **design B · Profiles card** (one Journey per page) | The Profiles card surface, filling the space between the dots and the tab bar (**no dead space**; the photo area takes the spare height). Top to bottom: the other person's round photo 150 (gold ring when they are Seeker One); full name; the **ONE** pill below the name when they are Seeker One (PROFILES_DETAILS_CARD spec); gold caps "STAGE n OF 8 · <STAGE>" (11 pt, letter-spacing 1.2, `#845F24`); 8-segment progress bar, 70 % wide (4 pt high, 3 pt gaps; done `#C08A3A`, to come `rgba(62,46,30,.12)`); tiles **AGE · LOCATION**, then **NEXT STEP** full width; the button, full width, at the bottom of the card. Tiles as the Profiles card: ivory `rgba(250,245,236,.85)`, radius 16, shadow `0 4px 14px rgba(62,46,30,.06)`, label 11 pt caps letter-spacing 1 `#6E6257`, value 15 pt `#2B2420` |
| The card's button | The default button style (no solid gold). It reads **"Begin Journey"** while the Journey is still at its first stage (Salam Exchange) and **"Continue Journey"** once the Journey has moved past stage 1 — read off the stage, with no "opened" flag (DR-ZYRA-172, DR-ZYRA-174; Founder 1 Dec, PF-25: "the very first time when not clicked its begin journey then after that its start journey"). It opens today's Journey page at its current stage. The Guardian's card keeps "Open Journey" (GUARDIAN_TABS spec) |
| Next-step line (the NEXT STEP tile) | Family Review open → "Family Review · N hours left"; this member's move → "Your turn: <action>" (Salam Exchange: send Salam · Compatibility reveal: choose to reveal · Guardian gate: add your Main Guardian · question stages: answer <stage name> · Family stage: answer Family Compatibility · Conversation: open the conversation); otherwise "Waiting for <first name>" |
| Order | Journeys first (most recent activity first), then free places |
| Free place card | Same size, dashed ivory card, centred: dashed gold circle with +, "Free place", "Find someone in Profiles". Tapping it opens the Profiles tab. No button and no ••• on this card |
| Moving | Swipe left / right for the next place — the same swipe as Profiles. No loop. There are no arrows and no bottom pill bar; the tab bar sits under the card |
| No Journey (j01, j06) | Centred in the space: Journey icon (the tab's two-person icon) in a 64 gold ring, "No Journey yet" (22 light), "You have 3 places. Send a Journey request from Profiles to begin." (Basic: "You have 1 place."), small gold-outline **Browse profiles** pill (40 high, LOCK 22 V3 empty-state style; Founder 22 Nov Decision 3, OA-ZYRA-397 g). No dots |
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

## Correction 1 Dec (PF-25 revised — both must begin; replaces the row "The card's button" in the table above)
Founder 1 Dec (clickable answer, his words): "no its begin journeyd does send salam . they bot hhave to clcik begin journey to begin journey.. so maybe its gotta say waiting for x to begin journey then once they begin they start with salam and after that its continue journey".

The design B card button has three states:

| State | Button | Notes |
|---|---|---|
| Accepted, you have not begun | **Begin Journey** | Tapping it is your "ready to begin". It does not send Salam. |
| You have begun, the other person has not | **Waiting for <name> to begin Journey** | Disabled; the label stays readable (APP_COLOURS disabled rule). |
| Both have begun (the Journey is at Salam or later) | **Continue Journey** | The Journey starts at Salam only when both have begun. |

Sources and conflict: this matches BLUEPRINT_2 JOURNEY_RULES V4 §4 ("Begin: only when both are ready; starts at Salam"). It replaces "Begin Journey while the Journey is at stage 1" (DR-ZYRA-172/174 as built in `connections_screen.dart`, where one tap starts the Journey). The Founder's decision and the CURRENT blueprint take priority; the decision-register row is with Fable. Server today (blueprint §4): "Ready: Missing", "Begin: Different — one person's tap starts it" (OA-ZYRA-317), so the Waiting state cannot be built in the app until that server piece exists.

Not approved yet (shown in prototype V423 for the Founder to judge): the card wording before both begin — label "ACCEPTED · READY TO BEGIN" / "WAITING TO BEGIN", 8-step bar empty, Next step lines "You both choose to begin" / "<name> has begun. Your turn." / "<name> chooses to begin". Master j03 stays as it is until that wording is approved, then it is re-rendered. Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V423.html`.

## Correction 1 Dec (Main Guardian check at Begin Journey)
Founder 1 Dec (clickable): **"Keep at stage 3, check at Begin (Recommended)"** — asked whether Meet the Guardians (the stage formerly called Guardian Gate) should move to after Salam. The stage order stays; the Main Guardian check moves to the card, in line with DR-ZYRA-236 (nothing in a Journey moves while either Seeker lacks a Main Guardian; End still works).

| State | Card | Notes |
|---|---|---|
| Accepted, **you** have no Main Guardian | Label "ACCEPTED · MAIN GUARDIAN NEEDED"; Next step "Add your Main Guardian to begin"; button **Add your Main Guardian** (opens the Guardian tab) | Comes before the three button states above. Once you have a Main Guardian the card returns to Begin Journey. |
| Accepted, the other person has no Main Guardian | No change on your card: you can tap Begin Journey and then see "Waiting for <name> to begin Journey" | They cannot begin until they have one. |
| Begun, a Main Guardian leaves | Button stays **Continue Journey**; Next step "Add your Main Guardian" / "Waiting for <name>'s Main Guardian" | The Journey page shows the hold on whatever stage it is at. |

Card wording is shown in prototype V435 for the Founder to judge with the other not-yet-approved card wording above. Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V435.html`.
