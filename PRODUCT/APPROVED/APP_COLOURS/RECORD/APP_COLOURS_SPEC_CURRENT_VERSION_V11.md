---
id: DOC-ZYRA-0578
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 14 - ZYRA app colours: Ivory, gold and warm neutrals, no purple; matching app icon and splash; no member colour choice
links: [DR-ZYRA-276, AD-AIOS-115, DOC-ZYRA-0338, DOC-ZYRA-0535]
owner: ZYRA chat
---

# APP COLOURS — SPEC — V11 (LOCKED 10 NOV 2026, APPEARANCE PAGE REMOVED 11 NOV, NO DARKER FILLS 11 NOV, CLEARER TEXT 22 NOV)

V10 is in `../ARCHIVE/APP_COLOURS_SPEC_2026-12-01_V10.md`. **What changed (V11):** the Founder's decisions in the 1 Dec design review (DV-25 one grey and four edges; DR-ZYRA-436, DESIGN_RULES §4b) are written into the sections below, and the sentences they replaced are removed. The app-wide rules (text sizes, buttons, corners, labels, tabs, sheets) are in the DESIGN_RULES spec (LOCK 52).

**V11 correction 1 (1 Dec, QUESTIONS 257; no design change):** the default and disabled button edges and shadow now read as DESIGN_RULES §4b and prototype V476 (Gold edge `.7`, Soft gold edge `.35`, Card shadow `0 6px 18px rgba(62,46,30,.06)`; the older values had been left in); the Scroll to begin example no longer names the retired `#4F443A`.

V9 is in `../ARCHIVE/APP_COLOURS_SPEC_2026-12-01_V9.md`. **What changed (V10):** nothing in the design. The corrections of 28 Nov (PF-17, no solid gold buttons) and 1 Dec (QUESTIONS 249, disabled button) are written into the sections below and the sentences they overruled are removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is now stated once.

**V9 (22 Nov 2026, Founder in the design-100% pass, clickable "B · Clearer text (Recommended)", OA-ZYRA-371 / audit F-15):** see "Clearer text (V9)" below. V8 is in `../ARCHIVE/APP_COLOURS_SPEC_2026-11-22_V8.md`.
**V9 correction (22 Nov, after Codex preflight, QUESTIONS 177; no design change):** small green text `#326B4C` (`#3D7D5A` measured 3.96 / 4.13 : 1 on `#EEE6D8` / `#F1EBDF`); 4.5 : 1 for all text under 24 pt at any weight (the bold 18.66 pt exception is removed); reference prototype V302. Applies the Founder's Decision 4 ("every small text 4.5 : 1").

**V9 correction 6 (24 Nov, QUESTIONS 208):** Flutter shadow values written out (row Shadow in Flutter); no design change.

**V9 correction 5 (23 Nov, QUESTIONS 193–195):** espresso last step, stacked comparison table, walkthrough cue (rows Real background, Label fit, Exempt); prototype V326.

**V9 correction 4 (23 Nov, Founder clickable "Small-screen check (Recommended)"):** every prototype state checked at 375 × 667 and 430 × 932, text scale 1.0 and 1.3; row Small-screen fit below; prototype V325; brief `../BRIEFS/FIX_BRIEF_2026-11-23_SMALL_SCREEN_FIT.md` (queue line 141).

**V9 correction 3 (23 Nov, after Codex line 126 rebuild, QUESTIONS 188–192):** danger dark fallback, Text on espresso, Text on photos fade, whole-word fact tiles, modal dim exempt (rows below); photo fade shown in prototype V324.

**V9 correction 2 (23 Nov, after Codex preflight, QUESTIONS 179–182; no design change):** label-fit and contrast-fallback rules added to "Clearer text (V9)" below (rows Label fit, Real background, Faded states, Exempt, Test scope); reference prototype V307.

**V8 (11 Nov 21:48, Founder iPhone screenshot of Settings with grey-brown cards):** "Remove this darker colour everywhere it is in app" → prototype V185 → clickable **"LOCK it app-wide (Recommended)"**. **No surface may be darker than the background.** The row "Other white overlays" below is replaced: cards, tiles, list cards (Settings, Profile, every page), search boxes, inputs, code boxes, the selected segment / tab pill, icon circles, quiet buttons ("Keep …", "Cancel") and Basic monogram fills use the **ivory floating fill** (`#FBF7F0` or `rgba(250,245,236,.85)`) with the soft floating shadow where they must stand out; a selected segment = ivory fill + gold border + soft shadow. Darker tints (`rgba(62,46,30,a)`) are allowed **only** for: thin dividers, the dim layer behind sheets, grab handles, slider / progress tracks and inactive page dots. V7 is in `../ARCHIVE/APP_COLOURS_SPEC_2026-11-11_V7.md`.

