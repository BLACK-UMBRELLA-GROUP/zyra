---
id: DOC-ZYRA-0589
type: PLAN
status: CURRENT
feature: JOURNEY INSIDE
purpose: Codex brief - LOCK 53 part 2 - the Guardian's view of a Journey (Journeys tab card, stages 1-8, Family Review, ended) in the preview app
links: [DOC-ZYRA-0586, DOC-ZYRA-0587, DOC-ZYRA-0588, DR-ZYRA-447]
owner: BLACK UMBRELLA GROUP Claude chat
---

# BRIEF — INSIDE THE JOURNEY · PART 2 · GUARDIAN — 3 DEC 2026

**LOCKed build (LOCK 53).** Spec: `PRODUCT/APPROVED/JOURNEY_INSIDE/RECORD/JOURNEY_INSIDE_SPEC_CURRENT_VERSION_V1.md` §3,
§4, §5. LOCK record: `PRODUCT/APPROVED/JOURNEY_INSIDE/RECORD/LOCK_RECORD.md`. Prototype: fixed copy
`BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-03_V518.html` (Guardian Journey button, or
All pages → Guardian Journey). Masters: `PRODUCT/APPROVED/JOURNEY_INSIDE/MASTERS/` gj01-gj25 (430 × 932 @3x).

`Needs: Founder present - his GO`. `NEEDS line 188 BUILT` - the Guardian view reuses the Seeker scene, stage parts and
question flow of line 188. Line budget: 6 hours or 3 failed full runs (L49).

## What to build (preview app, sample data: Hassan Khan, Adam's Journey with Sara)

| # | Build |
|---|---|
| 1 | Guardian Journeys tab card as spec §3 (gj01; not-shared state gj24). **Open Journey** replaces today's old Guardian Journey picture page |
| 2 | The Guardian scene (spec §4 intro): pair Adam ↔ Sara, role line in the foot, title card, ✕, ••• sheet and Who can see this Journey (gj19, gj20) |
| 3 | Stages 1, 2, 2b watched (gj02-gj05) — disabled status buttons only |
| 4 | Meet the Guardians with **Send Salam back to Sara** (gj06, gj07) — the same state as the My ZYRA "Sara sent Salam to your family" item, which is not in the app yet (Pre-flight 3 Dec below) |
| 5 | Stages 4-6: watched answers, the read-only answers reader (gj08-gj10) and the Family Review with Pause / Continue / Reopen for the Main Guardian only (gj11-gj13); stage 4's review is the existing My ZYRA Family Review decision — one state, two places. Additional Guardian view (gj22) |
| 6 | Stage 7: the Main Guardian answers Sara's four questions (gj14-gj17), sealed until all four finish, then the eight-answer reader and the Family Review |
| 7 | Stage 8 conversation (gj18): read for every Guardian who can view; write only with Guardian One and Chat on; read-only cards gj23 (Chat off) and gj25 (Guardian Basic) |
| 8 | Journey ended (gj21) with the safety-concern reason shown as "Prefer not to say" (GUARDIAN_RULES V5 §5) |
| 9 | Roles: Main (One / Basic) and Additional with View only / View and Chat / not shared, from the Seeker's per-Journey switches (sample data); a preview-only role switch may sit in the developer panel, never on the page |

Server: not in this line (spec §5).

## Pre-flight 3 Dec (question check, 21:39 UK)

**States and sizes.** The Journeys tab keeps its current empty state (no current Journey: the Guardian app's Monogram
empty state, GUARDIAN_TABS V11 "Empty states"), its header, chooser, dots and short-screen rule (photo beside the text);
only the card changes. Loading and errors: unchanged, the app's shared states (one error page, APP_ERROR V1). The scene
runs on sample data (spec §5): each stage page has fixed content and no empty, loading or error state of its own; the
sample conversation always holds the fixed copy's three messages (a Guardian's view of an empty conversation has no
design yet and waits for the Founder - chat note 3 Dec). Comparisons are at 430 × 932, text scale 1.0; at 375 × 667 and
at the larger-text limit (DESIGN_RULES V4 §3, DR-ZYRA-420) the APP_COLOURS V11 Small-screen fit and Label fit rules
apply unchanged (reading text and names wrap at word boundaries, never "…"; buttons that don't fit wrap onto a second
line) - including the card tiles (gj01, gj24), the FAMILY REVIEW, WHO HAS FINISHED and HOW IT ENDED panels, Who can see
this Journey and the answers reader.

