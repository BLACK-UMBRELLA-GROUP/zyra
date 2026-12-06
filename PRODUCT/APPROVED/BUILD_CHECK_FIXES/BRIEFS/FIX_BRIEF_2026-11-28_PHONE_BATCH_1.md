# FIX BRIEF — PHONE REVIEW BATCH 1 — 28 NOV 2026
Founder 28 Nov (Claude chat): reviews the real app on his phone; findings are logged as PF-n in the ZYRA chat note (`BLACK UMBRELLA GROUP/REPORTS/DAILY/2026-11/2026-11-28_ZYRA_CHAT_NOTE.md`) and sent in batches ("In batches when you say 'send' (Recommended)"). This batch: "lets get codex working". Prototype reference (fixed copy): `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V387.html`.

| # | Kind | Where | What to do | Match |
|---|---|---|---|---|
| PF-1 | Fix · **major** | App start (iPhone; check Android too) | Before the locked Splash (SIGN_UP V2 §3.1) the phone shows a different screen: small gold "ZYRA" with a **yellow underline** (unstyled text before the app's styling). Nothing may show before the Splash: the native launch screen is plain ivory (the Splash's background, no text, no logo) or the Splash itself, and the first Flutter frame is the Splash (never text without the app's text style). Also the app-switcher snapshot. | `BUILD_CHECK_FIXES/PHONE_FINDINGS/PF-1_before.jpeg` (wrong) · `PF-1_splash.jpeg` (right) |
| PF-2 | Change (locked) | Profiles card + full profile, Main Guardian row | Remove the green "✓ Verified". | PROFILES_DETAILS_CARD + FULL_PROFILE corrections 28 Nov |
| PF-3 | Fix | Compatibility Unlocks, "What's included" row | The row is sized per page (`lib/dev/zyra_draft_compatibility_store_presentation.dart` ~l.850-890), so page 3 wraps and the row grows. Use the height of the tallest of the 8 pages at the current width and text scale; fixed while paging; whole-word wrap. | prototype V387 store page |
| PF-4 | Change (locked) | Compatibility score, locked (before Unlock) | New page (option G): photos + dotted line + padlock, three icon facts, Overall + 6 areas + "+ 6 more areas", split pill [n Unlocks \| Get more ›], Unlock compatibility. | UNITY_PASS correction 28 Nov · masters `UNITY_PASS/MASTERS/x01`, `x01b` |
| PF-5 | Fix | Cards app-wide; Main Guardian row | (a) The Compatibility score row, the Main Guardian row and the cards on the Compatibility score page are **white** in the app: every card uses the one shared ivory card surface (prototype `rgba(250,245,236,.85)` + soft shadow; LOCK 14). Check all cards. (b) A tap on the Main Guardian row does nothing (today the photo tap zone sits on top and changes photo) — on the Profiles card and the full profile. | PROFILES_DETAILS_CARD correction 28 Nov |
| PF-6 | Change (locked) | Compatibility score, revealed, page 1 | New page 1 (option A): photo — dotted line — score ring — dotted line — photo; OVERALL COMPATIBILITY; <NAME>'S GUARDIANS (every Guardian, initial + surname, Main with shield); STRONGEST AREAS (up to 3 Strong). No "Demo" text. Page 2 unchanged. | COMPATIBILITY_TOPICS correction 28 Nov · master `COMPATIBILITY_TOPICS/MASTERS/ct01` |

## Notes
- PF-7 (Unlocks samples → real areas) was decided after this line started; it is its own line 152, not part of 151.
- Founder preview sample data: the other family's Guardians are sample people (e.g. Y. / K. / O. Ahmed for Sara); names never say "Demo" or "Sample".
- Older masters that still show the "✓ Verified" badge (profiles_tab__details_card_*, FULL_PROFILE fp01–fp07, LIMITS pr01–pr03): the badge is the only allowed difference.

## Checks
- x01, x01b, ct01 MATCH at 430 × 932 @1.0; 375 × 667 and text scale 1.3 with no clipping (V9 rules).
- PF-1: cold start on a real iPhone shows only ivory → Splash (record a screen capture in the task note); no yellow-underlined text in any first frame (widget test on the root before the app shell).
- PF-3: all 8 pages report the same row height at 375 and 430, 1.0 and 1.3.
- PF-5: a test that every card surface uses the shared token; a tap test on the Main Guardian row (no navigation, photo index unchanged).
- Focused checks only (S44); analyzer clean; no new failures. Then phone update as usual (PHONE_INSTALL).
