---
id: DOC-ZYRA-0391
type: SPEC
status: ARCHIVED (2026-12-01)
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 20 - Guardian Circle as Topics (All, one tab per Journey, Past), Seeker and Guardian sides; Guardian Basic reads; past topics open 30 days then read only
links: [AD-AIOS-115, DR-ZYRA-233, DR-ZYRA-248, DR-ZYRA-268]
owner: ZYRA chat
---

# GUARDIAN CIRCLE — SPEC — V4 (LOCKED 11 NOV 2026 · V4 UNREAD BUBBLES AND MUTE ONE CHAT 12 NOV)

**V4 (12 Nov 21:18–21:25, prototype V218 → V222):** Founder (iPhone, Past list): "Now if somone spoke in main chat or in this case a old past chat and list is long we need a icon bubble to show this chat has a notification or updated chat in it" → **"A · Unread first (Recommended)"**; "What if somone wanted to just mute a soecific chat not whole circle?" → **"LOCK it (Recommended)"**. V3 is in `../ARCHIVE/GUARDIAN_CIRCLE_SPEC_2026-11-12_V3.md`.

## 0. V4 — unread bubbles and muting one chat (Seeker and Guardian sides)
| Item | Rule |
|---|---|
| Bubble look | The UNREAD BUBBLE component (LOCK, `UNREAD_BADGE` V1): 16 high, gold `#C08A3A`, number `#2B2420` 10 pt semibold, 1–9 then **9+**, 2 pt ring in the page colour, 0 = none |
| Tab pills | Each pill (Main · each Journey · Past) carries the bubble at its top-right (−3 / −3) with the unread count of that tab (Past = all past chats added up). The pill you are on shows none |
| Past rows | Bubble on the right of the row, before the ›, with that chat's unread count |
| Past order | **Unread first:** chats with unread messages move to the top (newest message first); the rest stay newest-ended first |
| Clears | Opening a chat marks it read and its bubble (and the tab total) goes |
| Mute one chat | Circle ••• sheet: first row names the chat you are in — **Mute the Main chat** / **Mute <first name>’s chat** (Journey tab or an open past chat); then **Mute the whole Circle** (renamed from "Mute the Circle"). Muted rows read **Unmute …** with "Muted" on the right. On the Past list (no chat open) only the whole-Circle row shows |
| A muted chat | No alerts (push, My ZYRA, tab-bar attention); messages still arrive. A small bell-off icon (13 pt) after its name on the pill / row; its bubble turns **grey** (`#D9D0C2`, number `#5C5048`); it is **not** added to the tab total and does **not** move to the top. Toast: "<chat> muted — no alerts, messages still arrive." / "<chat> unmuted." |
| Whole Circle muted | As today: no alerts from any chat; bubbles still count |

**V3 (11 Nov, prototype V174):** Founder: "for gurdian chat lets change all to main and im thinking of scra[ping the past 30 day rule and let them talk whenebver they want assuming a father 31 days later wants to encourge son to talk to person in past i think we should let it" → clickable **"LOCK it (Recommended)"**. **(1)** The first tab **All** is renamed **Main**. **(2)** The 30-day rule is removed: past Journey topics are **always open** — no "Open · n days left", no "Read only", no closed composer, no grey photos; the Past foot note becomes "You can talk about a past Journey any time." (+ the Guardians-share sentence on the Seeker side); a past topic page has the head card and **All past** only (no status line). Guardian Basic still reads only. Where §2–§4 say "All", "30 days", "read only" for Past or "Closed", V3 replaces them. Messages still follow the existing retention (DR-ZYRA-248). V2 is in `../ARCHIVE/GUARDIAN_CIRCLE_SPEC_2026-11-11_V2.md`.

