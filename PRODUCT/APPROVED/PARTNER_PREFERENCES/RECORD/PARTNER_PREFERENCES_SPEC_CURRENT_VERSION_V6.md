---
id: DOC-ZYRA-0564
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 30 - Partner preferences - the light words (amber reads "Open to this", DR-ZYRA-250 D1), rows in one card, set-up lights, counterpart variants and totals; the legacy Quick check removed 1 Dec
links: [AD-AIOS-115, DR-ZYRA-250, DOC-ZYRA-0500]
owner: ZYRA chat
---

# PARTNER PREFERENCES — SPEC — V6 (LOCK 30 · LOCKED 12 NOV 2026 · ROWS IN ONE CARD, QUICK CHECK REMOVED 1 DEC 2026)

V5 is in `../ARCHIVE/PARTNER_PREFERENCES_SPEC_2026-12-01_V5.md`. **What changed (V6):** in the 1 Dec design review the
Founder chose, clickable, **"1 · Rows in one card"** and **"Remove it"** (DR-ZYRA-428; design rules spec, LOCK 52). The
Partner preferences pages list their rows **inside one card**, like Settings and Edit profile, and the one-time **Quick
check** of legacy amber answers is **removed from the app** - the V1-V2 Quick check card, Check tags and My ZYRA item, and
the V5 "One quick check first" page and combined check page. ZYRA has no members yet, so no one has a legacy amber answer.
The light words (V1), the set-up lights (V2), counterpart variants (V3) and totals (V4) stay.

Decision source for the lights: **DR-ZYRA-250 D1** (28 Sep): Green = Prefer this = 1 · **Amber = Open to this = 0.5** ·
Red = Not for me = 0. Reference: prototype V473 (`BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V473.html`),
Profile → Edit → Partner preferences. Masters: `DESIGN_RULES/MASTERS/dr27_partner_preferences__main`, `dr28_partner_preferences__area`.

## 1. Layout
| Item | Rule |
|---|---|
| Main page | Title **Partner preferences**; legend **Prefer · Open to this · Not for me**; the areas as **rows inside one ivory card** (Settings style): area name, "<n> of <N>" on the right, chevron. No separate card per area |
| Area page | The area's questions as **rows inside one card**: question, "<n> of <N>", chevron. The section label is grey (design rules §5) |
| Question page | The question and its options, each option with the three lights. Unchanged apart from §3 |
| Text, buttons, corners | Design rules spec (LOCK 52) |

## 2. Rules
| Item | Rule |
|---|---|
| Light words | Everywhere the three lights appear (Partner preferences, sign-up Chapter 3, edit screens): **Prefer this · Open to this · Not for me**. Legend on Partner preferences: **Prefer · Open to this · Not for me**. "No preference" / "Neutral" no longer appear as a light label (an answer *option* that is itself called "No preference" stays) |
| **Set-up lights** | Partner preferences → **Deen & Islamic Practice** starts with a section labelled **FROM YOUR PROFILE SET-UP** (small caps, grey) holding the Chapter 2 lights, then a small caps **PARTNER PREFERENCES** label before the Chapter 3 questions. Rows: **"Your partner's sect"** (one option each for Sunni · Shia · Other, three lights each) · **"Someone from outside your preferred sect"** (one light) · **"Someone who reverted to Islam"** (one light). Same question page and lights as the other rows. These rows are **not** counted in the Chapter 3 totals. A tap writes back to the same set-up answers (sect matrix, outside-sect flexibility, revert flexibility). Sign-up Chapter 2 keeps its own screens (only the light words change) |
| **Counterpart variants** | For every question with gender-specific wording or options, the Seeker sees **only the variant the counterpart answers** — the counterpart's question text and option words, with this Seeker's three lights (e.g. q26: a man sees the women's variant, a woman sees the men's variant). A question the counterpart is never asked (e.g. q39 Masjid attendance is asked of men, so it shows only to women) is not shown. These rows look and behave like every other row |
| **Unmatched controls** | A shown control with no saved light in the owner-only response is **"Not set"**; a saved light for a variant the Seeker no longer sees is left untouched (QUESTIONS 107) |
| **Totals** | Every "n of N" for partner preferences (My ZYRA status pill "Preferences n/N", the My ZYRA status item, Edit profile row "n of N", Partner preferences area and question rows) uses **N = the number of partner choices this Seeker can see** after the counterpart filter (e.g. **320** for the current male fixture), worked out from the displayed bank — **never a fixed 325**. **Set-up lights are not counted** in N or n. Area totals are the same count per area |

## 3. Removed (1 Dec, DR-ZYRA-428)
None of these appear anywhere in the app: the **QUICK CHECK** card on Partner preferences ("n answers to check", Check now);
"n to check" on area and question rows; the **Check** tag and the line "Saved before as “No preference”. Tap a light to
confirm." on options; the My ZYRA Needs-you item **"A few preferences need a quick check"**; the Compatibility reader's
**"One quick check first"** page; the **Quick check** page and its "Done · n left". The app sends no **reconfirmed** mark.
An ordinary save of a light is the only write.

Server note (Fable, for the server work after DESIGN COMPLETE): the scorer's `needs_reconfirmation` state and
`zyra_confirm_preference_lights` were for legacy answers only; with no members they are not needed at launch. The server
design decides whether they are removed (OA-ZYRA-317).

## 4. Version history
| Date | Version | Change |
|---|---|---|
| 2026-11-12 | V1 | Light words; one-time Quick check of legacy amber (Founder "LOCK it (Recommended)") |
| 2026-11-12 | V2 | Set-up sect and revert lights inside Deen, top section |
| 2026-11-12 | V3 | Counterpart variants and unmatched controls (QUESTIONS 107) |
| 2026-11-12 | V4 | Totals = visible partner choices, never a fixed 325 (QUESTIONS 114) |
| 2026-11-12 | V5 | Result-needs-a-check page and combined Quick check (QUESTIONS 115) |
| 2026-12-01 | V6 | Rows in one card; Quick check removed from the app (Founder "1 · Rows in one card", "Remove it"; DR-ZYRA-428). V5 archived |
