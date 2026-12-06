---
id: DOC-ZYRA-0584
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex brief - small follow-up to line 185 - two caps labels built gold go grey (OVERALL COMPATIBILITY and the Filters current-choice captions); the unread marker stays gold
links: [DOC-ZYRA-0581, DOC-ZYRA-0582, DOC-ZYRA-0583, DR-ZYRA-441, DR-ZYRA-445, OA-ZYRA-422]
owner: Fable
---

# BRIEF — LABELS GREY (follow-up to line 185) — 2 DEC 2026

**LOCKed build (LOCK 52, design rules V4 §5).** Founder, 2 Dec (ZYRA Claude chat): "Keep them gold" for status lines,
membership tags and where-you-are captions only (DR-ZYRA-441), then "Unread gold, other two grey (Recommended)"
(DR-ZYRA-445). Line 185 was built from an earlier answer to QUESTIONS 255 (2) and 257 (4) that kept two labels gold.
Specs: `PRODUCT/APPROVED/DESIGN_RULES/RECORD/DESIGN_RULES_SPEC_CURRENT_VERSION_V4.md` §5;
`COMPATIBILITY_TOPICS/RECORD/COMPATIBILITY_TOPICS_SPEC_CURRENT_VERSION_V6.md` §2;
`FILTERS/RECORD/FILTERS_SPEC_CURRENT_VERSION_V10.md` (Card head).

`Needs: none` - Founder preview, app code and tests only. No phone, server, download or install. `NEEDS line 185 BUILT`
(it changes labels line 185 built). Can run before or after line 186. Line budget: 2 hours or 3 failed full runs.

## What to build

| # | Where | Build |
|---|---|---|
| 1 | Compatibility score, page 1 | The caps line "OVERALL COMPATIBILITY" uses the shared **grey label** style (11 CAPS, `#6E6257`), not gold. Everywhere this line is drawn (Seeker and Guardian readers, Journey and Past) |
| 2 | Filters, every card head | The current-choice caption is the grey label style: "ANY AGE (18+)" and the age range, "UNITED KINGDOM" / "WITHIN n KM" / "WORLDWIDE", "ANY NATIONALITY", "ANY ETHNICITY", "<n> CHOSEN". The **"SEEKER ONE"** tag on a locked card stays gold (membership tag) |
| 3 | Guardian Circle | **No change:** the "UNREAD MESSAGES" marker stays gold |
| 4 | Anything else | If another caps label is gold and is not a status line, a membership tag, a where-you-are caption (STAGE n OF 8, QUESTION n OF N, OPENED TOGETHER · n OF N, tour PAGE n OF 5) or the unread marker, do **not** change it here: list it in the task note |

Use the shared label style from line 185; no new colour value.

## Masters
`DESIGN_RULES/MASTERS/` dr06 (Compatibility score) and dr10 (Filters) show both labels grey; dr09 shows the gold unread marker.

## Checks
- Analyzer clean through `node tooling/no_git_driver.mjs flutter analyze`. Never the plain `flutter` command.
- Affected tests through `node tooling/no_git_driver.mjs flutter test --no-pub <files>`; a golden that changed only by these two labels is refreshed and listed. Never refresh a golden to hide another difference.
- Captures of the two pages beside dr06 and dr10: the label colour matches. No new whole-app test, no new skip (S44).
- CI: the required push jobs on the exact commit (a push runs the affected tests only).
- Task note (under 4 KB): files touched, the captions changed, goldens refreshed, any other gold caps label found (item 4).
- Public checks A-F before the push. Mark the line BUILT, FAILED or QUESTION. Live: no.

## Not in this line
Any other design change · card edges (line 186) · the differences A-O of the line 185 build check (OA-ZYRA-424).
