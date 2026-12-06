---
id: DOC-ZYRA-0581
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 52 - the app-wide design rules from the 1 Dec design review (DV-1 to DV-24) - page height and sheets, buttons, the text rule and larger text, corners, spacing, labels, tabs, moving between cards, bottom sheets, and the page-level changes they bring
links: [DR-ZYRA-420, DR-ZYRA-421, DR-ZYRA-422, DR-ZYRA-423, DR-ZYRA-424, DR-ZYRA-425, DR-ZYRA-426, DR-ZYRA-427, DR-ZYRA-428, DR-ZYRA-429, DR-ZYRA-430, DR-ZYRA-431, DR-ZYRA-436, OA-ZYRA-422, DOC-ZYRA-0562, DOC-ZYRA-0577, DOC-ZYRA-0579]
owner: Fable
---

# DESIGN RULES — SPEC — V4 (LOCK 52 · LOCKED 1 DEC 2026)

V3 is in `../ARCHIVE/DESIGN_RULES_SPEC_2026-12-02_V3.md`. **What changed (V4):** the Founder's 2 Dec choices are written in: §5 which small caps are gold (DR-ZYRA-441) with the unread-marker exception (DR-ZYRA-445), and §9 no gold or dashed card edges (DR-ZYRA-440).

V2 is in `../ARCHIVE/DESIGN_RULES_SPEC_2026-12-01_V2.md`. **What changed (V3):** the Founder's 1 Dec choice that Advanced (Delete my account) stays a full page (DR-ZYRA-437) is written into §1.

V1 is in `../ARCHIVE/DESIGN_RULES_SPEC_2026-12-01_V1.md`. **What changed (V2):** the Founder's DV-25 decision (the surface rule, DR-ZYRA-436) is written in as §4b, and the reference prototype is now V475.

## Purpose
On 1 Dec the Founder asked the ZYRA Claude chat: "do a deep review and tell me if you think any page is not similar with
how app looks or if 2 simialr pages are completly different" … "this includes buttons or anythiung". It measured all 438
prototype pages and found 24 differences (DV-1 to DV-24). Every one was decided by the Founder that evening and built into
the prototype. This spec is the **one place** for the app-wide rules that came out of it. Page-specific changes are written
into their own specs where they live (Partner preferences, Edit profile); the others are in section 12 here.

Reference: prototype **V476**, fixed copy `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V476.html`
(V473 plus the DV-25 surface rule, the Journey Bio label fix and the two changes of section 14); the masters dr01-dr30 were
rendered from it. Founder's words for each rule: `LOCK_RECORD.md` and DR-ZYRA-420 to 431, 436.

**These rules win.** Where an older spec gives a different height, size, corner, label colour, tab style, way of moving
between cards or sheet ending, this spec is the rule. Section 13 lists the older rules it replaces. The ZYRA Claude chat's
regular consistency check measures every page against this spec; any other value is a finding.

## 1. Page height: sheet or full page (DV-1, DV-11; DR-ZYRA-422)
| Item | Rule |
|---|---|
| Short page | A Profile page whose content needs **two-thirds of the screen or less** opens as a **sheet** over the page behind it, only as tall as its content; tap outside or swipe down to close |
| Long page | Stays a full page; its cards **stretch to the bottom** (no dead space) |
| Always full pages | Result pages (Account closed, Report sent, Contact support · sent), the two gift pages (Eid, Ramadan), and **Advanced (Delete my account)** — deleting an account is serious, so it keeps a full page whatever its height (DR-ZYRA-437) |
| Sheets today (both roles) | Privacy & data · App lock · Switch profile (3 forms) · Download my data · Hidden and blocked · Invite someone to ZYRA · Private mode · Request restart. Guardian only: Your places · Your places, no Seekers yet |
| Full pages today | Notifications & emails · Sign-in & security · Membership · the Seeker's Your places · Contact support · Ramadan gift draw · Pause My Profile (tall enough since the text rule) |
| Measure | Content height at 430 × 932, text scale 1.0. A page that crosses the line when text grows stays what it is at 1.0 and scrolls inside |

## 2. Buttons (DV-2, DV-9, DV-20; DR-ZYRA-421)
| Item | Rule |
|---|---|
| Main button | **52 high, text 14** (the default button of APP_COLOURS "Buttons") |
| Button inside a card | **46 high, text 13** (request cards, Connect with Guardian replies and approvals, Network card buttons, Switch profile and similar) |
| Not changed | Apple / Google sign-in buttons (54 / 16), buttons inside email previews, small centred action pills ("View requests", "Browse profiles") |
| Error pages | Use the normal main button (it looked switched off) |
| Font | Every button, including the round ••• button, uses the app font |

