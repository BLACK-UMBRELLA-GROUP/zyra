---
id: DOC-ZYRA-0406
type: SPEC
status: ARCHIVED (2026-12-01)
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 8 - Guardian tabs and pages (Guardian One), V2 - Family Review pause, Connect received + private chat, Network rule
links: [DR-ZYRA-280, DR-ZYRA-292, DR-ZYRA-233, DR-ZYRA-110, DR-ZYRA-277, DR-ZYRA-306, DOC-ZYRA-0278, DOC-ZYRA-0283]
owner: ZYRA chat
---

# GUARDIAN TABS — SPEC — V9 (LOCKED 31 OCT 2026)

V8 is in `../ARCHIVE/GUARDIAN_TABS_SPEC_2026-10-31_V8.md` (old g06 in `../ARCHIVE/MASTERS_V8/`). **What changed (V9):** the **Network card avatar** is the shared gold-ring monogram — 110 pt circle, 1 pt gold ring, initial 52 pt weight 200 in gold; name line "A., 29" at 34 light. Privacy unchanged (no photo, no surname). Founder 31 Oct, Unity review 9 of 9: **"After A · Gold ring"**. Master g06 re-rendered.


V7 is in `../ARCHIVE/GUARDIAN_TABS_SPEC_2026-10-31_V7.md` (old g05/g16/g20 in `../ARCHIVE/MASTERS_V7/`). **What changed (V8):** every empty state in the Guardian app uses the app-wide **Monogram empty state** of LOCK 22 V3 (Founder 31 Oct, Unity review 7 of 9: **"After A · Monogram + action"**). Masters g05, g16, g20 re-rendered; g23 (Ended Journeys, empty) new. "Connect with Guardian · Sent" empty and "Introductions you've made" empty get a gold-outline **Open Network** action (Network tab). Texts unchanged.


V6 is in `../ARCHIVE/GUARDIAN_TABS_SPEC_2026-10-31_V6.md` (old g07/g08 in `../ARCHIVE/MASTERS_V6/`). **What changed (V7):** only the two confirm pages **Introduce to Adam** (g07) and **Connect with Guardian** (g08) — Monogram head + 3-point card + gold action (Founder 31 Oct, Unity review 6 of 9: **"After A · Monogram + card"**).

| V7 item | Rule |
|---|---|
| Head | 96 pt gold-ring monogram with the other Seeker's initial (no photo, no surname — same privacy as Network); title 24 light ("Put Aisha forward to Adam?" / "Aisha's Main Guardian"); gold small caps "INTRODUCTION" / "CONNECT WITH GUARDIAN" |
| Card | Introduce: "Adam sees Aisha in his Introductions" — "Marked "Put forward by Hassan"." · "Adam decides" — "Whether to send a Journey request is his choice." · "Aisha and her family are not told" — "Nothing is sent to them." Connect: "Send a request" — "To the Main Guardian supporting Aisha." · "They choose" — "Whether to respond is up to them." · "If they accept" — "A private chat opens between the two of you." |
| Actions | Gold **Introduce** / **Send request** (unchanged actions), text **Not now** / **Not yet** (back) |


V5 is in `../ARCHIVE/GUARDIAN_TABS_SPEC_2026-10-31_V5.md` (old g11/g12 in `../ARCHIVE/MASTERS_V5/`). **What changed (V6):** only the **Seeker page** (g11, g12) — Monogram head + floating cards (Founder 31 Oct, Unity review 5 of 9: **"After B · Monogram + cards"**).

| V6 item | Rule |
|---|---|
| Seeker page (g11 Adam, Main; g12 Yusuf, Additional) | Back. Head: 84 pt gold-ring monogram with the Seeker's initial, name 24 light, gold small caps "YOU ARE HIS MAIN GUARDIAN" / "YOU ARE AN ADDITIONAL GUARDIAN". Card 1 (grows 5), rows: Status "✓ Active · linked <date>" (gold tick) · Role · Journeys · Journey requests · Past summaries (same values as V5). Card 2 (grows 2): **Current Journey** "With Sara · Family Review" → Journey page (or muted "No current Journey") · **<Name>'s Guardian Circle** → Circle. Cards fill the height. The old status bar, section labels and two outline buttons are removed |


