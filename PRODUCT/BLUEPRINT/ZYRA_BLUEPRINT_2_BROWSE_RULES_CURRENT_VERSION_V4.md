---
id: DOC-ZYRA-0292
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Blueprint part 2 (Browse) - how Seekers find each other in the planned app - who appears and in what order, filters, the profile card and photos, requesting, hide, block and report, Find by ZYRA Code, browsing limits and revisits - each marked built, different or missing, with its decision
links: [OA-ZYRA-309, OA-ZYRA-317, OA-ZYRA-312, OA-ZYRA-352, DOC-ZYRA-0283, DOC-ZYRA-0291, DR-ZYRA-280, DR-ZYRA-282, DR-ZYRA-344, DR-ZYRA-345, DR-ZYRA-419]
owner: Fable
---

# ZYRA BLUEPRINT — PART 2 — BROWSE RULES — V4 (CURRENT)

Status: **CURRENT - approved by the Founder, 26 Oct 2026** (all 14 blueprint pages, review pack DOC-ZYRA-0299). Building anything that breaks this page needs a new decision first. Written 26 Oct 2026 from the planned app (`_discover`, `_filters`, the Portrait card design, the
browse options menu), the old app's Browse services and the server (`zyra_browse_ranked_ids`, `score_candidates`, blocks).
Last column: **Built** · **Different** · **Missing**.


> **How to read the server column (added 26 Oct, after the live check DOC-ZYRA-0294):** "Built" here means **in the repository
> files**. Production is about two months behind. Not live today: per-Guardian View/Chat switches and agreed access
> (`zyra_set_guardian_journey_permission`), Family places, the Main-Guardian Journey hold, the Guardian Circle, read receipts,
> the verified trial, Browse ranking (`zyra_browse_ranked_ids`) and the 5 Oct security fixes. Everything else marked Built is live.

## In one paragraph

The **Profiles** tab shows one person at a time on a **Portrait card**: public details first, then a swipeable photo gallery.
Only Seekers of the opposite gender who are active, complete, not blocked and **with a free Journey place** appear — and only
while **you** have a free place (Seeker One can keep browsing when full). People are ordered **by compatibility** (the server
already ranks this way); among similar matches **Seeker One profiles are shown first, four for every one Seeker Basic** (DR-ZYRA-419, 1 Dec; not built yet). Everyone can filter by **age and location**; **nationality and ethnicity filters are Seeker One only**
(DR-ZYRA-344, LOCK 10 V8). A Seeker One card shows a **gold ring**; Basic shows the photo with no ring. From a card you
**Request a Journey** (tap again to cancel), or open the options menu for **Compatibility** (Basic sees the overall score; the
breakdown is Seeker One, or one bought Unlock for that person - DR-ZYRA-345), **Find by ZYRA
Code**, **Filters**, **Hide** and **Report / Block**. Seeker Basic sees **25 profiles every 4 hours**. There is no Save, Pass
or Consider any more.

## 1. Who appears

| Rule | Decision | Server |
|---|---|---|
| Opposite gender, Seeker role, active, profile complete, viewable, not blocked either way | DR-ZYRA-131, DR-ZYRA-123 | **Built** — `zyra_browse_ranked_ids`, `zyra_can_view_profile` |
| Not someone who shares a Guardian with you, nor your own Guardian | DR-ZYRA-123 | **Built** — `zyra_can_match` (checked when a request would start a Journey) |
| Only people with a free Journey place; only while you have one (One: also when full) | DR-ZYRA-280 §2, DR-ZYRA-282 | **Missing** |
| Not people you hid | DR-ZYRA-095 | **Missing** — the app calls `zyra_my_hidden_profile_ids` / `zyra_set_profile_hidden`, which no migration creates ("prepared, not deployed") |
| Not people who paused their profile ("Pause My Profile" in Settings) | DR-ZYRA-290 | **Missing** — the app calls `zyra_my_profile_pause_state` / `zyra_set_my_profile_pause`, which no migration creates |
| Not people you are already in a request or Journey with | DR-ZYRA-280 | **Missing** in the request form |
| A person you ended a Journey with can appear again, without reopening the old Journey | DR-ZYRA-268 | **Missing** in the request form |

## 2. Order

