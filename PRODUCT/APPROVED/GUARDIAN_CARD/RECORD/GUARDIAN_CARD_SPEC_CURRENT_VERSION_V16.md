---
id: DOC-ZYRA-0580
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 19 - Seeker Guardian tab as Monogram Guardian cards, with Journey access side, the Guardian Basic chat sheet (ZYRA Family routes) and (V3) the Guardian's accept-a-Family-place page
links: [AD-AIOS-115, DR-ZYRA-233, DR-ZYRA-248, DR-ZYRA-252, DR-ZYRA-268, DR-ZYRA-289, DR-ZYRA-291, DOC-ZYRA-0387, DOC-ZYRA-0534, DOC-ZYRA-0576]
owner: ZYRA chat
---

# GUARDIAN CARD — SPEC — V16 (LOCK 19 · LOCKED 31 OCT 2026 · ONE DESIGN WITH THE SEEKERS TAB 1 DEC 2026)

V15 is in `../ARCHIVE/GUARDIAN_CARD_SPEC_2026-12-02_V15.md`. **What changed (V16):** the Founder's 2 Dec choice "No edges, as 13 Nov" (DR-ZYRA-440) is written into §2 and §6: no gold edge on the Main Guardian's card, no dashed edge on the Add card.

V14 is in `../ARCHIVE/GUARDIAN_CARD_SPEC_2026-12-01_V14.md`. **What changed (V15):** this is the one clean rewrite asked for in OA-ZYRA-420. Each rule is stated once, in today's words. The Founder's 1 Dec design review (DV-3, DR-ZYRA-423: the Seeker's Guardian tab and the Guardian's Seekers tab use one card design) is written in; the older layers (front and access sides, the Details · Journey access pills, ‹ ›, the "quiet list", and the V5–V13 notes stacked above the body) are removed. Three "7 days" lines left over from before the 12 Nov change (V12, "change it to 14 days") now read 14 days. The app-wide rules (text sizes, buttons, corners, labels, tabs, sheets) are in the DESIGN_RULES spec (LOCK 52). Founder's words for every version are in `LOCK_RECORD.md`.

Prototype: `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V473.html` (Seeker → Guardian tab). The Guardian's Seekers tab is the GUARDIAN_SEEKERS spec V3 (same card design).

## 1. Purpose and scope
The Seeker's **Guardian tab** main page: one card per Guardian, the invited-Guardian card, the **Add a Guardian** card, the ••• menu sheet, the **Guardian Basic chat sheet** with the ZYRA Family routes, and the two Guardian-side pages that come from it (§8).
**Not in scope:** the Guardian Circle page (LOCK 20); Add a Guardian / Code page (LOCK 9); What Guardians can do (LOCK 3); the Guardian's own app (LOCK 8, GUARDIAN_TABS / GUARDIAN_SEEKERS); any server, store product or price change.

## 2. The page
| Part | Rule |
|---|---|
| Header | Title **Guardian**; on the right two round buttons: the **Guardian Circle chat icon** with the LOCK 17 gold unread badge (opens the Guardian Circle) then **+** (Add a Guardian, LOCK 9). Same header as the Guardian's Seekers tab (DV-3) |
| Dots | LOCK 18, under the title: **one dot per Guardian plus one for the Add card** (DV-3, DESIGN_RULES §9), in card order; the current one is the long gold dot; tapping a dot moves to that card |
| Card order | Main Guardian first, then Additional Guardians (linked date order), then invited Guardians, then the **Add a Guardian** card last |
| Card size | One card filling the space to 16 pt above the tab bar (LOCK 24). No pills or buttons under the card. The card does not scroll up and down; only when Larger Text makes the content taller than the card may the content inside it scroll, with no bounce. Every Guardian card, the Main Guardian's included, is the same colour with **no gold edge** (DR-ZYRA-440; Founder 13 Nov "Same colour, no gold edge", confirmed 2 Dec "No edges, as 13 Nov") |
| Moving (V9 carousel) | The cards sit side by side in one horizontal track, **24 pt apart** (neighbours off-screen at rest). While dragging, the current card and its neighbour move **together with the finger**, so the next (or previous) card slides into view — never an empty area. Released past about 60 pt (or a quick flick), the track settles on the neighbour (~0.24 s, ease-out); a short drag springs back. Resistance at the first / last card. Taps on the card's left / right edge and dot taps animate the same track. A swipe starting on a chip never toggles it. Reduce Motion: instant change. A horizontal PageView-style controller (viewport fraction 1, 24 pt page gap). No ‹ › arrows (DESIGN_RULES §7) |
| Tab bar | Unchanged (LOCK 6), Guardian tab selected |

