---
id: DOC-ZYRA-0543
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex brief - old app removal, shared move E6 - move the Guardian Circle screen, the code page and the link panel that the planned app uses out of old-app files into planned-app libraries. Pure move, no behaviour or design change, nothing removed
links: [OA-ZYRA-316, DOC-ZYRA-0537, DR-ZYRA-274, AD-AIOS-157]
owner: Fable
---

# BRIEF — OLD APP REMOVAL · SHARED MOVE E6 — 1 DEC 2026

**Founder, 1 Dec 2026 (BLACK UMBRELLA GROUP Claude chat).** Old-app removal starts "After phone batches (Recommended)";
"the old purple app needds to completly go"; on what other accounts open (QUESTIONS 253): "the sample people are for me
the tester but in real life the apps gotta be ready without any test thigns inside". So the route cutover (C0) and the
retirement of old files wait for the real server connection. **The shared moves do not wait** - they change nothing a
person can see. This line is slice **E6** of the line 160 map,
`REPORTS/CURRENT/ZYRA_OLD_APP_REMOVAL_MAP_2026-12-01_V1.md` (sections "Seventeen direct old imports", "Exact declaration
blocks", "Guarded branch evidence", "Proposal slices").

`Needs: none` - app code and tests only, through the protected driver. No phone, server, download or install.
Order: After line 165 (order only: one owner holds SOURCE at a time and both lines edit the planned shell's imports). **Design first:** if a phone-review batch line is WAITING, it is built before this line.
Line budget: 6 hours or 3 failed full runs (L49).

## What moves (Circle topic / composer / callback and local code-page lifetime)

| Old file (`SOURCE/lib/…`) | Declarations the planned app uses (line spans as mapped on the pinned snapshot) | Lines |
|---|---|---:|
| `screens/wali/family_messaging_screens.dart` | the 19 blocks 42–2822 of the map's ledger. This library owns `part '../../dev/zyra_one_journey_circle_topics_state.dart'` (line 40): the new library takes the `part` line and the part file's `part of` is updated; its private extension calls must still resolve. `JourneyFlowScreen` (1236) and `WaliJourneyDetailScreen` (1253) are ordinary fallbacks, not planned edges; `SeekerProfileScreen` (610) is a real planned use and stays reachable (map, guarded branch 2) | 2,760 |
| `screens/wali/zyra_code_screen.dart` | 38–68, 70, 76–118, 120–1230, 1232–1313. `AcceptWaliInviteScreen` (1145) stays an ordinary-only callback (map, guarded branch 4) | 1,268 |
| `screens/wali/link_guardian_panel.dart` | `LinkGuardianScreen` 9–32 (`LinkGuardianPanel` 36–73 is old, stays) | 24 |

Line numbers are the map's, from its pinned snapshot. Find each declaration by **name** on today's source; if a name is
missing or the block has changed shape since the map, stop on that file and file a QUESTION.

## How

| # | Rule |
|---|---|
| 1 | **Pure move.** Each listed block is cut from the old file and pasted, unchanged, into a planned-app library. No rename, no rewording, no logic change, no formatting pass beyond what `dart format` does to the moved lines |
| 2 | **Where.** One new library per old file, in `SOURCE/lib/dev/`, named `zyra_planned_<old file name>` (for example `lib/dev/zyra_planned_edit_photos_screen.dart`). Blocks from one old file stay together in one library so their private names still resolve. If an existing planned library is clearly the right home for a small block, use it and say so in the task note |
| 3 | **Callers.** Planned-app callers (the three roots and everything they reach) and the retained tests import the new library. The old file keeps only what the old app alone uses; where old code still needs a moved public name, the old file imports the new library (a forwarding import or export, removed later with the old file). Nothing in `lib/dev/` may import an old file for these names afterwards |
| 4 | **Old-only branches.** Ordinary (non-preview) branches inside a moved block that point at old screens stay as they are and keep compiling; they are retired with their targets in the later R lines. Do not add a new screen, fallback or placeholder |
| 5 | **Nothing is removed.** No whole source or test file goes in this line. No route changes. No design, wording, master, spec, migration or package changes |
| 6 | **Stop rule.** If a move would need a private name made public, a behaviour change, or a test to be weakened, stop on that file, leave it unmoved, and file one QUESTION row (For Fable) with the file, the name and the reason. Finish the other files |

## Checks

- Analyzer clean through `node tooling/no_git_driver.mjs flutter analyze`. Never the plain `flutter` command.
- Focused suites (the map's selection for E6): test/family_circle_preview_authority_test.dart · test/guardian_invite_reuse_test.dart · test/dev_signup_code_boundary_test.dart. Plus any test file whose import you changed. Through
  `node tooling/no_git_driver.mjs flutter test --no-pub <files>`.
- **No capture or golden changes** - nothing on screen changes. If a golden moves, stop and file a QUESTION.
- No new whole-app test and no new skip (S44). The hosted CI on the push is the full check.
- Proof in the task note (under 4 KB): for each old file, lines moved and lines left; the new library paths; a search showing
  no `lib/dev/` file imports the old file for the moved names; the code-size table before and after
  (`SYSTEM/tools/blueprint/code_size.py`) - the totals should be the same apart from import lines.
- Public checks A-F before the push. Mark the line BUILT, FAILED or QUESTION. Live: no.

## Not in this line

Removing any old file or test (R lines) · separating mixed tests (T lines) · the route cutover C0 (waits for the real
server connection, QUESTIONS 253) · moving the planned app out of `lib/dev/` · any other slice.
