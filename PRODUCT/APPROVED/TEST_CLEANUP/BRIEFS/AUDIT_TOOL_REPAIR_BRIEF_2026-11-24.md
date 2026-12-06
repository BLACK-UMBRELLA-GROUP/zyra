# FIX BRIEF — SCREEN AUDIT TOOL REPAIR — 24 NOV 2026
Follow-up to line 143 (hosted text audit), from Codex's hosted run 45369751120 (relayed by the Founder, 24 Nov). **Test tooling only:** no app source, colour, wording or layout change. Do not infer an app colour change from these logs.

**Needs:** none - no download, no install, no phone; test files and the CI file only (as line 143).

## What the run showed
| Result | Detail |
|---|---|
| Required shards | All three ordinary shards passed |
| Full text audits (nonblocking) | All four failed: (a) a stale assertion; (b) eight LOCK 37 Help routes reported as uncovered; (c) the large-375 job ran past its 25-minute limit; (d) CI shows no per-item report, so the many remaining failures can't be sorted |

## Change
| # | What | Rule |
|---|---|---|
| 1 | Stale assertion `oa316_seeker_baseline_capture_test.dart:652` (expects Report submit disabled) | Assert the locked rule (LOCK 22 V2: UNITY_PASS spec V7 §3 "first chosen by default", masters x05 / x06, prototype `reportCards` with `k = S.rsn ?? 0`): **Report profile opens with the first reason chosen, so Submit report is enabled from the start and stays enabled when another reason is chosen.** Assert the state the test captures (x05 opened, x06 another reason). The Safety page has no Submit report button (LOCK 22 V1, x04). "Disabled until a reason is chosen" is the old drawn page (`reportDrawn`), not the LOCK. If the app opens with no reason chosen, that is an app gap: one QUESTIONS row, no app change here |
| 2 | Route corpus | Add the eight LOCK 37 Help & safety routes built on line 130 (Contact support, Report sent, Advanced, Download my data, Delete my account and its confirm / closed pages, Privacy & data) to the audit's route list, so they are audited, not flagged as uncovered |
| 3 | Per-item report | Upload the per-item raster report (JSON: screen, size, text scale, text, ink, real background, ratio, pass/fail) as a CI artifact on every full-audit job, pass or fail |
| 4 | large-375 time limit | Split the large-375 job into shards that each finish inside 25 minutes (for example Seeker / Guardian, or by route group). Keep the 25-minute limit per shard; never drop screens to fit |

## Not in this line
Any app change. Fixing what the per-item report later shows goes to a new line after the ZYRA Claude chat has read the report.

## Checks
- Hosted run: the three required shards still pass; every full-audit shard finishes inside 25 minutes; the report artifact is attached to each.
- The Report submit assertion passes in both captured states (Submit report enabled in each); the eight Help routes are listed as covered.
- No file under `SOURCE/lib` changes. Analyzer clean.
- Test route (SOURCE/README.md, "Rendered text audit"): local checks only through the protected driver - `node tooling/no_git_driver.mjs flutter analyze` and `node tooling/no_git_driver.mjs flutter test --no-pub ...` (ordinary regression + the focused replay for what this line changes) - never the plain `flutter` command. The four full-corpus drivers stay opt-in and are not a local gate (lesson S44; line budget: nothing over 10 minutes on this Mac); their result is the hosted run above.

_25 Nov 2026, pre-flight (ZYRA chat question check): Needs line and test route added; item 1 and its check restated to the LOCK 22 V2 rule - the earlier wording quoted the old drawn Report page. No other change._
