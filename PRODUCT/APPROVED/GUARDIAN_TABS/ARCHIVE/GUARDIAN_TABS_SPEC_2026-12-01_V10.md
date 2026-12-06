---
id: DOC-ZYRA-0521
type: SPEC
status: ARCHIVED (2026-12-01)
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 8 - the Guardian app's five tabs and their pages (Network, Journeys, My ZYRA, Seekers, Profile), Family Review and the rules kept
links: [DR-ZYRA-280, DR-ZYRA-292, DR-ZYRA-233, DR-ZYRA-110, DR-ZYRA-277, DR-ZYRA-306, DOC-ZYRA-0278, DOC-ZYRA-0283, DOC-ZYRA-0406]
owner: ZYRA chat
---

# GUARDIAN TABS — SPEC — V10 (LOCK 8 · LOCKED 31 OCT 2026 · CORRECTIONS TO 1 DEC 2026 WRITTEN IN)

V9 is in `../ARCHIVE/GUARDIAN_TABS_SPEC_2026-12-01_V9.md`. **What changed (V10):** nothing in the design. The twelve corrections of 24 Nov – 1 Dec (g07 wording, LOCK 49, PF-8, PF-9, PF-11, PF-12, PF-13, PF-14, PF-15, PF-19, PF-20, PF-23) and the V2–V9 "what changed" notes are written into the pages below, and every sentence they overruled is removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). This document now states each rule once. Founder's words for each change are in `LOCK_RECORD.md`; older texts are in `../ARCHIVE/`.

