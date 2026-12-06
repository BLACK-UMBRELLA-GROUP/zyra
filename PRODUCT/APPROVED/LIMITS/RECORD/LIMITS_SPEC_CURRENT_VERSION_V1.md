---
id: DOC-ZYRA-LIMITS-V1
type: SPEC
status: CURRENT
feature: LIMITS
purpose: Spec for LOCK 48 - how many Journey requests a Seeker can have waiting, and how many profiles a Seeker can browse
owner: ZYRA chat
---

# REQUEST AND BROWSING LIMITS — SPEC — V1 (LOCKED 24 NOV 2026)

## Purpose
Seeker One should clearly get more than Seeker Basic, with no hidden walls. Founder 24 Nov (Claude chat): "receiving both unlimited… you can request 20 journeys for seeker one… then you gotta remove a request if you want to add someone… seeker basic lets say 5"; "introductions do count actually should you wish to request"; "seeker basic can scroll… 25 every 4 hours" with an advert every 5. Browsing and reset tokens decided with Fable's advice (BLACK UMBRELLA GROUP Claude chat, clickable): "1 · One unlimited (Recommended)" and reset tokens "None at launch (Recommended)". Then: "lock the browsing and request limits". Fixed prototype reference: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-24_V342.html`.

## 1. Journey requests
| | Seeker Basic | Seeker One |
|---|---|---|
| Requests **received** | No limit | No limit |
| Sent requests **waiting at once** | **5** | **20** |

- Every Journey request you send counts while it waits: from Profiles, a full profile, an Introduction (once you tap Request a Journey) and a restart request. An introduction you have only received does not count.
- A request stops counting when it is accepted, declined, expires or you cancel it.
- No daily or lifetime limit. These replace the old "Consider" limits in the app (Basic 5 a day, 25 in total).
- **When full** (rl01 Seeker One, rl02 Seeker Basic): tapping Request a Journey sends nothing and opens a sheet — send icon in a gold ring, "Your requests are full", "You have <5|20> requests waiting. To ask someone new, cancel one you've sent." Seeker Basic adds "Seeker One lets you have 20 waiting." Buttons: gold **See sent requests** (Journey requests → Sent), Seeker Basic only **See Seeker One** (the Seeker One upgrade page), **Not now**.
- **Journey requests → Sent** (rl03, rl04): a grey line under the tabs, "<n> of <5|20> requests waiting"; when full it adds " · cancel one to ask someone new".
- Guardians are not affected. Pause rules are unchanged (PAUSE_PRIVATE).

## 2. Browsing profiles
| | Seeker Basic | Seeker One |
|---|---|---|
| Profiles | **25 every 4 hours**, an advert every 5 (unchanged policy) | **No limit** (the LOCK 42 perk "Unlimited profiles and every filter" stands) |
| On screen | One simple bar under the Profiles title (pr01) | Nothing (pr03) |

- **Seeker Basic bar** (pr01): left "<n> of 25 profiles", right "more at <time>" (the time the 4-hour window refills), 4 pt track with a gold fill.
- **At 25** (pr02): the card space shows a search icon in a gold ring, "You've seen your 25 for now", "More profiles at <time>. Seeker One has no limit.", one gold button **Try Seeker One free for 14 days** (opens the Seeker One upgrade page; the trial follows Q122 — "Continue" wording only when the App Store offer exists).
- **No weekly limits** for anyone. **No reset tokens or paid extra profiles** at launch (revisit about 3 months after launch with real numbers).
- Out of people (both plans): the existing empty state "No profiles in this view." with Clear filters / Adjust filters stays as it is.
- A hidden server-side guard against bots copying profiles and photos is Fable's server work; nothing is shown in the app for it.

## 3. Seeker One upgrade page (UPGRADE_PAGES V4)
The comparison row "Requests waiting at once" is **Basic 5 · One 20** (was 25 — corrected by this LOCK). The built page has no such row yet: add it after "Browse profiles".

## 4. Masters (430 × 932 @3x, `LIMITS/MASTERS/`)
pr01_basic__profiles_count · pr02_basic__25_seen · pr03_one__no_count · rl01_requests_full__one · rl02_requests_full__basic · rl03_sent__count · rl04_sent__basic_full

## 5. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-24 | First version (LOCK 48) |
