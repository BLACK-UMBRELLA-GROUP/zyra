---
id: DOC-ZYRA-0522
type: SPEC
status: ARCHIVED (2026-12-01)
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 27 - who sees every compatibility topic (Seeker One, Guardian One, or one Unlock) and the Seeker Basic locked topic pages
links: [AD-AIOS-115, DR-ZYRA-250, DR-ZYRA-288, DOC-ZYRA-0461]
owner: ZYRA chat
---

# COMPATIBILITY TOPICS — SPEC — V4 (LOCKED 11 NOV 2026 · BANDS 12 NOV · REVEALED PAGE 28 NOV)

V3 is in `../ARCHIVE/COMPATIBILITY_TOPICS_SPEC_2026-12-01_V3.md`. **What changed (V4):** nothing in the design. V3 kept the older "7 pages / 6 topics" rows under the 12-area rules and asked the reader to swap words; this version states each rule once, in today's words ("area", 2 pages), and writes in the 28 Nov correction (PF-6, revealed page 1). Founder 1 Dec, clickable: "Yes, new versions (Recommended)". Founder's words for every earlier choice are in `LOCK_RECORD.md`.

Decisions behind this spec: DR-ZYRA-250 (28 Sep: twelve internal areas, reduced-disclosure bands, no exact area %); Founder 11 Nov (an Unlock used on a person opens every area for that person; Guardians: Guardian One only); Founder 12 Nov ("Keep 28 Sep: bands, no exact % (Recommended)", "Strong · Good · Some differences", "75%+ / 50–74% / under 50%", "'Not enough answers' in grey"; Guardian entry "A row on the Guardian's Journey page (Recommended)" + "Yes, read-only in Past (Recommended)"); Founder 28 Nov (PF-6).

## 1. Areas and bands — the display contract
| Item | Rule |
|---|---|
| Areas | The **12 areas** of DR-ZYRA-250 D3, in this fixed order: Deen & Islamic Practice · Marriage Intentions & Structure · Children & Parenting · Family & In-Laws · Finances & Provision · Education, Career & Work · Home Life & Household Roles · Communication & Conflict · Personality & Connection · Lifestyle, Health & Well-being · Digital Life, Privacy & Boundaries · Culture & Language |
| Shown per area | One word, never a number: **Strong** (area match **75 % or more**) · **Good** (**50–74 %**) · **Some differences** (**under 50 %**) · **Not enough answers** (grey, when fewer than **3** applicable questions in that area have answers and preferences on both sides). The area % is worked out on the server and **never sent to the app** — only the band code |
| Area match | Same rule as the Overall score (D1: Green 1, Amber 0.5, Red 0; D2 applicability and strict validation), counted only over that area's applicable questions. The exact formula and the question → area map belong to Fable's scorer (OA-ZYRA-193); this spec fixes only the bands and thresholds |
| Saved result | Bands come from the **same one saved result** as the Overall (D5): no refresh; reopening never re-calculates or uses another Unlock |
| Wording | The app says **area** for this reader, never "topic" |

## 2. The reader — 2 pages
Swipe or ‹ › (loops). Pager "1 / 2".

