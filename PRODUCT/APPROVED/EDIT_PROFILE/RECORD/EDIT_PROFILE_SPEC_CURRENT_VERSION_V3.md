---
id: DOC-ZYRA-EDITPROFILE-V3
type: SPEC
status: CURRENT
feature: EDIT PROFILE
purpose: Spec for LOCK 45 - Profile → Edit; replaces the old dark edit_profile page and supersedes the UNITY_PASS s03 edit-profile master
owner: ZYRA chat
---

# EDIT PROFILE — SPEC — V3 (LOCK 45 · LOCKED 23 NOV 2026 · KEPT AS ONE PAGE 1 DEC 2026)

V2 is in `../ARCHIVE/EDIT_PROFILE_SPEC_2026-12-01_V2.md`. **What changed (V3):** the 1 Dec design review found two pages
both called "Edit profile" (DV-22), "Brother" on one and "Male" on the other (DV-23), and the Seeker's Edit profile listed on
the Guardian side (DV-24). The Founder chose, clickable, **"1 · One Edit profile"** and **"No, nothing to edit"**; when Fable
showed that the prototype's new YOUR ANSWERS rows brought back sections this LOCK removed on 23 Nov, he chose **"Keep 23 Nov
version (Recommended)"** (DR-ZYRA-431). So the page below is the 23 Nov page, now the **only** Edit profile; section 3 adds
what goes. Text, buttons, corners and labels follow the design rules spec (LOCK 52).

## Purpose
Edit profile is one place to change what a member's profile says. The 23 Nov walkthrough found the old dark page and an old
master that listed old-app sections ("Green / Yellow / Red … 325 preferences", "Hard requirements · introduction-blocking
answers", gender "Brother"). This spec replaced both (Founder 23 Nov, clickable: "Lock and queue (Recommended)").

## 1. Where it opens
Profile → **Edit** (Seeker only).

## 2. Layout
The page uses the Settings style (LOCK 37). Each row shows its current value or progress on the right, with a chevron.

| Section | Rows (value or sub-line) | Opens |
|---|---|---|
| PHOTOS | Photos and video ("<n> of 6"; "Your first photo is the one families see first") | Existing Manage photos (LOCK 29) |
| ABOUT YOU | A few words about you (first words of the text; at most 300 characters, SIGN_UP spec) · Where you live · Nationality · Ethnicity | Existing sign-up step pages for each, in edit mode (SIGN_UP spec), saving on Done |
| JOURNEY BIO | Work and education · Family and marriage · Practical life ("<answered> of <total>") | Existing Journey Bio question pages |
| PARTNER PREFERENCES | Partner preferences ("<n> of <N>"; "Prefer · Open to this · Not for me") | Partner preferences (PARTNER_PREFERENCES spec), with N as the actual total |
| FROM YOUR IDENTITY CHECK | Name · Date of birth (age) · Gender (**Male / Female**), each with a lock icon, not tappable | — |

Under the PHOTOS row: a small ivory card with three lines — ✓ (green) "Just you, with your face clear" · ✗ (red) "No group
photos" · ✗ (red) "No children or other people’s pictures"; tile style as the Profiles card tiles (radius 16, ivory, soft
shadow), 10 pt above, 20 pt below. The same card as the sign-up Photos step.

Lines under the sections:
- After JOURNEY BIO: "Your Journey Bio is shown only to someone you are in a Journey with."
- After FROM YOUR IDENTITY CHECK: "These come from your identity check and can't be changed here. If one is wrong, contact
  support." The words "contact support" open Contact support (LOCK 37).

## 3. Rules
- **One Edit profile.** No second page called "Edit profile" (the LOCK 22 V4 "your answers" page is retired). No **YOUR
  ANSWERS** section.
- The old-app sections must not appear anywhere: Green/Yellow/Red, Hard requirements, Lifestyle as a separate 46-question
  list, "About you" as a 20-question list, Marriage preferences as a 38-question list, and "Brother/Sister".
- The Filters link "Your preferences also shape who you see" opens **Partner preferences**.
- **Guardians have no Edit profile** (the Guardian Profile tab has no Edit button, and no Guardian page lists the Seeker's
  Edit profile).
- The UNITY_PASS `s03_edit_profile.png` master stays archived.

## 4. Masters (430 × 932 @3x)
`DESIGN_RULES/MASTERS/dr29_edit_profile__top`, `dr30_edit_profile__bottom` (from prototype V473 after the YOUR ANSWERS
section is removed). The older `EDIT_PROFILE/MASTERS/ep01`, `ep02` show the same page; where they differ only by a design
rule of LOCK 52, the new masters win.

## 5. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-23 | First version (LOCK 45). UNITY_PASS s03 archived |
| V1 correction | 2026-11-24 | Photo rules card under PHOTOS (Founder, photo rules "B") |
| V2 | 2026-12-01 | The correction written into the body |
| V3 | 2026-12-01 | One Edit profile kept as 23 Nov; YOUR ANSWERS rows not added; second page retired; Filters link → Partner preferences; Guardians have none (DR-ZYRA-431) |
