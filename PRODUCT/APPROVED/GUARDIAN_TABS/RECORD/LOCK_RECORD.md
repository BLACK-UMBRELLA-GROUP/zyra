---
id: DOC-ZYRA-0325
type: DECISION
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: LOCK record for LOCK 8 - the Guardian app's five tabs (Network, Journeys, My ZYRA, Seekers, Profile) and their pages, in the Seeker design
links: [AD-AIOS-115, DR-ZYRA-280, DR-ZYRA-292, DR-ZYRA-233, DOC-ZYRA-0278]
owner: ZYRA chat
---

# LOCK RECORD — GUARDIAN TABS

| Date | Founder's words | What it locks |
|---|---|---|
| 2026-10-29 (ZYRA chat) | "we kinda worked so much on seeker i think gurdian got outdated for exampel we screpped insight so check seeker with designs and stuff and update dashbaord to match it the best it can but of course keeping its own identy and gurdian but yeh bring it up to date please" | Guardian redrawn in the Seeker design; Insights and the Updates card removed |
| 2026-10-29 | "but you see in network we have sent recived profiles. is that also old ... seerk has 5 icons in nav bar gaurdian has 4 so right now is dashbaord doign too much ... how can we design all this" → chose **"5 tabs, mirror the Seeker"** | Network · Journeys · My ZYRA · Seekers · Profile; opens on My ZYRA |
| 2026-10-29 | "let change to connect with gurdian" | "Speak to Guardian" renamed "Connect with Guardian" |
| 2026-10-29 | Several Seekers: My ZYRA covers all, Network and Journeys switch "for Adam ▾", Seekers lists everyone → **"no i liek yout thinking continue"** | Multi-Seeker behaviour |
| 2026-10-29 (comment) | Journey requests chips → top-right "All Seekers ▾" switcher | Requests switcher |
| 2026-10-29 20:09 | **"lock in 5 guardian tabs"** | **LOCK** of `RECORD/GUARDIAN_TABS_SPEC_CURRENT_VERSION_V1.md` and the 14 `MASTERS/` (prototype V40, Guardian One layout) |
| 2026-10-30 ~11:20 | Connect with Guardian accept: **"private chat but is the seeker only has a basic gairdian then thier profile wont be shown on network"** | Accept opens a private Guardian chat; Guardian-Basic-only Seekers are not in Network |
| 2026-10-30 ~13:00 | Queue line 20 stopped (3 gaps). ZYRA chat drew Family Review pause/reopen, Connect received/accepted/chat/empty, fixed counts and stage text (V59); → **"LOCK all three (Recommended)"** | **LOCK V2**: `RECORD/GUARDIAN_TABS_SPEC_CURRENT_VERSION_V2.md` + 20 `MASTERS/` g01–g20. V1 spec and 14 masters in `ARCHIVE/` |

Guardian Basic differences are **not** part of this LOCK (drawn from rules; waiting for the queue line 15 capture).
| 2026-10-31 ~07:50 | (LOCK 15 V2, Founder "LOCK Focus" for Guardian My ZYRA) | **LOCK 8 V3**: My ZYRA layout → LOCK 15 V2 §6; g01, g14, g15 archived; all other tabs unchanged. V2 spec in `ARCHIVE/` |
| 2026-10-31 ~10:20 | Unity review 2 of 9 (Chat): Before · Today / After A · Chat header / After B · Monogram → clickable **"After A · Chat header (Recommended)"** | **LOCK 8 V4**: Guardian chat header card, empty state, Circle composer, ••• sheet (Report, Block); masters g19, g21, g22. Queue line 54 |
| 2026-10-31 ~10:40 | Unity review 4 of 9 (Photo card): Guardian Journeys Before · Today / After A · Photo card / After B · Floating card → clickable **"After A · Photo card (Recommended)"** | **LOCK 8 V5**: Guardian Journeys full photo card; masters g09, g09b, g09c. Queue line 56 |
| 2026-10-31 ~10:55 | Unity review 5 of 9 (Flat lists) → clickable **"After B · Monogram + cards (Recommended)"** | **LOCK 8 V6**: Seeker page Monogram head + cards; masters g11, g12. Queue line 58 |
| 2026-10-31 ~11:10 | Unity review 6 of 9 (Action pages): Scan / Add a Guardian left as LOCK 9 → Connect with Guardian + Introduce to Adam clickable **"After A · Monogram + card (Recommended)"** | **LOCK 8 V7**: g07, g08. Queue line 60 |
| 2026-10-31 ~11:20 | Unity review 7 of 9 (Empty pages) → clickable **"After A · Monogram + action (Recommended)"** | **LOCK 8 V8**: Guardian empty states follow LOCK 22 V3; masters g05, g16, g20, g23. Built by queue line 61 |
| 2026-10-31 ~11:40 | Unity review 9 of 9 (Monogram) → clickable **"After A · Gold ring (Recommended)"** | **LOCK 8 V9**: Network card gold-ring monogram; master g06. Queue line 63 |

