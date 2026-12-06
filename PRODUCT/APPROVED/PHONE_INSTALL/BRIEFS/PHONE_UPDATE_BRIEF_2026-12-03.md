---
id: DOC-ZYRA-0590
type: PLAN
status: CURRENT
feature: PHONE_INSTALL
purpose: Codex task - one fresh signed iPhone build after lines 185-189 (design rules batch 4 and inside the Journey), installed on the Founder's iPhone over USB on his GO
links: [DOC-ZYRA-0514, DOC-ZYRA-PHONEUPDATE-2026-11-27, DOC-ZYRA-0588, DOC-ZYRA-0589]
owner: BLACK UMBRELLA GROUP Claude chat
---

# BRIEF — PHONE UPDATE AFTER LINE 189 — 3 DEC 2026

**Founder-named task.** Founder, 3 Dec 2026 23:00 Riyadh (BLACK UMBRELLA GROUP Claude chat): "id say get codex ready to give me a app update please with all these build", then clicked "When I type GO". Same route as line 150 (`PHONE_UPDATE_BRIEF_2026-11-27.md`): the Mac mini is with the Founder for the trip; the iPhone connects to it by cable. No TestFlight.

**Needs: Founder present** - at the Mac to click Allow on signing and device prompts, iPhone plugged in by cable and unlocked (charters rule 15, Q162). Never in the 01:00 run; daytime GO only. **NEEDS line 188 BUILT** and **NEEDS line 189 BUILT** - the phone gets every line up to 189 in one build (185-187 are already BUILT and have not been on the phone yet; nor have 151-152, 155-157 and the clean-up lines 159-184 - the last phone build was line 150 on 28 Nov; pre-flight 4 Dec, no change of meaning). **NEEDS line 191 BUILT** - the phone gets languages too (LOCK 54, added 4 Dec by the BLACK UMBRELLA GROUP Claude chat).

**When:** after lines 188 and 189 are BUILT and committed, with nothing uncommitted in `SOURCE/lib`, `SOURCE/test`, `SOURCE/ios`. If another line is mid-edit, wait for it to commit; do not stash, reset or check out.

| Step | Detail |
|---|---|
| 1 | Note the commit. Run the protected analyzer and the focused tests named in the BUILT task notes of lines 185-189 |
| 2 | Build exactly as line 150's successful build (DOC-ZYRA-0514 steps 2-3: same route, same strict checks of signature, profile, entitlements, certificate, sole paired device, unlocked device). **One** Xcode attempt; if it fails, stop and file one QUESTIONS row |
| 3 | Tell Shakeel in one line: version/build, commit, and the main things new since his last phone build, in plain words (the phone review fixes of 28 Nov - 1 Dec: start-up screen, Compatibility pages, Network, Seekers and Journey cards, Circle and Guardian ••• sheets; the 1 Dec design rules pages, labels grey, and stepping inside a Journey as a Seeker and as a Guardian) |
| 4 | **Wait for his GO**, then install over the cable (wireless only if the phone is on the same network as the Mac) and open ZYRA once on the phone. That first open from fully closed is also line 151's PF-1 proof (Pre-flight 4 Dec below) |
| 5 | Task note: version/build, commit, install time, and "opened OK" or the exact error, plus the PF-1 cold-start result and its capture. Line BUILT or FAILED |

**Test route:** step 1 runs only through the protected driver named in `SOURCE/README.md` - `node tooling/no_git_driver.mjs flutter analyze` and `node tooling/no_git_driver.mjs flutter test --no-pub <focused files>` - never the plain `flutter` command. No new whole-app test (lesson S44). If the driver itself is refused, stop as QUESTION and quote the exact command and the exact error line.

**Pre-flight 4 Dec (question check 11:24 UK, no change of meaning).**

1. **PF-1 cold-start proof.** Line 151 (phone review batch 1) changed the start-up screen, and its real-iPhone proof was left for this phone update (QUESTIONS 245, Fable 28 Nov: "real-iPhone cold-start proof stays with the phone update"; line 151 handover, PENDING / NEXT OWNER). At step 4, open ZYRA from fully closed: only plain ivory, then the styled Splash - no text before the Splash, no underlined text - and the app-switcher picture plain ivory (`BUILD_CHECK_FIXES/BRIEFS/FIX_BRIEF_2026-11-28_PHONE_BATCH_1.md` check PF-1; Q245 R2). Record a screen capture that shows ZYRA only and name it in the task note; a simulator capture or line 150's build does not count. If anything shows before the Splash, say so in the task note and tell Shakeel in one line; it is line 151's proof - this line's BUILT or FAILED stays as step 5.
2. **Everything since line 150 goes on the phone.** The last phone build was line 150 (28 Nov, 1.0.0 (5)). Lines 151-152 and 155-157 were built after it with no phone build (line 157's note: "Separate Founder-present phone delivery of 155/156/157 remains"), so this build carries them with 159-189; step 3's list now names them. Step 1's checks stay as written.
3. **Cable or Wi-Fi.** Line 150's install went over Wi-Fi on the same network after its pre-build found no cable (`PHONE_INSTALL/BUILT/LINE150/`); step 4 already allows that.

Not in this line: live server changes, App Store or TestFlight upload, new features.
