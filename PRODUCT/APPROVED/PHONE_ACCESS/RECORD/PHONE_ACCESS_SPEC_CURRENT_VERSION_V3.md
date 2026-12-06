---
id: DOC-ZYRA-0526
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Spec for LOCK 12 - Phone access page
links: [DOC-ZYRA-0287, DOC-ZYRA-0375]
owner: ZYRA chat
---

# PHONE ACCESS — SPEC — V3 (LOCKED 30 OCT 2026)

V2 is in `../ARCHIVE/PHONE_ACCESS_SPEC_2026-12-01_V2.md`. **What changed (V3):** nothing in the design. The corrections of 24 Nov (Face ID wording, masters refreshed) are written into the sections below and the sentences they overruled are removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is now stated once.

Masters (430 × 932 @3x), both in Ivory: `../MASTERS/settings__phone_access_row.png` (re-rendered 24 Nov from prototype V356; old in `../ARCHIVE/MASTERS_2026-11-24_REFRESH/`) and `phone_access__normal.png` (re-rendered 24 Nov from prototype V354; old in `../ARCHIVE/MASTERS_2026-11-24_FACEID/`). Colours follow LOCK 14 (APP_COLOURS spec).

**V2 changes (after Codex preflight 30 Oct, LOCK12-PREFLIGHT-01/02):** no ZYRA explain sheets on this page; one Location wording.

| Item | Rule |
|---|---|
| Where | Settings → PRIVACY, third row after Pause My Profile and Hidden Profiles: **Phone access** with a NEW tag until first opened (Seeker and Guardian) |
| Page | Title "Phone access"; "What ZYRA can use on this phone."; one glass card of rows: icon, name, why, and a status pill (gold when allowed) |
| Rows | **Location** — "Distance in Filters. Only your approximate area is used — never shown to anyone." · **Notifications** — "Requests, Journey and Guardian updates." · **Photos** — "Choosing your profile photos. ZYRA only sees the ones you pick." · **Camera** — "Scanning ZYRA Codes, taking photos and the identity check." · **Face ID** — "Unlocking ZYRA and confirming it’s you before important account changes." |
| Status | Read from the phone each time the page opens: Location "While using" / "Off"; Notifications "Allowed" / "Off"; Photos "Selected photos" / "All photos" / "Off"; Camera "Allowed" / "Off" / "Ask first"; Face ID "On" / "Off" (follows App lock) |
| Tap a row | **Not yet asked → the iPhone prompt straight away (no ZYRA explain sheet — the row is the explanation).** Asked before → opens iPhone Settings → ZYRA. Applies to all five rows (Face ID: the iPhone Face ID prompt) |
| Footer | "Your phone decides these. Tap one to change it in your phone's Settings. ZYRA asks for each one only when you first need it." |
| Never ask for | Contacts, microphone, tracking (App Tracking Transparency), "Always" location |
| Purpose strings (`Info.plist`, exact) | `NSLocationWhenInUseUsageDescription` — **unchanged** (LOCK 11, already built): "Your approximate area is used to measure distance in Filters. It is never shown to anyone." · `NSCameraUsageDescription` — "Scanning ZYRA Codes, taking photos and the identity check." · `NSPhotoLibraryUsageDescription` — "Choosing your profile photos. ZYRA only sees the ones you pick." · `NSFaceIDUsageDescription` — "Unlocking ZYRA and confirming it’s you before important account changes." · `NSPhotoLibraryAddUsageDescription` — **unchanged** (not part of this page) · Notifications — no iOS purpose text |

## Change log
| Date | Version | Change |
|---|---|---|
| 2026-10-30 | V2 | No ZYRA explain sheets on this page; one Location wording (after Codex preflight) |
| 2026-11-24 | V2 correction | Face ID wording: LOCK 40 also asks for Face ID before four account actions (delete account, download data, sign out other devices, make Main Guardian), so the Face ID row and `NSFaceIDUsageDescription` read "Unlocking ZYRA and confirming it’s you before important account changes." (Founder 24 Nov, clickable "A"). Built in queue line 134. Both masters re-rendered in Ivory |
| 2026-12-01 | V3 | The correction written into the top of the spec (the Face ID words were already in the table). No change of meaning |
