---
id: DOC-ZYRA-PRIVSEC-V1
type: SPEC
status: CURRENT
feature: PRIVACY AND SECURITY SETTINGS
purpose: Spec for LOCK 40 - Hidden and blocked, App lock, Sign-in & security (devices), Face ID check before sensitive actions, If you're away rule
owner: ZYRA chat
---

# PRIVACY AND SECURITY SETTINGS — SPEC — V1 (LOCKED 23 NOV 2026)

## Purpose
These settings give members control and protection on shared family phones, against a lost phone and against people they've hidden or blocked.

The Founder asked which Telegram-style settings ZYRA should take. Fable's view is in the 23 Nov ZYRA chat note. The Founder then decided on 23 Nov (Claude chat, clickable):

| Decision | What it means |
|---|---|
| Design: Hidden and blocked list, App lock, Face ID before sensitive actions, Signed-in devices | These four are designed here |
| Away rule: "Hide at 6 months, close at 2 years (Recommended)" | §5 |
| "Lock and queue (Recommended)" | Locked and queued |
| Rejected | Two-step verification and passkeys (Apple and Google sign-in already has this); auto-delete messages (works against Guardian oversight and reports) |

Prototype V308 at `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V308.html` (fixed copy). All pages use the Settings style (LOCK 37).

## 1. Settings rows (ps00)
| Section | Row | Value | Opens |
|---|---|---|---|
| ACCOUNT | Sign-in & security | Apple | §4 |
| ACCOUNT | App lock | On / Off | §3 |
| PRIVACY | Hidden and blocked (was "Hidden Profiles") | — | §2 |

**Guardians (Founder 23 Nov, clickable "Remove it for Guardians"):** the Guardian Settings page has no "Pause My Profile" row (Guardians never appear in Profiles). Their Advanced page leaves out the "Want a break instead?" line and the 6-month row, and keeps only the 2-year row (ps09). Settings masters: `UNITY_PASS/MASTERS/s01/s02` (Seeker) and `s01g/s02g` (Guardian).

## 2. Hidden and blocked (ps01, ps02)
- **BLOCKED** section: each row shows the first name, "Blocked <date>" and an **Unblock** pill. Under the section: "Blocked people can't see you or contact you, and you won't see them."
- **HIDDEN** section: each row shows the first name, "Hidden <date>" and a **Show again** pill. Under the section: "Hidden people don't appear in your Profiles. They aren't told."
- An empty section reads "No one is blocked." or "No one is hidden."
- **Unblock** opens a confirm sheet: "Unblock <name>?" / "<name> won't be told. An ended Journey or an old request does not come back." with **Unblock** and **Keep blocked**. After unblocking, a toast: "Unblocked <name>. They were not told."
- **Show again** works at once, with the toast "<name> can appear in your Profiles again."
- Rules:
  - Nothing here notifies the other person.
  - Unblocking never restores an ended Journey or a past request, and never shortens the 30-day wait after a decline.
  - The list shows first name and date only. There is no way into the profile from this list.

## 3. App lock (ps03, ps04)
- **LOCK** section: switch "Lock ZYRA with Face ID" / "If Face ID doesn't work, use your phone's passcode." There is no separate ZYRA PIN.
- When the switch is on, **LOCK AFTER LEAVING ZYRA** pills appear: Straight away · 1 minute (default) · 15 minutes · 1 hour. **Existing users (QUESTIONS 206):** anyone who already has App lock on keeps **Straight away**, as it works today — a lock is never made weaker by an update. 1 minute is the default only when someone turns App lock on after this build.
- **PRIVACY ON THIS PHONE** section, both switches on by default:
  - "Hide ZYRA in the app switcher" / "Shows a plain ZYRA screen instead of your last page."
  - "Hide message text in notifications" / "Shows "New message" without the words."
- Footer: "These settings are for this phone only. Face ID stays on your phone; ZYRA never sees it." The settings are kept on the device and never synced.
- **Founder preview (QUESTIONS 206, 24 Nov):** both PRIVACY ON THIS PHONE switches are saved on the device. "Hide message text in notifications" is proven by a tested rule that turns a message notification's text into "New message" while the switch is on. Real notifications come later with the push work; nothing claims live notification privacy before then.

## 4. Sign-in & security (ps05, ps07)
- **SIGN-IN** section: "Signed in with Apple" (or Google) with the account email shortened. Line: "Your Apple ID protects your account, including its own two-step check."
- **SIGNED-IN DEVICES** section: each device shows its type and "Last active <date>". The current phone reads "This phone · active now" in green `#326B4C`. Device rows are removed when signed out, or after 90 days inactive.
- Line: "Lost a phone? Sign out everywhere else, then change your Apple ID password."
- **Sign out all other devices**: red outlined button. It needs the Face ID check (§6), then shows the toast "All other devices are signed out." When only this phone is signed in, the button is replaced by "Only this phone is signed in." in green.

## 5. If you're away (ps08)
Advanced shows the section **IF YOU'RE AWAY** with two rows:
- "After 6 months without opening ZYRA" / "Your profile is hidden from Profiles. Nothing is deleted; open ZYRA to show it again."
- "After 2 years" / "Your account is closed. We email you before, and you then have 30 days to change your mind. Never while a paid plan is running."

This is a fixed rule, not a member setting. Closing reuses LOCK 37 (30-day restore). The emails use the LOCK 39 style; their exact words come with the server work.

## 6. Face ID check (ps06)
A "Confirm it's you" Face ID prompt (phone passcode as fallback) appears before:
- Delete my account
- Download my data
- Sign out all other devices
- Make Main Guardian

If the check is cancelled or fails, nothing happens.

ps06 is illustrative: it is the prototype's stand-in for the phone's own Face ID prompt (brief item 3: the system prompt, with the phone passcode as fallback). ZYRA draws no Face ID sheet, so ps06 is checked by tests, not by a picture match (QUESTIONS 206, 24 Nov).

## 7. Server side (Fable — not this build)
The real device list and sign-out of other sessions; block records kept privately for report handling and removed with the blocker's account; the 6-month hide and 2-year close jobs, with their emails.

## 8. Masters
`PRIVACY_SECURITY/MASTERS/ps00–ps09` at 430 × 932 @3x (ps09 = Guardian Advanced); Settings pages `UNITY_PASS/MASTERS/s01, s02, s01g, s02g`. ps06 is illustrative (§6).

## 9. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-23 | First version (LOCK 40) |
| V1 correction | 2026-11-24 | Prototype path: the CURRENT V308 file no longer exists, so the fixed ARCHIVE copy is named (question-check pre-flight). No change of meaning |
