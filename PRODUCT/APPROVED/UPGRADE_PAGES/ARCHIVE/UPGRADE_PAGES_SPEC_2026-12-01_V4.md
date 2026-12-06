---
id: DOC-ZYRA-0471
type: SPEC
status: ARCHIVED (2026-12-01)
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 25 - Seeker One and Guardian One upgrade pages (Basic vs One table), plus the Guardian One monogram ring
links: [AD-AIOS-115]
owner: ZYRA chat
---

# UPGRADE PAGES — SPEC — V4 (… GUARDIAN ONE TRIAL 14 DAYS 12 NOV)

**V4 (12 Nov 16:05):** Founder: "seeker one and guardian one free trial should both be 14 days" → Guardian One line reads **"14 days free to start"** (still shown only if the App Store product offers it, Q86). V3 is in `../ARCHIVE/UPGRADE_PAGES_SPEC_2026-11-12_V3.md`.

**Founder, 11 Nov:** "everything we said different from seerk one and basic needs to be shown to sell seeekr one in upgrade
area of app same will apply to guridan once approved" → prototype V166 / V167 → clickable **"LOCK both + ring (Recommended)"**.
No masters (charter rule 13): prototype **V167** is the reference.

## 1. Where
| Page | Opened from |
|---|---|
| **Seeker One** | Seeker Basic: Profile → "Seeker Basic · See Seeker One"; every other "See Seeker One" / "View Seeker One" / upgrade link (e.g. "Seeker One: any 10 Guardians ›", Journey tab upsell) |
| **Guardian One** | Guardian Basic: Profile → "See Guardian One"; the locked Guardian One tiles (Connect with Guardian, Introductions) |
Replaces today's membership-section screens for these entries. Seeker One / Guardian One members keep today's Manage membership page.

## 2. Layout (both pages)
Back header with the plan name (**Seeker One** / **Guardian One**) · line "£29.99 a month · **14 days free to start**" / "£19.99 a month · **14 days free to start**" (the second part in small gold) · one floating card: header row (blank · **BASIC** muted · **ONE** gold, 11 pt caps) then one row per difference — label left, Basic value centred muted, One value centred `#845F24` weight 500 — rows sharing the card height (no dead space) · small note · gold button **Start 14 days free** / **Start 7 days free** (Apple's subscription sheet) · **Not now** (back). Button area stays visible (the table scrolls inside only if Larger Text needs it).

## 3. Seeker One rows (order)
| Row | Basic | One |
|---|---|---|
| Journey places | 1 | 3 |
| Browse profiles | 25 every 4 hours | Unlimited |
| Requests waiting at once | 5 | 20 |
| Compatibility score | Overall score | Every topic |
| Compatibility Unlocks | Buy when you need | 3 every month |
| Filters | Age and location | All filters |
| Profile video | — | 1 silent video |
| Guardians | 1 on Guardian Basic | Any 10 |
| Restart an ended Journey | — | Last 5 |
| Look again at declined profiles | — | Up to 10 |
| Gold ring on your profile | — | ✓ |
| Chaperoned video calls | — | Coming later |
Note: "You keep everything you have now. Cancel any time in Apple settings."

## 4. Guardian One rows (order)
| Row | Basic | One |
|---|---|---|
| See the Journeys your Seeker allows | ✓ | ✓ |
| Family Review (Main Guardian) | ✓ | ✓ |
| Chat in a Journey | — | ✓ |
| Guardian Circle | Read only | Read and write |
| Network: other families' Seekers | — | ✓ |
| Introductions | — | ✓ |
| Connect with Guardian | — | ✓ |
| Your Seeker shows in Network | — | ✓ |
| Compatibility score | Overall score | Every topic |
| Gold ring on your profile | — | ✓ |
| Join chaperoned video calls | — | Coming later |
Note: "A Seeker can also cover you with a ZYRA Family place. Cancel any time in Apple settings."

## 5. Honest table rule
A row describing a feature that is **not in the app yet** (e.g. per-topic compatibility, One-only filters, the gold ring before the server sends plans, trials before App Store products exist) stays hidden until that feature ships; "Chaperoned video calls · Coming later" is the only future row shown. The price / trial line shows only what the App Store product actually offers.

## 6. Guardian One monogram ring
On the Seeker's Guardian card (LOCK 19) and wherever a Guardian monogram shows, the 1 pt gold ring shows **only for Guardian One** (including a Family place); Guardian Basic: no ring, initial in muted ink on a faint fill. VoiceOver adds "Guardian One" when the ring shows.

## 7. Decisions recorded with this LOCK (for Fable's registers)
Seeker One per-topic compatibility (Basic: overall; a used Unlock shows that person's breakdown — LOCK 27) · chaperoned video calls later (off for both if either Seeker is Basic; the One side is told the other needs to upgrade; only Guardian One can join) · One-only filters: Nationality + Ethnicity (LOCK 10 V8) · Guardian One 14-day trial, once per person · Guardian One per-topic compatibility · gold ring = One for Seekers and Guardians. Rejected: guidance packs, introduction note, priority requests, boost, One-only verification.

## Correction 24 Nov (LOCK 48)
"Requests waiting at once" for Seeker One is **20**, not 25 (Founder 24 Nov, LOCK 48 — `LIMITS/RECORD/LIMITS_SPEC_CURRENT_VERSION_V1.md`). The row is added to the built page by queue line 146.

## 8. Version history
| Version | Date | Change |
|---|---|---|
| V4 | 2026-11-12 | Guardian One trial "14 days free to start" (Founder). V3 archived |
| V4 | 2026-11-12 | Correction (QUESTIONS 122): the future-features line said "Guardian One 7-day trial"; reads 14-day as decided in V4 |
| V3 | 2026-11-11 | Seeker One row "Profile video · — · 1 silent video" (LOCK 29; hidden until shipped). V2 archived |
| V2 | 2026-11-11 | Filters row "Age and location" (LOCK 10 V8); One-only filters and per-topic compatibility now designed (LOCK 10 V8, LOCK 27). V1 archived |
| V1 | 2026-11-11 | First version |