## 3. Text (DV-15, DV-16, DV-17, DV-21; DR-ZYRA-421, 430, 420)
**Eight sizes, each text sized by its job.**

| Job | Size | Notes |
|---|---:|---|
| Title | 28 | Page titles, every page; weight light |
| Big line | 24 | Journey statements and other one-line headlines inside a page; weight light |
| Small title | 20 | Card and sheet titles |
| Sub-heading and typing | 16 | Text fields and other typing (except chat) |
| Main text | 14 | Body text; chat messages and the chat box |
| Helper | 13 | The sentence under a title or big line; the line under a name; row values; codes and references (ZYRA code, ZS-48213) |
| Detail | 12 | Small detail lines |
| Label | 11 | CAPS labels with a 1 pt letter gap; the tag under a Journey avatar |

| Job rule | Size |
|---|---|
| CAPS section labels | always 11 |
| Sentence under a title or big line | always 13 |
| Line under a name | always 13 |
| Row values | always 13 |
| Chat messages and the chat box | 14 |
| Other typing | 16 |
| Journey statements | 24 |
| The "places are full" title | 28 |

- **Outside the rule:** the logo, initials and numbers in circles, count badges, glyphs, the Arabic greeting.
- **Titles:** 28 on every page (DV-15), at the **same height** on inner pages as on tab pages (DV-16).
- **Under a title:** a small grey 13 line, as on Scan and Phone access (DV-21). A question that is the page's content (for example a Partner preference question) is not a sub-line.
- **Larger text (DR-ZYRA-420):** text follows the phone's text-size setting up to the **largest normal iPhone size** (about
  1.35 times the size above), then stays there for the accessibility sizes. Never shrink below the member's setting (APP_COLOURS
  Label fit). Every page is checked at 1.0 and at the limit.
- **For the build:** one text style per job (eight styles), used everywhere; no size outside them.

## 4. Corners and side spacing (DV-18, DV-19; DR-ZYRA-421)
| Item | Rule |
|---|---|
| Corners | **26** request cards and Scan / Add a Guardian / website-page cards · **22** the photo card · **20** floating cards (Journey Bio cards included) · **16** tiles (answer tiles included) · **12** small inner parts · **round** circles and pills (DV-25) |
| Side spacing | **20** on every page, error pages included |

## 4b. Surfaces, edges, shadows and text colour (DV-25; DR-ZYRA-436)
Each job has one value everywhere (Founder 1 Dec, "Lock it", after a review of all 430 prototype pages).

| Job | Values |
|---|---|
| Text colour | **Ink** `#2B2420` · **Grey** `#6E6257` (every secondary, muted, hint and label text) · **Gold** `#845F24` (small gold text) · **Red** `#AC453E` · **Green** `#326B4C`. Only two others: the ZYRA logo gold and the Apple button's light text. Retired: `#857868`, `#867A6E`, `#4F443A` |
| Surfaces | **Card** `rgba(250,245,236,.85)` · **Solid** `#FBF7F0` · **Big card** `#F4EEE4` (the Profiles card and the Journey card alike) · **Sheet** `#F7F2EA` · **Highlight** `#FFFDF8` |
| Edges (borders and lines) | **Soft** `rgba(62,46,30,.06)` · **Firm** `rgba(62,46,30,.16)` · **Soft gold** `rgba(169,121,46,.35)` · **Gold** `rgba(169,121,46,.7)` |
| Shadows | **Card** `0 6px 18px rgba(62,46,30,.06)` · **Raised** `0 10px 24px rgba(62,46,30,.12), 0 2px 6px rgba(62,46,30,.07)` · **Sheet** `0 -10px 30px rgba(62,46,30,.18)` |
| Corners | 26 · 22 · 20 · 16 · 12 · round (§4 says which part takes which) |
| Spacing | Card side padding **16** (hero cards 20 / 24 and small inner parts may differ); gap between cards **12** |
| Contrast | If Grey fails 4.5 : 1 on what is really behind it, the text steps to **Ink** (there is no grey in between any more) |

## 5. Labels and colour (DV-10; DR-ZYRA-421)
Every caps label is **grey** (11 CAPS, `#6E6257`), including the Compatibility score page (OVERALL COMPATIBILITY), the Journey panels
and the Filters current-choice captions (ANY AGE (18+), ANY NATIONALITY, ANY ETHNICITY, n CHOSEN, the country and distance).
**Gold small caps** are only for (DR-ZYRA-441, DR-ZYRA-445): a person's **status line** ("YOU ARE HIS MAIN GUARDIAN", "Put forward by …");
**membership tags** (ONE, SEEKER ONE, GUARDIAN BASIC …); **where-you-are captions** (STAGE n OF 8, QUESTION n OF N, OPENED TOGETHER · n OF N,
tour PAGE n OF 5); and the **UNREAD MESSAGES** marker in the Guardian Circle (an attention signal, like the gold unread badge).
The "✓ CHOSEN" mark is a selected state, not a label.

