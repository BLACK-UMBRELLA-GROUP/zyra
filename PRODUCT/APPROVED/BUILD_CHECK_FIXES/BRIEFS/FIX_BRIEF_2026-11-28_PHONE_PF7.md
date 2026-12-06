# FIX BRIEF — PHONE REVIEW PF-7 — 28 NOV 2026
Founder 28 Nov (Claude chat), to "should the example pages in the Compatibility Unlocks shop use ZYRA's 12 real area names instead of the 6 made-up ones?": **"yes"**. Run after line 151 (same file). Prototype reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V388.html`. Spec: UNITY_PASS V7 correction 28 Nov (PF-7).

**Needs: none** — app code, sample text and tests only; no phone install, server, download or real member data (added 28 Nov, question-check pre-flight).

**Files (added 28 Nov, pre-flight):** spec `UNITY_PASS/RECORD/UNITY_PASS_SPEC_CURRENT_VERSION_V7.md` (Correction 28 Nov, PF-7) · LOCK `UNITY_PASS/RECORD/LOCK_RECORD.md` (LOCK 22, row 28 Nov "yes") · area names, order and band words `COMPATIBILITY_TOPICS/RECORD/COMPATIBILITY_TOPICS_SPEC_CURRENT_VERSION_V3.md` (Bands V3).

| What | Detail |
|---|---|
| Pages | 1 "Your match, revealed" / "One profile. Every score." · 2 "Overall" / "76%" · 3–14 the 12 COMPATIBILITY_TOPICS areas in their locked COMPATIBILITY_TOPICS order and names (first to last), each with a sample band: Strong / Good / Some differences (sample order as the prototype) — replaces `_fictionalScores` (Lifestyle, Work & Education, Family Values, Marriage Goals, Personality, Deen) |
| Counter | "n / 14", fixed width (sized for "14 / 14", tabular figures) so the text column never changes width |
| Height | PF-3 rule (line 151): one height = tallest of all 14 pages at the current width and text scale |
| Samples | Band on pages 3–14, area 1 to 12 in the COMPATIBILITY_TOPICS V3 order, as the prototype copy above (`UNL_PAGES`; added 28 Nov, pre-flight): 1 Strong · 2 Good · 3 Strong · 4 Strong · 5 Good · 6 Some differences · 7 Strong · 8 Good · 9 Strong · 10 Good · 11 Some differences · 12 Good |

- **Masters (added 28 Nov, pre-flight):** no new master for this line. The page keeps `UNITY_PASS/MASTERS/x02` (Seeker One) and `x03` (Seeker Basic), which still show the old first card with "1 / 8": the row's pages, counter and height follow this brief, not those two masters; this line changes nothing else on the page (other differences from x02/x03 come from their own LOCKs, for example the button style). The 14 row pages have no master of their own - the reference is the prototype copy above.
- **States and sizes (added 28 Nov, pre-flight):** the row is fixed sample content - no empty, loading or error state of its own; the rest of the page and its states are unchanged (shared). Small phone and Larger Text: as the Checks below.

## Checks
- All 14 pages report the same row height at 375 and 430, text scale 1.0 and 1.3; whole-word wrap; no "…".
- Existing tests that expected the old six sample names or "n / 8" move to these locked values (list them in the as-built record).
- Focused checks only (S44; no new whole-app test is the gate); analyzer clean. **Test route (added 28 Nov, pre-flight):** the protected driver from `SOURCE/README.md` - `node tooling/no_git_driver.mjs flutter analyze` and `node tooling/no_git_driver.mjs flutter test --no-pub <the focused test files>`; never the plain `flutter` command.
