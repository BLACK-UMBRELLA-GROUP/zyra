---
id: DOC-ZYRA-0532
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 20 - Guardian Circle as Topics (All, one tab per Journey, Past), Seeker and Guardian sides; Guardian Basic reads; past topics open 30 days then read only
links: [AD-AIOS-115, DR-ZYRA-233, DR-ZYRA-248, DR-ZYRA-268, DOC-ZYRA-0391]
owner: ZYRA chat
---

# GUARDIAN CIRCLE — SPEC — V5 (LOCK 20 · LOCKED 11 NOV 2026 · UNREAD AND MUTE 12 NOV · ••• SHEET B 1 DEC)

V4 is in `../ARCHIVE/GUARDIAN_CIRCLE_SPEC_2026-12-01_V4.md`. **What changed (V5):** nothing in the design. V4 carried the V3 and V4 changes as notes above an older body ("where §2–§4 say All, 30 days, read only … V3 replaces them") and four corrections below it. This version states each rule once: the first tab is **Main**, past topics are **always open**, and the corrections of 24 Nov (Ask my Guardians), 28 Nov (PF-12, Past for Guardians) and 1 Dec (PF-22 final, ••• sheet design B; QUESTIONS 250) are written in. Founder 1 Dec, clickable: "Yes, new versions (Recommended)". Founder's words for every choice are in `LOCK_RECORD.md` and §10.

