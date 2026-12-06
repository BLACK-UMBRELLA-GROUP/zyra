---
id: DOC-ZYRA-0565
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex brief - phone batch 4, part 1 - the app-wide design rules of LOCK 52 (page height and sheets, buttons, the text rule and larger text, corners, spacing, labels, tabs, moving between cards, bottom sheets) in the Founder preview
links: [DOC-ZYRA-0562, DOC-ZYRA-0563, DR-ZYRA-420, DR-ZYRA-421, DR-ZYRA-422, DR-ZYRA-424, DR-ZYRA-425, DR-ZYRA-426, DR-ZYRA-430, OA-ZYRA-422]
owner: Fable
---

# BRIEF — PHONE BATCH 4 · PART 1 · APP-WIDE DESIGN RULES — 1 DEC 2026

**LOCKed build (LOCK 52).** Founder, 1 Dec (ZYRA Claude chat): "do a deep review and tell me if you think any page is not
similar with how app looks or if 2 simialr pages are completly different"; every finding decided that evening, then
"Hand off to Fable". Larger text: "A · Yes, up to the normal top (Recommended)" (DR-ZYRA-420).
Spec: `PRODUCT/APPROVED/DESIGN_RULES/RECORD/DESIGN_RULES_SPEC_CURRENT_VERSION_V4.md` (read it whole - it is the rule,
this brief only says what to build). Prototype: fixed copy
`BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V476.html` (V473 plus the DV-25 surface
rule, written as a comment at the top of its styles, the Journey Bio label fix, Edit profile without YOUR ANSWERS and
Hassan Khan); the masters dr01-dr30 were rendered from it.

`Needs: none` - Founder preview, app code and tests only. No phone, server, download or install. The phone update stays the
separate Founder-present step after part 2.
**Starts only when the masters dr01-dr30 are in `PRODUCT/APPROVED/DESIGN_RULES/MASTERS/`** (the ZYRA Claude chat renders
them). Until then this line is skipped and the lines after it are not held back. Once they are there, it is built before
the test-separation lines 167-184 (design first). Line budget: 6 hours or 3 failed full runs (L49).

## What to build (design rules spec sections)

| # | Section | Build |
|---|---|---|
| 1 | §3 Text | **Eight text styles by job** in the shared text theme (`lib/theme/zyra_text.dart` or its successor): Title 28 · Big line 24 · Small title 20 · Sub-heading and typing 16 · Main text 14 · Helper 13 · Detail 12 · Label 11 (CAPS, 1 pt letter gap); titles and big lines light. Planned-app text uses only these styles, chosen by the job rules in §3. Every page title 28 at the same height (DV-15, DV-16). Phone access sub-line (DV-21) |
| 2 | §3 Larger text | One app-wide limit: text follows the phone's setting up to the **largest normal iPhone size** (scale about 1.35, 23/17), never above, never shrinking below the member's setting (keep APP_COLOURS Label fit) |
| 3 | §2 Buttons | Main button 52 / 14; in-card button 46 / 13; the exceptions as listed; error pages use the normal main button; every button in the app font (the round ••• included) |
| 4 | §4 Corners and spacing | Corner ladder 26 / 22 / 20 / 16 / 12 / round as listed; side spacing 20 everywhere |
| 4b | §4b Surfaces (DV-25) | One set of named colour and surface tokens in the shared theme: text Ink / Grey / Gold / Red / Green; surfaces Card / Solid / Big card / Sheet / Highlight; edges Soft / Firm / Soft gold / Gold; shadows Card / Raised / Sheet; card side padding 16, gap 12. Replace the retired values (`#857868`, `#867A6E`, `#4F443A`, `#F5EEE3`, `#FFFDF9`) and point every page at the tokens; APP_COLOURS V11 matches |
| 5 | §5 Labels | Section labels grey 11 CAPS everywhere; gold only for a person's status line |
| 6 | §6 Tabs | One tab component: 42 high, text 13, soft shadow, ivory + gold edge when chosen, grey when not, sideways scroll; used on every listed tab row |
| 7 | §7 Moving between cards | No ‹ › arrows: swipe or tap a dot (dots are buttons). Filters → one "Show profiles" button; What Guardians can do → "Manage your Guardians"; Compatibility score → dots only (also the Seeker Basic page in a Journey). Faith & Values back arrows unchanged |
| 8 | §8 Bottom sheets | Every confirm-type sheet ends with one main button then a quiet text link ("Not now" / "Keep"); red outline when the action removes something. Menu sheets unchanged |
| 9 | §1 Page height | The listed short Profile pages open as sheets sized to their content (tap outside or swipe down closes); the listed long pages stay full pages with cards stretched to the bottom; result and gift pages stay full pages **Advanced (Delete my account) stays a full page** (DR-ZYRA-437). |