| Page | Rule |
|---|---|
| **1 · Overall** (master ct01) | Inside the card frame: (1) your photo (66 pt) — gold dotted line — score ring (116 pt, gold arc, "<score>%") — gold dotted line — their photo (66 pt). (2) "You and <first name>" + gold caps "OVERALL COMPATIBILITY". (3) Label "<FIRST NAME>'S GUARDIANS" and one ivory card listing **every Guardian of the other Seeker**: round initial avatar, "<initial>. <surname>" (the other family's Guardians are shown by initial — photo-safety rule), relation, "Main Guardian" on the Main one with a small gold shield. The Guardian card is information, kept separate from the score (D4). (4) Label "STRONGEST AREAS" and one ivory card with up to 3 areas in the Strong band (the band chips below). No sample or demo wording on this page |
| **2 · Every area** | Title, "How you and Sara line up, area by area.", 12 rows sharing the height: area name left, band chip right. Chips: Strong = fill `#C08A3A`, text `#2B2420`; Good = ivory, gold border 60 %, text `#845F24`; Some differences = ivory, thin border, body text; Not enough answers = grey italic text, no chip |

## 3. Who sees what
| Who | Rule |
|---|---|
| **Seeker One** and **Guardian One** | Both pages, every area |
| **Seeker Basic** | Overall score only — **unless** they used an Unlock on that person (in Profiles or here): then every area for that person, everywhere (Journey Bio, archive) |
| **Guardian Basic** | Overall score only. A Seeker's Unlock does **not** open areas for the Guardians |
| Locked page 2 (Seeker Basic without an Unlock for that person; Guardian Basic) | The 12 area names, each with a small gold lock + "Locked" (no band; nothing is sent). Seeker Basic: gold **See every area for Sara** (uses 1 Unlock; with 0 left it reads **Get an Unlock for Sara** and opens the Unlocks store), the line "Uses 1 Unlock · n left" / "0 Unlocks left", and the link **Seeker One shows every area in every Journey ›** (upgrade page). Guardian Basic: gold **See Guardian One** (Guardian One page), no Unlock button |
| After an Unlock | The reader opens on page 1 with both pages open; toast "Every area is now open for Sara." |

## 4. Where a Guardian opens it
On the Guardian's Journey page: a **"Compatibility score"** floating row, same style and place as on the Seeker's Journey page; shown only once both Seekers have revealed (Journey step 2). It opens the reader: Guardian One every area, Guardian Basic page 1 + the locked page 2. On an ended Journey the same row sits on the **Past** summary, read-only, while the archive is readable (3 months). Data only through the result Fable specifies (QUESTIONS 91–92, OA-ZYRA-317).

## 5. Server and tables
| Item | Rule |
|---|---|
| Server | Area bands must not be sent to a Basic member without an Unlock for that person (not only hidden by the app) — server work for Fable (OA-ZYRA-317). If the server still sends them, file a QUESTIONS row; the app shows the locked page anyway |
| Upgrade tables | The "Compatibility score · Overall score · Every topic" rows of the upgrade tables (LOCK 25, UPGRADE_PAGES spec — the tables keep their own word) become true once this ships (honest-table rule) |

## 6. Change log

| Date | Version | Change |
|---|---|---|
| 2026-11-11 | V1 | First version (7-page reader, 6 topics) |
| 2026-11-12 | V2 | Guardian entry: row on the Guardian's Journey page + read-only in Past (QUESTIONS 93) |
| 2026-11-12 | V3 | Bands per DR-ZYRA-250: 12 areas, Strong / Good / Some differences / Not enough answers, 75 / 50 thresholds, 2-page reader, area % never sent |
| 2026-11-28 | V3 correction | PF-6: revealed page 1 — photos, ring, the other Seeker's Guardians, strongest areas (master ct01; prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V387.html`) |
| 2026-12-01 | V4 | One clean text: the 7-page / 6-topic rows removed, "area" throughout, PF-6 written in. No change of meaning |

Earlier prototype reference (Seeker Basic → Journey → Compatibility): `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ZYRA_PROTOTYPE_CURRENT_VERSION_V194.html`. V1 and V2 are in `../ARCHIVE/`.

## Correction 1 Dec (an earlier Unlock and the Journey reveal)
Founder 1 Dec (ZYRA Claude chat). He asked: "assuming both alraedy did what do you think - should we reavale straight away but i feel that might expose they both did ... or maybe do a deliberate 4 hour pause". He then chose (clickable): **"Private, everyone taps Reveal (Recommended)"**.

| Rule | Detail |
|---|---|
| An Unlock used before the Journey's Compatibility stage | Lets **that person** see the score and their areas at once (§3 unchanged). It does **not** count as their choice to reveal, and the other Seeker is **never told** that it was used. |
| Both still choose | Each Seeker taps **Reveal compatibility**. The score appears for both only when both have chosen (BLUEPRINT_2 JOURNEY_RULES V4 §5). |
| What the person who unlocked sees on arrival | Their score in the ring + "You've already seen your score." + "Your Unlock lets you see it. <name> sees it only when you both choose to reveal." + strongest areas + See every area + **Reveal compatibility**. After they tap: "You've chosen to reveal." / "When <name> chooses too, she sees your score as well." / "Waiting for <name>". |
| What the other Seeker sees | Exactly what they would see if nobody had unlocked. |
| Rejected | Reveal straight away when both unlocked (shows each that the other paid). A fixed 4-hour pause (a made-up "Waiting for…" message, and the timing itself gives it away). |

Working design for the Journey experience (prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V430.html`, stage 2, with the demo row "used an Unlock before this stage"). Server: an Unlock row must not mark a reveal and must not be visible to the other Seeker (OA-ZYRA-317, Fable).
