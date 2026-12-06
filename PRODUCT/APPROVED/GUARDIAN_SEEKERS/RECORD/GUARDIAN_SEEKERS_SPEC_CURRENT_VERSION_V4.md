---
id: DOC-ZYRA-GSEEKERS-V4
type: SPEC
status: CURRENT
feature: GUARDIAN SEEKERS PAGE
purpose: Spec for LOCK 35 - Guardian's Seekers tab as full-height swipe cards like the Seeker's Guardian page
owner: ZYRA chat
---

# GUARDIAN SEEKERS PAGE — SPEC — V4 (LOCK 35 · LOCKED 18 NOV 2026 · ONE DESIGN WITH THE GUARDIAN TAB 1 DEC 2026)

V3 is in `../ARCHIVE/GUARDIAN_SEEKERS_SPEC_2026-12-02_V3.md`. **What changed (V4):** the Founder's 2 Dec choice "No edges, as 13 Nov" (DR-ZYRA-440) is written into §3: the Invite card has no gold or dashed edge.

V2 is in `../ARCHIVE/GUARDIAN_SEEKERS_SPEC_2026-12-01_V2.md`. **What changed (V3):** the Founder's 1 Dec choice to remove the Guardian Circle row from the Seeker page (DR-ZYRA-438) is written into §2.

V1 is in `../ARCHIVE/GUARDIAN_SEEKERS_SPEC_2026-12-01_V1.md`. **What changed (V2):** the Founder's 1 Dec design review (DV-3, DR-ZYRA-423: the Guardian's Seekers tab and the Seeker's Guardian tab use one card design; Guardian Circle only from the header chat icon) is written in, and the older card (76 pt monogram, rows, Circle row) is removed. This spec is now the **only** description of the Seekers tab; the GUARDIAN_TABS spec points here. The app-wide rules (text sizes, buttons, corners, labels, tabs, sheets) are in the DESIGN_RULES spec (LOCK 52). Founder's words are in `LOCK_RECORD.md`.

Decisions: Founder 18 Nov (LOCK 35: "redesign this page - take inspiration from seeker one guardian page"; "whers chat icon on this page like seeker one"); Founder 28 Nov comment "this page also needs modernising taking inspiration from the seeker one style"; Founder 1 Dec 22:20 "is ther no way they can somehow combine" and 22:27 (the Circle row removed) → DV-3 locked (DR-ZYRA-423). Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V473.html` (Guardian side → Seekers).

## 1. The page

| Item | Rule |
|---|---|
| Header | Title "Seekers"; on the right two round buttons: the **Guardian Circle chat icon** (with an unread badge when there is a new Circle message; opens the Circle of the Seeker on screen) then **+** (Invite a Seeker → today's Invite your Seeker page). Same header as the Seeker's Guardian tab. Guided-tour step for the header: "Invite" / "Tap + to invite another Seeker." |
| Dots | Under the header: one dot per Seeker **plus one for the Invite card**; tappable; they follow the swipe (DESIGN_RULES §7) |
| Cards | One full-height card per Seeker, then the Invite card last. Swipe left / right (LOCK 26 V3 shared swipe). No arrows |
| Plans | Guardian Basic sees the same page. Chat shows locked in Journey access; the Circle opens read only (locked Guardian plan table) |
| Empty | No Seekers yet: only the Invite card, one dot (master gs05) |

## 2. The Seeker card (same design as the Seeker's Guardian card, DESIGN_RULES §9)

Card surface: radius 22, glass fill with the thin glass border, shadow `0 6px 18px rgba(62,46,30,.06)`, padding 20 / 16 / 16.

| Part | Rule |
|---|---|
| ••• | Top right of the card. Opens the **Seeker page** ("Your role with <Seeker>"; masters g11 Adam, Main; g12 Yusuf, Additional — GUARDIAN_TABS masters): Back. Head: 84 pt gold-ring monogram with the Seeker's initial, name 24 light, gold small caps "YOU ARE HIS MAIN GUARDIAN" / "YOU ARE AN ADDITIONAL GUARDIAN". Card 1 (grows 5), rows: Status "✓ Active · linked <date>" (gold tick) · Role · Journeys · Journey requests · Past summaries. Additional Guardian values: Journeys "As Yusuf allows, Journey by Journey", Journey requests "Main Guardian only"; Guardian Basic Main: Journeys "View only (Guardian Basic)". Card 2 (grows 2): **Current Journey** "With Sara · Family Review" → Journey page (or muted "No current Journey"). **No Guardian Circle row** on this page either (DR-ZYRA-438): the header chat icon on the Seekers tab is the way in. Cards fill the height. No status bar, no section labels and no outline buttons on this page |
| Photo | The Seeker's round photo **112** (shrinks to 60 at least on short screens); **gold ring 1.5 pt** when the Seeker is Seeker One. The photo area takes the spare height (no dead space) |
| Name | Full name, 28 light |
| ONE tag | Below the name when the Seeker is Seeker One (PROFILES_DETAILS_CARD spec) |
| Status line | Caps 11, letter gap 1: **"YOU ARE HIS MAIN GUARDIAN"** in gold `#845F24` / **"YOU ARE AN ADDITIONAL GUARDIAN"** in grey `#6E6257` |
| Tiles | **RELATIONSHIP · LINKED** side by side, then **MEMBERSHIP** full width. Ivory `rgba(250,245,236,.85)`, radius 16, shadow `0 4px 14px rgba(62,46,30,.06)`; label 11 caps `#6E6257`, value 14 `#2B2420` |
| JOURNEY ACCESS | Grey label, then one row per Journey of this Seeker: the other person's photo, first name, "Stage n of 8" + stage name, thin progress bar, and the **View** and **Chat** marks. On this side the marks show what the Seeker allows and **cannot be changed here**; Chat shows a lock on Guardian Basic. Tapping a row opens that Journey on the Journeys tab (master gs08) |
| Free places | After the Journeys: "<n> free Journey place(s)" with a small + circle and the muted line — Main: "You are part of every Journey <Seeker> begins"; Additional: "<Seeker> sets your access when a Journey begins". Seeker One has 3 places, Seeker Basic 1 |
| Past Journey summaries | Last row: "Past Journey summaries" and, right, "Always shared" in gold for the Main Guardian (PF-12); for an Additional Guardian, in grey, whether the Seeker shares them with you ("Not shared" in the sample) |
| Not on the card | **No Guardian Circle row** — the header chat icon is the one way into the Circle from this tab (DV-3) |

