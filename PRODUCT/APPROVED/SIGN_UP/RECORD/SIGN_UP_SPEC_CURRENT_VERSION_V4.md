---
id: DOC-ZYRA-SIGNUP-V4
type: SPEC
status: CURRENT
feature: SIGN UP
purpose: Spec for LOCK 34 - splash, Apple/Google account creation, sign-up steps, identity check before membership, setup continuation, verified-only rules
owner: ZYRA chat
---

# SIGN UP — SPEC — V4 (LOCKED 18 NOV 2026 · DECISION 5b 22 NOV 2026)

V3 is in `../ARCHIVE/SIGN_UP_SPEC_2026-12-01_V3.md`. **What changed (V4):** the Founder's decisions in the 1 Dec design review (DV-12 sign-up layout; DR-ZYRA-427, DESIGN_RULES §11) are written into the sections below, and the sentences they replaced are removed. The app-wide rules (text sizes, buttons, corners, labels, tabs, sheets) are in the DESIGN_RULES spec (LOCK 52).

V2 is in `../ARCHIVE/SIGN_UP_SPEC_2026-12-01_V2.md`. **What changed (V3):** nothing in the design. The corrections of 24 Nov (photo rules card) are written into the sections below and the sentences they overruled are removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is now stated once.

Founder 18 Nov (prototype comments 19:22–21:43, prototype V271 at `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ZYRA_PROTOTYPE_CURRENT_VERSION_V271.html`), locked with "Yes, lock and queue both (Recommended)" as an exception to AD-AIOS-149 (fixes only), built in the Founder preview on sample data like the rest of the planned app.

