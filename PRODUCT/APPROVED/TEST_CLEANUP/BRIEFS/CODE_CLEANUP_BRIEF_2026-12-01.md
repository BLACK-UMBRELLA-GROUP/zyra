---
id: DOC-ZYRA-0536
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex brief - small code clean-up from the 1 Dec ZYRA deep review - four unused app files, seven unused delivery scripts, one unused constant, one leftover note on the upgrade page. No design change
links: [OA-ZYRA-316, DR-ZYRA-418, AD-AIOS-157]
owner: Fable
---

# BRIEF — SMALL CODE CLEAN-UP — 1 DEC 2026

**Founder, 1 Dec 2026 (BLACK UMBRELLA GROUP Claude chat).** He asked for a deep review of ZYRA ("finding any mistakes
duplicates diffrences") and then chose, clickable, to start the clean-up **"After phone batches (Recommended)"**. Lines 155,
156 and 157 are BUILT, so this line may run. Review: `BLACK UMBRELLA GROUP/REPORTS/CURRENT/ZYRA_DEEP_REVIEW_2026-12-01_V1.md`
(private). This line removes only things nothing uses. There is no design, wording or master change.

`Needs: none` - app code and tests only, through the protected driver. No phone, server, download or install.
Order: any time. No dependency on another line. Line budget: 6 hours or 3 failed full runs (L49).

| # | What | Detail |
|---|---|---|
| 1 | Four app files that nothing opens | `SOURCE/lib/dev/zyra_email_template_preview.dart` · `lib/dev/zyra_request_help_content.dart` · `lib/screens/dev/zyra_health_usage_screen.dart` · `lib/services/zyra_notification_privacy.dart`. Fable's check (1 Dec): none is reachable from `lib/main.dart` by imports, and none is named in `SOURCE/tool/`, `tooling/`, `tools/`, `supabase/` or `.github/`. **First prove it yourself** (search for every class and top-level name each file declares; analyzer). A file that something in `lib/` does use stays, and you say so in the task note |
| 2 | Their tests | Remove only what exists for the removed files. Known users: `test/zyra_email_preview_test.dart` · `test/zyra_product_telemetry_test.dart` · `test/zyra_privacy_security_preview_test.dart`. Where a test file also covers code that stays, remove only the cases and imports for the removed file; every other case stays exactly as it is. Do not weaken or skip a case that covers code that stays |
| 3 | Empty folder | `SOURCE/lib/screens/notifications/` is empty. If `lib/screens/dev/` is empty after item 1, it goes too |
| 4 | One unused constant | `ZyraJourneyLifeSnapshotMock.bioCharacterLimit` (1000) in `SOURCE/lib/data/zyra_journey_life_snapshot.dart` - nothing reads it. Remove the constant only. The sign-up limit of 300 characters (SIGN_UP spec 3.8d) and `JourneyBio.characterLimit` are **not** touched (DR-ZYRA-418 is PENDING) |
| 5 | Seven delivery scripts nothing runs | `SOURCE/tools/line77_wifi_delivery.mjs`, `line78_…`, `line79_…`, `line80_…`, `line81_…`, `line86_…`, `line88_wifi_delivery.mjs` (127 lines each, the same script with a different line number). Fable found no reference to them in `SOURCE/`, `.github/`, `AGENTS.md` or `README.md`. Prove that first; then retire all seven. `SOURCE/tooling/verified_phone_delivery.mjs` and everything in `tooling/` stay |
| 6 | Upgrade page note | `SOURCE/lib/screens/subscription/zyra_one_upgrade_page.dart`: the two strings used outside the Founder preview still end with "Cancel any time in Apple settings." LOCK 38 took that sentence out (UPGRADE_PAGES spec, current version, sections 3 and 4). Both paths show "You keep everything you have now." / "A Seeker can also cover you with a ZYRA Family place." only. The Founder preview already does; nothing it shows changes |
| 7 | Where retired files go | Move them to the one delete folder: `~/_to_delete/ZYRA_LINE159_CLEANUP_2026-12-01/`, keeping their relative paths. Never a second delete folder |
| 7b | **Kept (corrected 1 Dec, after the line owner's preflight)** | `SOURCE/lib/data/onboarding_bank_contract.dart` **stays**, with `test/onboarding_structure_test.dart` unchanged: the SQL generator `SOURCE/tool/generate_onboarding_bank_sql_values.dart` and the Dart-to-SQL parity test both use it. Fable's first list was wrong (the check looked inside `lib/` only). Moving it somewhere better is not part of this line |
| 7c | **Kept (QUESTIONS 252, 1 Dec)** | `SOURCE/lib/widgets/zyra_onboarding_study.dart` and `SOURCE/lib/dev/dev_onboarding_welcome_motion.dart` **stay**, and every test and `test/support/` file that uses them stays **unchanged** (no fixture rewrite, no case removed): the kept sign-up regression fixtures need them (`dev_signup_process_test.dart` → `queue44_signup_flow_fixture.dart` → the onboarding story, opening and welcome-motion fixtures; the Guardian/CTA and visual sign-up regressions share them). Separating those fixtures is a later line of its own |
| 8 | Do not touch | Any other file in `lib/dev/` or `lib/screens/`, the old member app (its removal is a separate set of lines), any design, wording, master, LOCK, spec, migration or package |

If anything here turns out to be used, or a removed name is needed elsewhere, stop on that item, leave it as it is, and file
one QUESTION row (For Fable) with the file and the line that uses it. Finish the other items.

## Checks

- None of the removed files' class names appears in `SOURCE/lib` or `SOURCE/test`.
- Analyzer clean. **Test route:** only through the protected driver named in `SOURCE/README.md` -
  `node tooling/no_git_driver.mjs flutter analyze` and `node tooling/no_git_driver.mjs flutter test --no-pub` - never the
  plain `flutter` command. Focused replay of every test file you edited, then one ordinary full run and the hosted CI. No new
  whole-app test, no new skip (S44).
- No capture or golden changes: this line changes no screen. If a golden moves, stop and file a QUESTION.
- Task note (under 4 KB): the code-size table before and after (`SYSTEM/tools/blueprint/code_size.py`: all app code /
  developer and preview code / Founder preview / old-app files), lines and files removed, which items were kept and why.
  Add the "after" row to `REPORTS/CURRENT/ZYRA_CODE_SIZE_TRACKER_CURRENT_VERSION_V1.md`.
- Public checks A-F before the push. Mark the line BUILT, FAILED or QUESTION. Live: no.

## Not in this line

The old member app (queue line 160 maps it first) · the "Demo:" preview buttons · any colour change (the white avatar
initials are the QUESTIONS 250 rule, and white on a photo is allowed) · the biography length (DR-ZYRA-418 PENDING).