V4 is in `../ARCHIVE/GUARDIAN_TABS_SPEC_2026-10-31_V4.md` (its g09 in `../ARCHIVE/MASTERS_V4/`). **What changed (V5):** only the **Journeys** tab (Founder 31 Oct, Unity review 4 of 9: **"After A · Photo card"**). Masters g09, g09b (paused), g09c (Guardian Basic).


V3 is in `../ARCHIVE/GUARDIAN_TABS_SPEC_2026-10-31_V3.md` (its g19 in `../ARCHIVE/MASTERS_V3/`). **What changed (V4):** only the **Guardian chat** page (Founder 31 Oct, Unity review 2 of 9: **"After A · Chat header"**). New masters g19 (new), g21 (after a message), g22 (••• sheet). Everything else as V3.


V1 (DOC-ZYRA-0326) is in `../ARCHIVE/GUARDIAN_TABS_SPEC_2026-10-30_V1.md`, its 14 masters in `../ARCHIVE/MASTERS_V1/`.
**What changed** (queue line 20 stopped on three gaps):
1. Family Review: when it opens in the preview, what **Pause** does, and the paused state with **Reopen review** (g15) — from DR-ZYRA-110.
2. g01 said "0 sent · 0 received" while showing a received Connect request → now "0 sent · 1 received".
3. Connect with Guardian **Received** (g17), accepted (g18), the **private chat** (g19) and both empty states (g16, g20). Founder 30 Oct:
   Accept opens a **private chat** between the two Guardians.
4. Stage text made consistent with the Family Review: Journeys / Seekers / Seeker page say "Stage 4 of 8 · Family Review" (was "Salam Exchange").
5. New Network rule (Founder 30 Oct): a Seeker whose only Guardian is a **Guardian Basic** is **not shown in Network**.

Masters (430 × 932 @3x) in `../MASTERS/`, **g02–g13 and g16–g20** (prototype V59). **V3 (31 Oct):** the Guardian My ZYRA *layout* is now LOCK 15 V2 §6 (Focus) with its masters gm01–gm05 in `MY_ZYRA/MASTERS/`; g01, g14, g15 moved to `../ARCHIVE/MASTERS_V2_MY_ZYRA/`. The My ZYRA *texts and rules* below still apply.
Same look as the Seeker app (titles, tiles, rows, pills, cards, the LOCK 6 tab bar, the LOCK 5 gold-icon rule).
Sample Guardian: Hassan, Main Guardian of Adam, Additional Guardian of Yusuf. Adam is in a Journey with Sara.

## Tabs (left to right) — the app opens on My ZYRA

| # | Tab | Icon | Page |
|---|---|---|---|
| 1 | Network | group | Other families' Seekers, one details card at a time (g06) |
| 2 | Journeys | couple | The chosen Seeker's current Journey and Ended Journeys (g09) |
| 3 | **My ZYRA** (start) | grid | What needs you, across all your Seekers (g01, g14, g15) |
| 4 | Seekers | shield | The Seekers you support (g10) |
| 5 | Profile | person | Your own account (g13) |

"Guardian Dashboard", Guardian Insights and the separate Updates card are removed.

## Pages

