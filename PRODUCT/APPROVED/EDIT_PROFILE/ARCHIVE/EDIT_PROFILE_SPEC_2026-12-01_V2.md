---
id: DOC-ZYRA-EDITPROFILE-V2
type: SPEC
status: ARCHIVED (2026-12-01)
feature: EDIT PROFILE
purpose: Spec for LOCK 45 - Profile → Edit; replaces the old dark edit_profile page and supersedes the UNITY_PASS s03 edit-profile master
owner: ZYRA chat
---

# EDIT PROFILE — SPEC — V2 (LOCKED 23 NOV 2026)

V1 is in `../ARCHIVE/EDIT_PROFILE_SPEC_2026-12-01_V1.md`. **What changed (V2):** nothing in the design. The corrections of 24 Nov (photo rules card) are written into the sections below and the sentences they overruled are removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is now stated once.

## Purpose
Edit profile is one place to change what a member's profile says. The 23 Nov walkthrough found two problems:
- The prototype and the app still showed the old dark page.
- The UNITY_PASS `s03_edit_profile` master (31 Oct) still listed old-app sections: "Green / Yellow / Red … 325 preferences", "Hard requirements · introduction-blocking answers", and gender "Brother".

This spec replaces both. Founder 23 Nov (Claude chat, clickable): "Lock and queue (Recommended)". Fixed prototype reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V320.html`.

## 1. Where it opens
Profile → **Edit**.

## 2. Layout (ep01, ep02)
The page uses the Settings style (LOCK 37). Each row shows its current value or progress on the right, with a chevron.

| Section | Rows (value or sub-line) | Opens |
|---|---|---|
| PHOTOS | Photos and video ("<n> of 6"; "Your first photo is the one families see first") | Existing Manage photos (LOCK 29) |
| ABOUT YOU | A few words about you (first words of the text) · Where you live · Nationality · Ethnicity | Existing sign-up step pages for each, in edit mode (SIGN_UP V2), saving on Done |
| JOURNEY BIO | Work and education · Family and marriage · Practical life ("<answered> of <total>") | Existing Journey Bio question pages |
| PARTNER PREFERENCES | Partner preferences ("<n> of <N>"; "Prefer · Open to this · Not for me") | Existing Partner preferences (LOCK 30), with N as the actual total (Q172) |
| FROM YOUR IDENTITY CHECK | Name · Date of birth (age) · Gender (Male / Female), each with a lock icon, not tappable | — |

Under the PHOTOS row: a small ivory card with three lines — ✓ (green) "Just you, with your face clear" · ✗ (red) "No group photos" · ✗ (red) "No children or other people’s pictures"; tile style as the Profiles card tiles (radius 16, ivory, soft shadow), 10 pt above, 20 pt below. It is the same card as the sign-up Photos step (SIGN_UP spec).

Lines under the sections:
- After JOURNEY BIO: "Your Journey Bio is shown only to someone you are in a Journey with."
- After FROM YOUR IDENTITY CHECK: "These come from your identity check and can't be changed here. If one is wrong, contact support." The words "contact support" open Contact support (LOCK 37).

## 3. Rules
- The old-app sections must not appear anywhere: Green/Yellow/Red, Hard requirements, Lifestyle as a separate 46-question list, and "Brother/Sister".
- The UNITY_PASS `s03_edit_profile.png` master is superseded by ep01/ep02. It is archived (see the version history).

## 4. Masters
`EDIT_PROFILE/MASTERS/ep01_edit_profile__top`, `ep02_edit_profile__bottom`, at 430 × 932 @3x.

## 5. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-23 | First version (LOCK 45). UNITY_PASS s03 moved to UNITY_PASS/ARCHIVE/MASTERS_2026-11-23/ |
| V1 correction | 2026-11-24 | Photo rules card under the PHOTOS row (Founder, photo rules "B"); ep01, ep02 re-rendered from prototype V356 (old in `../ARCHIVE/MASTERS_2026-11-24_PHOTORULES/`) |
| V2 | 2026-12-01 | The correction written into §2. No change of meaning |