## 1. Purpose and scope
The Guardian Circle (the family's discussion) becomes **Topics**: one transcript you can view as **All**, **one tab per current Journey**, and **Past**. Same layout for the Seeker and for Guardians.
Prototype: V110. Masters: `../MASTERS/gc01–gc14` (1290 × 2796, Ivory, @3x).

**In scope:** Seeker Circle page (Seeker One and Basic); Guardian Circle page (Guardian One and Guardian Basic); the ••• sheet.
**Not in scope:** Journey chat; Connect private chat; the Guardian tab (LOCK 19); any server rule, guard or retention change (§8).

## 2. Page layout
| Part | Rule | Master |
|---|---|---|
| Header | Title **Guardian Circle**; right: round **•••** only. **No member count, no permanent notice row** | gc01 |
| Tabs | Pill tabs under the title, scroll sideways if needed: **All** · one tab per current Journey (the other person's first name) · **Past**. Selected = gold border, light gold fill, gold text | gc01 |
| Transcript | Day separators ("11 SEP", "YESTERDAY", "TODAY"); **UNREAD MESSAGES** separator in gold before the first unread; opens scrolled to the newest message | gc01 |
| Bubbles | Others left with sender line ("Hassan · Father · Main Guardian" / "Adam · Seeker"); own right with gold border; "✓✓ Seen by everyone" in gold under your newest read message | gc01, gc09 |
| Journey tag | A message tied to a Journey shows a small gold outline chip **About <first name>** above the text | gc01 |
| Composer | "Message your Circle" field + gold round send button | gc01 |
| Bubble clears | Opening the Circle clears the LOCK 17 gold bubble on the Guardian tab's Circle button | — |
| All tab | Shows **every** message in time order (tagged and untagged) — the one place to catch up; the only place to talk when there is no Journey (V2, Founder "Keep, rename All") | gc01 |
| All, empty (new family) | Centred gold-ring chat icon, **Talk about your search**, "Who to request, introductions, and what matters to your family. Each Journey gets its own tab when it begins." Composer stays. No Journey tabs; no Past tab until a Journey has ended | gc14 |

## 3. Journey tab
| Item | Rule | Master |
|---|---|---|
| Head card | Photo 64 × 64, first name, "Stage n of 8 · <stage>", outline gold **View Journey** → that Journey | gc03 |
| Transcript | Only messages tied to this Journey; empty day separators are hidden | gc03 |
| Sending | A message sent from a Journey tab is tied to that Journey (shows the About chip). Sent from All = not tied | gc03 |
| Empty | "No messages about <name> yet. Start the discussion below." | gc07 |
| Guardians | See tabs only for Journeys they have View access to (LOCK 19 access side) | gc09 |

## 4. Past
Founder 31 Oct: **"30 days, then read-only"**.

| Item | Seeker | Guardian | Master |
|---|---|---|---|
| Who sees Past | Once at least one Journey has ended | Only when the Seeker shares **Past Journey summaries** with that Guardian (DR-ZYRA-233; LOCK 3 V2 §3b). Sharing off = no Past tab | gc04, gc09, gc10 |
| List row | Photo 52, first name, "Journey ended <date>" | **No photo** (chat-icon tile), "**Adam & Zainab**", "**2 Oct – 24 Oct 2026**" (LOCK 3 V2 §3b format; nothing else shown) | gc04, gc10 |
| Right side | Gold "Open · n days left" or muted "Read only" | same | gc04 |
| Foot note | "You can talk about a Journey for 30 days after it ends. Then it becomes read only. Guardians see these only if you share past Journey summaries with them." | First sentence only | gc04, gc10 |
| Topic page | Head card (as list row) + outline **All past** button; status line: gold "Open until <date> · n days left" or muted "Closed <date> · read only" | same | gc05, gc06, gc11 |
| Open | Composer works; messages tied to that past Journey | same | gc05 |
| Closed | Composer replaced by: "This discussion closed 30 days after the Journey ended. You can still read it." | same | gc06, gc11 |
| Timing | Open from the Journey's end until end date + 30 days; then read only until the existing message retention removes it (DR-ZYRA-248) | same | — |

## 5. ••• sheet
| Item | Rule | Master |
|---|---|---|
| IN THE CIRCLE | Gold small caps, then one row per member: monogram 34, name ("You" for yourself), role (Main Guardian in gold), right "Writes" or "Reads only" | gc02, gc12 |
| Guardian Basic row | Seeker's view: "Reads only ›" — tap opens the LOCK 19 Guardian Basic chat sheet (ZYRA Family routes) | gc02 |
| Rows | (V4) **Mute <this chat>** / **Mute the whole Circle** (see §0);  **Report a message** (existing press-and-hold report); **Manage your Guardians** → Guardian tab (Seeker only) | gc02, gc12 |
| Button | Gold **Done** | gc02 |
| Seeker Basic | Members: You and Hassan only | gc08 |

## 6. Guardian Basic in the Circle
Founder 31 Oct: **"Read only"**. A Guardian Basic **is in the Circle and reads everything** the Circle shows them (same tabs and Past rule), but cannot write.

| Item | Rule | Master |
|---|---|---|
| Composer | Replaced by: lock icon + "You're reading only. Chat comes with Guardian One." + outline gold **See Guardian One** → Guardian membership page | gc13 |
| Seeker side | No permanent notice. Shown only in ••• as "Reads only" | gc02 |

## 7. Rules this changes (for Fable to log)
| Today | New | Founder |
|---|---|---|
| DR-ZYRA-248: every Circle member needs their own paid role (One) | Guardian Basic is a **read-only** Circle member | "Read only (Recommended)", 31 Oct |
| DR-ZYRA-268: Guardian Basic can view, cannot chat | Unchanged for writing; viewing now includes reading the Circle | same |
| (none) | Past Journey topics open for 30 days after the Journey ends, then read only | "30 days, then read-only (Recommended)", 31 Oct |

## 8. Build stage in this line
Founder preview, **local preview**: the read-only Guardian Basic view and the 30-day close use preview data; **no server guard, admission rule or retention change**. The server part (Basic read access, closing past topics) is separate SERVER work after Fable logs §7. **Preview writing rule (clarified 1 Nov, Codex question 6, as masters gc02/gc08/gc13 show):** the Seeker writes on Seeker One or Seeker Basic; a Guardian One writes; a Guardian Basic reads only and never stops others writing. Founder-preview check only.

## 9. Version history
| Date | Version | Change |
|---|---|---|
| 2026-10-31 | V1 | Founder: "LOCK Topics (Recommended)"; "30 days, then read-only"; "Read only" for Guardian Basic; "i dont think we need a permenat notificaton here" |
| 2026-10-31 | V2 | Founder comment on the Everyone tab → clickable "Keep, rename \"All\" (Recommended)": tab renamed **All**; new-family empty state (gc14); Past tab only once a Journey has ended; all masters re-rendered (V1 in `ARCHIVE/MASTERS_V1/`) |
| 2026-11-12 | V4 | Unread bubbles on tab pills and Past rows, unread first; mute one chat from the ••• sheet (Founder 21:18–21:25). V3 archived |

## Correction 24 Nov (Founder, introductions in the Circle — "A · Share into Main")
Every introduction card (Seeker Introductions, including family introductions) has **Ask my Guardians**. It opens the Guardian Circle on **Main** and posts the Seeker's message: a small introduction card (photo, name, "Introduction · put forward by <Guardian>" or "Family introduction", **View** opens the full profile) with "What do you all think?", tagged "About <first name>" like other topic messages. Posted once per introduction; tapping again just opens Main. No new tabs. Masters `FAMILY_INTRODUCTION/MASTERS/ci01_introductions__ask_my_guardians.png`, `ci02_guardian_circle__introduction_shared.png` (prototype V360). Built with queue line 147.

## Correction 28 Nov (PF-12 — Past for Guardians)
Founder 28 Nov (Claude chat), on the Guardian Circle Past pill: "yeh but they should still have the pill and main gurdian should cos main gurdian cant be blocked".
- **Every Guardian has the Past pill** once at least one Journey has ended (replaces the "Who sees Past" row above).
- **Main Guardian always sees Past** — the list and each past Journey, exactly as with sharing on. A Seeker cannot switch this off for the Main Guardian.
- **Other Guardians:** Past opens the list only when the Seeker shares Past Journey summaries with them. Until then the pill shows (no count) and opens the Monogram empty state (LOCK 22 V3): lock icon · "Adam hasn't shared these with you" · "Adam chooses whether you see his past Journeys. If he shares them, they appear here." No action button.
- Seeker's Past foot note second line: "Your Main Guardian always sees these. Other Guardians see them if you share past Journey summaries with them."
Masters gc04, gc09 re-rendered (old in `../ARCHIVE/MASTERS_2026-11-28_PF12/`); new gc15_guardian_basic__past_not_shared. Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V394.html`.

## Correction 1 Dec (PF-22; Founder artifact comment)
Founder 1 Dec, on the Circle options sheet (•••): "lets redeisgn this". Same bottom sheet, same actions, new look: centred title "Guardian Circle" 22 light + muted line "<who is in the circle>"; caps "IN THE CIRCLE" then **one ivory card per member** (radius 16, tile surface): avatar 40, name ("You" for yourself) 15, role in caps 10.5 (Main Guardian gold, others muted), right a small outline pill "Writes" (gold) / "Reads only" (muted); a reads-only member the Seeker can manage keeps its chevron and tap. Caps "SETTINGS" then **one ivory card** with icon rows (gold icons): notifications-off "Mute <this chat>" / "Mute the whole Circle" (right "Muted" gold when on), flag "Report a message", groups "Manage your Guardians" (Seeker only); chevrons muted. **Done** = default button. Masters gc02, gc08, gc12 re-rendered (old in `../ARCHIVE/MASTERS_2026-12-01_PF22/`). Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V409.html`.

## Correction 1 Dec (PF-22 final — design B; replaces the PF-22 correction above)
Founder 1 Dec: "lets redesign this" (again) → 3 designs → clickable **"B · Group + buttons"**. The Circle options sheet (•••): grab handle; **overlapping round photos** of everyone in the circle (58, each with a 3 pt sheet-coloured ring, 14 pt overlap); "Guardian Circle" 22 light; muted "<n> in this circle". Then a row of **round action buttons** (52, ivory fill, gold border at 35 %, gold icon, label 11.5 under): **Mute chat** (only when a chat is open; filled gold tint + "Unmute chat" when muted) · **Mute Circle** (same) · **Report** (tells how: press and hold a message) · **Guardians** (Seeker only → Manage your Guardians). Then **one ivory card** listing the members: photo 40, name ("You" for yourself) 15, role caps 10.5 (Main Guardian gold), right pill "Writes" (gold) / "Reads only" (muted); a reads-only member the Seeker can manage keeps a chevron and opens the same page as before. **Done** = default button. Masters gc02, gc08, gc12 re-rendered (V409 versions in `../ARCHIVE/MASTERS_2026-12-01_PF22_V409/`). Prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V414.html`.

**Clarified 1 Dec (QUESTIONS 250, question check; no change of meaning):** the "photos" in this sheet are each person's picture as PROFILE_TAB V5 §7 sets it - the Seeker's profile photo 1 (in the masters, the approved stand-in photo; no photo yet → the Profile-tab placeholder, never initials); Guardians have no photos and show their round initial avatar on its warm gradient. The initial is white `#FFFFFF` - large text, at least 3:1 against the avatar's own gradient (APP_COLOURS V9 "Initials"). gc02, gc08 and gc12 show it grey because the prototype's contrast pass measured it against the sheet instead of the gradient; until they are re-rendered, the white initial is the one allowed difference from them.