| Rule | Decision | Server |
|---|---|---|
| Highest compatibility first; ties keep the order they arrived in | DR-ZYRA-211, DR-ZYRA-250 | **Built** — `zyra_browse_ranked_ids` (uses the older scorer `score_candidates_legacy`) |
| Scoring follows the six approved Compatibility policies (twelve categories, strict answers) | DR-ZYRA-250 | **Different** — Browse still ranks with the legacy scorer |
| Among profiles in the same compatibility band (Strong 75 % or more · Good 50–74 % · under 50 %, by the overall score), **Seeker One profiles are shown before Seeker Basic: 4 Seeker One for every 1 Seeker Basic** while both remain in the band; inside each group, highest compatibility first. A lower band is never shown above a higher one, so good matches still come first. The same rule orders Guardian Network. It is a standing part of Seeker One, not a boost that is bought; Seeker One is never shown equally with Basic. The 4 : 1 mix is one server setting, looked at again about 3 months after launch with real numbers | DR-ZYRA-419 (Founder 1 Dec: "i dont want equal viewership i need seeker ones to always show more on other users profiles then seeker basic esspecially if the numbers grow"; clickable "4 One for every 1 Basic"; "Same rule in Network") | **Missing** — server work after DESIGN COMPLETE, done together with the move off the legacy scorer (OA-ZYRA-421) |

## 3. Filters

