---
id: DOC-ZYRA-0362
type: SPEC
status: ARCHIVED (2026-12-01)
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 13 - Seeker Journey tab (swipe cards, one per Journey place)
links: [DOC-ZYRA-0283, DR-ZYRA-277, AD-AIOS-115]
owner: ZYRA chat
---

# JOURNEY TAB — SPEC — V3 (LOCKED 31 OCT 2026)

V2 is in `../ARCHIVE/JOURNEY_TAB_SPEC_2026-10-31_V2.md` (j08 in `../ARCHIVE/MASTERS_V2/`). **What changed (V3):** only the **Journey options page** — Monogram head + floating cards (Founder 31 Oct, Unity review 5 of 9: **"After B · Monogram + cards"**). Masters j10 (Sara), j11 (Aisha), j12 (Seeker Basic) replace j08.


V1 is in `../ARCHIVE/JOURNEY_TAB_SPEC_2026-10-30_V1.md`. **What changed (V2):** the Journey options page is now part of this LOCK
(master j08): today's expanded Journey card becomes its own page, **without the inner ••• button**, and every row works
(Founder 30 Oct: "why odes this page have 3 dots in it … its not needed also ensure for this page all buttons work").

Masters (430 × 932 @3x, prototype V73) in `../MASTERS/`: j01 `one__no_journey`, j02 `one__journey_sara`, j03 `one__journey_aisha`,
j04 `one__free_place`, j05 `one__three_journeys_maryam`, j06 `basic__no_journey`, j07 `basic__journey_sara`,
j08 `one__journey_options` (prototype V76).
Replaces today's Journey tab (three "Awaiting a Journey" boxes / Journey list cards). The Journey page that Continue Journey opens is **not** changed.

