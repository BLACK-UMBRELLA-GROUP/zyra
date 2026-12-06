---
id: DOC-ZYRA-0558
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex brief - old app removal, test separation T15 - in 8 kept test files, separate the cases that test old-app code from the cases that test the planned app, so the old files can later be retired without touching kept tests. No case removed or weakened, no app code change
links: [OA-ZYRA-316, DOC-ZYRA-0537, DR-ZYRA-274, AD-AIOS-157]
owner: Fable
---

# BRIEF — OLD APP REMOVAL · TEST SEPARATION T15 — 1 DEC 2026

**Founder, 1 Dec 2026 (BLACK UMBRELLA GROUP Claude chat).** "the old purple app needds to completly go"; the route cutover
and the retirement of old files wait for the real server connection (QUESTIONS 253), but the preparation does not. The
shared moves E1-E6 are BUILT (lines 161-166). Founder, 1 Dec: "Write the queue lines for the real app's test separation;
it can start now". This line is slice **T15** of the line 160 map,
`REPORTS/CURRENT/ZYRA_OLD_APP_REMOVAL_MAP_2026-12-01_V1.md` (section "T slices: retain and separate mixed tests before
source retirement").

`Needs: none` - test files only, through the protected driver. No phone, server, download or install.
Order: After line 180 (order only: one owner holds SOURCE at a time). **Design first:** if a phone-review batch line is WAITING, it is built before this line.
Line budget: 6 hours or 3 failed full runs (L49). If the eight files do not fit, finish the ones done, list the rest in the
task note and file one QUESTION (For Fable) - do not rush the remainder.

## The files (8 files, 4985 lines today, 6 visual)

| Kept file | Lines | Old-app declaration it still uses (as mapped) |
|---|---:|---|
| `SOURCE/test/visual/signup_entry_guardian_capture_test.dart` | 763 | `GuardianOnboardingOverviewScreen` in `lib/screens/onboarding/account_path_overview_screen.dart`; `SignupMembershipChoiceScreen` in `lib/screens/onboarding/signup_membership_choice_screen.dart`; `TransitionScreen` in `lib/screens/onboarding/transition_screen.dart`; `WaliHomeShell` in `lib/screens/wali/wali_home_shell.dart`; `WaliOnboardingFlow` in `lib/screens/wali/wali_onboarding_flow.dart`; `ZyraSignupFirstPhotoCard` in `lib/widgets/zyra_signup_first_photo_card.dart` |
| `SOURCE/test/visual/signup_first_photo_visual_test.dart` | 220 | `OnboardingFlow` in `lib/screens/onboarding/onboarding_flow.dart` |
| `SOURCE/test/visual/signup_seeker_essentials_capture_test.dart` | 447 | `HomeShell` in `lib/screens/home/home_shell.dart`; `SeekerDashboardScreen` in `lib/screens/home/seeker_dashboard_screen.dart`; `SeekerPostIdentityChoiceScreen` in `lib/screens/onboarding/account_path_overview_screen.dart`; `OnboardingFlow` in `lib/screens/onboarding/onboarding_flow.dart`; `SignupMembershipChoiceScreen` in `lib/screens/onboarding/signup_membership_choice_screen.dart`; `ZyraSignupFirstPhotoCard` in `lib/widgets/zyra_signup_first_photo_card.dart` |
| `SOURCE/test/visual/signup_seeker_extended_capture_test.dart` | 530 | `HomeShell` in `lib/screens/home/home_shell.dart`; `Article9ConsentScreen` in `lib/screens/onboarding/article9_consent_screen.dart`; `Chapter2Flow` in `lib/screens/onboarding/chapter2_flow.dart`; `OnboardingStageIntroScreen` in `lib/screens/onboarding/onboarding_stage_intro_screen.dart`; `ProfileReadyScreen` in `lib/screens/onboarding/profile_ready_screen.dart`; `ValuesPreferencesFlow` in `lib/screens/onboarding/values_preferences_flow.dart` |
| `SOURCE/test/visual/zyra_quiet_dashboard_visual_test.dart` | 299 | `ZyraQuietDashboard` in `lib/widgets/zyra_quiet_dashboard.dart` |
| `SOURCE/test/visual/zyra_visual_regression_test.dart` | 1595 | `SeekerOnboardingStage` in `lib/screens/onboarding/onboarding_stage_intro_screen.dart`; `OnboardingStageIntroScreen` in `lib/screens/onboarding/onboarding_stage_intro_screen.dart`; `UpgradeScreen` in `lib/screens/subscription/upgrade_screen.dart`; `GuardianshipManagerView` in `lib/screens/wali/seeker_guardian_designs.dart`; `GNContext` in `lib/screens/wali/wali_gn_shared.dart`; `GNSeekerSlider` in `lib/screens/wali/wali_gn_shared.dart`; `GuardianNetworkAccessView` in `lib/screens/wali/wali_network_screen.dart` |
| `SOURCE/test/whole_app_settings_destinations_test.dart` | 972 | `AccountAdvancedScreen` in `lib/screens/settings/account_advanced_screen.dart`; `AppLockScreen` in `lib/screens/settings/app_lock_screen.dart`; `FeedbackScreen` in `lib/screens/settings/feedback_screen.dart`; `HiddenProfilesScreen` in `lib/screens/settings/hidden_profiles_screen.dart`; `NotificationSettingsScreen` in `lib/screens/settings/notification_settings_screen.dart`; `PrivacyAndDataScreen` in `lib/screens/settings/privacy_and_data_screen.dart`; `PrivacySettingsScreen` in `lib/screens/settings/privacy_settings_screen.dart`; `SignInSecurityScreen` in `lib/screens/settings/sign_in_security_screen.dart` |
| `SOURCE/test/zyra_bottom_promotion_test.dart` | 159 | `ZyraBottomPromotion` in `lib/widgets/zyra_bottom_promotion.dart` |

The map was written before lines 161-166. **A listed name that now lives in a `lib/dev/zyra_planned_*` library is no
longer an old target:** point the import at the planned library and leave the case where it is.

## How

| # | Rule |
|---|---|
| 1 | **Sort every case** in each file: PLANNED (tests code the planned app uses), OLD ONLY (tests only an OLD ONLY declaration of the map), or MIXED (one case asserts both) |
| 2 | **OLD ONLY cases move, unchanged,** into a sibling file in the **same folder**: `<original name without _test>_old_app_test.dart` (helpers: `<name>_old_app.dart`). Same folder so relative imports and golden paths keep working. The sibling carries the old imports; the original file no longer imports any OLD ONLY file |
| 3 | **MIXED cases are split** into a planned case (stays) and an old case (moves) only when each half keeps exactly the assertions it had. If a case cannot be split without changing what it proves, leave it whole in the original file, keep its old import, and list it in the task note - never rewrite its meaning |
| 4 | **Shared set-up** (fixtures, helpers, `setUp`) that both halves need stays in the original or its `test/support/` helper and is imported by the sibling; do not copy it. A helper file in this slice is split the same way: planned exports stay, old-only exports move to the `_old_app` sibling |
| 5 | **Nothing is lost.** No case is deleted, skipped, weakened or renamed. The number of `test(` / `testWidgets(` / `testGoldens(` declarations across the slice is the same before and after, and so is each case's name |
| 6 | **Goldens and captures do not change.** No PNG is regenerated, moved or renamed. A moved visual case must find its existing golden at the same path |
| 7 | **Lists of tests.** If a moved case or new file is named in a manifest, shard or scope list (`.github/scripts/`, `test/support/` corpus or catalog files, the CI workflow), update that list so exactly the same cases run as before |
| 8 | **No app code.** Nothing under `SOURCE/lib/` changes. No old file or old test is retired here (that is the R lines, after the route cutover) |
| 9 | **Newly found mixed files** outside this list are noted for a later slice, not handled here |
| 10 | **A file whose cases are all OLD ONLY** stays where it is, unchanged: no sibling, no rename, no copied fixtures. List it in the task note as WHOLE FILE OLD ONLY; it is retired whole by the R lines. It is exempt from the "no original imports an OLD ONLY file" check. Fixtures it shares with planned tests stay shared (rule 4); fixtures only it uses stay beside it |
| 11 | **A file whose old-only cases share private fixtures with kept cases** (private or main-local helpers and state, helper-defined registrations, one looped declaration that emits both kinds) stays **whole and byte-identical** (QUESTIONS 261, 262): no copied setup, no private name made public, no new fixture file, no split declaration. List it in the task note as LEFT WHOLE - SHARED PRIVATE FIXTURE; it keeps its old import and is exempt from the import check. Do not file a question for this pattern |

Stop rule: if separating a file would need app code to change, a private name made public, or a case's meaning rewritten,
leave that file as it is and file one QUESTION row (For Fable) naming the file and the case. Finish the other files.

## Checks

- Analyzer clean through `node tooling/no_git_driver.mjs flutter analyze`. Never the plain `flutter` command.
- Run every original file and every new sibling through `node tooling/no_git_driver.mjs flutter test --no-pub <files>`:
  the same cases pass as before the line (give the before and after counts per file).
- No original file in this slice imports an OLD ONLY file afterwards, except the cases listed under rule 3.
- No new whole-app test, no new skip (S44).
- **CI rule (Fable, 1 Dec 22:06 UTC, answering the Codex question relayed by the Founder; the same for lines 167-184).** A push to
  `main` runs only the affected tests (`.github/scripts/zyra_test_scope.py`), so it is **not** the full check (this brief said
  it was - Fable's mistake). Per line: (1) the required push jobs on the exact commit are green; (2) an exact before-and-after
  count of the affected cases - per file, and by case name - from `no_git_driver.mjs flutter test` on the originals and the new
  siblings, with the same names passing before and after. (3) Run the **manual full workflow** (`workflow_dispatch`) on the
  exact commit **only** when the line touches a manifest, shard or scope list, `test/support/`, or the CI workflow (rule 7),
  and on the last line of each group of six (lines 172, 178, 184): its case total must equal the last green full run's plus
  zero. Do not wait for the nightly run.
- Task note (under 4 KB): per file - cases PLANNED / OLD ONLY moved / MIXED split / left whole (with reason); new sibling
  paths; manifests touched; the code-size table (`SYSTEM/tools/blueprint/code_size.py`) before and after - app lines
  unchanged.
- Public checks A-F before the push. Mark the line BUILT, FAILED or QUESTION. Live: no.

## Not in this line

Retiring old source or old tests (R lines) · the route cutover C0 (QUESTIONS 253) · any app code, design, wording, master
or golden change · any other slice.
