---
id: DOC-ZYRA-0516
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex brief - take the every-screen text audit (added by queue line 126) out of each line's local gate and run it on hosted CI instead. Test tooling only, no app or design change
links: [OA-ZYRA-371, AD-AIOS-154]
owner: Fable
---

# BRIEF — EVERY-SCREEN TEXT AUDIT RUNS ON HOSTED CI, NOT IN A LINE'S LOCAL GATE — 24 NOV 2026

**Founder, 24 Nov 2026 (BLACK UMBRELLA GROUP chat):** "codex said hes on line 126 still, check what went wrong and
do a deep fix pelase". Fable's finding: line 126's app change (clearer text) was finished early; the new every-screen
text audit (four settings, 35 to 50 minutes a full run on this Mac, 25-minute limit per setting) took 11 full runs,
every failure in the audit tool or its timing, none in the app. It held the queue for 37 hours.

| # | Detail |
|---|---|
| Needs | **none**. No download, no install, no phone. `NEEDS line 126 BUILT - this line re-wires the audit that line 126 adds` |
| 1 | The audit stays in the repo exactly as line 126 lands it: same thresholds (4.5 : 1 and 3 : 1), same coverage, same controls. Nothing is loosened. Line 126 lands with the four full drivers opt-in only (QUESTIONS 197); this line never builds against a held candidate - while 126 is not BUILT it stays WAITING and blocks nothing |
| 2 | **Local gate of every later line** (127 onward) = whole-project analyzer + the ordinary regression + the audit run only for the screens or fixtures that line changes (the focused replay route line 126 already uses). All through the protected driver (`node tooling/no_git_driver.mjs ...`, SOURCE/README.md). The full four-setting audit is not run locally as a gate |
| 3 | **Hosted CI:** add the full four-setting audit to `.github/workflows/zyra-ci.yml` as its own job (shard it as needed), on push to main and in the nightly schedule. It reports; it is **not** a required check for landing a line. Use hosted time limits that fit hosted runners; do not tune limits for this Mac |
| 4 | When the hosted audit fails: if the fault is in the app (a text under the threshold), file ONE QUESTIONS row with page, text, measured ratio and setting - the ZYRA chat turns it into a fix line. If the fault is in the audit tool, say so in the daily report; a tool repair is its own line under the line budget in the queue header |
| 5 | SOURCE/README.md: document the two routes (local focused run, hosted full run) in a few lines |
| 6 | No change to `lib/`, to any design, wording, master or LOCK |

## Checks
- Whole-project analyzer clean and the ordinary regression green through the protected driver.
- The CI file is valid and the new job appears on the next push; the existing shard jobs are unchanged.
- Task note under 4 KB: the local gate as now documented, the CI job name, and the first hosted result when it exists.

| Date | Change |
|---|---|
| 2026-11-24 | Created (Fable) on the Founder's words of 24 Nov |
| 2026-11-24 | Step 1 aligned with QUESTIONS 197 (Fable): drivers opt-in in line 126; this line adds the hosted job |
