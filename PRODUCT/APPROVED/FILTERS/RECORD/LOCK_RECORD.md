---
id: DOC-ZYRA-0357
type: DECISION
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: LOCK record for LOCK 10 - Filters page redesign (cards, sliders, city search, no counts)
links: [AD-AIOS-115]
owner: ZYRA chat
---

# LOCK RECORD — FILTERS

| Date | Founder's words (prototype comments) | What it locks |
|---|---|---|
| 2026-10-30 08:14 | "should we add fildter by compatibily score?" → ZYRA chat: no (reveals scores, best matches already first) → **"ok"** | No Compatibility filter; line "Best matches are shown first" |
| 2026-10-30 08:35 | "show me 5 redesigns of whis whole page" | Five designs (V52) |
| 2026-10-30 08:40 | "lets just make this better and not limit it to 3 optoins maybe a slider" | Distance slider (V53) |
| 2026-10-30 08:41 | "same applies to this, lets better this so user can choose" | City search, several cities (V54) |
| 2026-10-30 08:42 | "also again it shouldnt count number of profilers- it exposes zyras user count" | "Show profiles" — no counts (V55) |
| 2026-10-30 08:46 / 08:47 | "lets lock this in" · question → **"1 Cards (Recommended)"** | **LOCK** of `RECORD/FILTERS_SPEC_CURRENT_VERSION_V1.md` and the 3 `MASTERS/` (prototype V58) |
| 2026-10-30 ~13:00 | Queue line 25 stopped (no picture for city typing / no match / keyboard). ZYRA chat drew them (V59); → **"LOCK all three (Recommended)"** | **LOCK V2**: `RECORD/FILTERS_SPEC_CURRENT_VERSION_V2.md` + 2 new `MASTERS/` (city_search_matches, city_search_no_match). V1 spec in `ARCHIVE/` |
| 2026-10-30 13:25–13:35 | Comment: **"…we have distance and city so why is city needed is we have distance. also we gotta allow aoption of maybe thier home contry for example uk aswell as worldwide. what do oyu suggest…"** (plus real geography, Muzz filter list) → ZYRA chat proposal V60 (Where card; filter only what is on the card) → **"LOCK it (Recommended)"** | **LOCK V3**: `RECORD/FILTERS_SPEC_CURRENT_VERSION_V3.md` + 4 `MASTERS/` (default, age_range, where_near, where_worldwide). V1/V2 in `ARCHIVE/` |
| 2026-10-30 13:39–13:46 | Comments: **"remove and lets also try the card style for this page you know swiping left to right"** · **"this page gotta improve how can a person find a nationality that isnt on here same will apply to ethnicity"** · **"remove text"** ×2 · then **"after everythign is changed lock in filter page for codex"** | **LOCK V4**: `RECORD/FILTERS_SPEC_CURRENT_VERSION_V4.md` + 10 `MASTERS/` f01–f10 (prototype V65). V3 in `ARCHIVE/` |
| 2026-10-30 18:16 | Comment on the Age card: **"the slider in real app is way to close to the 2 pills above it fix that please"** | **V5**: 26 pt under the Age pills, 22 pt under the Where pills, 18 pt under the origin line; f01–f05 re-rendered (V83). V4 in `ARCHIVE/` |
| 2026-10-30 18:16 | Comment on the "Where" title: **"lets change this to location"** | **V6**: card titled "Location"; f03–f05 re-rendered (V84). V5 in `ARCHIVE/` |
| 2026-10-31 ~10:10 | Unity review 1 of 9 (Swipe cards): Before · Today / After A · Monogram / After B · One page → clickable **"After A · Monogram (Recommended)"** | **LOCK 10 V7**: Monogram card head with current-choice line; Age/Location centred; f01–f10 re-rendered (V6 in `ARCHIVE/MASTERS_V6/`). Queue line 53 |

Pictures showing sample photos moved to the private group folder 9 Nov 2026 (OA-AIOS-430); recaptured with placeholders when ZYRA restarts.
| 2026-11-11 20:33 | Design 3 of 3: Seeker One-only filters → prototype V182 (A Nationality + Ethnicity are One / B all 4 free, other country + Worldwide One) → clickable **"A · Nationality + Ethnicity are Seeker One (Recommended)"** | **LOCK 10 V8**: Basic = Age + Location; Nationality + Ethnicity locked cards → See Seeker One. Spec V8; queue line 81 step 1i |
| 2026-12-01 | the 1 Dec design review (ZYRA Claude chat; DESIGN_RULES spec, LOCK 52): DV-4 no arrows between cards; DV-22 Filters link opens Partner preferences | **Spec V9** (`RECORD/FILTERS_SPEC_CURRENT_VERSION_V9.md`): DR-ZYRA-424, DR-ZYRA-431 written into the body. V8 in `ARCHIVE/FILTERS_SPEC_2026-12-01_V8.md` |
| 2026-12-02 | Founder 2 Dec (ZYRA Claude chat, clickable) "Unread gold, other two grey (Recommended)": Filters current-choice captions grey | **Spec V10** (`RECORD/FILTERS_SPEC_CURRENT_VERSION_V10.md`): DR-ZYRA-441, DR-ZYRA-445 written into the body. V9 in `ARCHIVE/FILTERS_SPEC_2026-12-02_V9.md` |