## 1. Rules
| Rule | Detail |
|---|---|
| Accounts | Created **only** with Sign in with Apple or Google. No email sign-up, no recovery email (line 120). |
| Button order | iPhone: Apple first, Google second. Android: Google first, Apple second. |
| Verified only (V2, Founder 22 Nov Decision 5b) | Every person who is **seen** on ZYRA is verified. Before the identity check passes a member may look around: Profiles (Seeker) and Network (Guardian) show members with **first name (Seeker) or initial (Guardian Network), age, nationality and ethnicity only** — no surname, no town (the Location value reads "Verify to see"; Guardian Network line "Verify to see the town") — and **every photo blurred** with the note "Verify your identity to see photos". They cannot request a Journey (button "Verify to request a Journey"; Guardian: "Verify to introduce" / "Verify to connect"), are **not shown to anyone**, and **cannot link a Guardian** (below). Each of these buttons opens the identity check. The server must never send a full name, town or photo to an unverified account (photo rule: OA-ZYRA-381, server side with Fable). |
| Guardians verified only (Founder 22 Nov) | A Guardian link only ever joins two verified people. Unverified Seeker: Guardian tab shows no Guardians, only the Add a Guardian card reading "Verify your identity first. Guardians only link to verified members." (tap opens the identity check); the + button does the same; setup step 3 Add a Guardian shows the verify card (master s33) instead of the ZYRA Code. Unverified Guardian: the "Add your Seeker" sign-up step stays; the link request is held and only sent once the Guardian's identity check passes. |
| Pay after verify | The membership step only appears after the identity check passes. No payment or trial can start before. Seeker One trial (14 days) starts only after verification. |
| Journeys need setup | A Journey cannot be requested until setup (§3.8) is complete; Request a Journey says "Finish setting up your profile to start a Journey." |
| Style | Every step: thin gold progress bar with ‹ Back; gold primary button at the bottom; no dead space. **The question sits in the same spot at the top of every step** (DV-12, Founder 1 Dec "Option 1 · question at the top"): typing steps show it at the top inside the tall ivory card (shared card surface, line 114); choice steps line their question up with the same spot. Choice steps use full-height swipe cards with dots (Guardian page style): the card swiped to is the choice (no Choose button) and the bottom button follows it. **"Do this later"** always sits directly under the main button (Verify your identity, Add your Seeker) |
| Errors | A wrong entry turns its box red (1.5 pt #AC453E border, light red tint) with one plain line saying what to fix. Primary button stays disabled until valid. |

## 2. Order
Seeker: Splash → Welcome → Seeker or Guardian → Name → Date of birth → Gender → Where do you live? → Nationality → Ethnicity → Photos → Verify your identity → (if verified) Choose your membership → Account ready.
Guardian: Splash → Welcome → Seeker or Guardian → Name → Date of birth → Who are you to your Seeker? → Add your Seeker → Verify your identity → Account ready.
Setup (after "Finish setting up"): Seeker: the **full Partner preferences check** (the existing Partner preferences pages: categories → questions with Prefer / Open to this / Not for me — every item those pages show this member) with a dark setup bar at the bottom "Setting up · Partner preferences · n/N answered" + **Finish later** + **Next ›** → A few words about you → Add a Guardian → You're all set. (Founder 18 Nov: "the finish set up should start the whole preference check".) The age-range-only step is removed. Guardian: A few words about you → You're all set.

## 3. Screens
| # | Screen | Content |
|---|---|---|
| 3.1 | Splash (about 1 s) | Gold **ZYRA** wordmark (wide letter-spacing), "Connecting Through Trust", thin line. Then Welcome. |
| 3.2 | Welcome | Wordmark + "Connecting Through Trust"; two dark espresso pill buttons "Continue with Apple" / "Continue with Google" (order per §1). Nothing else. |
| 3.3 | How will you use ZYRA? | "Swipe to the one that fits you. You can add the other role later." Two swipe cards: **Seeker** (S, LOOKING FOR A SPOUSE: Build your profile and photos · Send and receive Journey requests · Bring your Guardians into each Journey) and **Guardian** (G, SUPPORTING A FAMILY MEMBER: Link to your Seeker with their ZYRA Code · See their Journeys as they allow · Lead Family Review as Main Guardian). |
| 3.4 | Your name | Filled in from Apple/Google ("Filled in from your Apple account. Check it's right; you can change it."). First name max 30, surname max 40 (LOCK 33) with a live count inside each box ("0/30", gold at limit). |
| 3.5 | Date of birth | DD / MM / YYYY boxes. "ZYRA is for adults aged 18 and over. Your identity check confirms it later." Errors: day 1–31, month 1–12, year 4 digits 1926–current ("Enter your year of birth in full, for example 1997."), under 18 ("You need to be 18 or over to join ZYRA.", all three red). Apple and Google do not supply a date of birth. |
| 3.6 | Gender | Title "Gender"; two large cards filling the page: **Male** (M) and **Female** (F); chosen card gold outline + "✓ CHOSEN". |
| 3.7 | Location / Nationality / Ethnicity | Three separate pages, each a type-to-search box filtering a list (max 6 shown, "No match. Try another spelling."). Location and Nationality: one answer. Ethnicity: several (chosen show as gold chips with ✕ and ticks in the list). |
| 3.7b | Photos | 6 spaces, at least 1; first photo = profile picture everywhere (PROFILE_TAB V4 §7). Under the grid, a small ivory card with three lines: ✓ (green) "Just you, with your face clear" · ✗ (red) "No group photos" · ✗ (red) "No children or other people’s pictures" (Founder 24 Nov, "B"). The same card sits under Edit profile → PHOTOS (EDIT_PROFILE spec). The server still checks every photo (Fable). |
| 3.8 | Verify your identity | "Every member is checked so families can trust who they meet. It takes about 2 minutes." Steps: 1 photo of passport or driving licence · 2 short selfie video · 3 we confirm your name and that you're 18 or over. **Verify now** / **Do this later** — the line "You can look around, but profiles stay hidden and membership can't start until you're verified. No one sees you either." appears **only after tapping Do this later** (Founder 22 Nov Decision 1, OA-ZYRA-397 a; master s21 shows the page before tapping). Provider: the existing identity-check integration. |
| 3.8b | Choose your membership (verified only) | Card circles read **BASIC** and **ONE** in words (Founder 18 Nov: "its ONE NOT 1"), never the digit 1. Swipe cards Seeker Basic (£4.99 once: 1 Journey place · 25 profiles every 4 hours · 10 Guardians, 1 on the free place) and Seeker One (14 days free, then £29.99 a month: 3 Journey places · Unlimited profiles and all filters · 10 Guardians on any plan). Button follows the card: "Pay £4.99 for Seeker Basic" / "Start 14 days free, then £29.99 a month". Checkout until purchases exist: the existing "not available in this build" behaviour. |
| 3.8c | Account ready | Monogram, "Welcome, <first name>", "Your account is ready. Here's what's left." Checklist (green tick when done): Identity check · Photos · Partner preferences ("Set any time in Profile") · Guardians ("Optional · add any time"); Guardian: Identity check · Your Seeker linked. One main button **Finish setting up** (gold) and **Look around first** as a quiet text link under it — not two equal buttons (DV-12); line "You need a finished profile to start a Journey." |
| 3.8d | Setup steps | One sequence (QUESTIONS 167, matches §2). **Seeker:** (1) the full Partner preferences check (existing pages, every item they show this member; answers save as they are given; dark setup bar "Setting up · Partner preferences · n/N answered" with **Finish later** and **Next ›**; Next › is available at any count, unanswered ones stay open in Profile → Partner preferences) → (2) A few words about you → (3) Add a Guardian → (4) You're all set. **Guardian:** A few words about you → You're all set. **Count (QUESTIONS 172):** N is the actual applicable total — the same items, gender filter and conditional hiding the existing Partner preferences pages already use, counted in the same unit; N updates when a controlling answer hides or shows items. Never a fixed 320, never omit items. Master s26 shows the male-Seeker sample (N = 320); a female Seeker sees her own N. **Completion:** setup is complete when You're all set is reached (Enter ZYRA); only then can a Journey be requested. **Resume:** Finish later (bar) or "Finish later and go to ZYRA" opens My ZYRA with the Needs you card (§3.9); **Continue setting up** returns to the step left (to Partner preferences if paused there). There is no age-range-only step. Screen details: A few words about you (300 characters, live count) · Add a Guardian (your ZYRA Code + Share my code; "You can also do this later from the Guardian tab.") · You're all set (green tick, "Your profile is complete. You can now start Journeys.", Enter ZYRA → My ZYRA). Under the button on every setup step **except You're all set** (its own button is Enter ZYRA): **Finish later and go to ZYRA** (QUESTIONS 170). |
| 3.8e | Welcome back (an existing member signs in again) | Same layout as You're all set (DV-12): green tick in a round pale-green circle, "Welcome back" (24 light), "You're signed in.", main button **Enter ZYRA**. Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V464.html`. Built with the connection to real accounts (route cutover C0; QUESTIONS 253, 263); the Founder preview has no entry for it (DEVELOPER PANEL V2 §7.2). |
| 3.10 | Can't sign in | Uses the sign-up header row, card and button spot (DV-12); words and steps in the ACCOUNT_RECOVERY spec (LOCK 50) |
| 3.9 | Paused setup / gates | Paused: My ZYRA Needs you card "Finish setting up · You can't start a Journey until your profile is complete. It only takes a few minutes." → **Continue setting up** returns to the step left. Pills under it (Founder 22 Nov Decision 2, OA-ZYRA-397 d): **Finish setup · <n> of <places> places in use · Preferences n/N** (master s30). Unverified Profiles / Network (V2): the full-page gate is **retired**; the member browses as in §1 "Verified only" (masters s31, s34). |

## 4. Not in this version
Adverts (pending). Security / account recovery (Founder: "we will talk security further down line").

## 5. Version history
| Version | Date | Change |
|---|---|---|
| V4 | 2026-12-02 | QUESTIONS 263: §3.8e is built with the connection to real accounts (C0), no preview entry; §3.4's count from 0 is this page's rule over NAME_DISPLAY's 5-left counter (NAME_DISPLAY correction 1). No design change |
| V4 | 2026-12-01 | DV-12 (Founder "Option 1 · question at the top"; DR-ZYRA-427): question in the same spot on every step; Account ready = one main button + "Look around first" link; Welcome back like You're all set; Can't sign in in the sign-up frame; "Do this later" under the main button. Masters: dr21 name (typing step), dr22 gender (choice step), dr23 Account ready ("Welcome to ZYRA"), dr24 Can't sign in (DESIGN_RULES §14); they replace the sign-up masters that show the older layout |
| V3 | 2026-12-01 | The 24 Nov correction (photo rules card on the Photos step, Founder "B"; built in queue line 139) written into §3.7b and §6. No change of meaning. V2 archived |
| V2 | 2026-11-22 | Founder Decision 5b: before verifying, look around with first name, age and details, town hidden, photos blurred, no requests, not shown; gate page retired. Guardians link to verified members only. Masters s31–s34. V1 archived to `SIGN_UP/ARCHIVE/SIGN_UP_SPEC_2026-11-22_V1.md`. |
| V1 | 2026-11-18 | First version (LOCK 34) |
| V1 | 2026-11-22 | Founder design-100% decisions: Verify message only after Do this later (397a); paused pills Finish setup · places · preferences (397d), s30 re-rendered. |
| V1 | 2026-11-19 | QUESTIONS 172: setup bar count = actual applicable total n/N (existing filters), not a fixed 320. No design change |
| V1 | 2026-11-19 | Correction after Codex preflight (QUESTIONS 170): s13 re-rendered (chosen state); Finish later not on You're all set; Back exceptions written. No design change |
| V1 | 2026-11-18 | Correction after Codex preflight (QUESTIONS 166/167): §3.8d one setup sequence with completion and resume; §6 masters (41). No design change |

## 6. Masters (QUESTIONS 166, 18 Nov)
Rendered 430 × 932 @3x from prototype V275 (same sign-up as LOCKed V271), folder `SIGN_UP/MASTERS/`:
| Files | Covers |
|---|---|
| s01 | Splash |
| s02, s03 | Welcome — iPhone (Apple first), Android (Google first) |
| s04, s05 | Seeker or Guardian swipe cards |
| s06, s07 | Name filled from Apple; empty (button disabled) |
| s08–s11 | Date of birth empty, filled, year error, under 18 |
| s12, s13 | Gender none / Male chosen |
| s14, s15, s16 | Location empty and chosen; Nationality chosen |
| s17, s18 | Ethnicity several / empty |
| s19, s20 | Photos empty / two — with the photo rules card (re-rendered 24 Nov from prototype V356; old in `../ARCHIVE/MASTERS_2026-11-24_PHOTORULES/`) |
| s21 | Verify your identity |
| s22, s23 | Membership — Seeker One / Seeker Basic card (button follows the card) |
| s24, s25 | Account ready — verified / not verified |
| s26–s29 | Setup: Partner preferences with setup bar · A few words about you · Add a Guardian · You're all set |
| s30 | Paused setup (My ZYRA Needs you) |
| s35 (V2, 24 Nov) | Before verifying: Profiles photo page — photo blurred (Gaussian 14 pt, no overlay), pill "Verify your identity to see photos" (QUESTIONS 198); s31 re-rendered 24 Nov with the placeholder photo blurred |
| s31–s34 (V2) | Before verifying: Profiles (first name, town hidden, photos blurred, Verify to request) · Guardian tab (Add a Guardian, verify first) · Setup step Add a Guardian (verify card) · Guardian Network (initial, town hidden, Verify to introduce / connect). The V1 gate master is archived in `SIGN_UP/ARCHIVE/MASTERS_V1/`. |
| s91, s92 | Error states: offline, server — the existing app error page (unchanged shared state; "Demo: connection comes back" is a prototype-only hint, not app text) |
| g01–g08 | Guardian path: name, relationship empty/chosen, Add your Seeker, verify, account ready, setup about you, all set |
Loading: no sign-up step loads ZYRA data except Apple/Google sign-in and the identity check, which use their own system screens; any wait uses the existing loading spinner (unchanged shared state). Empty states are the empty step masters above. Navigation (QUESTIONS 170, as LOCKed prototype V271): ‹ Back returns one step on every step **except** Splash, Account ready, and the **first setup page** (A few words about you) — setup starts a new sequence from Account ready, so its way out is Finish later and go to ZYRA; You're all set keeps ‹ Back. Skip appears in the preview only. Gender master s13 re-rendered 19 Nov with the gold outline and "✓ CHOSEN" (the 18 Nov picture used a wrong sample value).