## 3. The Guardian card (DV-3 — the same design as the Seekers tab card)
| Part | Rule |
|---|---|
| ••• | Top right of the card (not on an invited card). Opens the ••• menu sheet (§4) |
| Badge | Round, **112** (shrinks to 60 at least on short screens), the Guardian's first initial 44 weight 200 (Guardians have no photos). **Guardian One:** 1.5 pt gold ring `rgba(169,121,46,.75)`, gold initial `#A9792E`. **Guardian Basic** (and not joined yet): ivory fill `#FBF7F0`, thin border `rgba(62,46,30,.08)`, muted initial `#6E6257`. Invited: the badge at 55 % opacity |
| Name | Full name, 28 light, 10 pt under the badge |
| ONE tag | Below the name when the Guardian is on Guardian One (PROFILES_DETAILS_CARD spec) |
| Status line | Caps 11, letter gap 1: **YOUR MAIN GUARDIAN** in gold `#845F24` · **YOUR ADDITIONAL GUARDIAN** in grey `#6E6257` · invited: **INVITATION SENT** / **INVITATION EXPIRED** (grey) |
| Tiles | **RELATIONSHIP · LINKED** side by side (invited: **RELATIONSHIP · STATUS**, "Waiting for <name>" / "Expired <date>"), then **MEMBERSHIP** full width ("Guardian One", "Guardian Basic", "Guardian One · Family place", invited: "Not joined yet"). Ivory `rgba(250,245,236,.85)`, radius 16, shadow `0 4px 14px rgba(62,46,30,.06)`, label 11 caps `#6E6257`, value 14 `#2B2420` |
| JOURNEY ACCESS | Grey label, then one row per Journey: the other person's photo · first name · "Stage <n> of 8" + stage name · a thin gold progress bar (stage / 8) · **View** and **Chat** chips on the right (on = gold outline, light gold fill, `#845F24` label with ✓; off = muted outline). Defaults: View on; Chat on for the Main Guardian, off for the others. Turning View off turns Chat off. **Guardian Basic:** Chat is a dashed chip with a lock that opens the Guardian Basic sheet (§7) |
| Free places | After the Journeys: dashed gold "+" circle, **"<n> free Journey place(s)"**, small "<name>'s access is set when a Journey begins". 14 pt between the circle (or a Journey photo) and the text (V13). Seeker One has 3 places, Seeker Basic 1. Rows never leave an empty band in the card at 1, 2 or 3 places |
| Past Journey summaries | Last row. **Main Guardian:** "Always shared" in gold, no switch (PF-12, "main gurdian should cos main gurdian cant be blocked"). **Additional Guardians:** a switch, per Guardian, default **off** (DR-ZYRA-233; LOCK 3 V2 §3b). No (i) on the row — the explanation is in Help & Support → FAQs → Guardians (HELP_FAQ spec) |
| Not on the card | No Guardian Circle row (the header chat icon is the way in, DV-3); no Remove / Make Main buttons (they are in the ••• sheet) |