## 6. Tabs (DV-5; DR-ZYRA-425)
Every row of tabs looks like the Journey requests tabs: **42 high, text 13**, soft shadow; ivory with a gold edge when
chosen, grey when not; rows with many items scroll sideways. Applies to: Journey requests (Seeker and Guardian),
Introductions, Add a Guardian, Connect with Guardian, Guardian Circle, Help & support categories, legal-page sections.
Not tabs (unchanged): the Filters distance switch (Near me · Country · Worldwide).

## 7. Moving between cards (DV-4; DR-ZYRA-424)
Pages that show a set of cards have **no ‹ › arrows**. Move by swiping, or by tapping a dot at the top (the dots are
buttons). Each page keeps **one plain main button**: Filters → **Show profiles** · What Guardians can do → **Manage your
Guardians** · Compatibility score → dots only (both pages; also on the Seeker Basic page in a Journey). Arrows that go back
a question inside the Faith & Values questions are not affected.

## 8. Bottom sheets (DV-8; DR-ZYRA-426)
Every **confirm-type** sheet (Hide, Remove, Requests full, Cancel plan, Location, Delete account, cancel invitation and
similar) ends with **one main button, then a quiet text link** ("Not now" / "Keep"). The main button has a **red outline**
when the action removes something. **Menu sheets** (a list of actions, for example the ••• sheets) are a different kind and
stay as their own specs say.

## 9. Guardian tab and Seekers tab: one design (DV-3; DR-ZYRA-423)
Both the Seeker's **Guardian tab** and the Guardian's **Seekers tab** use one card design:
- badge or photo 112; full name; the ONE tag; status line (gold for Main, grey for Additional); tiles **RELATIONSHIP ·
  LINKED · MEMBERSHIP**; the same **Journey access** list (the Seeker switches View and Chat; the Guardian sees what is
  allowed, Chat locked on Guardian Basic); **Past Journey summaries**; ••• top right;
- the same **add card** at the end, the same colour as the other cards with **no gold edge and no dashed edge**; the Main card has no gold edge either (DR-ZYRA-440); the swipe dots include the add card;
- **Guardian Circle: a chat icon in the header on both pages**, with an unread badge; on the Guardian side it opens the
  circle of the Seeker on screen. **No Circle row in the card.**

## 10. My ZYRA (DV-14; DR-ZYRA-429)
Seeker My ZYRA (One and Basic, every state): shortcut tiles **two per row**, the same size as the Guardian's; the greeting
**"Assalamu alaikum, Adam."** under the title, with the dots under it — the same order as the Guardian side.

## 11. Sign up (DV-12; DR-ZYRA-427)
- The question sits in the **same spot at the top** of every step: typing steps inside the tall card, choice steps lined up
  with them.
- **Welcome to ZYRA:** one main button + **"Look around first"** as a quiet link.
- **Can't sign in:** the same header row, card and button spot as sign up.
- **Welcome back:** green tick, the same layout as You're all set.
- **"Do this later"** always sits under the main button (Verify, Add your Seeker).

## 12. Other page changes (DV-6, DV-7, DV-13, DV-22 to DV-24)
| Page | Rule | Where it is written |
|---|---|---|
| Guardian Ended Journeys | Keeps the bottom nav when opened from My ZYRA, like the Seeker's (DV-6) | here |
| Journey tab, no Journey | "No Journey yet" sits in the **same dashed card as Free place** (DV-7) | here |
| Partner preferences | Rows inside one card; amber Quick check removed (DV-13) | PARTNER_PREFERENCES spec V6 |
| Edit profile | One Edit profile (the 23 Nov sections, no YOUR ANSWERS section); the second page retired; Filters link opens Partner preferences; Guardians have none (DV-22 to DV-24) | EDIT_PROFILE spec V3 |

## 13. Older rules this spec replaced
Done 1 Dec (OA-ZYRA-422): every page spec that carried an older rule has been rewritten as one text with the rule below
written in, so the page spec and this spec now say the same thing. The older versions are in each spec's `ARCHIVE/`.

