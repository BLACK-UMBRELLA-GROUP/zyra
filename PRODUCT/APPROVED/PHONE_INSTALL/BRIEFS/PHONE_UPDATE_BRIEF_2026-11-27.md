---
id: DOC-ZYRA-PHONEUPDATE-2026-11-27
type: PLAN
status: CURRENT
feature: PHONE_INSTALL
purpose: Codex task - one fresh signed iPhone build after lines 147-149, installed on the Founder's iPhone over USB on his daytime GO
links: [DOC-ZYRA-0514]
owner: Fable
---

# BRIEF — PHONE UPDATE AFTER LINE 149 — 27 NOV 2026

**Founder-named task.** Founder, 27 Nov 2026 (BLACK UMBRELLA GROUP Claude chat): "codex zyra has 3 lines left get him onces hes done to prepare for a app update on my phone", then: "Cant it just do its normal update via usb or wireless like it always does not test flight app". The Mac mini is with the Founder for the trip; the iPhone connects to it by cable.

**Needs: Founder present** - at the Mac to click Allow on signing and device prompts, iPhone plugged in by cable and unlocked (charters rule 15, Q162). Never start this line in the 01:00 run; daytime GO only. **NEEDS line 148 BUILT** and **NEEDS line 149 BUILT** - the phone must get every line up to 149 in one build (pre-flight 28 Nov, no change of meaning: line 148 was parked and 149 was built first, so 149 BUILT alone no longer means 148 is in; the When line below already asks for 147, 148 and 149).

**When:** after lines 147, 148 and 149 are BUILT and committed, with nothing uncommitted in `SOURCE/lib`, `SOURCE/test`, `SOURCE/ios`. If another line is mid-edit, wait for it to commit; do not stash, reset or check out.

| Step | Detail |
|---|---|
| 1 | Note the commit. Run the protected analyzer and the focused tests of lines 147-149 |
| 2 | Build exactly as line 117's successful build (DOC-ZYRA-0514 steps 2-3: same route, same strict checks of signature, profile, entitlements, certificate, sole paired device, unlocked device). **One** Xcode attempt; if it fails, stop and file one QUESTIONS row |
| 3 | Tell Shakeel in one line: version/build, commit, and the main things new since his last phone build (in plain words) |
| 4 | **Wait for his GO**, then install over the cable (wireless only if the phone is on the same network as the Mac) and open ZYRA once on the phone |
| 5 | Task note: version/build, commit, install time, and "opened OK" or the exact error. Line BUILT or FAILED |

**Test route (added 28 Nov, pre-flight):** step 1 runs only through the protected driver named in `SOURCE/README.md` - `node tooling/no_git_driver.mjs flutter analyze` and `node tooling/no_git_driver.mjs flutter test --no-pub` with the focused test files named in the briefs and BUILT handovers of lines 147, 148 and 149 - never the plain `flutter` command. The gate stays step 1 as written; no new whole-app test is added to it (lesson S44). If the driver itself is refused, stop as QUESTION and quote the exact command and the exact error line.

Not in this line: live server changes, App Store or TestFlight upload, new features.
