---
id: DOC-ZYRA-0569
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 3 - the "What Guardians can do" row in the Seeker Profile tab and its four swipeable cards
links: [DR-ZYRA-292, DR-ZYRA-232, DR-ZYRA-233, DR-ZYRA-110, DOC-ZYRA-0290, DOC-ZYRA-0311, DOC-ZYRA-0524]
owner: ZYRA chat
---

# WHAT GUARDIANS CAN DO — SPEC — V4 (LOCKED 29 OCT 2026)

V3 is in `../ARCHIVE/WHAT_GUARDIANS_CAN_DO_SPEC_2026-12-01_V3.md`. **What changed (V4):** the Founder's decisions in the 1 Dec design review (DV-4 no arrows between cards; DR-ZYRA-424) are written into the sections below, and the sentences they replaced are removed. The app-wide rules (text sizes, buttons, corners, labels, tabs, sheets) are in the DESIGN_RULES spec (LOCK 52).

**V4 correction 1 (1 Dec, QUESTIONS 259; no design change):** the card title size is written as a number: **28 light**, the Title style of the DESIGN_RULES text rule (§3) - the same as the name at the head of the Profiles details card (PROFILES_DETAILS_CARD V6) and as master `../../DESIGN_RULES/MASTERS/dr11_what_guardians_can_do.png` and prototype V476 draw it. "Large" had no number; the app showed 34.

V2 is in `../ARCHIVE/WHAT_GUARDIANS_CAN_DO_SPEC_2026-12-01_V2.md`. **What changed (V3):** nothing in the design. The corrections of 28 Nov (PF-12) are written into the sections below and the sentences they overruled are removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is now stated once.

Pictures: `../MASTERS/` (430 × 932 logical, @3x). Match content, words, order and behaviour exactly; take fonts, spacing,
colours, back navigation and card component from the app (the Profiles details card and Profiles bottom row), not from the
prototype's drawing.

## 1. The row (Seeker Profile tab only)
| Item | Rule |
|---|---|
| Where | First row of the **SAFETY & SHARING** section of the Seeker Profile tab, above the existing rows |
| Icon | Shield, gold (same icon family and size as the other Profile rows) |
| Title / subtitle | **What Guardians can do** / **Who sees what, and what you control** (subtitle in gold, like "Manage membership") |
| NEW tag | Small gold pill **NEW** before the chevron until the Seeker opens the page once (stored on the device) |
| Opens | The page in §2 |
| Guardian accounts | Not shown in the Guardian role's Profile tab |
Master: `profile_tab__what_guardians_can_do_row.png` (scrolled to the section).

## 2. The page
| Item | Rule |
|---|---|
| Title | **What Guardians can do** |
| Layout | The Profiles tab layout: page dots above the card (current dot = long gold pill; the dots are buttons), one large card, then one plain main button. No ‹ › arrows |
| Card style | The Profiles **details card**: centred gold-ring circle with a gold icon, title (28 light, the Title style; long titles wrap evenly, never cut or shrunk), gold subtitle, then rows separated by thin lines |
| Moving | Swipe left/right, tap right half = next / left half = previous, or tap a dot. No wrap-around |
| Main button | **Manage your Guardians** (52 high) → opens the Seeker Guardian tab |
| Accessibility | Each card is read as "<title>, card n of 4", rows in order; the dots are the button equivalents of the swipe |

## 3. The four cards (words exact)
| # | Icon | Title | Subtitle | Rows |
|---|---|---|---|---|
| 1 | Shield | **Your Main Guardian** | **<Main Guardian first name> · <relationship>** (e.g. Hassan · Father). No Main Guardian: **You have no Main Guardian yet** | Is part of every Journey you begin · Sees your Journey requests — sent and received — and who each is with · Sees that person's profile as anyone browsing would · Decides each 48-hour Family Review |
| 2 | Group | **Your Additional Guardians** | **You choose, Journey by Journey** | See a Journey only if you switch View on · Write in it only if you switch Chat on and they have Guardian One · Don't see your Journey requests |
| 3 | Couple | **Other Seekers’ Guardians** | **When you send someone a request** | Their Main Guardian sees that you asked to begin a Journey · They see your profile as anyone browsing would · Nothing more |
| 4 | Eye with line | **No Guardian ever sees** | **Yours stays yours** | Your private answers · Your Compatibility Unlock details · Your past Journey summaries — except your Main Guardian, and Guardians you switch it on for |
Masters: `what_guardians_can_do__1_your_main_guardian.png` … `__4_no_guardian_ever_sees.png`.