**No master of their own, by reason.** In-between states use the nearest master's layout and the fixed copy's words
exactly (functions `gjx`, `gxNext`, `gxYouTile`, `gxYouLine`; the short confirmations in `gxAct`): stage 1 "Adam has
sent Salam." (gj02 layout, one bubble); stage 2 before both chose (the lock ring, as sj04) and "Adam has chosen to
reveal."; stage 2b before both shared (WHAT'S IN A JOURNEY BIO) and "Adam has shared his Journey Bio."; stage 3 "Both
families have exchanged Salam."; stages 4-6 "Adam has sealed his answers." and "Your families have reviewed."; stage 7
for an Additional Guardian (the intro, sealed page and WHO HAS FINISHED name Hassan), "All the answers are open.", the
eight-answer reader (gj10 layout) and its Family Review (gj11-gj13 layout); the card's NEXT STEP for each stage, its YOU
tile ("Guardian · Not shared" as gj24) and its ended state ("JOURNEY ENDED", "Read-only"); the hold (spec 4.11, sj26
layout). The "Demo …" links and "Demo · …" chip rows are prototype controls, not in the app (spec intro).

**Rules this line relies on.** (1) LOCK 53 replaces GUARDIAN_TABS V11's sentence "Open Journey opens the existing
Journey page for that card's person (`_conceptGuardianJourney` …)"; the rest of that Journeys row is unchanged.
(2) A paused review shows the fixed copy's paused page whichever family paused (gj13 for the Main Guardian, "The
families are taking more time." for other Guardians), as My ZYRA's paused card (MY_ZYRA V8: "You or another Main
Guardian paused"); any active Main Guardian can reopen it (GUARDIAN_TABS V11 rule "Reopen review"). (3) "Talk about it
in the Guardian Circle" opens the Circle on this Journey's tab (GUARDIAN_CIRCLE V5 Topics). (4) Item 4's My ZYRA item
"Sara sent Salam to your family" is not in the app (no such item in `lib/`, no row in MY_ZYRA V8; only the fixed
copy's My ZYRA has it). Hold the Salam-back state once, so the Journey button and that item can share it.

**Waiting for the Founder (chat note 3 Dec):** whether this line also builds that My ZYRA item; when the Guardian title
card shows (the fixed copy renders it but never plays it for a Guardian - only the Seeker's first entry at stage 1 plays
it); the stage 7 reader label "YOU · TO SARA" when the viewer is not Hassan. If GO comes before his answers, those three
go in one QUESTIONS row (stop rule) and the rest is built.

## Q266 (question check, 5 Dec)

**Ended Journeys - answered, meaning unchanged.** This line changes nothing in My ZYRA: Ended Journeys stay there
unchanged (spec §3). gj21's foot line "Main Guardians always see ended Journeys, in My ZYRA." is the built rule:
DR-ZYRA-403 (PF-12 - the Main Guardian always sees Past; other Guardians once the Seeker shares) and MY_ZYRA V8 §6b /
QUESTIONS 249 B (first names and dates only, no photo, read-only). HOW IT ENDED follows GUARDIAN_RULES V5 §5
(DR-ZYRA-268; a safety concern shows as "Prefer not to say"). gj21 shows only for a Journey this Guardian could view when
it ended; no Ended Journeys row opens gj21 or anything richer; the protected Past summary tests stay as they are.

**Also waiting for the Founder (QUESTIONS 266 (4)): where a Guardian opens the full compatibility reader.**
COMPATIBILITY_TOPICS V6 §3-§4 (LOCK 27) puts a "Compatibility score" row on the Guardian's Journey page (Guardian One
every area; Guardian Basic the locked page with "See Guardian One"); LOCK 53 replaces that page, and gj04 / gj19 show no
entry. Until he answers, add no entry (no hidden tap target) and leave the existing reader and its protected tests
unchanged. Questions (1)-(3) are the three above.

## Checks
- Analyzer clean through `node tooling/no_git_driver.mjs flutter analyze`. Never the plain `flutter` command.
- Focused tests only, through `node tooling/no_git_driver.mjs flutter test --no-pub <files>`: new tests for the
  Guardian rules (only the Main Guardian sees Continue / Pause; writing needs Guardian One **and** Chat on; a not-shared
  Journey cannot be opened; stage 4 review state is shared with My ZYRA) and the files you changed. No new whole-app test
  and no new skip (S44).
- **Captures:** each master gj01-gj25 from the built page at 430 × 932 @3x, text scale 1.0, beside its master in
  `PRODUCT/APPROVED/JOURNEY_INSIDE/BUILT/189/`. MATCH or the exact difference.
- **Larger text:** Meet the Guardians panels, the Family Review panel and the conversation at the limit; nothing clips.
- Task note (under 4 KB): files touched, captures and MATCH / differences, the code-size table before and after.
- Public checks A-F before the push. Mark the line BUILT, FAILED or QUESTION. Live: no.

Stop rule: as line 188.

## Not in this line
Server work · the phone update (a separate Founder-present step after 188 and 189 are BUILT).
