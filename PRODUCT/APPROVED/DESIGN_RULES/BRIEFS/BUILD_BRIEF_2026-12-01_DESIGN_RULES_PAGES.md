---
id: DOC-ZYRA-0566
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex brief - phone batch 4, part 2 - the page changes of the 1 Dec design review (Guardian tab and Seekers tab one design, My ZYRA tiles, sign up layout, Journey and Ended Journeys, Partner preferences without the Quick check, one Edit profile, sample surname) in the Founder preview
links: [DOC-ZYRA-0562, DOC-ZYRA-0564, DR-ZYRA-421, DR-ZYRA-423, DR-ZYRA-427, DR-ZYRA-428, DR-ZYRA-429, DR-ZYRA-431, OA-ZYRA-422]
owner: Fable
---

# BRIEF — PHONE BATCH 4 · PART 2 · PAGE CHANGES — 1 DEC 2026

**LOCKed build (LOCK 52, LOCK 30 V6, LOCK 45 V3).** Same Founder decisions as part 1 (design review 1 Dec, "Hand off to
Fable"); Edit profile: "Keep 23 Nov version (Recommended)". Specs: design rules spec
`PRODUCT/APPROVED/DESIGN_RULES/RECORD/DESIGN_RULES_SPEC_CURRENT_VERSION_V4.md` §9-§13;
`PARTNER_PREFERENCES/RECORD/PARTNER_PREFERENCES_SPEC_CURRENT_VERSION_V6.md`; `EDIT_PROFILE/RECORD/EDIT_PROFILE_SPEC_CURRENT_VERSION_V3.md`.
Page specs rewritten the same evening with these rules written in (read the one for each item you build): GUARDIAN_CARD V16,
GUARDIAN_SEEKERS V4 (the only description of the Seekers tab), GUARDIAN_TABS V11, MY_ZYRA V8, SIGN_UP V4, ACCOUNT_RECOVERY V2,
JOURNEY_TAB V5, each `RECORD/<NAME>_SPEC_CURRENT_VERSION_V<n>.md`. From JOURNEY_TAB V5 build **only** the "No Journey" card
(item for DV-7); its Begin Journey states (DR-ZYRA-433/434/435) wait for the server's both-ready step (OA-ZYRA-317) and are
not part of this line. GUARDIAN_CARD V16 says invitations last **14 days**; the prototype still shows "7 days" in the
invited card - the spec wins.
Prototype: fixed copy `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V476.html` (the masters were rendered from it) - except
Edit profile (no YOUR ANSWERS section), the surname (Hassan **Khan**) and the Guardian's Seeker role page from ••• (no Guardian Circle row; Past summaries "Always shared" for the Main Guardian - GUARDIAN_SEEKERS V4, DR-ZYRA-438, QUESTIONS 258), where the specs and the masters win.

`Needs: none`. `NEEDS line 185 BUILT` - part 2 uses part 1's shared text, button, tab and sheet parts. Same masters rule
as part 1 (starts only when dr01-dr30 exist). Then the phone update for batch 4 is the separate Founder-present step.
Line budget: 6 hours or 3 failed full runs (L49).

## What to build

| # | Where | Build |
|---|---|---|
| 1 | §9 Guardian tab + Seekers tab (DV-3) | One card design on both pages as §9: badge or photo 112, full name, ONE tag, status line (gold Main, grey Additional), tiles RELATIONSHIP · LINKED · MEMBERSHIP, the same Journey access list, Past Journey summaries, ••• top right, the same add card at the end, dots include the add card. **No gold edge on the Main Guardian's card and no dashed or gold edge on the add card** - every card is the same colour; only the + circle keeps its gold outline (DR-ZYRA-440, Founder 2 Dec "No edges, as 13 Nov"). **Guardian Circle: a chat icon in the header on both pages** with an unread badge (Guardian side opens the Circle of the Seeker on screen); **no Circle row in the card.** Replaces the PF-9 / PF-11 Seekers card row and "header + only" The Guardian's Seeker page (from •••) has **no Guardian Circle row** either (DR-ZYRA-438, GUARDIAN_SEEKERS V4). |
| 2 | §10 My ZYRA (DV-14) | Seeker My ZYRA (One and Basic, every state): shortcut tiles two per row, the Guardian's size; greeting "Assalamu alaikum, <first name>." under the title, dots under it |
| 3 | §11 Sign up (DV-12) | Question in the same spot at the top of every step; Welcome to ZYRA one main button + "Look around first" link; Can't sign in with the sign-up header, card and button spot; Welcome back like You're all set (**not in this line** - it waits for the connection to real accounts, route cutover C0; QUESTIONS 263); "Do this later" under the main button |
| 4 | §12 Journey tab (DV-7) | "No Journey yet" inside the same dashed card as Free place (text unchanged) |
| 5 | §12 Guardian Ended Journeys (DV-6) | Keeps the bottom nav when opened from My ZYRA |
| 6 | Partner preferences V6 (DV-13) | Main and area pages: rows inside one card. **Remove from the planned app** the Quick check card, "to check" counts, Check tags and line, the My ZYRA "A few preferences need a quick check" item, the "One quick check first" page and the Quick check page, and the reconfirmed mark. The lights, set-up lights, counterpart variants and totals stay. Retired files go to the one delete folder `~/_to_delete/ZYRA_LINE186_2026-12-01/`; services stay |
| 7 | Edit profile V3 (DV-22 to DV-24) | One Edit profile as V3 (the 23 Nov sections). **No YOUR ANSWERS section.** Retire the second "Edit profile" (LOCK 22 V4 your-answers page) from the planned app; the Filters link "Your preferences also shape who you see" opens Partner preferences; gender reads Male / Female; no Edit profile anywhere on the Guardian side |
| 8 | Sample family | Adam Khan's father is **Hassan Khan** everywhere in sample data (today "Hassan Rahman", e.g. `lib/dev/zyra_request_account_session.dart`, `zyra_view_request_draft_model.dart`, `zyra_one_journey_concept_shell.dart`). Other sample people (Amira Rahman and the rest) unchanged |

## Masters
`DESIGN_RULES/MASTERS/` dr14-dr30. Existing GUARDIAN_CARD, GUARDIAN_TABS, MY_ZYRA, SIGN_UP, JOURNEY_TAB and EDIT_PROFILE
masters that show the replaced layouts (design rules spec §13) are not used for these pages.

**Answers from QUESTIONS 258 (ZYRA question check 1 Dec):** build the written specs; allowed comparison differences: **dr14, dr15 and dr16 are right as drawn - flat cards with no gold edge and no dashed edge** (DR-ZYRA-440, GUARDIAN_CARD V16; Fable 2 Dec: this replaces answer (1) of QUESTIONS 258, which had asked for the edges); dr18 the Chat mark locked on Guardian Basic; dr22 one chosen card only (Male: gold outline and ✓ CHOSEN; Female plain); dr24 the tall ivory sign-up card holding the title, sentence and steps, with its LOST YOUR APPLE OR GOOGLE ACCOUNT? label grey; dr27 "<n> of <N>" on the right of each area row; dr29 the full Photos line "Your first photo is the one families see first", wrapped, never cut.

**Answers from QUESTIONS 263 (ZYRA question check 2 Dec):** (1) **Welcome back** (SIGN_UP V4 §3.8e) is not built in this line: it shows only when an existing member signs in again, which first happens with the connection to real accounts (route cutover C0, QUESTIONS 253). No new step, route, Developer control or sign-in change; list it in the task note as waiting for C0. (2) The sign-up **Your name** count shows from 0 ("0/30" and "0/40" when empty, gold at the limit; SIGN_UP V4 §3.4, LOCK 34): dr21 MATCH, limits 30/40 unchanged; the line 121 widget test's 5-left expectations for this step change to the count from 0.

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
Server work (QUESTIONS 246, OA-ZYRA-317) · removing old-app files (old-app removal lines) · the phone update.
