---
id: DOC-ZYRA-PAUSEPRIVATE-V1
type: SPEC
status: ARCHIVED (2026-12-01)
feature: PAUSE MY PROFILE AND PRIVATE MODE
purpose: Spec for LOCK 44 - Pause My Profile (full break) and Private mode (Seeker One); replaces the old dark account_action__overview_visibility page
owner: ZYRA chat
---

# PAUSE MY PROFILE AND PRIVATE MODE — SPEC — V1 (LOCKED 23 NOV 2026)

## Purpose
ZYRA gives members two different ways to step back. The 23 Nov walkthrough found the old Pause page still dark, with developer wording shown to members; these pages replace it.

| Date | Founder (Claude chat) | What it settled |
|---|---|---|
| 23 Nov | Pause: "b" | **Pause is a full break** |
| 23 Nov | "i want something where they can hide there profile but still find others … like muzz" | Asked for a second option → Private mode |
| 23 Nov | Private mode: "A · Seeker One only (Recommended)" | Private mode is a **Seeker One** feature |
| 23 Nov | "Lock and queue both (Recommended)" | Both pages locked and queued |

Fixed prototype reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V319.html`.

| | Pause My Profile | Private mode |
|---|---|---|
| Found in Profiles | No | No |
| Can browse and send requests | No | Yes |
| Can receive new requests | No (waiting ones stay) | Only from people they sent a request to |
| Journeys already running | Carry on | Carry on |
| Who | Every Seeker | Seeker One |

## 1. Settings rows (pp06)
Settings → PRIVACY: **Pause My Profile** (value "Paused" when on) · **Private mode** (value On / Off; Seekers only, not Guardians) · Hidden and blocked · Phone access.

## 2. Pause My Profile (pp01, pp02)
- Status card:
  - Visible: green tick, "Your profile is visible" / "Families can find you in Profiles".
  - Paused: gold pause icon, "Your profile is paused" / "Until you turn it off" or "Comes back on its own in <1 week | 1 month>".
- **WHILE PAUSED** rows:
  - "You are hidden from Profiles" / "No one new can find you or send you a request."
  - "No new requests either way" / "You can't send requests while paused. Requests waiting for you stay until you return."
  - "Your Journeys carry on" / "Nothing changes for the people you are already in a Journey with."
- **PAUSE FOR** pills, shown only while visible: Until I turn it off (default) · 1 week · 1 month.
- Line: "Your profile, Guardians, membership and Journeys are kept. Your membership keeps running while paused."
- Button: **Pause my profile** (toast "Paused. You are hidden from Profiles.") or **Show my profile again** (toast "Your profile is visible again."). A timed pause ends on its own.

## 3. Private mode (pp03–pp05)
- Intro: "Browse quietly. You stay out of Profiles, but you can still find people and send Journey requests."
- A switch row "Private mode" with a **ONE** badge. Sub-line: "On · only people you send a request to can see you" or "Off · families can find you in Profiles".
- **HOW IT WORKS** rows:
  - "You don't appear in Profiles" / "No one finds you by browsing."
  - "You can still browse and send requests" / "The person you send a request to sees your full profile, as normal."
  - "Your Journeys carry on" / "Nothing changes for the people you are already in a Journey with."
- Line: "Want a full break instead? Use Pause My Profile."
- Seeker Basic: the switch does not turn on. The bottom button reads **Private mode comes with Seeker One** and opens the plans page (pp05).
- If a Seeker One member moves to Basic, Private mode turns off.

## 4. Server side (Fable — not this build)
Discovery leaves out paused and private members. Paused members can't send or receive new requests. A private member's profile is visible to someone once they have sent that person a request. The timed pause ends on its own.

## 5. Masters
`PAUSE_PRIVATE/MASTERS/pp01–pp06` at 430 × 932 @3x.

## 6. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-23 | First version (LOCK 44) |

## Correction 25 Nov (Q225, Founder clickable answers in the Claude chat; prototype V371–V372)
1. **While paused, Profiles shows one calm card** ("A · Calm card (Recommended)", after seeing A/B/C in the prototype): in place of the profiles, the 25-seen card layout (LOCK 48) with the gold pause icon, "Your profile is paused", "Until you turn it off", and the gold button **"Show my profile again"** (turns the pause off, toast "Your profile is visible again."). The tab bar stays. No request can be sent while paused. Private mode (§3) stays the way to look around quietly. Master pp07.
2. **No timed pause** (Founder: "THEY CHOOSE TO UNPASUE - ITS LIKE TAKING A BREAK"): the PAUSE FOR pills (Until I turn it off · 1 week · 1 month) are removed; a pause lasts until the member turns it off. Paused status reads "Until you turn it off" only; "Comes back on its own in …" is gone. §2 lines on PAUSE FOR and the timed end no longer apply. Masters pp01, pp02 re-rendered (old in ARCHIVE/MASTERS_2026-11-25_NO_TIMED).
Masters: pp01–pp07. Fixed reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-25_V372.html`.
