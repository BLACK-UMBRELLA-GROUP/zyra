---
id: DOC-ZYRA-0570
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 22 - Unity pass, pages with no LOCK of their own moved into ZYRA's styles (V1 - Compatibility score, Compatibility Unlocks, Safety)
links: [AD-AIOS-115, DOC-ZYRA-0434, DOC-ZYRA-0523]
owner: ZYRA chat
---

# UNITY PASS — SPEC — V9 (LOCKED 31 OCT 2026, NAME 11 NOV)

V8 is in `../ARCHIVE/UNITY_PASS_SPEC_2026-12-01_V8.md`. **What changed (V9):** the Founder's decisions in the 1 Dec design review (DV-15 title 28, DV-10 grey labels, DV-17 text rule on the Monogram head; DR-ZYRA-421, DR-ZYRA-430) are written into the sections below, and the sentences they replaced are removed. The app-wide rules (text sizes, buttons, corners, labels, tabs, sheets) are in the DESIGN_RULES spec (LOCK 52).

V7 is in `../ARCHIVE/UNITY_PASS_SPEC_2026-12-01_V7.md`. **What changed (V8):** nothing in the design. The corrections of 28 Nov (PF-4, PF-7) are written into the sections below and the sentences they overruled are removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is now stated once.

**V7 (11 Nov, prototype V162):** the preferences page is called **Partner preferences** everywhere members see it (row, page title, hints); "Green / Yellow / Red" and "traffic lights" never appear in member-facing words. Founder 11 Nov: "this still says green yellow red - i dont want that" → clickable **"Partner preferences (Recommended)"**. V6 is in `../ARCHIVE/UNITY_PASS_SPEC_2026-11-11_V6.md`.

## 1. Purpose and scope
On 31 Oct the Founder asked for every page to use ZYRA's five styles: Monogram, Photo card, Floating cards, Chat and Bottom sheet. Pages are reviewed one section at a time. Sections that touch a page already under its own LOCK go into that LOCK (Filters → LOCK 10 V7; Guardian chat → LOCK 8 V4). **This spec holds the pages that have no LOCK of their own.** It grows by version as more sections are locked.

| Version | Section | Pages | Founder |
|---|---|---|---|
| V1 | 3 of 9 · Big ring | Compatibility score (locked state), Compatibility Unlocks, Safety | "After A · Monogram (Recommended)" |
| V2 | 5 of 9 · Flat lists | Report profile | "After B · Monogram + cards (Recommended)" |
| V3 | 7 of 9 · Empty pages | **Every empty state, app-wide** (Seeker and Guardian) | "After A · Monogram + action (Recommended)" |
| V4 | 8 of 9 · Floating cards | Settings, Edit profile (Phone access, Green / Yellow / Red, Journey requests ×2, Seekers left as they are) | "After A · Tidy (Recommended)" |
| V5 | Open finding | New **Safety & advice** page (Seeker) | "Design a real advice page" → "A · One page, LOCK" |
| V6 | Open finding | **Guardian Safety & advice** page (Guardian One and Guardian Basic) | "After A · Guardian advice (Recommended)" |

