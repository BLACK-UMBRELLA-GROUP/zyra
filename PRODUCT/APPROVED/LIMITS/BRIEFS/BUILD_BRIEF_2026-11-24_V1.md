# BUILD BRIEF — REQUEST AND BROWSING LIMITS (LOCK 48) — 24 NOV 2026
**Needs: none.** This is a LOCKed design (Founder 24 Nov). Spec: `PRODUCT/APPROVED/LIMITS/RECORD/LIMITS_SPEC_CURRENT_VERSION_V1.md`. Masters: `LIMITS/MASTERS/pr01–pr03, rl01–rl04`. Prototype: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-24_V342.html`. Build in the Founder preview (planned app) on sample data. Run after line 142.

## Build
| # | What | Match |
|---|---|---|
| 1 | One client policy for sent requests waiting at once: Seeker Basic 5, Seeker One 20; received unlimited. Replace the old Basic "Consider" limits (5 a day, 25 total) in `zyra_seeker_basic_policy.dart` / `zyra_seeker_plan_limits.dart`; One stays without a daily limit | spec §1 |
| 2 | Every send path checks it before sending: Profiles, full profile, Introductions Request a Journey, restart request. When full, nothing is sent and the "Your requests are full" sheet opens | rl01, rl02 |
| 3 | Journey requests → Sent count line | rl03, rl04 |
| 4 | Seeker Basic Profiles bar and the 25-reached card (uses the existing 25-every-4-hours window; adverts unchanged). Seeker One shows no bar | pr01–pr03 |
| 5 | Seeker One upgrade page: add the row "Requests waiting at once · 5 · 20" after "Browse profiles" | spec §3 |

## Reaching the limits in tests (QUESTIONS 220, 24 Nov)
The Founder preview has eight sample people, so 20 waiting or 25 viewed cannot be reached by tapping. Tests and captures set the waiting count (5 / 20) and the viewed count (25) directly in the policy state they own. No real requests, no new sample people, no new preview controls. In the normal preview the bar and Sent count show the real counts from the eight people. The as-built note lists which states were seeded.

## Not in this line
Server enforcement and the hidden anti-bot guard (Fable's server work); adverts; weekly limits and reset tokens (none). The "No profiles in this view" empty state is unchanged.

## Checks
- pr01–pr03 and rl01–rl04 MATCH at 430 × 932 **for the LOCK 48 parts only** (corrected 24 Nov, Fable, QUESTIONS 219, no change of meaning): pr01–pr03 the Basic count bar, the 25-reached card and no bar on One - the Profiles card around them is line 135's new shared card (LOCK 4 V5), not the older card drawn in these masters; rl01/rl02 the "Your requests are full" sheet only (the page behind is the page it opened from, dimmed); rl03/rl04 the Sent count line.
- **Small-screen states (LOCK 14 V9 correction 4):** at 375 × 667 and 430 × 932, text scale 1.0 and 1.3: the count bar, the 25-reached card, the full sheet (both plans) and the Sent count line show all their text - no "…", nothing off screen, buttons wrap rather than clip - and stay at 4.5 : 1.
- Tests: the 6th (Basic) / 21st (One) waiting request is refused with the sheet and nothing sent; cancelling one allows a new one; received requests are never limited; an introduction counts only after Request a Journey; the Basic bar counts each new profile and the card appears at 25; One never shows a bar or limit.
- **Focused rendered-text replay (protected route; corrected 24 Nov, Fable).** From `SOURCE`, one command:
  `node tooling/no_git_driver.mjs flutter test --no-pub --dart-define=ZYRA_FULL_TEXT_AUDIT=true --name "^(Seeker|Basic plans|Seekers) " test/zyra_clearer_text_contrast_test.dart test/zyra_clearer_text_contrast_430_test.dart test/zyra_clearer_text_contrast_large_375_test.dart test/zyra_clearer_text_contrast_large_430_test.dart`
  (375 × 667 / 1.0, 430 × 932 / 1.0, 375 × 667 / 1.3, 430 × 932 / 1.3). Add a group to `--name` if a touched page sits in another one (for example Introductions or Membership); a filtered run gets no whole-app coverage credit. Never the plain `flutter` command; if the driver refuses, QUESTION with the exact command and error line.
- Ordinary gate: `node tooling/no_git_driver.mjs flutter analyze --no-pub` and `node tooling/no_git_driver.mjs flutter test --no-pub`; analyzer clean; no new failures (S44).