## 3b. Fix first — past Journeys in the Guardian Circle (V2, Founder decision 30 Oct 2026)
Codex's preflight (queue lines 7 and 13) found the preview's **Guardian Circle** shows past-Journey topics (`discussionArchiveFor`,
shell ≈ lines 4730–4831) with sharing off, and with the other person's name, which DR-ZYRA-233 item 4 did not allow (dates only).
Founder, 30 Oct 2026, asked "Adam had a Journey with Hafsa that ended on 10 Sep … Adam switches on Share past Journey summaries
for Hassan. What should Hassan see?" → **"Show the name"** (amends DR-ZYRA-233 item 4).

| Rule to enforce in the Founder preview | Source |
|---|---|
| The **Main Guardian always sees** the Seeker's past Journeys, in the form of the next rows; the sharing switch is for every other Guardian | Founder 28 Nov (PF-12): "main gurdian should cos main gurdian cant be blocked"; GUARDIAN_CIRCLE and GUARDIAN_CARD specs |
| Sharing **off** (the default for every newly linked Guardian who is not the Main Guardian): the Guardian sees **no** past-Journey topic or archive in the Circle | DR-ZYRA-233 items 2–3 |
| Sharing **on** for that Guardian: each past Journey shows as **"Adam & Hafsa · 1–10 Sep 2026"** — the Seeker's first name, the other person's **first name**, start and end dates — with the topic's existing View Journey | DR-ZYRA-233 item 4 as amended 30 Oct |
| Nothing else about a past Journey is shown: no surname, photo, stage, messages, answers, reasons, notes, Compatibility or safety data | DR-ZYRA-233 item 4 (unchanged part) |
| Switching it off removes those topics at once; re-linking starts with it off; Journeys that ended before the Guardian linked follow the same switch | DR-ZYRA-233 |
| The Seeker's own Circle view is unchanged | — |

Tests: off → no past topics; on → "first name & first name · dates" only; off again → removed; re-link → off; Seeker view
unchanged. Preview and sample data only — the server summary (`zyra_attempt_summary_for_guardian`, four fields) gains the
first name in the server design (OA-ZYRA-317), not in this build. Build this before the page in §1–3.

## 4. Must not change
Every other Profile tab row and section; the Guardian tab; any rule, server or database. Words come from the approved rules
(DOC-ZYRA-0290 §3–5); if code behaviour disagrees with a sentence, stop and report — do not edit the sentence.

## Change log
| Date | Version | Change |
|---|---|---|
| 2026-10-29 | V1 | LOCKed by the Founder |
| 2026-10-29 | V1 | §3b added after Codex's preflight (line 7 FAILED): Circle past topics must follow DR-ZYRA-233 so card 4 is true |
| 2026-10-30 | V2 | §3b rewritten: with sharing on, a Guardian sees the other person's first name and the dates (Founder "Show the name", amends DR-ZYRA-233 item 4); off shows nothing. V1 archived in ARCHIVE/ |
| 2026-11-28 | V2 correction | PF-12: card 4 wording — the Main Guardian always sees past Journey summaries (prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V394.html`) |
| 2026-12-01 | V3 | The correction written into §3 and §3b. No change of meaning |
| 2026-12-01 | V4 correction 1 | §2 Card style: the card title is 28 light (DESIGN_RULES §3 Title style, master dr11; QUESTIONS 259). No change of meaning |