## 4. The ••• menu sheet (V8, PF-24)
A **full-screen bottom sheet** like the other sheets (DESIGN_RULES §8): the whole screen dims (scrim `rgba(30,22,16,.38)`, tab bar included), sheet `#F7F2EA`, top corners 26, soft shadow, grab handle; in the Circle-sheet style (GUARDIAN_CIRCLE spec, ••• sheet design B): the Guardian's round initial avatar 64 (white initial `#FFFFFF` on its gradient); name 22 light; caps "<ROLE> · <RELATION>" (Main Guardian gold, others muted). **One ivory card** with two icon rows (chevron on each): gold shield **"Remove as Main Guardian"** / "You choose who takes over" (on the Main Guardian) or **"Make Main Guardian"** / "<Name> walks every Journey with you" (on the others); red person-remove icon **"Remove <Name>"** (red `#AC453E`) / "They leave your Guardian Circle". **Cancel** = default button. Tap outside closes. The card shows no outline, corners or scrim of its own while the sheet is open. Each row opens the existing confirm sheet (LOCK 28). Masters k23, k24 (they draw the initial grey; the white initial is the one allowed difference, QUESTIONS 250).

## 5. The invited Guardian card (V10, V12)
Same top and tiles as §3 (no •••; status INVITATION SENT / INVITATION EXPIRED). Instead of Journey access, one dashed box:
| State | Rule |
|---|---|
| **Waiting** | Mail icon, "Waiting for <name> to accept", "Invitation sent <date>. <name> has until <date> to accept in their app. Access starts once they accept.", small muted **Cancel invitation** (confirm). **No resend button while waiting** |
| **Expired** (14 days passed) | "!" icon, "The invitation has expired", "<name> didn't accept within 14 days (ended <date>). Send it again — no code needed.", full-width **Send again** → resends the same invitation at once (no code, no QR, no Add a Guardian page), toast "Invitation sent again to <name>. He has until <date>.", the card returns to Waiting with new dates |
| Preview only | A demo button that makes the 14 days pass; never outside the Founder preview |

## 6. How many Guardians, and the Add card (V7, V13)
| Item | Rule |
|---|---|
| Limit | Every Seeker: **up to 10 Guardians** (Main included). A Guardian supports at most 10 Seekers (unchanged) |
| Seeker One | Any mix of **Guardian Basic** and **Guardian One** |
| Seeker Basic | At most **1 Guardian on Guardian Basic**; every other Guardian (up to 10 in total) must be on **Guardian One** — paid by the Guardian, or by the Seeker's ZYRA Family place. Or the Seeker upgrades to Seeker One |
| Seeker Basic Add card | Replaces "Add more Guardians" (lock). Plus icon · **Add a Guardian** · "<n> of 10 Guardians. One Guardian can be on Guardian Basic; the rest need Guardian One." (when the Basic place is used: "Your Guardian Basic place is used, so new Guardians need Guardian One.") · two small boxes: **Free / Used** "Guardian Basic place" and **<n>** "Guardian One places" · link **Seeker One: any 10 Guardians ›** (→ existing upgrade page) |
| Guardian side | What a second Guardian sees when the Seeker Basic's Guardian Basic place is already used: §8.1 |
| Add card (layout) | A card the same size and colour as a Guardian card, with **no gold edge and no dashed edge** (DR-ZYRA-440); content centred: the **104 pt round + button** (ivory fill, 1.5 pt gold outline, soft shadow, gold plus 40 pt stroke 1.6, pressed scale 0.96; opens Add a Guardian, LOCK 9; accessibility label "Add a Guardian") · **Add a Guardian** 24 light · Seeker One: "Share your ZYRA Code, or scan theirs. You choose who joins."; Seeker Basic: the text, boxes and link above. It has its own dot (§2). The same add card as the Seekers tab's Invite card; only the + circle keeps its gold outline. No pill under it — also when there are no Guardians yet |

## 7. Guardian Basic chat sheet
Bottom sheet over a dimmed page (`rgba(30,22,16,.38)`; tap outside closes), ivory `#F7F2EA`, radius 26 at the top, grab handle.