## 3. The Invite card (last)

A card the same size and colour as a Seeker card, with **no gold edge and no dashed edge** (DR-ZYRA-440): a 104 round button with + (gold outline; opens Invite your Seeker), "Invite a Seeker" (24 light), "Share your ZYRA Code, or scan theirs. You can support up to 10 Seekers." (13). This is the same add card as the Seeker's Guardian tab.

## 4. Masters

New masters (430 × 932 @3x, `DESIGN_RULES/MASTERS/`, rendered by the ZYRA Claude chat): **dr17** `seekers_tab__guardian_one` (header chat icon) and **dr18** `seekers_tab__guardian_basic` (Chat locked), DESIGN_RULES §14. Until they exist, the old masters below show the **older card** and are not used for the card layout (DESIGN_RULES §13); they still show the states:

| File | Covers |
|---|---|
| gs01 | Guardian One — Adam, Main Guardian, current Journey (older card) |
| gs02 | Yusuf — Additional Guardian, no current Journey (older card) |
| gs03 | Invite card |
| gs04 | Guardian Basic — Adam (older card) |
| gs05 | Empty: no Seekers yet — only the Invite card, one dot |
| gs06, gs07 | Guardian Circle — Guardian One; read only on Guardian Basic (the way in is now the header icon only) |
| gs08 | Journey row → Journeys tab on Adam's Journey |
| gs91, gs92 | Error states: offline, server — existing app error page (unchanged shared state) |

Unchanged shared states: + / the Invite card open today's **Invite your Seeker** page; loading uses the existing loading spinner; the Journeys tab is today's page.

## 5. Version history

| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-18 | First version (LOCK 35), prototype V244 → V271 |
| V1 | 2026-11-18 | Correction after Codex preflight (QUESTIONS 168): masters (10) and what the Current Journey row opens. No design change |
| V4 | 2026-12-02 | The Invite card has no gold or dashed edge (DR-ZYRA-440) |
| V3 | 2026-12-01 | The Seeker page from ••• has no Guardian Circle row (Founder "Remove it (Recommended)"; DR-ZYRA-438) |
| V2 | 2026-12-01 | DV-3 (DR-ZYRA-423): one card design with the Seeker's Guardian tab — photo 112, name 28, ONE tag, gold / grey status line, tiles, Journey access list, free places, Past Journey summaries, ••• role page; Circle only from the header chat icon; the GUARDIAN_TABS Seekers row now points here (one description of the page) |
