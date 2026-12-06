# FIX BRIEF — JOURNEY TAB · 4 DESIGNS TO TRY — 29 NOV 2026

> **SCOPE CHANGE 1 DEC (ZYRA Claude chat, before line 155 started):** Founder 1 Dec **"but im thinking just lock in b - profiel cards instead please"**. Build **only design B · Profiles card**. **No Founder preview / Developer panel switch. Do not build G, I or E**; if you reuse the line 154 candidate, delete its G/I/E layouts and the switch. Spec: JOURNEY_TAB V3 "Correction 1 Dec". Masters: `JOURNEY_TAB/MASTERS/` j02, j03, j04, j05, j07 (B). Prototype reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V406.html`. Rows 2 and the G/I/E parts of rows 1 and 3 below are withdrawn; checks apply to B only.

Founder 29 Nov (ZYRA Claude chat): **"i want you to add b- g , i and e for codex and i gotta decide on the app"**. Spec: `JOURNEY_TAB/RECORD/JOURNEY_TAB_SPEC_CURRENT_VERSION_V3.md` → "Correction 29 Nov (PF-21)". Masters: `JOURNEY_TAB/MASTERS/OPTIONS_2026-11-29/`. Prototype reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-29_V405.html` (Journey tab, options B · G · I · E).

**Needs: Founder present** (queue line 155, Fable Q248, 29 Nov: line 154 FAILED on a 15-minute approval wait - the protected test driver asks for an approval outside the sandbox; start only on Shakeel's GO while he can answer approvals). Scope unchanged: app code, the existing sample Journeys and tests only; no phone install, server, download or real member data (Q247). Aligned by the ZYRA chat morning check 29 Nov.

| # | What |
|---|---|
| 1 | Replace the full-bleed photo Journey card (and the ‹ Continue Journey › pill) with four layouts **B · Profiles card**, **G · Stage list**, **I · Stage ring**, **E · Ivory rows**, exactly as the spec table and masters. **ONE pill (Q247):** B and I only, centred under the name when the other person is Seeker One (PF-18); G and E have no ONE pill - Seeker One shows as the gold ring round the photo (LOCK 4 V2), as the masters and V405 draw it |
| 2 | **Founder preview** gets one switch "Journey page design: B / G / I / E" (default **B**). Members always get B. The switch changes the real Journey tab (no UI-only copy), Reset returns it to B. **Where (Q247):** the existing Developer panel (LOCK 31 V2), JOURNEYS section - one row "Journey page design" B · G · I · E; the panel's Reset (Clear sample data) returns it to B. The row is not shown when View as is Guardian One or Guardian Basic (no Seeker Journey tab there; same as NOTICES, panel spec §7.4) |
| 3 | B, G, I: one place per page, dots, the app's Profiles swipe; ••• opens Journey options for the Journey shown. E: all places on one page, tap a row = Continue Journey |
| 4 | Free place card and the Seeker Basic "More Journeys" card as spec; Continue Journey uses the default button (PF-17) |

## Checks
- Each design at 375 × 812 and 430 × 932, text scale 1.0 and 1.3: no dead space, no "…", whole-word wrap, buttons ≥ 44 pt.
- 1, 2 and 3 Journeys and free places in each design; Seeker Basic with 0/1 Journey.
- Journey options and Continue Journey open the same pages as today.
- Focused checks only (S44; no new whole-app test is the gate); analyzer clean. **Test route (added 28 Nov, question check):** the protected driver from `SOURCE/README.md` - `node tooling/no_git_driver.mjs flutter analyze` and `node tooling/no_git_driver.mjs flutter test --no-pub <the focused test files>`; never the plain `flutter` command. Old tests for the full-bleed card move to the B layout (list them in the as-built record).
- Do not remove the other designs — the Founder chooses on his phone, then a follow-up line removes three of them and the switch.