Prototype: V134 (x01, x01b: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V387.html`). Masters: `../MASTERS/x01–x06` and `x01b`, `e01–e02`, `s01–s03` (s03 Edit profile superseded by LOCK 45: use `EDIT_PROFILE/MASTERS/ep01–ep02`, DR-ZYRA-377 - note added 25 Nov), `x07`, `x08–x09` (Guardian empty masters in `GUARDIAN_TABS/MASTERS/` g05, g16, g20, g23) (1290 × 2796, Ivory, @3x). (s01/s02 re-rendered 23 Nov with Guardian s01g/s02g; s03 superseded by EDIT_PROFILE.)

## 2. Shared Monogram head
A 96 pt circle with a 1 pt gold ring (`rgba(169,121,46,.7)`) and gold content inside. Below it: title 28 light, a small-caps line (11, 1 pt letter gap; gold only when it is a person's status, otherwise grey), and an optional grey line (13). Sizes follow the DESIGN_RULES text rule. The head sits centred in the free space above the page's action. There's no empty block at the bottom.

## 3. Pages
| Page | Layout | Master |
|---|---|---|
| **Compatibility score** (locked, before Unlock; opened from a profile) | (1) Title "Compatibility score". (2) Your photo and theirs (round, 92 pt, gold ring, soft shadow) joined by a **gold dotted line** with a small round padlock in the middle. (3) "You and <first name>" (24 light) + gold caps "READY TO REVEAL". (4) Three ivory fact tiles, icon above a short line, **no big numbers**: Overall + 12 areas · Uses 1 Unlock · Stays open for <first name>. (5) One ivory card: Overall + the first 6 of the 12 compatibility areas (COMPATIBILITY_TOPICS spec names, in order), each with a short blurred bar and a small lock; last row "+ 6 more areas" with a lock. (6) **Split pill** (gold outline): left "🔓 <n> Unlock(s)", right "Get more ›" (light gold fill) — opens Compatibility Unlocks. (7) Gold **Unlock compatibility** (existing unlock action; behaviour at 0 Unlocks unchanged). No dead space: flexible gaps above the photos and above the pill. The revealed state is in the COMPATIBILITY_TOPICS spec | x01 (Seeker One), x01b (Seeker Basic, 0 Unlocks) |
| **Compatibility Unlocks** | Title "Compatibility Unlocks". Head: the number of Unlocks left in the ring · "Unlock left" / "Unlocks left" · Seeker One: "3 MORE EACH MONTH WITH SEEKER ONE", Seeker Basic: "SEEKER ONE INCLUDES 3 EACH MONTH". Floating row: lock icon, **Your match, revealed** / "One profile. Every score.", ‹ "n / 14" › — the "What's included" row pages through ZYRA's real areas: "Your match, revealed", Overall, then the 12 COMPATIBILITY_TOPICS areas with sample bands (14 pages), one fixed height. Three pack tiles: **1 Unlock £2.99** "For one profile" · **3 Unlocks £6.99** "£2.33 each" · **5 Unlocks £9.99** "£2.00 each". The chosen tile has a gold border and light gold fill, and 3 Unlocks is the default. Bottom: gold **Continue** (purchasing not available yet, as today); "Purchase terms · Purchasing isn't available yet". The "Unlocks remaining" box and the (i) button are replaced by the head | x02, x03 |
| **Report profile** (V2) | Title "Report profile". Head: 72 pt round photo with gold ring · "<First> <Surname>" 22 light · gold small caps "CHOOSE THE REASON". One floating card with the seven reasons as radio rows (gold radio when chosen; first chosen by default): Impersonation or fake profile · Nudity or sexual content · Harassment or abusive behaviour · Minor or underage · Violence or disturbing content · Privacy or personal information · Something else. Bottom: **Submit report** outline (still a draft — LOCK 16 V2), then **Hide profile** (muted) and **Block profile** (red) → existing flows and the LOCK 16 warning sheets | x05, x06 |
| **Safety** | Title "Safety". Head centred on the page: shield icon · "Choose a profile to report" · "Open the person's profile and choose Report. You can then pick the reason that fits best." **The disabled "Submit report" button is removed** (it did nothing) | x04 |

## 3b. Empty state (V3, app-wide)
One shared widget: 96 pt circle with a 1 pt gold ring (`rgba(169,121,46,.65)`) holding the gold outline icon (34); title 21 light; muted text 12.5 (line height 1.5, about 270 wide); optional gold-outline action pill (40 high) that opens an **existing** page. Centred in the free space. Loading spinners are not empty states and stay as they are.

| Empty state (known) | Title / text | Action |
|---|---|---|
| Profiles — no profiles in this view | today's text | — |
| Profiles — couldn't load | today's text | — |
| Journey requests — received / sent / past | today's texts | — |
| Introductions (Seeker) (e01) | "No introductions yet" / "People your Guardians put forward will appear here." | — |
| Ended Journeys (Seeker) (e02) | **"No ended Journeys" / "When a Journey ends, it's kept here with its Timeline."** (new line) | — |
| Guardian Journey requests — received / sent | today's texts | — |
| Connect with Guardian · Sent (g16) | today's text | **Open Network** |
| Connect with Guardian · Received (g20) | today's text | — |
| Introductions you've made (g05) | today's text | **Open Network** |
| Ended Journeys (Guardian) (g23) | today's text | — |
| Any other "no … yet" state found in the app | today's text | — |

## 3c. Settings and Edit profile (V4)
| Page | Rule | Master |
|---|---|---|
| **Settings** | Standard page header: back + large left title "Settings" (was a small centred title). Top summary card unchanged (Membership · Guardians · Signed in with). The bottom **MEMBERSHIP** section is removed — Membership lives on the Profile tab (LOCK 21) and in the summary card. All other sections and rows unchanged (Account, Privacy incl. Phone access, Notifications, Support, Legal) | s01, s02 |
| **Edit profile** | Title **Edit profile** (was "Profile"). Intro "Your answers stay private. ZYRA uses them to calculate compatibility and honour your requirements." Floating card: About you "0 of 20 answered" · Lifestyle "0 of 46 answered" · Marriage preferences "0 of 38 answered" · **Partner preferences** "<n> of 325 set" (V7) · Hard requirements "0 introduction-blocking answers" (gold icons, chevrons, same targets). Card: Date of birth "Age 30" + lock · Gender "Brother" + lock. Note "Your date of birth and gender are saved with your account essentials and can't be edited here. If either is wrong, contact Support." Card row **Open Help & support** | s03 **Superseded 23 Nov by the EDIT_PROFILE spec in `EDIT_PROFILE/RECORD/` (LOCK 45); master s03 archived to `../ARCHIVE/MASTERS_2026-11-23/`.** |

## 3d. Safety & advice (V5, Seeker)
Opened from Profile → **Safety & advice** (LOCK 21 row; previously it opened the Safety report-instructions page).

| Part | Rule |
|---|---|
| Header | Back + title "Safety & advice" |
| Head | Monogram 88: gold health-and-safety shield · "Stay safe on your Journey" · gold small caps "ZYRA SAFETY" |
| Tips card | Five rows (gold icon, title, muted text): **Keep your family close** — "Your Main Guardian is part of every Journey. Talk to your Guardians before you meet anyone." · **Meet safely** — "Meet in a public place, with a Guardian or family member there. Tell someone where you are going." · **Never send money** — "No one on ZYRA should ask you for money, gifts or bank details. If they do, report them." · **Protect your details** — "Keep your address, workplace and finances private until you have met the family and feel sure." · **Trust how you feel** — "If something feels wrong, you can end a Journey, hide or block at any time. They are not told why." |
| Help card | **Report a profile** — "Open their profile and choose Report" → the Safety page (x04) · **Help & support** → existing Help page |
| Footer | Muted, centred: "In danger right now? Call your local emergency number (999 in the UK)." |
| Rules | No heart icons. Fits one screen at standard text; scrolls with Larger Text |

## 3e. Guardian Safety & advice (V6, Guardian One and Guardian Basic)
Opened from the Guardian Profile tab → **Safety & advice** (today it opens the shared Safety report page; it now opens this page).
Same layout, sizes and rules as §3d; only the words below differ.

| Part | Rule |
|---|---|
| Header | Back + title "Safety & advice" |
| Head | Monogram 88: gold health-and-safety shield · "Support a safe Journey" · gold small caps "ZYRA SAFETY · GUARDIANS" |
| Tips card | Five rows (gold icon, title, muted text): **Support, don't decide** (people icon) — "You are part of every Journey a Seeker you support begins. They choose whether to continue; share your view in the Guardian Circle." · **Be there when they meet** (place) — "First meetings should be in a public place, with you or another family member present." · **Never send money** (payments) — "No one on ZYRA should ask you or the Seeker for money, gifts or bank details. If they do, report them." · **Protect family details** (lock) — "Keep your home address, work and family finances private until both families have met and feel sure." · **Speak up early** (outlined flag) — "If something worries you, talk to the Seeker first, and report the profile if you need to." |
| Help card | **Report a profile** — "Open their profile and choose Report" → the Guardian's existing Safety page (x04 layout) · **Help & support** → existing Help page |
| Footer | Muted, centred: "In danger right now? Call your local emergency number (999 in the UK)." |
| Rules | Identical for Guardian One and Guardian Basic (x08, x09). No Seeker names in the tips. No heart icons |

## 4. Rules
- Prices come from the existing Unlock pack data, never typed in.
- Larger Text: rows and tiles grow taller; nothing clips.
- No member counts.

## 5. Open finding
Resolved in V5 (§3d) and V6 (§3e).

## 6. Version history
| Date | Version | Change |
|---|---|---|
| 2026-10-31 | V1 | Unity review 3 of 9 (Big ring) → "After A · Monogram" |
| 2026-10-31 | V2 | Unity review 5 of 9 (Flat lists) → Report profile "After B · Monogram + cards" |
| 2026-10-31 | V3 | Unity review 7 of 9 (Empty pages) → app-wide Monogram empty state, "After A · Monogram + action" |
| 2026-10-31 | V4 | Unity review 8 of 9 (Floating cards) → Settings + Edit profile "After A · Tidy" |
| 2026-10-31 | V5 | New Safety & advice page (Founder: "Design a real advice page" → "A · One page, LOCK") |
| 2026-10-31 | V6 | Guardian Safety & advice page (Founder: "After A · Guardian advice (Recommended)", wording as shown) |
| 2026-11-11 | V7 | "Partner preferences" name everywhere members see it |
| 2026-11-28 | V7 corrections | PF-4: new locked Compatibility score page (Founder "g lock in"; old x01 in `../ARCHIVE/MASTERS_2026-11-28_PF4/`) · PF-7: "What's included" pages through Overall + the 12 areas, 14 pages (Founder "yes") |
| 2026-12-01 | V8 | Both corrections written into §3; the old padlock-ring head, two info rows and "1 / 8" removed. No change of meaning |