### 7.1 First step — depends on the Seeker's ZYRA Family
| Family state | Third row (plus icon) | Gold button | Master |
|---|---|---|---|
| No Family | **Pay for <Name> with ZYRA Family** — "Put your membership and <Name>'s Guardian One in one monthly plan. You'll see the price first." | **See the price** → §7.2 | k09 |
| Family with a free Guardian place | **Give <Name> your free Guardian place** — "Your ZYRA Family has a Guardian One place free. It costs you nothing more." | **Give <Name> the place** → §7.3 directly | k11 |
| Family with no free Guardian place | **Add a Guardian place for <Name>** — "Your ZYRA Family has no free Guardian place. You'll see the new price first." | **Add a place** → §7.2 | k12 |

Always shown: header (monogram 44, "<Name> can view, but not chat", "<Name> is on Guardian Basic"); row 1 eye icon **What <Name> can do now** — "See the Journeys you let them view, follow each stage, and read your Guardian Circle." (V2, LOCK 20); row 2 chat icon **Chat comes with Guardian One** — "With Guardian One, <Name> can also chat in your Journeys when you turn Chat on."; row 4 person icon **Or <Name> upgrades** — "Guardian One is also in Profile → Membership in <Name>'s app."; text button **Not now** closes.

### 7.2 Price step
| Item | Rule | Master |
|---|---|---|
| Title | "Cover <Name> with ZYRA Family" / "Guardian One for <Name>, in your monthly plan" | k10 |
| Lines | **Now ·** current plan and monthly price (muted) · **New ·** ZYRA Family · n places and the new monthly price (gold) | k10, k13 |
| Prices | From the ZYRA Family formula (Pricing V6 §2; server `zyra_family_formula_monthly_pence`). Never hard-coded. Masters show: no Family £29.99 → 2 places £49.98; full Family 2 places £49.98 → 3 places £66.47 | k10, k13 |
| Small print | No Family only: "You keep Seeker One as your own Family place; your current membership is replaced." Always: "Starts today; Apple adjusts this month's charge. <Name> still has to accept." | k10 |
| Buttons | Gold **Continue with Apple** → §7.3; text **Back** → §7.1 | k10 |

### 7.3 Invite sent
| Item | Rule | Master |
|---|---|---|
| Title | "Invite sent to <Name>" / "Guardian One · ZYRA Family place" | k14 |
| Rows | mail icon **<Name> accepts in their app** — "<Name> has 14 days to accept. If they don't, the place stays free for you." · chat icon **Then you choose Chat** — "Once <Name> accepts, the Chat switch opens here. It stays off until you turn it on." | k14 |
| Buttons | Gold **Done**; text **Cancel invite** (withdraws the invite, place stays free, sheet closes) | k14 |
| Card after | The locked Chat chip reads **🔒 Invited**; tapping it reopens §7.3 | k15 |
| After accept | MEMBERSHIP tile "Guardian One · Family place"; Chat becomes a normal chip, **off** | k16 |

## 8. Guardian-side pages that start here

### 8.1 Free Guardian place taken (V11)
| Item | Rule |
|---|---|
| When | A person opens a Guardian invitation from a **Seeker Basic** whose one Guardian Basic place is already used, and this person is not on Guardian One (Guardian Basic, or new and not yet paid). Seeker One invitations never show this |
| Entry | Guardian **My ZYRA → Needs you** item: "Adam asked you to be his Guardian" · "His free Guardian Basic place is already used. You can still join on Guardian One." · gold **View**. A new Guardian coming from the code / QR lands on the same page straight after the invitation is found |
| Page | Full page, back header "Invitation". Gold-ring monogram (Seeker initial, 96) · title **"Adam’s free place is taken"** · gold small caps "GUARDIAN INVITATION". One floating card that **fills the height** (rows share the space, no dead space) with three rows: **Adam is on Seeker Basic** — "One of his Guardians can join on Guardian Basic. That place is already used." · **Join on Guardian One** — "Become Adam’s Guardian now. Chat in his Journeys when he turns it on, plus Connect with Guardian and Introductions." · **Or wait for Adam** — "If Adam moves to Seeker One, his Guardians can join on any plan. Your invitation stays open for 14 days." |
| Buttons | Gold **Join with Guardian One** → the Guardian One upgrade page (LOCK 25; trial line only what the App Store product offers, Q86) and, once paid, the invitation is accepted. **Not now** → back to My ZYRA; the Needs-you item goes; the invitation stays open until it expires (V10) |
| Privacy | Never show who uses the free place (no name, no relationship) |
| Not | No "Let Adam know" button (Founder chose A) |
| Server | Needs the invitation to say "free place used" for this person. If the client cannot tell, file a QUESTIONS row (server work for Fable, OA-ZYRA-317) and do not guess |

