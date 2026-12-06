---
id: DOC-ZYRA-SMALLPAGES-V1
type: SPEC
status: ARCHIVED (2026-12-01)
feature: PROFILE SMALL PAGES
purpose: Spec for LOCK 46 - Your places, Switch profile, Invite someone to ZYRA, Request restart, Make Main Guardian sheet; replaces the last old dark pages from the 23 Nov walkthrough
owner: ZYRA chat
---

# PROFILE SMALL PAGES — SPEC — V1 (LOCKED 23 NOV 2026)

## Purpose
These are the last five old dark-Plum pages found in the 23 Nov walkthrough; this spec replaces them. Founder 23 Nov (Claude chat, clickable): "Lock and queue all five (Recommended)". The Make Main wording is B1, approved 29 Oct. Fixed prototype reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V321.html`. All pages use the Settings style (LOCK 37).

## 1. Your places (ls01) — Profile → Your places
- **JOURNEY PLACES**: one row per place.
  - In use: Journey icon (two-person outline — never a heart, QUESTIONS 204), "<name> · Stage <n> of 8", "In use".
  - Free: "+" icon, "Free place".
  - Line: "Seeker One has 3 Journey places. A place frees up when a Journey ends." (Basic: 1 place.)
- **ZYRA FAMILY PLACES** (only with a ZYRA Family): "You · <plan>" ("Your own place") · each Guardian on a family place ("<name> · Guardian One", "Family place") · "<n> place free" ("Give it to a Guardian from their card in the Guardian tab").
  - Line: "Your ZYRA Family pays for these together in one monthly plan."

## 2. Switch profile (ls02) — Profile → Switch
- Intro: "One account, two roles. Switch any time; each keeps its own Journeys, Guardians and membership."
- A card per role, each with an icon, "<Role> profile" and its plan line. The current card has a gold edge and "Using now" in green. The other card has **Switch to <Role>**.
- If the member has only one role, the second card reads "Add a <Role> profile" and starts that role's sign-up steps.

## 3. Invite someone to ZYRA (ls03) — Profile → Invite someone to ZYRA
- Intro: "Know someone looking for marriage the right way? Send them your link. They join as themselves; nothing about you is shared."
- Link card: "YOUR INVITE LINK", the link, **Copy link** (outline) and **Share** (gold, the system share sheet).
- **GOOD TO KNOW**:
  - "They choose their own role" / "Seeker or Guardian, when they sign up."
  - "You don't see them unless you'd see anyone" / "An invite doesn't link you or start anything."
- Line: "Adding a Guardian? Use Add a Guardian in the Guardian tab instead; it links them to you."

## 4. Request restart (ls04) — Ended Journey → Request restart
- Card: "A new Journey, not a reopened one" / "<name> would need to accept a new request. Your ended Journey and its Timeline stay as they are."
- **GOOD TO KNOW**:
  - "You can ask once" / "<name> can accept or decline. If declined, you can't ask again."
  - "Seeker One: your last 5 ended Journeys" / "Older ones can't be restarted."
- **Request restart** (gold), which becomes **Request sent** (disabled), with the toast "Request sent. <name> will see it in her requests."
- Where a restart isn't available (Basic, or older than the last 5), the existing "not available" wording stays, in this style.

## 5. Make Main Guardian sheet (ls05) — Guardian card → Make Main
- Sheet with the Guardian's initial and "<name> will be your Main Guardian".
- Text (B1): "<name> is part of every Journey you begin. <name> will also see your Journey requests (the ones you send and the ones you receive) and who each is with. <name> sees that person's profile as anyone browsing would. Nothing more."
- **Make <name> Main** (gold `#C08A3A`, espresso text) and **Cancel**.
- Confirming runs the Face ID check (LOCK 40), then the toast "<name> is now your Main Guardian."

## 5b. Guardian Profile (23 Nov Guardian walkthrough, same LOCK)
- Profile → **Membership**: Guardian One opens the Membership page (LOCK 42); Guardian Basic keeps the plans page.
- Profile → **Your places** (ls06): YOUR PLAN ("Guardian One · Your own plan", "You pay £19.99 a month"; or "Guardian One · Family place", "Paid by <Seeker>'s ZYRA Family") and YOUR SEEKERS (one row each: name, role and access). Line: "A Seeker can cover your Guardian One with their ZYRA Family place."
- Profile → **Invite someone to ZYRA** (ls07): the same page as §3, with the Guardian's own link, and the last line "Adding a Seeker? Use + in the Seekers tab instead; it links you to them."

## 6. Masters
`PROFILE_SMALL_PAGES/MASTERS/ls01–ls07` at 430 × 932 @3x (ls06–ls07 Guardian). Fixed reference for §5b: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V323.html`.

## 7. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-23 | First version (LOCK 46) |
| V1 | 2026-11-23 | §5b Guardian Profile pages added from the Guardian walkthrough (no new design: same pages for the Guardian role) |

## Correction 25 Nov (Q222, Founder clickable answers in the Claude chat; prototype V366–V369)
1. **Guardian pages are LOCKed** ("Add them as drawn (Recommended)"): §5b Your places (ls06) and Invite someone to ZYRA (ls07) are part of LOCK 46 as drawn.
2. **Only one role** ("A · Gold Add button (Recommended)", after seeing A and B in the prototype): Switch profile shows the current role's card as ls02, and the other role's card with its icon and "<Role> profile" (no plan line) and the gold button **"Add a <Role> profile"** where "Switch to <Role>" sits; it starts that role's sign-up. Same for a Guardian-only account. The intro line stays. Masters ls08 (Seeker only), ls09 (Guardian only).
3. **Guardian Basic / no Seekers** ("A · Same page, says it (Recommended)"): Your places keeps its row and page. YOUR PLAN on Guardian Basic: "Guardian Basic · Free plan" / "You pay nothing". With no Seekers: YOUR SEEKERS has one row "No Seekers yet" / "Use + in the Seekers tab to add one"; the Profile tab's Your Seekers row shows no names. Masters ls10 (Guardian Basic), ls11 (no Seekers).
Masters: ls01–ls11. Fixed reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-25_V369.html`.
