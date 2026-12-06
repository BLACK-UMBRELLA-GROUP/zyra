# FIX BRIEF — LINE 129 FOLLOW-UP (bounded route, L49) — 24 NOV 2026
Follow-up to BUILD_QUEUE line 129 (`FIX_BRIEF_2026-11-22_OPEN_CHECKS.md`), which reached the L49 limit (3 failed full gates) and is parked at `SOURCE/build/held/LINE129/Q209_GATE_PARK_2026-11-24_110233UTC`. Answers: QUESTIONS 208, 209, 212. Run after line 131 releases SOURCE (order only; 131 BUILT 24 Nov). Budget (L49): at most 6 hours or 3 failed full-gate runs; then park and file one QUESTIONS row.

**Needs: none** — preview captures, tests and app code only; no phone, server, download or install (as line 129; added 25 Nov, question-check pre-flight).

## Start
Restore the parked candidate exactly as held (check its recorded hashes first). Nothing else from line 129 is redone.

**Resume point (added 25 Nov, pre-flight):** this line has already restored the LINE129 candidate onto line 131 and made the five fixes; it parked on QUESTIONS 214 (answered) at `SOURCE/build/held/LINE145/Q214_VISUAL_PARK_2026-11-24_125448UTC`. Start from that park: check its `PARK_MANIFEST.json` hashes and follow its `RESUME_NOTE.md`, then merge with the lines built since without overwriting them.

## Fix
| # | What | Rule |
|---|---|---|
| 1 | Real shadows in captures: in `BaselineHarness.capture` (`test/visual/baseline_capture_support.dart`) save `debugDisableShadows`, set it `false`, repaint, capture, restore in `finally` — as `lock15_focus_capture_test.dart` `cap()` already does | Q209; APP_COLOURS V9 row "Shadow in Flutter" |
| 2 | Guardian Journeys (g09, g09b, g09c): remove the extra card padding. Ended Journeys card bottom sits **16 pt** above the tab bar top; the photo card takes the remaining height | LOCK 24 Rule A; the g09 masters already show 16 pt |
| 3 | Avatar placeholder fill uses the shared surface token, not a literal colour | APP_COLOURS V9; `global_app_surface_test` |
| 4 | The Guardian Journey photo goes through the same prepared-photo and allowed-state gate as every other photo (no direct path) | SIGN_UP V2 photo rules; Journey sharing rules |
| 5 | `lock19_v3_family_acceptance_test` never writes into tracked BUILT paths, and writes evidence only when capture is opted in, to the evidence folder | TEST_CLEANUP rules |

Specs: `APP_COLOURS/RECORD/APP_COLOURS_SPEC_CURRENT_VERSION_V9.md` (rows "Shadow in Flutter" and "No cut-off shadows"), `APP_SPACING/RECORD/APP_SPACING_SPEC_CURRENT_VERSION_V2.md` (LOCK 24 Rules A and C), `SIGN_UP/RECORD/SIGN_UP_SPEC_CURRENT_VERSION_V2.md` (photo rules), `PROFILE_TAB/RECORD/PROFILE_TAB_SPEC_CURRENT_VERSION_V5.md` §7 (the shared avatar placeholder).

**Masters (paths checked 25 Nov, pre-flight):** j01 `JOURNEY_TAB/MASTERS/j01_one__no_journey.png` (soft shadow under the tab bar, fix 1) · g09, g09b, g09c `GUARDIAN_TABS/MASTERS/g09_journeys__adam.png`, `g09b_journeys__adam_paused.png`, `g09c_journeys__adam_guardian_basic.png` (fix 2; the photo card shows the public placeholder photo — compare layout, not the picture, as line 129 item 13) · p11 with no photo `PROFILE_TAB/MASTERS/p11_seeker_one__one_screen.png` (fix 3, as line 129 item 12) · g11, g12: the 31 Oct `GUARDIAN_TABS/MASTERS/g11_seeker__adam_main.png` and `g12_seeker__yusuf_additional.png` are not the comparison (step 2). No master: fixes 1 and 5 (tests only) and fix 4 (photo path; the card layout is g09's).

## Then check, in this order
1. Recapture j01, g09, g09b, g09c, g11, g12 at 430 × 932 with real shadows (fix 1) and compare with the current masters (list above). On g09/g09b/g09c the espresso text on the gold **Open Journey** button belongs to line 141 (item 6): if 141 is not BUILT yet, record that one difference as "line 141" — not a fix here.
2. g11/g12 goldens in `zyra_visual_regression_test` (**corrected 24 Nov 13:25 UTC, QUESTIONS 214**): the GUARDIAN_TABS g11/g12 masters are an older prototype frame render (dark corners, old monogram, different card positions that the approved queue75 golden already differs by), so they are not the comparison. Compare your 1× capture with the current queue75 golden, outer 40 px corners masked. Allowed differences: the avatar circle (item 12) and the soft card shadow (item 2) only; every card and text box within 1 px. If that holds, refresh g11 and g12 and record before/after; otherwise keep the golden and say what moved. **Avatar authority (added 25 Nov, pre-flight):** the avatar circle on g11/g12 follows PROFILE_TAB V5 §7 "Others see" (12 Nov: a Seeker shown to their Guardians is photo 1 or the shared placeholder, never a letter monogram). GUARDIAN_TABS V9's Seeker page row (31 Oct), the g11/g12 masters and the prototype's Seeker page still draw the Seeker's initial; do not restore the initial in this line. How a Guardian's own Seeker appears on the Guardian pages (initial or photo/placeholder) is with Shakeel (ZYRA chat note, 25 Nov); this line does not wait for it.
3. `lock24_tab_spacing_test` Guardian One / Basic cases pass (fix 2).
4. Focused rendered-text replay for the changed screens; analyzer clean.
5. One ordinary full regression run. Handover with hashes.

**Test route (added 25 Nov, pre-flight):** run analysis and tests only through the protected driver named in `SOURCE/README.md` — `node tooling/no_git_driver.mjs flutter analyze` and `node tooling/no_git_driver.mjs flutter test --no-pub` — never the plain `flutter` command. The gate is the README's "Rendered text audit" route: whole-project analyzer, the focused rendered-text replay for the screens this line changes (step 4) and the one ordinary regression run (step 5). The four full-screen corpus drivers are opt-in and are not this line's gate (S44). If the driver itself is refused, stop as QUESTION and quote the exact command and the exact error line.

**States and sizes (added 25 Nov, pre-flight):** empty, loading and error states are the shared ones and do not change in this line. Comparisons are at 430 × 932, text scale 1.0. At 375 × 667 and with Larger Text, LOCK 24 applies as written (Rule A: 16 pt above the tab bar on both sizes, default text and Larger Text; Rule C: content scrolls, with no bounce, only when Larger Text makes it taller than its space) — the `lock24_tab_spacing_test` Guardian One / Basic cases (step 3) check it; the LOCK 14 V9 label-fit rules apply unchanged.

## Not in this line
No new design, no other screens, no new whole-app test (S44). The 23 older ambiguous BUILT PNGs stay untouched.
