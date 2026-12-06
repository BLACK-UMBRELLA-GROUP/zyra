# FIX BRIEF — LINE 135 FACT FIT (bounded follow-up, Q221) — 25 NOV 2026
Founder 25 Nov 06:12 KSA: "Answer Q221 with the locked way … issue a bounded follow-up for line 135. Specify a safe route for the uncommitted candidate." This brief is the whole remaining scope of line 135. Brief V2 stays the design; nothing else changes.

## 1. The locked rule (Q191, unchanged)
- Fact labels and values wrap only between whole words. A word is **never split and never hyphenated**, at any size.
- If one word is wider than its half-width tile, that tile takes the **full row** (both columns); the tiles after it move down. Same at 375 pt, 1.3 and Larger Text (200 % in tests). Font sizes unchanged (V5: label 11, value 15). Card width unchanged; the photo shrinks first (never below 72 pt).
- 430 × 932 at 1.0 stays exactly as the masters (2 × 2).
- **A word wider than even the full-row tile** (Q221's case): this never happens at runtime because fact values come from ZYRA's fixed pick lists (towns, nationality, ethnicity, age). The guarantee is a **list test**, not a new layout: the longest single word in each list must fit the full-row tile's text room at 375 pt and 200 %. No in-word break, no ellipsis, no smaller font, no clipping. If a list word ever fails that test, it is a ZYRA Claude question, not a code change.

## 2. Safe route for the uncommitted candidate (no reset, no stash, no checkout)
1. Fresh line-135 chat (one fresh chat per line). Do not discard anything.
2. Record the candidate first: write the current unstaged and staged diffs (read-only) to `held/LINE135/candidate_2026-11-24_before_fact_fit.patch`, and note the file list in the task note.
3. Remove **only** the in-word emergency wrap by a forward edit of those lines. Keep all other line 135 work (it passed full gate 3: 7,895 / 206 / 0).
4. Put the full-row step back into the shared V5 card (as line 126 had it).
5. Tests: full row exactly when a word is wider than the half tile's text room (not a fixed grid); keep line 126 whole-word tests incl. "Northern / Stratford-upon-Avon" (no break at the hyphen); the three 375 pt / 1.3 whole-word checks that failed must pass; 200 % test expects LOCATION full-row with Birmingham on one line; add the list test in §1.
6. Checks: these focused checks + analyzer only (S44). No new full run — gate 3 already passed and this change is limited to the fact tile.
7. Pass → normal line 135 commit by Codex, line BUILT. Fail twice → leave the candidate uncommitted as it is, file a QUESTION, line stays held; no other SOURCE line starts in this checkout.

## 3. Admin sweep
Until line 135 is BUILT, the 01:00 admin sweep commits registers only and **must not stage or commit anything under SOURCE/lib or SOURCE/test** (the latest wrap change has not passed its focused checks).
