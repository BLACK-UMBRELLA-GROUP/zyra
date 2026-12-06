---
id: DOC-ZYRA-0537
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex brief - old member app removal, step 1 - a read-only removal map (which old files the planned app still uses, which are old-only, which tests go with them) and a slice plan. No code change
links: [OA-ZYRA-316, DR-ZYRA-274, DOC-ZYRA-0279, DOC-ZYRA-0285, DOC-ZYRA-0286, AD-AIOS-157]
owner: Fable
---

# BRIEF — OLD APP REMOVAL · STEP 1 · THE REMOVAL MAP — 1 DEC 2026

**Founder, 1 Dec 2026 (BLACK UMBRELLA GROUP Claude chat, clickable).** Asked "The old app still holds the £4.99 offer,
'Wali', 'Pause Journey' and old limits. When should the Codex chat start removing it?" he chose **"After phone batches
(Recommended)"**. Lines 155, 156 and 157 are BUILT. The planned app is the Founder preview (AGENTS.md, "What we are
building"; DR-ZYRA-274); the old member app must never reach members.

**Why a map first.** Fable's check on 1 Dec: every one of the 380 app files that `lib/main.dart` reaches is also reached
from `lib/dev/zyra_founder_launch_screen.dart`, because the planned app imports old entry points (the list below). So "old
only" cannot be told from imports, and a hand-written file list would break the preview. This line finds the real edges
with the analyzer and writes them down. **It changes no code, no test and no design.** The removal lines are written from
its result.

`Needs: none` - read-only: searches, the analyzer through the protected driver, and one report file. No phone, server,
download or install. Order: any time; no dependency on line 159. Line budget: 6 hours (L49).

## Known starting points (Fable, 1 Dec - check them, do not trust them)

| Fact | Detail |
|---|---|
| Size | `SOURCE/lib`: 387 files, 199,183 lines. `lib/dev` 103 files / 65,539 lines. `lib/screens` 81 files / 72,681 lines |
| Old files the planned app imports directly | `screens/auth_gate.dart` · `screens/home/home_shell.dart` · `screens/wali/wali_home_shell.dart` · `screens/wali/family_messaging_screens.dart` · `screens/wali/seeker_guardian_designs.dart` · `screens/wali/zyra_code_screen.dart` · `screens/wali/link_guardian_panel.dart` · `screens/profile/compatibility_editors.dart` · `screens/profile/edit_profile_screen.dart` · `screens/profile/edit_photos_screen.dart` · `screens/profile/my_profile_preview_screen.dart` · `screens/onboarding/identity_verification_screen.dart` · `screens/onboarding/bio_onboarding_flow.dart` · `screens/subscription/zyra_one_upgrade_page.dart` · `screens/settings/help_support_screen.dart` · `screens/connections/connections_section_controller.dart` · `screens/connections/zyra_sample_activity.dart` |
| Retired things still in old files | Sign-up offer "Try Seeker One for £4.99" / "first month" (`screens/onboarding/signup_membership_choice_screen.dart`) · the word "Wali" shown to members (`screens/wali/wali_gn_shared.dart`, `accept_wali_invite_screen.dart`) · the "Pause Journey" button (`screens/journey/journey_flow_screen.dart`) and `data/zyra_journey_pause_state.dart` · the Consider limits (`data/zyra_seeker_basic_policy.dart`, `screens/browse/browse_screen.dart`, `services/zyra_seeker_basic_usage_store.dart`) |
| Copies | `onboarding_flow.dart` ↔ `wali_onboarding_flow.dart` · `dev/zyra_one_journey_journey_presentation.dart` ↔ `screens/journey/journey_flow_screen.dart` · `profile_screen.dart` ↔ `wali_profile_screen.dart` · `dev/zyra_one_journey_browse_designs.dart` ↔ `widgets/zyra_browse_designs.dart` |
| Tests | 668 test files; 277 import `screens/`, 317 import `lib/dev` |

## Steps

1. **By name, not by import.** For every file outside `lib/dev/` (screens, widgets, services, data, models, state): list
   which of its classes and top-level names the planned app uses - reached from `ZyraFounderLaunchScreen` /
   `ViewRequestDraftScreen` / `ZyraOneJourneyConceptShell` by real use. Mark each file **SHARED** (the planned app uses
   something in it - name what, and from where), **OLD ONLY** (nothing in the planned app uses it), or **ENTRY** (sign-in
   and routing that decides which app opens). Use the existing tools where they help (`SYSTEM/tools/blueprint/`,
   DOC-ZYRA-0279 old-app screen list, DOC-ZYRA-0286 planned-app inventory); the analyzer only through
   `node tooling/no_git_driver.mjs flutter analyze`.
2. **The seventeen direct imports above:** for each, the exact names the planned app takes from it, and whether those names
   could live in a planned-app file so the old file can go (say how many lines would move).
3. **Who gets which app today:** the route from `main.dart` through `auth_gate.dart` and `services/zyra_session_router.dart`
   to `HomeShell`, the old onboarding and the Founder preview - one short table: account kind → what opens. Do not change it.
4. **Tests:** each test file marked PLANNED, OLD ONLY, SHARED or TOOLING, with counts. For OLD ONLY say which old file it
   covers.
5. **Server calls:** the service functions that only OLD ONLY files call (names only, from the code - no keys, no project
   details). Services are **not** removed in these lines; this is for Fable's server plan.
6. **Slice plan.** Propose removal slices that each fit one line (6 hours, focused checks): the files that go, the lines
   and test files removed, what the planned app must stop importing first, and the order. Start from this order and change
   it if the map shows a safer one: (a) old sign-up and onboarding · (b) old Browse and the Consider limits · (c) old
   Journey screens and Pause · (d) old Guardian screens (the `wali` folder) and the old shells. Say plainly which slice
   first needs a decision on what a non-Founder account opens once the old app is gone.
7. **Write the report** `REPORTS/CURRENT/ZYRA_OLD_APP_REMOVAL_MAP_2026-12-01_V1.md` (front matter `type: REPORT`): the tables
   of steps 1-6, and at the top the code-size table (`code_size.py`) with one extra row "Old only: files / lines". Plain
   words; file paths in code style. Nothing private: no keys, no account details, no security gaps (public checks).
8. **Questions, in one batch (L48):** anything that needs a decision goes into QUESTIONS rows - "For Fable" for code and
   server edges, "For ZYRA Claude" for anything a member would see. Do not decide them.

## Checks

- `SOURCE/` is byte-identical before and after (hash of the tracked tree, or a clean status, in the task note).
- The report exists, every file outside `lib/dev/` appears in exactly one of SHARED / OLD ONLY / ENTRY, and the totals add
  up to the file count.
- No whole-app test run is needed (nothing changes); the analyzer run is for finding uses only.
- Task note under 4 KB: start_pack bytes, files read, the three totals, the proposed slices in one line each. Public checks
  A-F on the report. Mark the line BUILT, FAILED or QUESTION. Live: no.

## Not in this line

Removing, moving or renaming any file · any change to which app opens for which account · any design or wording · the
server. The removal lines follow, one slice per line, written by Fable from this map.