Shared components first: change the shared text styles, button, tab, sheet ending, card radius and dots **once** and let
pages pick them up; do not restyle page by page where a shared part exists.

## Masters
`DESIGN_RULES/MASTERS/` dr01-dr13 (sections 1-8). Other masters that differ from the build only by a rule of this spec are
allowed differences (spec §14).

**Answers from QUESTIONS 255-257 and 259 (ZYRA question check 1 Dec):** where a master differs from the written rule, build the rule. Allowed comparison differences: dr05 WHAT YOU CAN TRY grey (master gold) and its REFERENCE line Helper 13 (master 11); dr07 summary card values 13 (master 14). MATCH as drawn: dr06 OVERALL COMPATIBILITY and dr09 UNREAD MESSAGES stay gold (a status line and the unread marker, not section labels); dr10 ANY AGE (18+) stays gold (the current-choice line). Page titles: one position on every page, as every master shows (baseline 101.7 pt from the screen top at 430 × 932). Buttons: the §4b edges and Card shadow (APP_COLOURS V11 corrected). The Seeker Basic Requests full ending waits for the Founder (QUESTIONS 257 (5)); the Seeker One sheet is dr13. Card heads (QUESTIONS 259): the head line of a full-page card (one card per screen, moved with the dots) takes the Title style, 28 light - the Filters card titles and the What Guardians can do card titles (34 in the app today → 28), the same job as the names on the Profiles, Guardian, Seekers and Journey cards; dr10 and dr11 MATCH.

**Goldens of a page with no dr master (QUESTIONS 260, question check 2 Dec):** g11/g12, the Guardian's Seeker page - compare your 1× capture with the current approved golden (Q214 method). Allowed differences are only what a rule of this spec makes, each named: §4b colours (page, Card surface, edge, Card shadow, inks), §4 side spacing 20 and card padding 16, §3 sizes by job, and the moves these cause to rows and cards (each within 3 px). Same words, rows, icons and avatar. If that holds, refresh and record before/after; otherwise keep the golden and say what moved. Exact Mac checks unchanged (Q159).

## Checks

- Analyzer clean through `node tooling/no_git_driver.mjs flutter analyze`. Never the plain `flutter` command.
- Focused tests only, through `node tooling/no_git_driver.mjs flutter test --no-pub <files>`: every test file you changed,
  plus the tests of each page you changed. No new whole-app test and no new skip (S44); the hosted CI on the push is the full
  check.
- **Captures:** for every master named in "Masters" below, capture the built page at 430 × 932 @3x, text scale 1.0, and
  put it beside its master in `PRODUCT/APPROVED/DESIGN_RULES/BUILT/<line>/` (master left, build right). Record MATCH or the
  exact difference. Differences in sample data are not design.
- **Goldens:** a golden whose page changed by these rules is refreshed **only** where the new capture matches its master;
  list each refreshed golden. Never refresh a golden to hide a difference.
- **Larger text** (where this line touches it): check each changed page at the limit as well; nothing clips.
- Task note (under 4 KB): what changed per section, files touched, captures and MATCH / differences, goldens refreshed, the
  code-size table before and after (`SYSTEM/tools/blueprint/code_size.py`).
- Public checks A-F before the push. Mark the line BUILT, FAILED or QUESTION. Live: no.

Stop rule: if a rule here contradicts another current spec in a way section 13 of the design rules spec does not settle,
or a master is missing or shows something different from the rule, stop on that item and file one QUESTION row (For ZYRA
Claude for a design point, For Fable for a spec point). Build the other items.

## Not in this line
Part 2 (line 186): Guardian tab and Seekers tab, My ZYRA tiles, sign up, Journey and Ended Journeys pages, Partner
preferences, Edit profile, the sample surname · any server work · the phone update.