| Page spec (now current) | What it now states | From |
|---|---|---|
| FILTERS V10 | Dots and one main button, no ‹ › bar | §7 |
| COMPATIBILITY_TOPICS V6 | Dots only on both pages, no pager | §7 |
| WHAT_GUARDIANS_CAN_DO V4 | Dots and one main button, no ‹ · › row | §7 |
| GUARDIAN_CARD V16 · GUARDIAN_SEEKERS V4 · GUARDIAN_TABS V11 | One card design, header chat icon + "+", no Circle row; the Seekers tab described once (GUARDIAN_SEEKERS) | §9 |
| JOURNEY_TAB V5 | "No Journey yet" in the dashed Free place card | §12 |
| MY_ZYRA V8 | Seeker greeting, tiles two per row; Guardian Ended Journeys keeps the tab bar | §10, §12 |
| SIGN_UP V4 · ACCOUNT_RECOVERY V2 | Question at the top, one button + link, Welcome back, Can't sign in in the sign-up frame | §11 |
| UNITY_PASS V9 | Monogram head title 28 | §3 |
| APP_COLOURS V11 · HELP_SUPPORT_PAGE V3 | One grey `#6E6257`; surfaces, edges and shadows as §4b | §4b |
| PARTNER_PREFERENCES V6 · EDIT_PROFILE V3 | Rows in one card, no Quick check; one Edit profile | §12 |

For any other spec: a button height or text size, card corner, side spacing, label colour or tab style other than §2–§6
is replaced by §2–§6. Masters that show an older layout are not used for layout once the dr master for that page exists.

## 14. Masters (430 × 932 @3x, `DESIGN_RULES/MASTERS/`) — rendered by the ZYRA Claude chat
Done by the ZYRA Claude chat 1 Dec 22:05 UTC (prototype V476), before rendering - two prototype changes: (1) **Edit profile:** remove the YOUR ANSWERS section
(DR-ZYRA-431, "Keep 23 Nov version"); (2) **sample family:** the Guardian account Hassan is **Hassan Khan** (not Rahman)
everywhere. Then it rendered these, stand-in photos in place (S45), Seeker One unless named:

| Master | Shows |
|---|---|
| dr01_sheet__privacy_data | §1 short page as a sheet |
| dr02_full__notifications_emails | §1 long page, cards stretched |
| dr03_buttons__journey_options | §2 main button 52 / 14 |
| dr04_buttons__request_card_open | §2 in-card buttons 46 / 13, §8 pair |
| dr05_error__offline | §2 normal main button on an error page, §4 spacing 20 |
| dr06_text__compatibility_page1 | §3 text rule, §5 grey labels, §7 dots |
| dr07_text__settings | §3 text rule on rows and values |
| dr08_tabs__journey_requests | §6 tabs |
| dr09_tabs__guardian_circle | §6 tabs in the Circle |
| dr10_filters__show_profiles | §7 Filters with dots and one button |
| dr11_what_guardians_can_do | §7 |
| dr12_sheet__confirm_hide | §8 confirm sheet with red outline |
| dr13_sheet__requests_full | §8 confirm sheet, not removing |
| dr14_guardian_tab__main_one_journey | §9 Seeker side |
| dr15_guardian_tab__main_three_journeys | §9 |
| dr16_guardian_tab__add_card | §9 |
| dr17_seekers_tab__guardian_one | §9 Guardian side, header chat icon |
| dr18_seekers_tab__guardian_basic | §9 Chat locked |
| dr19_my_zyra__seeker_one | §10 |
| dr20_my_zyra__seeker_basic | §10 |
| dr21_signup__name | §11 typing step |
| dr22_signup__gender | §11 choice step |
| dr23_signup__welcome | §11 Welcome to ZYRA |
| dr24_signup__cant_sign_in | §11 |
| dr25_guardian__ended_journeys | §12 bottom nav |
| dr26_journey__no_journey | §12 dashed card |
| dr27_partner_preferences__main | §12 rows in one card |
| dr28_partner_preferences__area | §12 |
| dr29_edit_profile__top | §12 (23 Nov sections) |
| dr30_edit_profile__bottom | §12 |

Where an existing master in another feature folder now differs from these rules only in a rule of this spec, this spec wins
and that difference is allowed until the master is next re-rendered.

## 15. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-12-01 | First version (LOCK 52): the 1 Dec design review DV-1 to DV-24, larger text (DR-ZYRA-420), Edit profile kept as 23 Nov (DR-ZYRA-431) |
| V1 | 2026-12-01 | §13 brought up to date after the page specs were rewritten (OA-ZYRA-422). No rule changed |
| V4 | 2026-12-02 | §5 the gold list (DR-ZYRA-441) with the unread-marker exception (DR-ZYRA-445); §9 no card edges (DR-ZYRA-440) |
| V3 | 2026-12-01 | Advanced (Delete my account) is always a full page (DR-ZYRA-437) |
| V2 | 2026-12-01 | §4b the surface rule (DV-25, DR-ZYRA-436); corners 12 and round; reference prototype V475 |