### 8.2 The Guardian accepts or declines a ZYRA Family place (V3, Guardian Basic)
Example: Adam gives his father Hassan a Guardian One place (the same page shows for Ibrahim, Omar, or anyone invited).

| Item | Rule | Master |
|---|---|---|
| Where it appears | Guardian **My ZYRA → Needs you**, first: shield icon · **<Seeker> has given you Guardian One** · "A place in <Seeker>'s ZYRA Family. You pay nothing. Choose by <date>." · gold **View** | k20 |
| Page | Header back + title **Guardian One**. Monogram 96 with the Seeker's initial · title **<Seeker> has given you Guardian One** (24 light) · gold small caps **ZYRA FAMILY PLACE** | k21 |
| Card | Four rows (gold icon, title, muted line): **What Guardian One adds** (membership icon) — "Chat in <Seeker>'s Journeys when he turns it on, plus Connect with Guardian and Introductions." · **<Seeker> pays** (payments) — "It's a place in <Seeker>'s ZYRA Family. You pay nothing." · **Your role stays the same** (people) — "You stay <Seeker>'s <relationship> and <Main / Additional> Guardian. Chat stays off until <Seeker> turns it on." · **Choose by <date>** (history) — "If you don't accept, the place stays free for <Seeker>." (date = invite + 14 days) | k21 |
| Buttons | Gold **Accept Guardian One**; text **Decline** | k21 |
| Accept | The Guardian becomes Guardian One; Profile membership row **Guardian One** · "Family place · paid by <Seeker>"; locked tiles open; the Seeker's card shows k16 (Chat chip, off). Uses the existing identity check if the Guardian has not passed it (DR-ZYRA-221) | k22 |
| Decline | Page closes; toast "Declined. The place stays free for <Seeker>."; the Seeker's card returns to Guardian Basic and the place stays free | — |
| Pronoun | Follows the Seeker (he / she) | — |

## 9. Rules carried (all already approved)
| Rule | Source |
|---|---|
| Guardian Basic can view, cannot chat | DR-ZYRA-268 |
| A Seeker may buy Guardian One places in ZYRA Family and give them; up to 10 places in total | DR-ZYRA-291, Pricing V6 §2 |
| The invited person must consent, be verified and match the role; invites and code link requests expire after **14 days** (V12) | Pricing V6 §4 |
| Paying never links anyone, never changes Main, never turns Chat on | Pricing V6 §1, DR-ZYRA-289 |
| A removed member keeps funded access to renewal; that place can't be reused before then | Pricing V6 §4 |
| Owner must hold a place for their own role (why "You keep Seeker One as your own Family place") | Pricing V6 §4 |
| A Guardian who already has Guardian One (own or another Family) is not Basic, so the sheet never shows | Pricing V6 §1 |
| No member counts anywhere | Founder standing rule |

## 10. Build stage
Seeker side and the Guardian's accept page (§8.2), **local preview** like LOCK 8 V2 Connect: the price step reads the real formula; **Continue with Apple**, **Give the place** and **Cancel invite** change local state only — no charge, no server write. Real store products and the Family invite server path are OA-ZYRA-317 items 3 and 7.