| Item | Rule |
|---|---|
| Header | Title "Journey". Gold **•••** top-right (same as Profiles) **only while the card shown is a Journey** → opens the **Journey options page** (below) for that Journey |
| Dots | Under the title, one dot per **place**: Seeker One 3, Seeker Basic 1. Current = long gold pill (as Profiles) |
| Journey card | Fills all the space between the dots and the bottom pill (**no dead space**). Radius 22, gold border at 60%. The other person's **main photo** full-bleed; dark fade on the lower 70%; on it, bottom-left: gold stage line "Stage 4 of 8 · Faith & Values" (12.5), **first name** 30 light, "27 · Birmingham" 15, an **8-segment progress bar** (gold up to the current stage, 4 high, 3 apart), and the **next-step line** (12, muted) |
| Next-step line | Family Review open → "Family Review · N hours left"; this member's move → "Your turn: <action>" (Salam Exchange: send Salam · Compatibility reveal: choose to reveal · Guardian gate: add your Main Guardian · question stages: answer <stage name> · Family stage: answer Family Compatibility · Conversation: open the conversation); otherwise "Waiting for <first name>" |
| Order | Journeys first (most recent activity first), then free places |
| Free place card | Same size, dashed border, centred: dashed gold circle with +, "Free place", "When you and someone both agree, your Journey starts here.", gold-outline **Browse profiles** (→ Profiles tab) |
| Moving | Swipe left / right on the card, or the arrows in the bottom pill. No loop; ‹ disabled on the first card, › on the last |
| Bottom pill | The Profiles request pill (LOCK 7): **‹ · Continue Journey · ›**; on a free place the middle reads **Browse profiles** (gold). Continue Journey → today's Journey page at its current stage |
| No Journey (j01, j06) | Centred in the space: Journey icon (the tab's two-person icon) in a 64 gold ring, "No Journey yet" (22 light), "You have 3 places. Send a Journey request from Profiles to begin." (Basic: "You have 1 place."), small gold-outline **Browse profiles** pill (40 high, LOCK 22 V3 empty-state style; Founder 22 Nov Decision 3, OA-ZYRA-397 g). No dots, no pill bar |
| **Seeker Basic** (j06, j07) | One place (one dot). Under the card / empty state: dashed upsell card — lock icon, "More Journeys come with Seeker One", "Up to 3 at once.", gold "See Seeker One ›" → Plans. The Journey card shrinks to leave room for it |
| **Journey options page** (j10–j12 — V3) | Pushed page inside the Journey tab (tab bar shown, Journey selected). Title "Journey". Head: 88 pt round photo with the gold ring; "<First> <Surname>" 24 light; gold small caps "STAGE n OF 8 · <STAGE>"; muted "<age> · <city> · <nationality>"; full-width gold **Continue Journey** — **no ••• button**. Then three floating cards filling the height to the tab bar (grow 4 : 1 : 2; rows share the card height, at least 46 each; thin dividers; gold icons): (**View Profile** → their profile · **Timeline** → the Journey Timeline · **Journey Bio** (locked until both share — muted, lock) · **Compatibility score** (locked until revealed — muted, lock)) · (**Guardians** → the Journey's Guardians page) · (**Report** → Report with this person · **End Journey** in red `#B84A42`, no chevron → today's End Journey confirmation). Unlocked Bio / Compatibility show a chevron and open the shared pages. All destination pages are today's pages, unchanged |
| Never | No hearts anywhere; no counts of other members; no distances |
| Accessibility | Card announced "Journey with Sara, stage 4 of 8, Faith & Values, Family Review 41 hours left, 1 of 3"; arrows are the swipe equivalents; Larger Text wraps the text block upward, never clips |
| Data | Preview: the existing sample Journeys and their stages (Sara / Aisha / Maryam in the masters are samples). Server: Journeys, stages, Family Review timers as built (DOC-ZYRA-0329 for the gaps) |
| 2026-11-22 | V3 | Founder Decision 3 (OA-ZYRA-397 g): no-Journey button is the small outlined pill (LOCK 22 V3), not the full-width gold button; masters j01, j06 re-rendered. Matches the build |

## Correction 29 Nov (PF-21; Founder — 4 designs to try on the phone)
Founder 28–29 Nov: "i feel this page is outdated ... take inpiration from profiles pagr" → designs in the prototype → "for a b and c i said i dont want the big photo which takes up whole card" → **"i want you to add b- g , i and e for codex and i gotta decide on the app"**.
The full-bleed photo Journey card above is **replaced**. The app carries **four designs** for the Seeker Journey tab so the Founder can choose on his phone; a **Founder preview** switch "Journey page design" picks one (**B** default). Founder preview only — members always see the default. After his choice, the other three and the switch are removed (follow-up line).

Shared parts (each looks the same wherever a design uses it; the design rows below say which parts each design shows): ivory surfaces and tiles as the Profiles card (tile `rgba(250,245,236,.85)`, radius 16, shadow `0 4px 14px rgba(62,46,30,.06)`, label 11 pt caps letter-spacing 1 `#6E6257`, value 15 pt `#2B2420`); 8-segment progress bar (4 pt, 3 pt gaps; done `#C08A3A`, to come `rgba(62,46,30,.12)`); gold caps 11 pt letter-spacing 1.2 `#845F24`; **Continue Journey** = the default button (PF-17); ONE pill below the name (PF-18) - B and I only, when the other person is Seeker One; a free place = dashed ivory card, plus icon, "Free place" / "Find someone in Profiles", opens Profiles. Header "Journey"; ••• (Journey options) only on the one-Journey designs while a Journey is shown.

| Design | Layout |
|---|---|
| **B · Profiles card** (one Journey per page) | Dots (one per place) under the title; swipe left/right for the next place (same swipe as Profiles). Card = Profiles card surface: round photo 150 (gold ring when Seeker One) and full name + ONE, gold caps "STAGE n OF 8 · <STAGE>", progress bar 70 % wide; the photo area takes the spare height. Tiles AGE · LOCATION, then NEXT STEP full width; Continue Journey full width at the bottom of the card |
| **G · Stage list** (one per page, swipe) | Card top: round photo 72 (gold ring when Seeker One; no ONE pill) + full name 22 light + "27 · City". Then an ivory panel listing all 8 stages (Salam Exchange · Compatibility Reveal · Guardian gate · Faith & Values · Building a Life · Navigating Life · Family Compatibility · Conversation), rows share the height: done = gold filled circle ✓, current = gold-ring circle with its number + "· now", to come = grey ring + number. Then NEXT STEP tile and Continue Journey |
| **I · Stage ring** (one per page, swipe) | Centre: the other person's photo (156) inside a 200 pt progress ring (8 pt, gold for stages done / 8, track `rgba(62,46,30,.10)`), badge "Stage n of 8" on the ring's bottom edge; full name + ONE; gold caps stage name. Tiles AGE · LOCATION, NEXT STEP; Continue Journey |
| **E · Ivory rows** (all places on one page) | No dots, no swipe, no •••. One ivory card per place sharing the height: round photo 84 (gold ring when Seeker One; no ONE pill), full name 19 light, gold caps "STAGE n OF 8 · <STAGE>", progress bar, next-step line 12.5 muted, chevron; tap = Continue Journey. Free places as the dashed card |

Next-step wording unchanged (rows above). Seeker Basic: one place, same designs, plus the existing "More Journeys come with Seeker One" card.
Masters (430 × 932 @3x, prototype ARCHIVE `ZYRA_PROTOTYPE_2026-11-29_V405.html`) in `../MASTERS/OPTIONS_2026-11-29/`: jt_B_profiles_card__sara, jt_B_profiles_card__free_place, jt_G_stage_list__sara, jt_I_stage_ring__sara, jt_E_ivory_rows__three, jt_E_ivory_rows__two_and_free. Old j01–j05/j07 stay as reference for the empty and Basic states only.

Question check 28 Nov (QUESTIONS 247): wording only - the ONE pill is in B and I (Seeker One only), as the design rows, masters and V405 already show; G and E mark Seeker One with the gold photo ring (LOCK 4 V2). No design change.

## Correction 1 Dec (PF-21 decided — B locked)
Founder 1 Dec (ZYRA Claude chat): "ydh add j and k also" then, in the same minute, **"but im thinking just lock in b - profiel cards instead please"**. The Journey tab is **design B · Profiles card only** (rows in the 29 Nov correction). **No Founder preview switch; G, I and E are dropped** (J and K were never queued). Everything else in the 29 Nov correction (shared parts, B row, free place, Seeker Basic card, ••• → Journey options, swipe, dots) stands.
Masters re-rendered as B (430 × 932 @3x, prototype ARCHIVE `ZYRA_PROTOTYPE_2026-12-01_V406.html`): j02_one__journey_sara, j03_one__journey_aisha, j04_one__free_place, j05_one__three_journeys_maryam, j07_basic__journey_sara. The full-bleed versions and the `OPTIONS_2026-11-29` folder are in `../ARCHIVE/MASTERS_2026-12-01_PF21/`. j01, j06, j10–j12 unchanged.

## Correction 1 Dec (PF-25 — button wording kept from DR-ZYRA-172/174)
Founder 1 Dec (artifact comment): "the very first time when not clicked its begin journey then after that its start journey". The design B card's button follows the existing rule (DR-ZYRA-172, DR-ZYRA-174, Aug 2026; still in `connections_screen.dart`): **"Begin Journey" while the Journey is still at its first stage (Salam Exchange)**, **"Continue Journey" once the Journey has moved past stage 1**. Read off the stage — no "opened" flag. Same default button. The Guardian's card keeps "Open Journey". Master j03_one__journey_aisha (Aisha, stage 1) re-rendered (old in `../ARCHIVE/MASTERS_2026-12-01_PF25/`). Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V416.html`.