**V7 (11 Nov):** the Appearance & haptics page no longer exists (LOCK 21 V2); the two rows below that described it are updated. Nothing else changes. V6 is in `../ARCHIVE/APP_COLOURS_SPEC_2026-11-11_V6.md`.

V1 is in `../ARCHIVE/APP_COLOURS_SPEC_2026-10-30_V1.md` (masters in `../ARCHIVE/MASTERS_V1/`). **What changed (V2):** the **floating
look** — surfaces are ivory like the background and separated by a soft warm shadow instead of white boxes (Founder 30 Oct:
"lets see how this looks with it loking similiar to background so it looks floating", "do it for everything thats white and
seperated in colour" → "LOCK it").

**Ivory · no purple** replaces Midnight Plum everywhere in the planned app — Seeker and Guardian, One and Basic, every tab and
page, sheets, the app icon, the iPhone launch screen and the app splash. **Layouts do not change; only colours.** Every
earlier LOCK master (LOCK 2–13) shows the old Plum colours: build those layouts as locked and apply this colour table to them.

Masters (430 × 932 @3x, prototype **V82**; c11–c13 unchanged from V79) in `../MASTERS/`: c01 profiles · c02 journey_tab · c03 my_zyra · c04 guardian_tab ·
c05 profile_tab · c06 filters_where · c07 requests_opened · c08 add_guardian_found · c09 guardian_my_zyra · c10 guardian_network;
c11 app_icon_1024 (colour reference) · c12 splash · c13 iphone_launch; **c14 traffic_light_dots (V3, prototype V86)**.
**V4 (31 Oct, prototype V94):** gold-button fill changed for readability; c08 and c14 re-rendered (V3 pictures in `../ARCHIVE/MASTERS_V3/`).
**V6 (10 Nov, prototype V144):** small danger text deepened to `#AC453E` for readability (was `#B84A42`, 4.1 : 1; Founder clickable "Deeper red #AC453E (Recommended)", QUESTIONS row 21). No masters re-rendered (charter rule 13): the prototype is the reference; masters keep their V5 pictures. V5 is in `../ARCHIVE/APP_COLOURS_SPEC_2026-11-10_V5.md`.
**V5 (31 Oct, prototype V97):** small gold text deepened for readability; c01, c02, c05–c10 re-rendered (V4 pictures in `../ARCHIVE/MASTERS_V4/`). c03 still shows the old My ZYRA layout (replaced by LOCK 15) — use it for surfaces only; its small gold text follows this table.

## Colour table (old → new)

| Role | Old (Plum) | New (Ivory) |
|---|---|---|
| App background | gradient `#30203F → #160E20` | gradient `#FBF7F0 → #EEE6D8` (170°, top-left to bottom-right) |
| Primary text | `#FFFFFF` / `#F3EDF7` | `#2B2420` (espresso) |
| Secondary text | `#D8CDE3`, `#CDBFD9` | `#6E6257` |
| Strong secondary text | `#E2D8EA`, `#DDD3E6` | `#6E6257` — one grey for all secondary text (DV-25; the separate `#4F443A` is retired) |
| Icons / quiet text | `#CFC3DC` | `#7A6E62` |
| Muted / hints | `#B7A9C6`, `#A99CB7`, `#9D92A9` | `#6E6257` (DV-25; `#857868` / `#867A6E` are retired) |
| Gold accent (eyebrows, links, active underline, outlines, sliders, checks) | `#E8C98A`, `rgba(232,201,138,a)` | `#A9792E`, `rgba(169,121,46,a)` |
| **Small gold text (V5)** — any gold-coloured text below large size (smaller than 24 pt regular / 18.66 pt bold): eyebrows ("NEEDS YOU", "NEW ACTIVITY"), links ("View request →", "Change ›", "Clear"), status words ("Journey request", "1 new"), gold pill outlines' labels such as "Request sent" | `#E8C98A` | **`#845F24`** (≥ 4.65 : 1 on every Ivory background; `#A9792E` measured 3.1–3.6 : 1, failed). One token, e.g. `ZyraColors.goldText` |
| **Gold fills with text (V4)** — NEW badges and small gold pills with text only. **Not buttons:** no button is a gold fill (see Buttons below) | fill `#E8C98A`, text `#241A2F` | fill **`#C08A3A`**, text `#2B2420` (contrast 5.0 : 1; was `#A9792E` = 3.97 : 1, failed). The accent gold `#A9792E` stays for icons, lines, outlines, sliders, dots and the active underline |
| Glass cards, tiles, pills, tab bar | `rgba(255,255,255,.07)` | `rgba(250,245,236,.85)` — ivory like the background (**floating**, see below); tab bar solid `#F1EBDF` |
| Borders | `rgba(255,255,255,.14)` | Four edges only (DV-25): Soft `rgba(62,46,30,.06)` (almost invisible, the default) · Firm `rgba(62,46,30,.16)` · Soft gold `rgba(169,121,46,.35)` · Gold `rgba(169,121,46,.7)` |
| Dividers | `rgba(255,255,255,.12)` | `rgba(62,46,30,.10)` |
| Other white overlays (segment fills, quiet backgrounds) — **replaced by V8** | `rgba(255,255,255,a)` | **V8: ivory `#FBF7F0` + soft shadow** (darker tint only for dividers, dim layer, handles, tracks, inactive dots) |
| Solid card / details surfaces | `#2A1F36`, `#3A2A4A`, `#2C1F3B` | `#F4EEE4` |
| Lower card / sheet surfaces | `#2B2035`, `#1B1226`, `#1A1126` | `#F1EBDF`, `#F3EDE2`, `#F1EBDF` |
| Danger (End Journey, Remove, Decline accents) | `#E07B76` | `#B84A42` for icons, outlines and large text; **small danger text `#AC453E` (V6)** |
| **Traffic-light dots (V3)** — Prefer / No preference / Not for me (Green / Yellow / Red editor, partner-preference questions, Meaning card) | green `#84D0A8` (`positiveGreen`), gold `#E8C98A`, red `#E18A91` (`negativeRed`) | green `#4E9A72`, gold `#A9792E`, red `#B84A42`; selected button fill = the dot colour at 14% with a border at 82%; selected label `#2B2420` (was white) — c14 |
| Sample avatar tints | plum/lilac tones | warm sand tones (`#9C8A72`, `#6B5B49`, `#857560`) |
| Text on photos (Profiles photo pages, Journey card) | white on dark fade | white on the dark fade; **Q190:** from the photo bottom to 8 pt above the first text line the fade is at least 70 % dark, then fades to clear over the next 30 % of the card (prototype V324; fixed copy ARCHIVE V324) |
| System keyboard, iPhone prompts | — | system default |

## Floating look (V2)

| Item | Rule |
|---|---|
| What floats | Every separate surface: cards, tiles, list rows in cards, pills, segmented controls, tabs, chips, buttons, search boxes, the request pill, the Profiles card, Filters cards, Journey cards, code boxes, sheets' option cards, the tab bar and the Profiles ••• bar |
| Shadow | `0 10px 24px rgba(62,46,30,.12), 0 2px 6px rgba(62,46,30,.07)`; tab bar `0 12px 28px rgba(62,46,30,.16), 0 3px 8px rgba(62,46,30,.08)`; default buttons the Card shadow `0 6px 18px rgba(62,46,30,.06)` (DESIGN_RULES §4b). Nested boxes inside a floating box get no second shadow |
| Shadow in Flutter (Q208, 24 Nov) | The numbers above are **CSS** values (blur = 2 × standard deviation). Flutter's `BoxShadow.blurRadius` is converted with `sigma = 0.57735 × r + 0.5`, so the same look needs: cards `BoxShadow(color: Color(0x1F3E2E1E), offset: Offset(0, 10), blurRadius: 19.92)` + `BoxShadow(color: Color(0x123E2E1E), offset: Offset(0, 2), blurRadius: 4.33)`; tab bar `BoxShadow(color: Color(0x293E2E1E), offset: Offset(0, 12), blurRadius: 23.38)` + `BoxShadow(color: Color(0x143E2E1E), offset: Offset(0, 3), blurRadius: 6.06)`; gold buttons `BoxShadow(color: Color(0x40A9792E), offset: Offset(0, 8), blurRadius: 14.72)`. Spread 0. Colours and offsets unchanged. A **hard grey band** is not a value problem: it means the shadow is clipped (a clip, a scroll view or a parent with no room) — draw it on an unclipped layer and pad the scroll area (row below). **Captures (Q209):** Flutter widget tests switch shadows off by default (`debugDisableShadows`), which paints each shadow as a flat block with no blur. Every capture compared with a master turns real shadows on first (set `debugDisableShadows = false`, repaint, capture, restore) |
| No cut-off shadows | Scrolling page areas must leave room for the shadow on both sides (pad the scroll area, not the content) so no shadow ends in a hard line — check every page |
| Kept | Gold borders and outlines (Profiles card, opened request, selected tab underline), the thin dividers (`rgba(62,46,30,.10)`) and the camera frame (`rgba(62,46,30,.55)`) |

**No purple anywhere** — no plum, lilac or lavender tints in text, borders, surfaces or avatars.

## Icon, launch and splash

| Asset | New |
|---|---|
| App icon (`AppIcon.appiconset`, and Android adaptive foreground) | Same design as today's icon (ZYRA wordmark + gold line with its glow) on the ivory gradient; wordmark and line `#A9792E`. Re-generate from today's icon source with only the colours changed (c11 is a colour reference — keep today's wordmark lettering) |
| iPhone launch screen (`LaunchBackground` + `LaunchImage`, `splash_logo.png`) | Background `#FBF7F0`; ZYRA logo in `#A9792E` (today's white logo would vanish) — c13 |
| App splash screen | Ivory gradient; ZYRA `#A9792E`; "Connecting Through Trust" `#6E6257`; gold line `#A9792E` — c12 |

## Member choice removed (Founder 30 Oct: "Ivory only")

| Item | Rule |
|---|---|
| Background picker | (V7: the whole Appearance & haptics page is removed, LOCK 21 V2.) The **Background** choice (Midnight Plum, Royal Blue, Rose Pink, Deep Emerald, Sapphire Night, Desert Rose, Warm Cocoa, Charcoal Gold, Midnight blue) is **removed**. Everyone sees Ivory. Saved palette preferences are ignored (no member data deleted) |
| Rest of Appearance & haptics (V7) | Page removed (LOCK 21 V2). Gold accents off for everyone; haptics move to Settings → Haptics |
| Developer palettes | Unused palette values and their code go (moved to `~/_to_delete/`), together with the developer toggle removal (queue line 35) |

## Clearer text (V9) — app-wide rule
| Rule | Detail |
|---|---|
| Contrast | **Every piece of text under 24 pt reaches 4.5 : 1 against what is actually behind it, whatever its weight**; text 24 pt and larger 3 : 1. Measured on the real background, including cards, pills and the darkest end of the page gradient (`#EEE6D8`). (Corrected 22 Nov, QUESTIONS 177: no bold 18.66 pt exception — matches the brief and the Founder's "every small text".) |
| Replacements for small text | Journey gold `#A9792E` and bright gold `#C08A3A` used as small text → `#845F24` · green `#4E9A72` (and `#3D7D5A`) small text → **`#326B4C`** (5.07 : 1 on `#EEE6D8`, 5.29 : 1 on `#F1EBDF`; `#3D7D5A` failed at 3.96 / 4.13, QUESTIONS 177) · muted / quiet greys below 4.5 → `#6E6257` · faded labels (45 % strength) → full `#6E6257` · light text on a gold fill → `#2B2420` |
| Weight | No text below regular (400) under 16 pt; thin (300) stays only for 16 pt and larger |
| Label fit (Q179–181) | Quick-access tile labels: letter spacing 0 (also the 11 pt stage line and chips). At text scale 1.0 a label may scale down to fit, minimum 10 pt; never shrink against the member's larger-text setting. A word is never split except at a hyphenated syllable when one word is wider than the line ("Intro-" / "ductions"). Labels wrap at word boundaries onto **as many lines as they need** (Q183: e.g. `Connect / with / Guar- / dian` at 375 pt, 1.3×); where they need more than 2, that row of tiles grows taller together (width, shape, padding, icon unchanged). **Fact tiles (Q191):** profile fact labels and values wrap at word boundaries and are never split or hyphenated; if one word is wider than its half-width tile, that tile takes the full row. **Comparison tables (Q194):** if a word in a plan cell is wider than its column, the whole table switches to stacked rows — feature label full width, then Basic and One values in two equal columns beneath; at 430 pt, 1.0 the 46 / 27 / 27 table is unchanged. At 430 pt and text scale 1.0 every tile stays exactly as its master |
| Real background (Q182 a) | Measure reading text on what is really behind it (tints, shadows, gradients blended). If the named ink fails 4.5 : 1 there, step to the darker ink: `#6E6257` → `#2B2420` (DV-25: no grey in between); gold text `#845F24` → `#5C4319`. E.g. stage caption on `#DCC8A8` → `#5C4319` (5.66); Scroll to begin on `#E1D8CA` → `#2B2420` (10.8). Small danger text `#AC453E` → danger dark `#7A2E29` (Q188). **Last step (Q193):** on light and tinted backgrounds every ladder ends at espresso `#2B2420` (e.g. Journey ribbons: 6.40 on `#C4A36E`). Backgrounds and tokens unchanged |
| Faded states (Q182 b) | Text never sits under parent opacity below 1. Inactive/faded states (Not sent, Awaiting Salam) use full-opacity `#6E6257` text; the faded look stays on icons, borders and fills **Animation exception (Q187):** short entrance/exit/feedback fades (≈ 0.6 s or a looping cue) may pass text through partial opacity if they come to rest at full opacity; tests measure settled frames; reduced motion shows text at full strength at once. |
| Text on espresso (Q189) | Small reading text on espresso bars, buttons and dark sheets uses ivory `#FBF7F0` (14.3 : 1), never gold |
| Small-screen fit (23 Nov) | Reading text is never cut with "…" (only one-line email previews in a list may be); names and the Guardian card stage line wrap at word boundaries. Guardian card access rows: `Stage n of 8` / stage name on two lines; below 400 pt wide View and Chat stack. Quick-access tiles: four equal columns, a long word never widens its tile. Buttons that don't fit wrap onto a second line, never off screen. Reference codes never break at their hyphen. "No sound" badge white on espresso 78 %. Gold-fill buttons on photo cards use espresso text |
| Provider marks (Q186) | The Google "G" (and Apple logo) on a dark espresso sign-in button use the button label ink, ivory `#FBF7F0`, never gold |
| Initials (Q182 c) | Avatar initials are large text (3 : 1): initials on gold fills use espresso `#2B2420` (6.0 : 1 on `#C09D66`) |
| Exempt (Q182 c, Q192) | Only content behind the walkthrough's dim layer (the lit item and coach note are tested), content behind an ordinary modal dim layer while the sheet, dialog or menu is open (the sheet itself is tested), and text inside scroll-edge fade bands. **Walkthrough tap / swipe cue (Q195):** a looping cue under the animation exception — the lit text is measured with the cue hidden; with Reduce Motion on the cue is not drawn (prototype V326) |
| Test scope (Q182 d) | Every text node outside the exemptions, Seeker and Guardian planned-app screens, at 430 × 932 and 375 × 667, text scale 1.0 and 1.3 |
| Unchanged | Large titles, icons, outlines, shapes, gold fills, dark/gold backgrounds keep their colours |
| Proof | An automatic contrast check over every planned-app screen in the preview (Seeker and Guardian), failing on any small text under 4.5 : 1 |
Reference: prototype V307, fixed archived copy (`BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V307.html`, Q185), which applies this on every page. Check values: gold `#845F24` 4.65, secondary `#6E6257` 4.78, danger `#AC453E` 4.61, green `#326B4C` 5.07 — all on `#EEE6D8`.

## Buttons (28 Nov, PF-17 · disabled state 1 Dec, QUESTIONS 249)
Founder 28 Nov, on the Profiles "Request a Journey / Request sent" button: "also i noties some button are gold but this should be defult colour so check wholee app and change any gold to this style pelase" → clickable **"All buttons outline"**.

| Item | Rule |
|---|---|
| No solid gold buttons | **Anywhere in the app.** Every action that was a gold fill (Continue, Open Journey, Send request, Introduce, View request, Connect with Guardian, Reopen review, upgrade and sheet actions, and the rest) uses the **default button** |
| Default button | Fill `#FBF7F0`, 1 pt Gold edge `rgba(169,121,46,.7)`, text `#2B2420` regular, Card shadow `0 6px 18px rgba(62,46,30,.06)` (Flutter `BoxShadow(color: Color(0x0F3E2E1E), offset: Offset(0, 6), blurRadius: 14.72)`; DESIGN_RULES §4b); same height and radius as the old gold button |
| Disabled default button | Only the **surface and border** fade: fill `rgba(251,247,240,.5)`, Soft gold edge `rgba(169,121,46,.35)`, no shadow. The **label stays full-opacity `#2B2420`** (at least 4.5 : 1; the Faded states rule, Q182 b) |
| Selected / sent state | "Request sent", "Introduced ✓" keep their gold text + gold border |
| Masters | A master that still shows a solid gold button differs from the build only in that button; this spec wins. Masters are re-rendered when each page is next touched |

Where another spec says "gold button" or "gold **<action>**", read the default button. Prototype references: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-28_V399.html`, `ZYRA_PROTOTYPE_2026-12-01_V407.html`.

## Accessibility

Body text `#2B2420` and secondary `#6E6257` meet WCAG AA on the ivory background; gold `#A9792E` is used for large text,
icons, outlines and large text; small gold text uses `#845F24` (V5). Small danger text uses `#AC453E` (4.6 : 1, V6); `#B84A42` stays for icons, outlines, traffic-light dots and large text. Gold fills that carry text use `#C08A3A` with `#2B2420` text (5.0 : 1, V4). Check every screen with Larger Text and
Increase Contrast.
