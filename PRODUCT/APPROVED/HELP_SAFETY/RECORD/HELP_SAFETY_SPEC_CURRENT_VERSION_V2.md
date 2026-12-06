---
id: DOC-ZYRA-HELPSAFETY-V2
type: SPEC
status: CURRENT
feature: HELP AND SAFETY PAGES
purpose: Spec for LOCK 37 - Contact support, Report sent, Advanced (Download my data, Delete my account), Privacy & data
owner: ZYRA chat
---

# HELP AND SAFETY PAGES — SPEC — V2 (LOCKED 22 NOV 2026)

V1 is in `../ARCHIVE/HELP_SAFETY_SPEC_2026-12-01_V1.md`. **What changed (V2):** nothing in the design. The corrections of 24 Nov (QUESTIONS 200) are written into the sections below and the sentences they overruled are removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is now stated once.

## Purpose
These are the pages a member needs to get help, report someone safely, take a copy of their data and close their account. Apple needs these before launch. Founder 22 Nov (Claude chat, clickable): "Help & safety pages (Recommended)" chosen as the first undesigned group. Decision 7 was **"A · 30 days to change mind"**, and the set was locked with **"Lock and queue (Recommended)"**. Prototype V304 at `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ZYRA_PROTOTYPE_CURRENT_VERSION_V304.html`. Design-100% pass (roadmap DOC-BUG-0067 §0).

## Scope
These pages are built in the Founder preview (the planned app) on sample data, for Seeker and Guardian, both plans. The server side (support inbox, report queue, data export, soft delete) is not in scope here. Fable carries it (§6).

## 1. Where they live
| Entry | Opens |
|---|---|
| Settings → SUPPORT: Replay the walkthrough · Help & support · **Contact support** (new) · Send feedback | Contact support (§2) |
| Report profile → **Submit report** (any reason chosen) | Report sent (§3), replacing the old toast |
| Settings → ACCOUNT → **Advanced** | Advanced (§4): YOUR DATA Download my data · ACCOUNT Delete my account (red) · line "Want a break instead? Pause My Profile in Settings → Privacy. Your Journeys and Guardians stay as they are." This keeps the inactivity email's path "Settings → Advanced → Delete account" true |
| Settings → LEGAL → **Privacy & data** | Privacy & data (§6): READ Privacy policy · Terms of use · How photos are kept safe; YOUR DATA Download my data; line "To delete your account, go to Settings → Advanced." |

Every page uses the Settings style: no on-screen Back (Founder 30 Oct: "not one in app just prototype"): going back is the iOS edge swipe; the prototype's ‹ Back pill sits outside the phone (correction 24 Nov, QUESTIONS 200); large title, small uppercase section labels, ivory row cards, gold main button at the bottom, no dead space. Text colours follow APP_COLOURS V9 (Clearer text).

## 2. Contact support (hs02, hs03, hs04)
- **WHAT IS IT ABOUT?** Six pills, choose one: Account and sign-in · Membership and payments · Journeys · Guardians · Safety · Something else. Chosen pill: ivory, gold border, gold text.
- **YOUR MESSAGE** box: placeholder "Tell us what happened and what you expected.", 1000 characters, live count "n/1000".
- Row **Add a screenshot**, value "Optional". Once a screenshot is added the row reads "Screenshot added · 1 of 1".
- Line: "We reply by email within 2 working days. Your name, membership and app version are added so you don't have to type them."
- **Send message** (gold) is disabled until a topic is chosen and the message has at least 10 characters.
- Sent page: green tick, "Message sent", "We'll reply by email within 2 working days.", a reference chip "Reference ZS-xxxxx", and **Done**, which returns to Settings.

## 3. Report sent (hs05)
- This page appears after Submit report. It has no back button.
- Shield ring, "Thank you for telling us", "Your report about <first name> has been sent."
- **WHAT HAPPENS NEXT** card, four rows:
  - "We look at every report within 24 hours" / "A person on the ZYRA team reads it, not a computer alone."
  - "<first name> is not told who reported" / "Your name is never shared."
  - "If our rules were broken, we act" / "From a warning to removing the account."
  - "We tell you when it's done" / "You'll see the outcome in My ZYRA."
