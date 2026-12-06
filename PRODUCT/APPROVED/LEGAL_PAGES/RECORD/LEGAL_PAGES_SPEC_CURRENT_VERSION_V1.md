---
id: DOC-ZYRA-LEGALPAGES-V1
type: SPEC
status: CURRENT
feature: LEGAL PAGES
purpose: Spec for LOCK 51 - the in-app page that shows the Privacy policy, Terms of use and How photos are kept safe
owner: ZYRA chat
---

# LEGAL PAGES — SPEC — V1 (LOCKED 25 NOV 2026)

## Purpose
Replace the short pop-ups on the legal rows with one in-app reader. Founder (via Fable, clickable) "Design the page, wording stays parked (Recommended)"; Founder 25 Nov (Claude chat, clickable) **"Lock and queue (Recommended)"**. Prototype V365, fixed copy `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-24_V365.html`.

**Wording is not part of this LOCK.** The text in the prototype and masters is short sample text. The real wording is written later (legal work, after the app is done) and is loaded into this same page.

## 1. Where it opens (universal)
- Settings → Privacy & data → READ: Privacy policy · Terms of use · How photos are kept safe (lg00).
- Every "Terms of use" / "Privacy policy" link under a purchase button: Membership / plans pages (Seeker and Guardian), Guardian "Before you pay", sign-up plan step.
- Same page for Seekers, Guardians and sign-up. Leaving: iOS swipe back (no on-screen Back, no tab bar on this page).

## 2. The page (lg01–lg06)
| Part | Design |
|---|---|
| Title | Page name (28 pt light, wraps evenly); under it "Last updated <date>" |
| Section chips | One row of chips under the title that stays in place while the text scrolls: a list button, then "1 · <short name>", "2 · …". The chip of the section being read is gold-outlined and slides into view as you read; tapping a chip scrolls to that section |
| All sections | The list button opens a sheet "ON THIS PAGE · N SECTIONS" with every full heading, numbered; tapping one closes the sheet and jumps there (lg02) |
| In short | Privacy and Terms: a card "IN SHORT" with 4 gold-tick points. How photos are kept safe: one lead line instead (lg06) |
| Sections | Gold number + heading (16.5 pt), body 14.5 pt, line height 1.6, indented under the heading |
| End | READ NEXT card: the other two pages + "Questions? Contact support" (opens Contact support; on sign-up the signed-out support form); then "Also on the web at zyraconnect.app/privacy · /terms · /photo-safety" (DR-ZYRA-369) (lg04) |

Section counts follow the legal drafts' headings when built (now Privacy 18, Terms 15, Photos 6); the page takes any number.

## 3. Rules
- Works at 375 pt wide and with Larger Text (headings, chips and sheet rows wrap or scroll; nothing cut off; whole words).
- Colours = the light Settings sub-pages (LOCK 14); no hearts; no on-screen Back.
- Text comes from one source per page so the wording can change without a redesign.

## 4. Masters (430 × 932 @3x, `LEGAL_PAGES/MASTERS/`)
lg00_privacy_data__rows · lg01_privacy__top · lg02_privacy__all_sections · lg03_privacy__jumped_to_section · lg04_privacy__end_read_next · lg05_terms__top · lg06_photos__top. (The page looks the same for Guardians and from purchase links.)

## 5. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-25 | First version (LOCK 51) |