## 11. Masters (430 × 932 @3x)
| Master | Covers |
|---|---|
| **dr14** `guardian_tab__main_one_journey`, **dr15** `guardian_tab__main_three_journeys`, **dr16** `guardian_tab__add_card` (`DESIGN_RULES/MASTERS/`, rendered by the ZYRA Claude chat) | The card layout of §2–§6. They replace k01–k08 and k17–k19 for the layout; until they exist the prototype above is the reference and k01–k08, k17–k19 (older two-sided card) are not used for layout (DESIGN_RULES §13) |
| k09–k14 | Guardian Basic chat sheet (§7) |
| k15, k16 | The Chat chip after inviting / after accepting (state only; the card layout is dr14) |
| k20–k22 | Guardian side: Family place Needs-you item, page, Profile (§8.2) |
| k23, k24 | ••• menu sheet (§4) |

## 12. Version history
| Date | Version | Change |
|---|---|---|
| 2026-10-31 | V1 | Founder: "LOCK it" (Monogram card) and "LOCK it in 19" (Basic sheet with ZYRA Family routes, V106) |
| 2026-10-31 | V2 | Basic sheet row 1 adds "and read your Guardian Circle" (LOCK 20, Founder "Read only"); masters k09, k11, k12 re-rendered (V1 pictures in `ARCHIVE/MASTERS_V1/`) |
| 2026-10-31 | V3 | The Guardian accepts or declines a ZYRA Family place — My ZYRA Needs-you item and full page (Founder: "After A · Full page (Recommended)"); masters k20–k22 |
| 2026-10-31 | V3 | Correction after Codex question 5 (line 48): §5 invited card — "Send invitation again" opens Add a Guardian (LOCK 9); the preview seeds the k07 sample. My spec wrongly said "existing resend". No design change |
| 2026-11-12 | V13 | Founder LOCK (21:15): Add card without pill, normal card size, 104 pt round + is the add button (Seeker One and Basic). V12 archived |
| 2026-11-12 | V13 | Same LOCK (21:15–21:16): Journey access rows — 14 pt between the free-place circle / Journey photo and the text; Past Journey summaries row has no (i), the FAQ explains it |
| 2026-11-28 | V13 correction | PF-12: the Main Guardian's Past Journey summaries row is "Always shared", no switch; k01, k17 re-rendered (old in `../ARCHIVE/MASTERS_2026-11-28_PF12/`; prototype V394) |
| 2026-12-01 | V13 correction | PF-24: ••• sheet redesigned in the Circle-sheet style; masters k23, k24 (prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-01_V415.html`; DR-ZYRA-415; built by queue line 157); QUESTIONS 250 on the initial |
| 2026-12-01 | V14 | Both corrections written into §6.0 and §3. No change of meaning |
| 2026-11-11 | V4–V11 (summary) | V4 one dot per Guardian · V5 swipe, two pills · V6 one-page card, quiet list + ••• · V7 10 Guardians per Seeker, Seeker Basic Add card · V8 ••• full-screen sheet, card moves with the swipe · V9 carousel · V10 invited card Waiting / Expired, Send again without a code · V11 free place taken (Guardian side). Founder's words in `LOCK_RECORD.md` |
| 2026-11-12 | V12 | Every invitation and code link request lasts **14 days** (Founder "change it to 14 days", "Both 14 days (Recommended)") |
| 2026-12-02 | V16 | No gold edge on the Main Guardian's card and no dashed edge on the Add card (DR-ZYRA-440); replaces the QUESTIONS 258 (1) answer |
| 2026-12-01 | V15 | **One clean text** (OA-ZYRA-420). The 1 Dec design review (DV-3, DR-ZYRA-423) is written in: badge 112, name 28, ONE tag, status line, tiles, Journey access chips, ••• on the card, the dots include the Add card, header chat icon. The older layers (two-sided card, pills, ‹ ›, quiet list, the V5–V13 notes) are removed. The three "7 days" left over from before V12 now read 14 days. Masters dr14–dr16 replace the card-layout masters |