Masters (430 × 932 @3x) in `../MASTERS/`: g02, g03, g03b (Journey requests) · g05 (Introductions you've made, empty) · g06, g06b (Network) · g07 (Introduce) · g09, g09b, g09c (Journeys) · g10, g10b (Seekers) · g11, g12 (Seeker page) · g13 (Profile) · g16, g20 (Connect with Guardian empty states) · g23, g24 (Ended Journeys). My ZYRA layout and masters gm01–gm05: MY_ZYRA spec (LOCK 15), `MY_ZYRA/MASTERS/`; the My ZYRA texts and rules below still apply. Connect with Guardian pages: FAMILY_INTRODUCTION spec (LOCK 49), masters fi01–fi12 in `FAMILY_INTRODUCTION/MASTERS/`.
Same look as the Seeker app (titles, tiles, rows, pills, cards, the LOCK 6 tab bar, the LOCK 5 gold-icon rule).
Sample Guardian: Hassan, Main Guardian of Adam, Additional Guardian of Yusuf. Adam is in a Journey with Sara.

## Tabs (left to right) — the app opens on My ZYRA

| # | Tab | Icon | Page |
|---|---|---|---|
| 1 | Network | group | Other families' Seekers, one Profiles-style card at a time (g06, g06b) |
| 2 | Journeys | couple | The chosen Seeker's current Journeys (g09) |
| 3 | **My ZYRA** (start) | grid | What needs you, across all your Seekers (gm01–gm05) |
| 4 | Seekers | shield | The Seekers you support (g10, g10b) |
| 5 | Profile | person | Your own account (g13) |

"Guardian Dashboard", Guardian Insights and the separate Updates card are removed.

## Seeker chooser pill (Network, Journeys, Journey requests)

The pill shows **just the Seeker's name** — "<Seeker> ▾" (no "for"). With nothing to switch it reads "<Seeker>" with no ▾ and no action. Size: **38 pt high, 14 pt text, 16 pt side padding**. Tapping cycles the Guardian's Seekers. On Journey requests it cycles only the Seekers this Guardian is **Main Guardian** for. There is no "All Seekers" choice.

## Pages

| Page | Content (see master) |
|---|---|
| **My ZYRA** (texts; layout in the MY_ZYRA spec) | Greeting "Assalamu alaikum, Hassan. You support Adam and Yusuf." **Needs you** (gold eyebrow): the Family Review card — title "Family Review for Adam and Sara", "Faith & Values is complete. Continue, or pause the move to the next stage. 41 hours left — if you do nothing, the Journey continues."; **Continue** (gold outline) / **Pause**; then a tile per other item ("Adam · Connect with Guardian — Noor's Main Guardian asks to connect about Adam", opens Connect with Guardian on **Received**). Several items stack, newest first. Rule, then **Quick access** tiles: Journey requests ("Adam 1 received · 1 sent · Yusuf none"), Connect with Guardian ("0 sent · 1 received" — counts this Guardian's own Connect requests, never members), Introductions you've made ("0 for Adam"). Ended Journeys is reached from My ZYRA (MY_ZYRA spec), not from the Journeys tab |
| **My ZYRA — review paused** | Same card after **Pause**: "You paused the move to Building a Life. Adam and Sara stay on Faith & Values. When your families have spoken, reopen the review for a fresh 48 hours." One full-width gold-outline **Reopen review**. The Connect tile stays under it |
| My ZYRA — nothing due | "All caught up" (muted eyebrow) / "Nothing needs you right now." then Quick access. Shown when no review is open or paused and no Connect request waits |
| **Journey requests** (g02 Received, g03 Sent, g03b Past) | Back; title; top-right Seeker chooser pill (Main Guardian Seekers only); three tabs **Received · Sent · Past** (same as the Seeker's). Received and Sent: one card per request (photo, name, age · city, gold status "Journey request to Adam" / "Adam is waiting for a response"). **Past** lists the Seeker's past requests, read only, newest first: photo, full name, the Received or Sent date, and the outcome in muted text written about the Seeker ("Adam declined", "Not taken up", "Cancelled", "Adam let it go"); the row does not repeat the Seeker's name. Past empty: Monogram empty state, history icon, "No past requests." / "Requests that were declined, expired or cancelled stay here." Foot line on every tab: "You see these as their Main Guardian. Each Seeker decides on their own requests." Read only (DR-ZYRA-292). Only Seekers you are **Main** Guardian for appear |
| **Connect with Guardian** | A **family introduction** (LOCK 49). Every page, card, reply and rule is in `FAMILY_INTRODUCTION/RECORD/` (current spec): set replies only, a non-Main Guardian's request is approved by their own Main Guardian first, only Main Guardians receive, and both Seekers answer privately. Masters fi01–fi12. There is no private Guardian chat and no Accept / Not now pair. Empty states kept here: **Sent empty** (g16): "No requests sent yet." / "Find a family in Network and choose Connect with Guardian." with a gold-outline **Open Network** action (Network tab). **Received empty** (g20): "No requests received yet." / "When another family's Guardian asks to speak about Adam, it appears here." |
| **Introductions you've made** (g05) | Back; list of people you put forward ("Suggested to Adam"); empty: "No introductions yet. Find someone in Network and choose Introduce to Adam." with a gold-outline **Open Network** action (Network tab) |
| **Network** (g06 details card, g06b photo) | Title; top-right Seeker chooser pill. Shows the other family's Seeker like the Seeker Profiles card (LOCK 4, PROFILES_DETAILS_CARD spec): photo avatar (gold ring when Seeker One), full name with the ONE pill below it (PROFILES_DETAILS_CARD spec), four ivory fact tiles AGE · TOWN · NATIONALITY · ETHNICITY, the Main Guardian row — one line only, "Main Guardian · <relation>", no action, no Verified badge — then **Connect with Guardian** (gold, full width) over **Introduce to <Seeker>** (outline, full width). After use the buttons read "Request sent" / "Introduced". **Moving between families = swipe**, the same app swipe as Profiles (the next card follows the finger); there are no ‹ › buttons and no position indicator. **Tap = next photo**, as Profiles: page 1 is the details card, then each photo full-card; dots at the top count the details card + photos (same as Profiles). Buttons sit above the tap zone. A viewer not yet verified sees photos blurred. **Only Seekers whose Main Guardian is Guardian One appear** — a Seeker with only a Guardian Basic is never shown here (Founder 30 Oct). There is no initial-only rule: photos and full names show |
| Introduce (g07) | Head: 96 pt circle with the other Seeker's **photo**; title 24 light "Put Aisha forward to Adam?"; gold small caps "INTRODUCTION". Card, three points: "Adam sees Aisha in his Introductions" — "Marked "Put forward by Hassan"." (the words the Seeker sees in Introductions) · "Adam decides" — "Whether to send a Journey request is his choice." · "Aisha and her family are not told" — "Nothing is sent to them." Gold **Introduce**, text **Not now** (back). Introductions stay one-way (DR-ZYRA-280 §9; Founder 24 Nov, option A) |
| Connect with Guardian confirm | Now fi05 (Main) and fi06 (not Main) in the FAMILY_INTRODUCTION spec; the head circle shows the other Seeker's photo |
| **Journeys** (g09, g09b paused, g09c Guardian Basic) | Title; Seeker chooser pill; LOCK 18 dots (one per current Journey); **one card per Journey**, swipe between Journeys. The card is the **Seeker Journey card, design B** (JOURNEY_TAB spec): ivory card, the other Seeker's round photo 150 (gold ring when Seeker One), "Adam & <first name>" 28 light + ONE below, gold caps stage line "STAGE n OF 8 · <STAGE / PAUSED BY FAMILY>" — review open "STAGE 4 OF 8 · FAMILY REVIEW"; paused "STAGE 4 OF 8 · PAUSED BY FAMILY"; after Continue "STAGE 5 OF 8 · BUILDING A LIFE" — then the 8-segment progress bar; tiles WITH "<full name>, <age>" · LOCATION, YOU "Main Guardian · View and Chat" (Guardian Basic: "View only") full width, NEXT STEP full width ("Family Review · n hours left" / "Paused by the family" / the stage's next step); **Open Journey** = default button. The card runs down to 16 pt above the nav bar; this tab has no Ended Journeys row. Short screens: photo beside the text (same rule as Profiles). **Which Journeys (1 Nov, Codex question 8):** Cards come from the existing permitted projection (`_permittedGuardianJourneys` — the chosen Seeker's current Journeys this Guardian may View), in the Seeker's Journey-tab order; nothing is inferred from requests and a card never grants View or Chat. The local Adam–Sara Family Review sample belongs **only to the Sara card**: its stage line follows the existing review mapping (open = Stage 4 Family Review, paused = Paused by family, continued = Stage 5 Building a Life); every other card shows its own model stage with no review. **Open Journey** opens the existing Journey page for that card's person (`_conceptGuardianJourney` focused on that Journey). Masters g09–g09c show the one-Journey case (Sara, first card) |
| **Seekers** (g10 Main, g10b Additional) | Title; header **+** only (Invite a Seeker) — there is no Guardian Circle (chat) icon in the header. One card per Seeker in the Profiles-card look: the Seeker's photo (gold ring when Seeker One), full name with the ONE pill below it (PROFILES_DETAILS_CARD spec), gold small caps "YOU ARE HIS MAIN GUARDIAN" / "YOU ARE AN ADDITIONAL GUARDIAN"; ivory tiles RELATIONSHIP · LINKED, then MEMBERSHIP full width; ivory row "Current Journey · With <name>" / stage (or "No current Journey" / "See <Seeker>'s page"), chevron; ivory row "<Seeker>'s Guardian Circle", chevron — the one way into that Seeker's Circle from this tab. The photo area takes the spare height (no dead space). Taps, swipe between cards, the dots and the last "Invite a Seeker" card ("You can support up to 10 Seekers") are as the GUARDIAN_SEEKERS spec. Guided-tour step for the header: "Invite" / "Tap + to invite another Seeker." |
| Seeker page (g11 Adam, Main; g12 Yusuf, Additional) | Back. Head: 84 pt gold-ring monogram with the Seeker's initial, name 24 light, gold small caps "YOU ARE HIS MAIN GUARDIAN" / "YOU ARE AN ADDITIONAL GUARDIAN". Card 1 (grows 5), rows: Status "✓ Active · linked <date>" (gold tick) · Role · Journeys · Journey requests · Past summaries. Additional Guardian values: Journeys "As Yusuf allows, Journey by Journey", Journey requests "Main Guardian only". Card 2 (grows 2): **Current Journey** "With Sara · Family Review" → Journey page (or muted "No current Journey") · **<Name>'s Guardian Circle** → Circle. Cards fill the height. There is no status bar, no section labels and no outline buttons on this page |
| **Profile** (g13) | Avatar, name, ⇄ Switch; MEMBERSHIP (Guardian One · Manage membership; Your subscriptions); ABOUT ME (Relationship, Linked Seekers); SAFETY & SHARING (Safety & advice; Invite someone to ZYRA); PERSONALISATION (Appearance & haptics; Settings; Sign out) |

**Empty states.** Every empty state in the Guardian app uses the app-wide **Monogram empty state** of LOCK 22 V3 (masters g05, g16, g20, g23).

**Photo help text** (where a Seeker manages photos): "Verified members who can see your profile, and their Guardians. Guardians browsing Network see them too. Anyone not yet verified sees them blurred."

## Family Review (DR-ZYRA-110, DR-ZYRA-277) — how it behaves

| Item | Rule |
|---|---|
| When it opens | After both Seekers finish a question stage (Faith & Values, Building a Life, Navigating Life) or Family Compatibility. In the **Founder preview** the sample opens with Adam and Sara's review already open, 41 hours left (a seeded sample state; no timer runs) |
| Who decides | Each Seeker's **Main** Guardian only. Additional Guardians and Seekers see status, no buttons |
| Continue | If all expected Main Guardians choose Continue it resolves at once; otherwise silence for 48 hours = continue. Preview: Continue → stage moves to Building a Life, toast "The Journey continues to Building a Life.", My ZYRA shows "nothing due" when nothing else waits |
| Pause | Any Main Guardian's Pause stops the move at once (no timer). Adam and Sara are told their families are taking more time. Preview: Pause → "review paused", toast "Paused. Adam and Sara are told their families are taking more time." |
| Reopen review | Any active Main Guardian on the Journey can reopen a paused review: earlier answers are cleared and a fresh 48 hours starts. Preview: Reopen → the Family Review card with "48 hours left", toast "Review reopened. 48 hours from now." |
| Server | Built (`open_family_review`, `wali_review_decision`, `resolve_family_review_if_due`, `reopen_family_review`). The preview stays local; connecting it is server work (OA-ZYRA-317) |

## Rules kept

| Rule | Source |
|---|---|
| The **Main Guardian always sees** the Seeker's past Journey summaries; any other Guardian sees them only if the Seeker switches sharing on | Founder 28 Nov (PF-12): "main gurdian should cos main gurdian cant be blocked". Details in the GUARDIAN_CIRCLE and GUARDIAN_CARD specs. Supersedes DR-ZYRA-233 for the Main Guardian |
| Journey requests are shown only to the Main Guardian, read only | DR-ZYRA-292, LOCK 2 |
| Pages opened from these tabs that already exist (the Journey page, Guardian Circle, invite) keep their current design | — |
| No member counts anywhere | Founder 30 Oct |
| Who appears in Network: only Seekers whose Main Guardian is Guardian One | Founder 30 Oct; unchanged by PF-8 |

## Version history

| Version | Date | Change (Founder's words in `LOCK_RECORD.md`) |
|---|---|---|
| V1 | 2026-10-29 | Five Guardian tabs in the Seeker design |
| V2 | 2026-10-30 | Family Review pause and reopen; counts; stage text; Guardian-Basic-only Seekers not in Network |
| V3 | 2026-10-31 | My ZYRA layout moved to LOCK 15 (masters gm01–gm05) |
| V4 | 2026-10-31 | Guardian chat header (retired 24 Nov by LOCK 49) |
| V5 | 2026-10-31 | Journeys full photo card (replaced 1 Dec by PF-23) |
| V6 | 2026-10-31 | Seeker page: Monogram head + cards |
| V7 | 2026-10-31 | Introduce and Connect confirm pages: Monogram head + 3-point card |
| V8 | 2026-10-31 | Monogram empty states |
| V9 | 2026-10-31 | Network gold-ring monogram (replaced 28 Nov by PF-8) |
| V9 corrections | 2026-11-24 | g07 wording "Marked "Put forward by Hassan"."; Connect with Guardian becomes a family introduction (LOCK 49), private Guardian chat retired |
| V9 corrections | 2026-11-28 | PF-8 Network = Profiles card with photos, swipe and tap · PF-9 Seekers cards · PF-11 Seekers header + only · PF-12 Main Guardian always sees Past · PF-13 Journey requests Past tab · PF-14 pill by name · PF-15 Ended Journeys to My ZYRA · PF-19 chooser name only, bigger · PF-20 Network Main Guardian one line |
| V9 corrections | 2026-12-01 | PF-23 Guardian Journeys card = Seeker Journey card B (built by queue line 157) |
| V10 | 2026-12-01 | All of the above written into the body; overruled sentences removed; no change of meaning |

Prototype references: PF-8 `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V391.html` · PF-9 V392 · PF-11 V393 · PF-13 V395 · PF-14 V396 · PF-19 V401 · PF-20 V402 · PF-23 `ZYRA_PROTOTYPE_2026-12-01_V410.html` (same folder). Older masters are in `../ARCHIVE/MASTERS_*`.