- **Done** (gold) returns to where the report started. Below it, red text: **Block <first name> too**, which runs the existing block action and shows its confirmation.

## 4. Download my data (hs07, hs08)
- "A copy of everything ZYRA keeps about you, in one file."
- **WHAT'S IN IT**:
  - Seeker: Your profile and photos · Your Partner preferences answers · Your Journeys, Timelines and Journey Bios · Your Guardian links · Messages you sent.
  - Guardian: Your profile · Your Seeker links · Messages you sent (h07g, h08g).
- Line: "Other members' photos and private answers are not included."
- **Request my data** (gold). After tapping, a green panel replaces the button: "Requested on <date>. We'll email you a download link, usually within 2 days. The link works for 7 days." Elsewhere, the row value reads "Requested".

## 5. Delete my account (hs09, hs10, hs11, hs13)
- **WHAT HAPPENS** card:
  - "Your profile disappears straight away" / "No one can find you or send you requests."
  - Seeker: "Your Journeys end" / "The other person sees "Journey ended", with no reason."
  - Seeker: "Your Guardians are unlinked" / "They see that you left ZYRA."
  - Guardian, in place of the two Seeker rows: "Your Seekers are unlinked" / "Your Seekers see that you left ZYRA."
  - "You have 30 days to change your mind" / "Sign in again within 30 days and everything comes back. After that it is deleted for good." (Decision 7 A)
- **BEFORE YOU GO**: Download my data · Cancel subscription in App Store (opens the App Store subscriptions page). Line: "Deleting your account does not cancel an App Store subscription. Cancel it first so you aren't charged again."
- **Delete my account**: red outlined button. It opens a confirm sheet with the member's initial, "Delete your account?", "Your profile disappears now. Sign in within 30 days to change your mind.", **Delete my account** (red) and **Keep my account**.
- Closed page: tick, "Your account is closed", "Thank you for being part of ZYRA, <first name>. If you change your mind, sign in again before <date + 30 days> and everything comes back.", and **Close**, which signs out to the splash.

## 6. Privacy & data (hs12)
Described in §1. Privacy policy, Terms of use and How photos are kept safe open the hosted pages. Their wording is legal work and is not in this spec. **Until those pages are approved and live (QUESTIONS 203):** each row shows a toast — "The privacy policy opens here." / "The terms of use open here." / "Opens the photo privacy page." — with no link and no web view. Never link to the current website-only or pre-launch pages. When live, each row opens its page in an in-app Safari sheet and the URL is added here.

## 7. Requirements for the server side (Fable — not this build)
| Promise on screen | Needs |
|---|---|
| Support reply in 2 working days; reference ZS-… | Support inbox with references |
| Report reviewed by a person within 24 hours; outcome in My ZYRA | Report queue, moderator, outcome notice |
| Data file, usually within 2 days, link valid 7 days | Export job and signed link |
| 30 days to restore, then deleted for good (photos included) | Soft delete, restore on sign-in, hard delete at day 30 |

## 8. Masters
`HELP_SAFETY/MASTERS/` at 430 × 932 @3x:

| Master | Shows |
|---|---|
| h01 | Settings, Support rows |
| h02–h04 | Contact support: empty, ready, sent |
| h03b | Contact support: "Screenshot added · 1 of 1" |
| h05 | Report sent |
| h06 | Advanced |
| h07–h08 | Download my data: request, requested |
| h07g–h08g | Download my data, Guardian list: request, requested |
| h09–h11 | Delete my account: Seeker, confirm, closed |
| h12 | Privacy & data |
| h13 | Delete my account, Guardian |

## 9. Risks
- The promises on screen must match the privacy policy and what the team can actually do. Fable checks this before launch.

## 10. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-22 | First version (LOCK 37) |
| V1 correction | 2026-11-24 | QUESTIONS 200: no on-screen Back on any page (§1; masters h01–h13 correct as drawn); extra masters h03b, h07g, h08g (prototype V334) |
| V2 | 2026-12-01 | The correction written into §4 and §8. No change of meaning |