## 1. Purpose and scope
The Guardian Circle (the family's discussion) is **Topics**: one transcript you can view as **Main**, **one tab per current Journey**, and **Past**. Same layout for the Seeker and for Guardians.
Masters: `../MASTERS/gc01–gc15` (1290 × 2796, Ivory, @3x; some file names keep older words such as "everyone" and "past_closed" — the pictures are current). The shared introduction card: `FAMILY_INTRODUCTION/MASTERS/ci02`.

**In scope:** Seeker Circle page (Seeker One and Basic); Guardian Circle page (Guardian One and Guardian Basic); the ••• sheet.
**Not in scope:** Journey chat; family introductions (FAMILY_INTRODUCTION spec); the Guardian tab (LOCK 19); any server rule, guard or retention change (§9).

## 2. Page layout
| Part | Rule | Master |
|---|---|---|
| Header | Title **Guardian Circle**; right: round **•••** only. **No member count, no permanent notice row** | gc01 |
| Tabs | Pill tabs under the title, scroll sideways if needed: **Main** · one tab per current Journey (the other person's first name) · **Past**. Selected = gold border, light gold fill, gold text | gc01 |
| Transcript | Day separators ("11 SEP", "YESTERDAY", "TODAY"); **UNREAD MESSAGES** separator in gold before the first unread; opens scrolled to the newest message | gc01 |
| Bubbles | Others left with sender line ("Hassan · Father · Main Guardian" / "Adam · Seeker"); own right with gold border; "✓✓ Seen by everyone" in gold under your newest read message | gc01, gc09 |
| Journey tag | A message tied to a Journey shows a small gold outline chip **About <first name>** above the text | gc01 |
| Composer | "Message your Circle" field + gold round send button | gc01 |
| Bubble clears | Opening the Circle clears the LOCK 17 gold bubble on the Guardian tab's Circle button | — |
| Main tab | Shows **every** message in time order (tagged and untagged) — the one place to catch up; the only place to talk when there is no Journey | gc01 |
| Main, empty (new family) | Centred gold-ring chat icon, **Talk about your search**, "Who to request, introductions, and what matters to your family. Each Journey gets its own tab when it begins." Composer stays. No Journey tabs; no Past tab until a Journey has ended | gc14 |

## 3. Journey tab
| Item | Rule | Master |
|---|---|---|
| Head card | Photo 64 × 64, first name, "Stage n of 8 · <stage>", outline gold **View Journey** → that Journey | gc03 |
| Transcript | Only messages tied to this Journey; empty day separators are hidden | gc03 |
| Sending | A message sent from a Journey tab is tied to that Journey (shows the About chip). Sent from Main = not tied | gc03 |
| Empty | "No messages about <name> yet. Start the discussion below." | gc07 |
| Guardians | See tabs only for Journeys they have View access to (LOCK 19 access side) | gc09 |

## 4. Past
Past topics are **always open**: there is no 30-day rule, no "Open · n days left", no "Read only" or "Closed" state, no closed composer and no grey photos (Founder 11 Nov: "let them talk whenebver they want"). Messages still follow the existing retention (DR-ZYRA-248).

| Item | Seeker | Guardian | Master |
|---|---|---|---|
| Who has the Past pill | Once at least one Journey has ended | **Every Guardian**, once at least one Journey has ended | gc04, gc09 |
| Who sees what is in it | Everything | **Main Guardian: always** — the list and each past Journey, exactly as with sharing on; the Seeker cannot switch this off. **Other Guardians:** only when the Seeker shares **Past Journey summaries** with them. Until then the pill shows (no count) and opens the Monogram empty state (LOCK 22 V3): lock icon · "Adam hasn't shared these with you" · "Adam chooses whether you see his past Journeys. If he shares them, they appear here." No action button | gc10, gc15 |
| List row | Photo 52, first name, "Journey ended <date>" | **No photo** (chat-icon tile), "**Adam & Zainab**", "**2 Oct – 24 Oct 2026**" (LOCK 3 V2 §3b format; nothing else shown) | gc04, gc10 |
| Right side of a row | The unread bubble (§5), then › | same | gc04 |
| Order | **Unread first:** chats with unread messages move to the top (newest message first); the rest stay newest-ended first | same | gc04 |
| Foot note | "You can talk about a past Journey any time." Second line: "Your Main Guardian always sees these. Other Guardians see them if you share past Journey summaries with them." | First sentence only | gc04, gc10 |
| Topic page | Head card (as the list row) + outline **All past** button; no status line. The composer works; messages are tied to that past Journey | same (Guardian Basic reads only, §7) | gc05, gc06, gc11 |

## 5. Unread bubbles and muting one chat (Seeker and Guardian sides)
| Item | Rule |
|---|---|
| Bubble look | The UNREAD BUBBLE component (LOCK, `UNREAD_BADGE` V1): 16 high, gold `#C08A3A`, number `#2B2420` 10 pt semibold, 1–9 then **9+**, 2 pt ring in the page colour, 0 = none |
| Tab pills | Each pill (Main · each Journey · Past) carries the bubble at its top-right (−3 / −3) with the unread count of that tab (Past = all past chats added up). The pill you are on shows none |
| Past rows | Bubble on the right of the row, before the ›, with that chat's unread count |
| Clears | Opening a chat marks it read and its bubble (and the tab total) goes |
| A muted chat | No alerts (push, My ZYRA, tab-bar attention); messages still arrive. A small bell-off icon (13 pt) after its name on the pill / row; its bubble turns **grey** (`#D9D0C2`, number `#5C5048`); it is **not** added to the tab total and does **not** move to the top. Toast: "<chat> muted — no alerts, messages still arrive." / "<chat> unmuted." |
| Whole Circle muted | No alerts from any chat; bubbles still count |

## 6. ••• sheet — design B · Group + buttons
Founder 1 Dec, clickable: **"B · Group + buttons"**.

| Part | Rule | Master |
|---|---|---|
| Top | Grab handle; **overlapping round photos** of everyone in the circle (58, each with a 3 pt sheet-coloured ring, 14 pt overlap); "Guardian Circle" 22 light; muted "<n> in this circle" | gc02, gc12 |
| Round action buttons | A row of round buttons (52, ivory fill, gold border at 35 %, gold icon, label 11.5 under): **Mute chat** (only when a chat is open — Main, a Journey tab or an open past chat; on the Past list it does not show; filled gold tint + "Unmute chat" when muted) · **Mute Circle** (same) · **Report** (tells how: press and hold a message) · **Guardians** (Seeker only → Manage your Guardians, the Guardian tab) | gc02, gc12 |
| Members | **One ivory card** listing the members: photo 40, name ("You" for yourself) 15, role caps 10.5 (Main Guardian gold), right pill "Writes" (gold) / "Reads only" (muted). A reads-only member the Seeker can manage (a Guardian Basic) keeps a chevron and opens the LOCK 19 Guardian Basic chat sheet (ZYRA Family routes) | gc02 |
| Button | **Done** = default button | gc02 |
| Seeker Basic | Members: You and Hassan only | gc08 |
| Pictures in this sheet | Each person's picture as PROFILE_TAB V5 §7 sets it: the Seeker's profile photo 1 (in the masters, the approved stand-in photo; no photo yet → the Profile-tab placeholder, never initials). Guardians have no photos and show their round initial avatar on its warm gradient; the initial is white `#FFFFFF` — large text, at least 3:1 against the avatar's own gradient (APP_COLOURS "Initials"). gc02, gc08 and gc12 draw the initial grey (a fault of the prototype's contrast pass); until they are re-rendered, the white initial is the one allowed difference from them (QUESTIONS 250) | gc02, gc08, gc12 |

## 7. Guardian Basic in the Circle
Founder 31 Oct: **"Read only"**. A Guardian Basic **is in the Circle and reads everything** the Circle shows them (same tabs and Past rule), but cannot write.

| Item | Rule | Master |
|---|---|---|
| Composer | Replaced by: lock icon + "You're reading only. Chat comes with Guardian One." + outline gold **See Guardian One** → Guardian membership page | gc13 |
| Seeker side | No permanent notice. Shown only in ••• as "Reads only" | gc02 |

## 8. Ask my Guardians — introductions shared into Main
Founder 24 Nov: "A · Share into Main". Every introduction card (Seeker Introductions, including family introductions) has **Ask my Guardians**. It opens the Guardian Circle on **Main** and posts the Seeker's message: a small introduction card (photo, name, "Introduction · put forward by <Guardian>" or "Family introduction", **View** opens the full profile) with "What do you all think?", tagged "About <first name>" like other topic messages. Posted once per introduction; tapping again just opens Main. No new tabs. Masters `FAMILY_INTRODUCTION/MASTERS/ci01_introductions__ask_my_guardians.png`, `ci02_guardian_circle__introduction_shared.png` (prototype V360). Built with queue line 147.

## 9. Rules this changes, and build stage
| Earlier rule | Rule now | Founder |
|---|---|---|
| DR-ZYRA-248: every Circle member needs their own paid role (One) | Guardian Basic is a **read-only** Circle member | "Read only (Recommended)", 31 Oct |
| DR-ZYRA-268: Guardian Basic can view, cannot chat | Unchanged for writing; viewing includes reading the Circle | same |
| 31 Oct: past topics open for 30 days, then read only | Past topics are always open | 11 Nov (V3) |
| DR-ZYRA-233: a Guardian sees past Journeys only if the Seeker shares them | The Main Guardian always sees Past; the switch is for every other Guardian | 28 Nov (PF-12) |

Founder preview, **local preview**: the read-only Guardian Basic view uses preview data; **no server guard, admission rule or retention change**. The server part (Basic read access) is separate SERVER work. **Preview writing rule (1 Nov, Codex question 6, as masters gc02/gc08/gc13 show):** the Seeker writes on Seeker One or Seeker Basic; a Guardian One writes; a Guardian Basic reads only and never stops others writing. Founder-preview check only.

## 10. Version history
| Date | Version | Change |
|---|---|---|
| 2026-10-31 | V1 | Founder: "LOCK Topics (Recommended)"; "30 days, then read-only"; "Read only" for Guardian Basic; "i dont think we need a permenat notificaton here" |
| 2026-10-31 | V2 | Founder comment on the Everyone tab → clickable "Keep, rename \"All\" (Recommended)": tab renamed All; new-family empty state (gc14); Past tab only once a Journey has ended |
| 2026-11-11 | V3 | Founder: "for gurdian chat lets change all to main and im thinking of scra[ping the past 30 day rule and let them talk whenebver they want assuming a father 31 days later wants to encourge son to talk to person in past i think we should let it" → "LOCK it (Recommended)": All renamed **Main**; 30-day rule removed (prototype V174) |
| 2026-11-12 | V4 | Unread bubbles on tab pills and Past rows, unread first ("A · Unread first (Recommended)"); mute one chat ("LOCK it (Recommended)"); prototype V218 → V222 |
| 2026-11-24 | V4 correction | Ask my Guardians ("A · Share into Main") |
| 2026-11-28 | V4 correction | PF-12: every Guardian has the Past pill; Main Guardian always sees Past ("yeh but they should still have the pill and main gurdian should cos main gurdian cant be blocked"); gc04, gc09 re-rendered, gc15 new (prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V394.html`) |
| 2026-12-01 | V4 correction | PF-22: "lets redeisgn this" → first redesign (V409) → "lets redesign this" again → "B · Group + buttons" (prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V414.html`; DR-ZYRA-413; built by queue line 157); QUESTIONS 250 on the pictures and initials |
| 2026-12-01 | V5 | One clean text: Main, always-open Past and the four corrections written in; the "All", 30-day, "Read only / Closed" rows and the old row-list ••• sheet removed. No change of meaning |
