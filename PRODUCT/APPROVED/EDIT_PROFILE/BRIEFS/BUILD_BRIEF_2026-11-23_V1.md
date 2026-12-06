# BUILD BRIEF — EDIT PROFILE (LOCK 45) — 23 NOV 2026
This is a LOCKed design (Founder 23 Nov, clickable). Spec: `PRODUCT/APPROVED/EDIT_PROFILE/RECORD/EDIT_PROFILE_SPEC_CURRENT_VERSION_V1.md`. Masters: `EDIT_PROFILE/MASTERS/ep01–ep02`. Prototype reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V320.html`. Build in the Founder preview (planned app) on sample data. Run after line 138.

## Build
| # | What | Match |
|---|---|---|
| 1 | Profile → Edit opens the new page, replacing the old one | ep01, ep02 |
| 2 | Each row opens the existing page named in spec §2 in edit mode, and comes back with the value updated | spec §2 |
| 3 | Name, Date of birth and Gender are shown locked; the "contact support" words open Contact support | spec §2 |
| 4 | Remove the old-app sections from the edit-profile code and tests (Green/Yellow/Red, Hard requirements, Lifestyle 46, "Brother/Sister"); list them in the as-built record | spec §3 |

## Checks
- ep01–ep02 MATCH at 430 × 932.
- Tests: every row routes and returns; no old-app section text remains; the locked rows are not tappable.
- Analyzer clean; no new failures.
- **Photo rules (Founder 24 Nov, "B"):** add the three-point photo rules card under Edit profile → PHOTOS **and** under the photo grid of the sign-up Photos step (one shared widget). Match ep01, ep02, s19, s20 (re-rendered 24 Nov, prototype V356). Specs: EDIT_PROFILE V1 and SIGN_UP V2, corrections 24 Nov.