Pictures showing sample photos moved to the private group folder 9 Nov 2026 (OA-AIOS-430); recaptured with placeholders when ZYRA restarts. **Done 23 Nov (OA-ZYRA-351), see the row below.**
| 2026-11-23 19:40 KSA | OA-ZYRA-351 (Founder clickable "Re-make 56 pictures") | Masters re-rendered with placeholder photos from prototype V324 (fixed copy ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V324.html), 430 × 932 @3x: g02, g03, g04, g09, g09b, g09c, g17, g18. They show the current design (Ivory, current LOCKs), so where a later LOCK changed a page the master follows the later LOCK. Read back and hash-checked on the Mac. |
| 2026-11-28 | Phone review PF-8: artifact comment "lets bring this back up to modernisation taking insperation from our latest progression withing the app" → "a"; "it should be same as seeker - swipe for text - tap for photo change"; clickable answer "lets remove the intials only rule - and yeh tap to view photo is active" | LOCK 8 V9 addendum (spec correction 28 Nov): Network = Profiles card with photos and full name, swipe between families, tap for photos; confirm-page heads show the photo; initial-only rule retired. Masters g06, g06b, g07 |
| 2026-11-28 | Phone review PF-9: artifact comment "this page also needs modernising taking inspiration from the seeker one style" | LOCK 8 V9 addendum (spec correction 28 Nov): Seekers tab cards use the Profiles-card look. Masters g10, g10b |
| 2026-11-28 | PF-11: "so do you think we should remove this or remove the text at bottom saysin adams gurdian circle cos we dont need both" → recommendation applied (header icon removed, card row kept) | LOCK 8 V9 addendum: Seekers header = + only. Masters g10, g10b |
| 2026-11-28 | PF-13: "likewise should they have past here also to see seekers past" → yes | LOCK 8 V9 addendum: Guardian Journey requests gets a Past tab (read only). Masters g02, g03, g03b |
| 2026-11-28 | PF-14: "i dont think we should have all seekers i think it should be names" | LOCK 8 V9 addendum: Journey requests pill = one Seeker by name (Main Guardian Seekers only). Masters g02, g03, g03b (renamed, no "_all") |
| 2026-11-28 | PF-15 | Ended Journeys row removed from the Journeys tab (moved to My ZYRA). Masters g09, g09b, g09c |
| 2026-11-28 | PF-19: "we dont need for jus tthe name and lets make it a little bigger..." | LOCK 8 V9 addendum: Seeker chooser = name only, 38 pt / 14 pt, all Guardian pages |
| 2026-11-28 | PF-20: "remove text in main gurdian answers when... ( all of it0" | Network Main Guardian row = one line only |
| 2026-12-01 | PF-23: "this gotta take insperation from seekers on journey page" | LOCK 8 addendum (batch 3): Guardian Journeys card = Seeker Journey card B. Masters in MASTERS/PENDING_BATCH_3 |
| 2026-12-01 | Founder (BLACK UMBRELLA GROUP Claude chat, clickable, after the ZYRA deep review): "Yes, new versions (Recommended)" - fold the spec corrections into clean versions | **Spec V10** (`RECORD/GUARDIAN_TABS_SPEC_CURRENT_VERSION_V10.md`): the corrections of 24 Nov, 28 Nov and 1 Dec (PF-8, 9, 11-15, 19, 20, 23; LOCK 49; g07 wording) are written into the body and the sentences they overruled are removed. No change of meaning, no new design, masters unchanged. V9 is in `ARCHIVE/GUARDIAN_TABS_SPEC_2026-12-01_V9.md` |
| 2026-12-01 | the 1 Dec design review (ZYRA Claude chat; DESIGN_RULES spec, LOCK 52): DV-3 Seekers tab one design with the Guardian tab; header chat icon | **Spec V11** (`RECORD/GUARDIAN_TABS_SPEC_CURRENT_VERSION_V11.md`): DR-ZYRA-423, DESIGN_RULES §9 written into the body. V10 in `ARCHIVE/GUARDIAN_TABS_SPEC_2026-12-01_V10.md` |
