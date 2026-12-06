---
id: DOC-ZYRA-0588
type: PLAN
status: CURRENT
feature: JOURNEY INSIDE
purpose: Codex brief - LOCK 53 part 1 - the Seeker's Journey scene, stages 1-8 and the Main Guardian hold, in the preview app
links: [DOC-ZYRA-0586, DOC-ZYRA-0587, DR-ZYRA-447]
owner: BLACK UMBRELLA GROUP Claude chat
---

# BRIEF — INSIDE THE JOURNEY · PART 1 · SEEKER — 3 DEC 2026

**LOCKed build (LOCK 53).** Spec: `PRODUCT/APPROVED/JOURNEY_INSIDE/RECORD/JOURNEY_INSIDE_SPEC_CURRENT_VERSION_V1.md` §1, §2, §5.
LOCK record: `PRODUCT/APPROVED/JOURNEY_INSIDE/RECORD/LOCK_RECORD.md`. Prototype: fixed copy
`BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-03_V518.html` (Seeker Journey button, or
All pages). Masters: `PRODUCT/APPROVED/JOURNEY_INSIDE/MASTERS/` sj01-sj26 (430 × 932 @3x).

`Needs: Founder present - his GO` (Founder 3 Dec clicked "When I type GO"; never in the 01:00 run).
Line budget: 6 hours or 3 failed full runs (L49).

## What to build (preview app, sample data)

| # | Build |
|---|---|
| 1 | The scene of spec §1: from the Journey card, Begin Journey (both begun) / Continue Journey opens a full-screen Journey page with no tab bar; ✕ returns to the card; ••• opens the existing Journey options page (DR-ZYRA-446 rules). The first-entry title card at stage 1 |
| 2 | Stages 1, 2, 2b, 3 as spec §2 rows, with the states in sj01-sj09. "See every area ›" opens the existing Compatibility reader; "Read <name>'s Bio →" the existing Journey Bio page |
| 3 | The shared question-stage flow for 4, 5, 6 (FAITH & VALUES, BUILDING A LIFE, NAVIGATING LIFE; question texts as in the prototype — 8, 7 and 7 questions; app `journey_questions.dart` keys where they exist) and 7 (four questions each way, sealed until all four finish): intro · question pages (400 characters, counter, back) · review · sealed · opened together with private notes · Close this chapter · 48-hour Family Review (reviewing / paused / reviewed) — sj10-sj21 |
| 4 | Stage 8 Open Conversation (sj22-sj24): head, the always-visible who-can-read line and its sheet (DR-ZYRA-444), bubbles, Seen, chat box |
| 5 | The Main Guardian hold on any stage (sj25 yours, with the Make Main confirm sheet; sj26 hers) |
| 6 | Journey card NEXT STEP follows the stage (JOURNEY_TAB V5). Sample data: Adam's Journey with Aisha starts at stage 1 like the prototype's Seeker Journey test; a preview-only way to move the other person's steps (as the prototype's demo links) may sit in the developer panel, never on the page |

Server: not in this line (spec §5). Reuse the existing Journey parts (`lib/dev/zyra_one_journey_*`) where they already draw
these pieces; old-app Journey screens are not changed.

## Checks
- Analyzer clean through `node tooling/no_git_driver.mjs flutter analyze`. Never the plain `flutter` command.
- Focused tests only, through `node tooling/no_git_driver.mjs flutter test --no-pub <files>`: new tests for the stage
  state rules (each stage moves on only as spec §2 "Moves on when"; hold blocks every move but End) and the files you
  changed. No new whole-app test and no new skip (S44).
- **Captures:** each master sj01-sj26 captured from the built page at 430 × 932 @3x, text scale 1.0, beside its master in
  `PRODUCT/APPROVED/JOURNEY_INSIDE/BUILT/188/` (master left, build right). MATCH or the exact difference; sample-data
  differences are not design.
- **Larger text:** the question pages, the Family Review panel and the conversation at the limit; nothing clips.
- Task note (under 4 KB): files touched, captures and MATCH / differences, the code-size table before and after.
- Public checks A-F before the push. Mark the line BUILT, FAILED or QUESTION. Live: no.

Stop rule: a master that disagrees with the spec, or a spec row another current spec contradicts → one QUESTION row (For
BLACK UMBRELLA GROUP Claude), build the other items.

## Not in this line
The Guardian side (line 189) · server work · the phone update.