| Page | Content (see master) |
|---|---|
| **My ZYRA** (g01) | Greeting "Assalamu alaikum, Hassan. You support Adam and Yusuf." **Needs you** (gold eyebrow): the Family Review card — title "Family Review for Adam and Sara", "Faith & Values is complete. Continue, or pause the move to the next stage. 41 hours left — if you do nothing, the Journey continues."; **Continue** (gold outline) / **Pause**; then a tile per other item ("Adam · Connect with Guardian — Noor's Main Guardian asks to connect about Adam", opens Connect with Guardian on **Received**). Several items stack, newest first. Rule, then **Quick access** tiles: Journey requests ("Adam 1 received · 1 sent · Yusuf none"), Connect with Guardian ("0 sent · 1 received" — counts this Guardian's own Connect requests, never members), Introductions you've made ("0 for Adam") |
| **My ZYRA — review paused** (g15, new) | Same card after **Pause**: "You paused the move to Building a Life. Adam and Sara stay on Faith & Values. When your families have spoken, reopen the review for a fresh 48 hours." One full-width gold-outline **Reopen review**. The Connect tile stays under it |
| My ZYRA — nothing due (g14) | "All caught up" (muted eyebrow) / "Nothing needs you right now." then Quick access. Shown when no review is open or paused and no Connect request waits |
| **Journey requests** (g02, g03) | Back; title; top-right switcher **"All Seekers ▾"** cycling All → for Adam → for Yusuf; Received / Sent segmented tabs; one card per request (photo, name, age · city, gold status "Journey request to Adam" / "Adam is waiting for a response"); line "You see these as their Main Guardian. Each Seeker decides on their own requests." Read only (DR-ZYRA-292). Only Seekers you are **Main** Guardian for appear |
| **Connect with Guardian** list | Back; Sent / Received tabs. **Sent** (g04): card "Aisha's Main Guardian · For Aisha, 29 · London · Waiting for a response". **Sent empty** (g16): "No requests sent yet." / "Find a family in Network and choose Connect with Guardian." **Received** (g17): card with photo, "Noor's Main Guardian", "For Noor, 25 · Nottingham", gold "Asks to connect about Adam", **Accept** (gold outline) / **Not now** side by side; under the card "Accepting opens a private chat between you and Noor's Main Guardian about Adam and Noor. Only the two of you see it." **Accepted** (g18): gold "Connected · private chat" and a full-width **Open chat**. **Received empty** (g20, after Not now): "No requests received yet." / "When another family's Guardian asks to speak about Adam, it appears here." Not now tells the sender "Not taken up" (same wording as Journey requests) |
| **Guardian chat** (g19, g21, g22 — V4) | Back; title **Guardian chat**; floating header card: 44 pt gold-ring monogram "N", "Noor's Main Guardian", gold small caps "ABOUT ADAM AND NOOR", round **•••**. Empty: centred lock, **A private chat**, "Only you and Noor's Main Guardian see it. Keep it respectful — you can report anything here." (gone once there is a message). Composer as the Guardian Circle (LOCK 20): "Message Noor's Main Guardian" + gold round send; own messages right with gold border. ••• → sheet "Guardian chat": Report a message (existing press-and-hold), Block Noor's Main Guardian (red, existing block flow), gold Done. No member counts |
| **Introductions you've made** (g05) | Back; list of people you put forward ("Suggested to Adam"); empty: "No introductions yet. Find someone in Network and choose Introduce to Adam." |
| **Network** (g06) | Title; top-right **"for Adam ▾"** (cycles your Seekers); details card like Profiles (round initial photo, "A., 29", city, Main Guardian "Father · ✓ Verified", Nationality, Ethnicity); row: ‹ · **Introduce to Adam** · **Connect with Guardian** · ›. After use the buttons read "Introduced" / "Request sent". **Only Seekers whose Main Guardian is Guardian One appear** — a Seeker with only a Guardian Basic is never shown here (Founder 30 Oct) |
| Introduce (g07) | "Put Aisha forward to Adam?" — "Adam sees Aisha in his Introductions, marked "Put forward by Hassan". Adam decides whether to send a Journey request. Aisha and her family are not told." **Introduce** / Not now (DR-ZYRA-280 §9) |
| Connect with Guardian (g08) | "Aisha's Main Guardian" — "Send a request to the Main Guardian supporting this Seeker. They choose whether to respond." **Send request** / Not yet |
| **Journeys** (g09, g09b, g09c — V5) | Title; "for Adam ▾"; LOCK 18 dots (one per current Journey); **one full photo card per Journey** (same component as the Seeker Journey tab, LOCK 13), swipe between Journeys. On the photo over a dark fade: **white** small caps stage line (as masters g09–g09c and the LOCK 14 V5 white-on-photo rule; corrected 1 Nov, Codex question 9) — review open "STAGE 4 OF 8 · FAMILY REVIEW"; paused "STAGE 4 OF 8 · PAUSED BY FAMILY"; after Continue "STAGE 5 OF 8 · BUILDING A LIFE" — then "Adam & Sara" 28 light, "Sara Ahmed · 27 · Birmingham · You: Main Guardian · View and Chat" (Guardian Basic: "View only"), full-width gold **Open Journey**. Under the card: tile Ended Journeys "Only what Adam shares with you" (DR-ZYRA-233), unchanged. The old letter tile is removed. **Which Journeys (1 Nov, Codex question 8):** Cards come from the existing permitted projection (`_permittedGuardianJourneys` — the chosen Seeker's current Journeys this Guardian may View), in the Seeker's Journey-tab order; nothing is inferred from requests and a card never grants View or Chat. The local Adam–Sara Family Review sample belongs **only to the Sara card**: its stage line follows the existing review mapping (open = Stage 4 Family Review, paused = Paused by family, continued = Stage 5 Building a Life); every other card shows its own model stage with no review. **Open Journey** opens the existing Journey page for that card's person (`_conceptGuardianJourney` focused on that Journey). Masters g09–g09c show the one-Journey case (Sara, first card) |
| **Seekers** (g10) | Title; + (invite your Seeker); a card per Seeker (initial, name, your role, gold "Journey with Sara · Family Review" / "No current Journey"); "You can support up to 10 Seekers." |
| Seeker page (g11, g12) | Back; name; Active · Linked date; YOUR ACCESS (Role, Journeys, Journey requests, Past summaries); JOURNEY (Current "With Sara · Family Review"); **Open Journey** (Main only); **Enter <name>'s Guardian Circle**. Additional Guardian: Journeys "As Yusuf allows, Journey by Journey", Journey requests "Main Guardian only" |
| **Profile** (g13) | Avatar, name, ⇄ Switch; MEMBERSHIP (Guardian One · Manage membership; Your subscriptions); ABOUT ME (Relationship, Linked Seekers); SAFETY & SHARING (Safety & advice; Invite someone to ZYRA); PERSONALISATION (Appearance & haptics; Settings; Sign out) |

## Family Review (DR-ZYRA-110, DR-ZYRA-277) — how it behaves

| Item | Rule |
|---|---|
| When it opens | After both Seekers finish a question stage (Faith & Values, Building a Life, Navigating Life) or Family Compatibility. In the **Founder preview** the sample opens with Adam and Sara's review already open, 41 hours left (a seeded sample state; no timer runs) |
| Who decides | Each Seeker's **Main** Guardian only. Additional Guardians and Seekers see status, no buttons |
| Continue | If all expected Main Guardians choose Continue it resolves at once; otherwise silence for 48 hours = continue. Preview: Continue → stage moves to Building a Life, toast "The Journey continues to Building a Life.", My ZYRA shows g14 when nothing else waits |
| Pause | Any Main Guardian's Pause stops the move at once (no timer). Adam and Sara are told their families are taking more time. Preview: Pause → g15, toast "Paused. Adam and Sara are told their families are taking more time." |
| Reopen review | Any active Main Guardian on the Journey can reopen a paused review: earlier answers are cleared and a fresh 48 hours starts. Preview: Reopen → g01 with "48 hours left", toast "Review reopened. 48 hours from now." |
| Server | Built (`open_family_review`, `wali_review_decision`, `resolve_family_review_if_due`, `reopen_family_review`). The preview stays local; connecting it is server work (OA-ZYRA-317) |

## Connect with Guardian — rules

| Rule | Detail |
|---|---|
| Who can send | Guardian One only (Guardian Basic sees the locked card — not part of this LOCK) |
| Who receives | The Main Guardian of the Seeker shown in Network. Because Guardian-Basic-only Seekers are not in Network, every receiver is Guardian One, so both sides can chat |
| Accept | Opens a **private chat between the two Guardians** about the two Seekers. Neither Seeker sees it. Report and block work as in other chats |
| Not now | The sender sees "Not taken up"; the card leaves Received |
| Server | Missing today: DOC-ZYRA-0329 `guardian_contact_requests` (§6 Q6 "After the core"); the chat and the Network filter are added to that later brief. The preview is local only |

## Rules kept

| Rule | Source |
|---|---|
| A Guardian never sees a Seeker's past Journey summaries unless that Seeker switches sharing on | DR-ZYRA-233, LOCK 3 §3b |
| Journey requests are shown only to the Main Guardian, read only | DR-ZYRA-292, LOCK 2 |
| Pages opened from these tabs that already exist (the Journey page, Guardian Circle, invite) keep their current design | — |
| No member counts anywhere | Founder 30 Oct |

## Correction 24 Nov (wording match)
Introduce (g07) now says **Marked "Put forward by Hassan".** — the words the Seeker sees in Introductions. Introductions stay one-way (Founder 24 Nov, option A). g07 re-rendered (old in `../ARCHIVE/MASTERS_2026-11-24_G07/`); prototype V351.

## Correction 24 Nov (LOCK 49 Family introduction)
Connect with Guardian is now a **family introduction** — `FAMILY_INTRODUCTION/RECORD/FAMILY_INTRODUCTION_SPEC_CURRENT_VERSION_V1.md`. The "Connect with Guardian — rules" above (Accept opens a private chat) and the Guardian chat page (g19, g21, g22) are **retired**: set replies only, a non-Main Guardian's request is approved by their own Main Guardian first, only Main Guardians receive, and both Seekers answer privately. Masters g04, g08, g17, g18, g19, g21, g22 moved to `../ARCHIVE/MASTERS_2026-11-24_SUPERSEDED/`; use fi01–fi10.

## Correction 28 Nov (phone review PF-8; Founder artifact comment + Claude chat)
Founder 28 Nov: "lets bring this back up to modernisation taking insperation from our latest progression withing the app" → chose **"a"** (Profile card); then "why is the next profile got a indicator at top it should be same as seeker - swipe for text - tap for photo change"; then **"lets remove the intials only rule - and yeh tap to view photo is active"**.
- **Initial-only rule removed.** Network shows the other Seeker like the Seeker Profiles card (LOCK 4 V5 + its 28 Nov correction): photo avatar (gold ring when Seeker One), full name + ONE pill, four ivory fact tiles AGE · TOWN · NATIONALITY · ETHNICITY, the Main Guardian row ("Main Guardian · <relation>" / "Answers when you Connect with Guardian", no action, no Verified badge), then **Connect with Guardian** (gold, full width) over **Introduce to <Seeker>** (outline, full width). Replaces the g06 rows of the Pages table and V9's monogram + "A., 29".
- **Moving between families = swipe**, the same app swipe as Profiles (next card follows the finger). The ‹ › buttons are removed. No position indicator.
- **Tap = next photo**, as Profiles: page 1 is the details card, then each photo full-card; dots at the top count the details card + photos (same as Profiles). Buttons sit above the tap zone. A viewer not yet verified sees photos blurred.
- **Confirm pages** (Introduce g07; Connect fi05/fi06 in LOCK 49): the 96 pt head circle shows the other Seeker's photo instead of the initial.
- Photo help text: "Verified members who can see your profile, and their Guardians. Guardians browsing Network see them too. Anyone not yet verified sees them blurred."
- Unchanged: who appears in Network (Guardian-Basic-only Seekers are not shown), "for <Seeker> ▾", what both actions do.
Masters: g06_network__for_adam, g06b_network__photo_2, g07_introduce_to_adam__confirm (old in `../ARCHIVE/MASTERS_2026-11-28_PF8/`). Prototype reference `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V391.html`.

## Correction 28 Nov (phone review PF-9; Founder artifact comment)
Founder 28 Nov: "this page also needs modernising taking inspiration from the seeker one style". The **Seekers tab cards** (g10) now use the Profiles-card look: the Seeker's photo (gold ring when Seeker One), full name + ONE pill, gold small caps "YOU ARE HIS MAIN GUARDIAN" / "YOU ARE AN ADDITIONAL GUARDIAN"; ivory tiles RELATIONSHIP · LINKED, then MEMBERSHIP full width; ivory row "Current Journey · With <name>" / stage (or "No current Journey" / "See <Seeker>'s page"), chevron; ivory row "<Seeker>'s Guardian Circle", chevron. The photo area takes the spare height (no dead space). Taps, swipe between cards, the dots and the last "Invite a Seeker" card are unchanged. Masters g10_seekers__list, g10b_seekers__additional (old g10 in `../ARCHIVE/MASTERS_2026-11-28_PF9/`). Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V392.html`.

## Correction 28 Nov (PF-11; Founder artifact comment)
Founder 28 Nov, on the Seekers header chat icon: "so do you think we should remove this or remove the text at bottom saysin adams gurdian circle cos we dont need both" → ZYRA Claude recommendation applied: the **header Guardian Circle (chat) icon is removed** from the Seekers tab; the header keeps only **+** (Invite a Seeker). The card row "<Seeker>'s Guardian Circle" is the one way in, because it names the Seeker and always opens that Seeker's circle (the header icon could not tell which Seeker was meant). Guided-tour step for the header: "Invite" / "Tap + to invite another Seeker." Masters g10, g10b re-rendered (V392 copies in `../ARCHIVE/MASTERS_2026-11-28_PF11/`). Prototype `ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V393.html`.

## Correction 28 Nov (PF-12)
"Rules kept" row 1 is replaced: **the Main Guardian always sees the Seeker's past Journey summaries; any other Guardian sees them only if the Seeker switches sharing on** (Founder 28 Nov (Claude chat), on the Guardian Circle Past pill: "yeh but they should still have the pill and main gurdian should cos main gurdian cant be blocked"). Details: GUARDIAN_CIRCLE V4 and GUARDIAN_CARD V13 corrections 28 Nov. Supersedes DR-ZYRA-233 for the Main Guardian (DR row for Fable).

## Correction 28 Nov (PF-13; Founder artifact comment)
Founder 28 Nov, on the Guardian's Journey requests page: "likewise should they have past here also to see seekers past" → **yes**. The Main Guardian's Journey requests page has three tabs **Received · Sent · Past** (same as the Seeker's). Past lists the Seeker's past requests, read only, newest first: photo, full name, "<Received/Sent date> · <Seeker>" (Seeker name only when the Guardian has more than one Seeker), and the outcome in muted text written about the Seeker ("Adam declined", "Not taken up", "Cancelled", "Adam let it go"). Follows the "for <Seeker> ▾ / All Seekers" chip. Empty: Monogram empty state, history icon, "No past requests." / "Requests that were declined, expired or cancelled stay here." Foot note unchanged. Still Main Guardian only, read only (DR-ZYRA-292). Masters g02, g03 re-rendered (three tabs; old in `../ARCHIVE/MASTERS_2026-11-28_PF13/`), new g03b_journey_requests__past_all. Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V395.html`.

## Correction 28 Nov (PF-14; Founder artifact comment)
Founder 28 Nov, on the Journey requests "All Seekers ▾" pill: "i dont think we should have all seekers i think it should be names". The pill shows **one Seeker by name**: "for <Seeker> ▾", cycling only the Seekers this Guardian is **Main Guardian** for (requests stay Main Guardian only, DR-ZYRA-292). With only one such Seeker the pill reads "for <Seeker>" with no ▾ and no action. "All Seekers" is removed; the Past row no longer repeats the Seeker's name (PF-13). Masters renamed and re-rendered: g02_journey_requests__received, g03_journey_requests__sent, g03b_journey_requests__past (the "_all" versions in `../ARCHIVE/MASTERS_2026-11-28_PF14/`). Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V396.html`.

## Correction 28 Nov (PF-15)
The **Ended Journeys** row ("Only what Adam shares with you") is removed from the Guardian **Journeys** tab; the Journey photo card now runs down to 16 pt above the nav bar. Ended Journeys lives in My ZYRA (MY_ZYRA V6 correction 28 Nov). Masters g09, g09b, g09c re-rendered (old in `../ARCHIVE/MASTERS_2026-11-28_PF15/`).

## Correction 28 Nov (PF-19; Founder artifact comment)
Founder 28 Nov, on the Network "for Yusuf ▾" pill: "we dont need for jus tthe name and lets make it a little bigger across any same thing that uses this sectin in gurdian app". The Seeker chooser pill on every Guardian page (Network, Journeys, Journey requests) shows **just the name** — "<Seeker> ▾" (no "for"), or "<Seeker>" with no ▾ when there is nothing to switch — and is larger: **38 pt high, 14 pt text, 16 pt side padding** (was 32 / 12). Behaviour unchanged. Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V401.html`.

## Correction 28 Nov (PF-20; Founder artifact comment)
Founder 28 Nov: "remove text in main gurdian answers when... ( all of it0". On the Network card the Main Guardian row shows **only "Main Guardian · <relation>"** — the second line "Answers when you Connect with Guardian" is removed (overrides that line in the PF-8 correction). Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V402.html`.

## Correction 1 Dec (PF-23; Founder artifact comment) — PENDING BATCH 3
Founder 1 Dec, on the Guardian **Journeys** tab: "this gotta take insperation from seekers on journey page". The full-bleed photo card is replaced by the **Seeker Journey card (design B, JOURNEY_TAB V3 correction 1 Dec)**: ivory card, the other Seeker's round photo 150 (gold ring when Seeker One), "Adam & <first name>" 28 light + ONE below, gold caps "STAGE n OF 8 · <STAGE / PAUSED BY FAMILY>", 8-segment progress bar; tiles WITH "<full name>, <age>" · LOCATION, YOU "Main Guardian · View and Chat" (Guardian Basic: "View only") full width, NEXT STEP full width ("Family Review · n hours left" / "Paused by the family" / the stage's next step); **Open Journey** = default button. Header, name chooser and dots unchanged. Short screens: photo beside the text (same rule as Profiles). **Not part of line 156**: masters for this are in `../MASTERS/PENDING_BATCH_3/` (g09, g09b, g09c) and replace the g09 set when batch 3 is sent. Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V410.html`.
