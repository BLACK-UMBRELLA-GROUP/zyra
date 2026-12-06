---
id: DOC-ZYRA-ACCOUNTRECOVERY-V2
type: SPEC
status: CURRENT
feature: ACCOUNT RECOVERY
purpose: Spec for LOCK 50 - what a member does when they cannot sign in, and the backup sign-in that prevents it
owner: ZYRA chat
---

# ACCOUNT RECOVERY — SPEC — V2 (LOCKED 24 NOV 2026)

V1 is in `../ARCHIVE/ACCOUNT_RECOVERY_SPEC_2026-12-01_V1.md`. **What changed (V2):** the Founder's decisions in the 1 Dec design review (DV-12 Can't sign in in the sign-up frame; DR-ZYRA-427, DESIGN_RULES §11) are written into the sections below, and the sentences they replaced are removed. The app-wide rules (text sizes, buttons, corners, labels, tabs, sheets) are in the DESIGN_RULES spec (LOCK 52).

## Purpose
Sign-in is Apple or Google only and there is no recovery email (line 120), so a member who loses their Apple or Google account needs a way back (OA-ZYRA-394). Founder 24 Nov (Claude chat): "lets do all in order you see best fit"; recovery (clickable) **"B · Support only"**. Prototype V364, fixed copy `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-24_V364.html`.

## 1. Welcome → Can't sign in? (ar01, ar02)
- Under Continue with Apple / Continue with Google: a quiet gold text button **Can't sign in?** (ar01).
- It opens the recovery page (ar02), built in the sign-up frame (DV-12, DESIGN_RULES §11): the same header row (‹ Back), the same tall ivory card and the main button in the same spot at the bottom as every sign-up step. Title "Can't sign in?"; "If you can still use your Apple or Google account, sign in with it on any phone — your ZYRA account comes with you."; one card "LOST YOUR APPLE OR GOOGLE ACCOUNT?" with two steps — **1 Contact support** "Tell us your name and the email on your old Apple or Google account." · **2 We check it's you** "A member of the ZYRA team checks your details by email. This can take a few days."; gold **Contact support** button at the bottom. The new master is dr24 `signup__cant_sign_in` (DESIGN_RULES §14); ar02 shows the older layout and is replaced once dr24 exists.
- Contact support here opens the support form **without signing in** (name, the email on the old Apple/Google account, message). In the Founder preview it is a toast. The checking itself is ZYRA support's work (Fable: process and server).

## 2. Settings → Sign-in & security: backup sign-in (ar03, ar04)
- New section **BACKUP SIGN-IN** under SIGN-IN: "Add Google as a backup" (or "Add Apple as a backup" for a Google member) → after linking: "Google · Added" in green. Note: "If you ever lose your Apple ID, you can still sign in with Google."
- Linking uses the same Apple / Google sign-in sheet; both methods then open the same account.

## 3. Masters (430 × 932 @3x, `ACCOUNT_RECOVERY/MASTERS/`)
ar01_welcome__cant_sign_in · ar02_cant_sign_in__support · ar03_sign_in_security__backup · ar04_sign_in_security__backup_added. (ar01 shows the prototype-only "Preview: iPhone · switch to Android" pill — not part of the app.)

## 4. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-24 | First version (LOCK 50) |
| V2 | 2026-12-01 | Can't sign in uses the sign-up header, card and button spot (DV-12, DR-ZYRA-427) |