| Filter | Planned app | Server |
|---|---|---|
| Age | "Any age (18+)" or a two-handle range slider 18–70 (LOCK 10; one of four swipe cards with Clear (n) and "Show profiles") | **Missing** — not filtered on the server |
| Location | One card: **Near me** (slider 5–500 km), **Country** (default the member's own country) or **Worldwide** (LOCK 10 V6, card title "Location"); Near me starts from the home town, or the approximate current area if the member allows it — never exact, never shown, no distances on cards (LOCK 11, Founder "so lets build location"). No City filter; country of residence lives in this card | **Missing** — no location stored or filtered; home town as a real place with its position and real km are in OA-ZYRA-317 / server design DOC-ZYRA-0329, after the DPIA |
| Nationality, ethnicity | **Seeker One only** (LOCK 10 V8, Founder 11 Nov "A Nationality + Ethnicity are One", DR-ZYRA-344; advanced filters are a Seeker One extra, DR-ZYRA-345 §4). Search over the full lists, several choices shown as chips (LOCK 10 V6) | **Missing** — not filtered on the server, and no plan check |
| Only what is on the card | Filters use only what the profile card shows; private and Unlock answers stay in the green / amber / red preferences (filters would reveal them); no verified, bio or membership filters (DR-ZYRA-319) | — |
| Never | A Compatibility filter (reveals scores without an Unlock; Founder "ok", 30 Oct) and **any count of members or matching profiles** (Founder: "it exposes zyras user count") | — |

## 4. The card and photos

| Rule | Decision | Server |
|---|---|---|
| Portrait card, **Details first**: page 1 is the name card (name, surname, age, location, nationality, ethnicity); the next pages are the photos **with no name or details on them**. The "Original photos" layout (name over the photo) is not used (Founder 29 Oct: "since users first picture is a name card the photos dont need info in them") | DR-ZYRA-276, Founder 29 Oct | — (app) |
| Photos come from the private photo store, never public links | — | **Built** — private `profile-photos` bucket, owner checks |
| Name shown as **first name and surname**, then age · city (corrected 29 Oct: DR-ZYRA-162 always had the surname; this row had dropped it. Founder confirmed 29 Oct: "Show the surname") | DR-ZYRA-162, DR-ZYRA-163 | — (app) |
| Profiles you have looked at are remembered on the phone (for the "new" cue) | — | app only |
| **Gold ring = Seeker One**; Seeker Basic gets no ring, just the profile photo (Founder 11 Nov: "yes gold and basic get no ring just profiel photo") | DR-ZYRA-345 §5 | — (app; plan read from the server) |

## 5. Actions

| Action | Rule | Decision | Server |
|---|---|---|---|
| **Request a Journey** | Sends a request; tap again to cancel | DR-ZYRA-280, DR-ZYRA-277 | **Missing** |
| Compatibility | Basic sees the overall score; the compatibility breakdown is Seeker One, and a bought Unlock opens that one person's breakdown for Basic | DR-ZYRA-250, DR-ZYRA-135, DR-ZYRA-345 §4 | **Built** — `zyra_unlock_profile` (plan split: OA-ZYRA-317) |
| Find by ZYRA Code | Look someone up by code | DR-ZYRA-231 | **Built** — `zyra_preview_match_code`, `zyra_consider_match_code` |
| Hide | Removes them from your Browse and stops them sending you requests; they are not told | DR-ZYRA-095, DR-ZYRA-284 | **Missing** (see §1) |
| Report | Report a profile | DR-ZYRA-095 | **Built** — `profile_reports` |
| Block | Removes them everywhere, closes messages both ways, ends access | DR-ZYRA-131 | **Built** — `zyra_block_user`, `zyra_unblock_user` |
| ~~Save, Pass, Consider, Like~~ | Retired | DR-ZYRA-274, DR-ZYRA-280 | old tables `saves`, `passes`, `likes` remain — clean-up |

## 6. Limits

| Rule | Decision | Server |
|---|---|---|
| Seeker Basic: 25 profiles every 4 hours; Seeker One: unlimited | DR-ZYRA-282 | **Missing** — counted only on the phone today (`zyra_seeker_basic_usage_store.dart`: "not a security boundary") |
| Seeker One may revisit up to 10 declined profiles | DR-ZYRA-282 | **Missing** |
| Requests waiting at once: **Basic 5** (was 3; Founder 11 Nov: "for basic up to 5"), **Seeker One 20** (LOCK 48, Founder 24 Nov; was 25) | DR-ZYRA-345 §1; LOCK 48 (LIMITS spec) | **Missing** — server limits in OA-ZYRA-317 |

## 7. Found while mapping

| # | Finding | Goes to |
|---|---|---|
| 1 | The app calls **5 database functions that no migration creates**: hide (`zyra_my_hidden_profile_ids`, `zyra_set_profile_hidden`), Pause My Profile (`zyra_my_profile_pause_state`, `zyra_set_my_profile_pause`) and the old `wali_has_wali_one`. The first four are marked "prepared, not deployed"; the last is a left-over in an old-app file | OA-ZYRA-317 (build them); OA-ZYRA-312 (are any live?); clean-up for the left-over |
| 2 | Browse ranks with the **legacy** compatibility scorer, not the six approved policies | OA-ZYRA-317 |
| 3 | The data inventory (part 3) did not list database **views** (e.g. `zyra_my_attempt_participation`) | **Fixed 26 Oct** — generator now lists views |

## 8. Questions

| # | Question |
|---|---|
| Q1 | Requests waiting at once — **decided: Basic 5, Seeker One 20** (DR-ZYRA-345; LOCK 48, 24 Nov; first Basic 3 and One 25 in DR-ZYRA-283) |

## Change log

| Date | Version | Change |
|---|---|---|
| 2026-10-26 | V1 | First draft (OA-ZYRA-309) |
| 2026-10-26 | V1 | Paused profiles: DR-ZYRA-290 |
| 2026-10-26 | V1 | Approved by the Founder ("a" - all 14 pages); status CURRENT |
| 2026-10-29 | V1 | §4 card: Details first, photos carry no name or details; Original photos not used (Founder) |
| 2026-10-29 | V1 | §4 name row corrected to first name + surname (DR-ZYRA-162); Founder confirmed "Show the surname" (ZYRA chat) |
| 2026-10-30 | V2 | §3 Filters: LOCK 10 (sliders, city search, no counts, no Compatibility filter) and LOCK 11 (location). V1 archived in REPORTS/ARCHIVE/PRODUCT_BLUEPRINT_VERSIONS/ |
| 2026-10-31 | V2 | §3 brought up to LOCK 10 V6 (built 30 Oct, queue 37): four swipe cards; Location card replaces Distance, City and country of residence; searchable nationality and ethnicity; filters only on card fields (DR-ZYRA-319). Fable, daily maintenance |
| 2026-11-16 | V3 | DR-ZYRA-344/345 (OA-ZYRA-352): nationality and ethnicity filters Seeker One only (LOCK 10 V8); gold ring = Seeker One; Basic sees the overall score, breakdown Seeker One or one Unlock; pending requests Basic 5. V2 archived by rename to REPORTS/ARCHIVE/PRODUCT_BLUEPRINT_VERSIONS/. Fable, own actions |
| 2026-12-01 | V4 | DR-ZYRA-419 (Founder 1 Dec): Seeker One profiles shown more - 4 Seeker One for every 1 Seeker Basic among similar matches, Profiles and Network; good matches still first; not built (OA-ZYRA-421). Seeker One requests waiting at once 20 (LOCK 48), was 25. V3 archived by rename to REPORTS/ARCHIVE/PRODUCT_BLUEPRINT_VERSIONS/. Fable |
