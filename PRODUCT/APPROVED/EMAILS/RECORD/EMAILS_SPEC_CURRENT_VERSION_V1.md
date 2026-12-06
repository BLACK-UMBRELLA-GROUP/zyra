---
id: DOC-ZYRA-EMAILS-V1
type: SPEC
status: CURRENT
feature: EMAILS
purpose: Spec for LOCK 39 - every email ZYRA sends (one look), and Settings → Notifications & emails
owner: ZYRA chat
---

# EMAILS — SPEC — V1 (LOCKED 23 NOV 2026)

## Purpose
This spec covers every email ZYRA sends and the setting that controls them. The design session was asked for in OA-ZYRA-355 (list `EMAILS/ARCHIVE/EMAIL_LIST_2026-11-23_V1.md`).

Founder decisions:

| Date | Decision (Claude chat, clickable) |
|---|---|
| 22 Nov | "Emails (Recommended)" as the next design group |
| 23 Nov | Decision 8 **B**: also send Journey activity emails. Founder: "b but there needs to be a area in setting where they can turn it off" |
| 23 Nov | "Lock and queue (Recommended)" |

Prototype V307 at `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-23_V307.html` (fixed copy); em04b was added in V339, `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-24_V339.html`. In the prototype, the screen list has Emails (draft) → Inbox, and the `MAILS` table holds the exact words.

## 1. One look for every email
Every email uses the LOCK 32 inactivity-email style:
- The ZYRA wordmark, then a status chip coloured muted, gold, green `#326B4C` or red `#AC453E`.
- "Assalaamu alaikum <first name>," then short paragraphs.
- One button: outlined gold, opening the right page in the app.
- Grey footer lines, then the sign-off "The ZYRA team" (support replies are signed by the person who answered).
- A last line: "Email settings in the app: Settings → Notifications & emails".

**Privacy:** emails never contain surnames, towns, photos or messages. They use first name and age only.

## 2. The emails (masters em01–em15 and em04b; em00 = all of them in an inbox)
| Master | Subject | Chip | To | Sent when | Can be turned off? |
|---|---|---|---|---|---|
| em01 | Welcome to ZYRA | Account created | Adam (sample) | Account created | Always on |
| em02 | You’re verified | Identity confirmed | Adam (sample) | Identity check passed | Always on |
| em03 | Your identity check needs another try | Not confirmed yet | Adam (sample) | Identity check not confirmed | Always on |
| em04 | Sara would like to begin a Journey with you | New Journey request | Adam (sample) | Seeker receives a Journey request | Journey email (can be turned off) |
| em04b | Sara would like to restart your Journey | Journey restart request | Adam (sample) | Seeker receives a request to restart a Journey that ended (TIME_RULES V4: open after 24 h, waits 30 days). Same template as em04; the second paragraph says "This request waits 30 days." | Journey email (can be turned off) |
| em05 | Adam has a new Journey request | For Adam’s Main Guardian | Hassan (sample) | Same request, to the Seeker’s Main Guardian | Journey email (can be turned off) |
| em06 | Your Journey with Sara has begun | Journey begun | Adam (sample) | A Journey begins (both Seekers) | Journey email (can be turned off) |
| em07 | Adam has asked you to be his Guardian on ZYRA | Guardian invitation | Hassan (sample) | Seeker invites a Guardian by email | Always on |
| em08 | Your Seeker One free trial has started | 14 days free | Adam (sample) | Free trial or subscription starts | Always on |
| em09 | Your free trial ends in 3 days | Trial ends 6 Dec | Adam (sample) | 3 days before a free trial ends | Always on |
| em10 | Seeker One renews on 6 June | Renewal reminder | Adam (sample) | Every 6 months before a renewal | Always on |
| em11 | Re: Journeys · ZS-48213 | Support reply | Adam (sample) | ZYRA support replies (Contact support) | Always on |
| em12 | We’ve reviewed your report | Report reviewed | Adam (sample) | A report is reviewed | Always on |
| em13 | Your ZYRA data is ready | Link works until 1 Dec | Adam (sample) | Download my data file is ready | Always on |
| em14 | Your ZYRA account is closed | 30 days to change your mind | Adam (sample) | Account closed (Delete my account) | Always on |
| em15 | Sorry to see you go | Account deleted | Adam (sample) | Day 30 after closing: deleted for good | Always on |

Journey emails (em04, em04b, em05, em06) end with: "Don't want these emails? Turn off Journey emails in Settings → Notifications & emails."

Apple sends purchase receipts. ZYRA sends its own trial-ending and 6-monthly renewal reminders (em09, em10), as UK subscription rules require from 1 Jan 2027 (QUESTIONS 118). The 2-year inactivity emails stay as LOCK 32 (`INACTIVITY_NOTICE`). There is no recovery email, because sign-in is Apple or Google only (line 120); account recovery waits for the security conversation (OA-ZYRA-394).

## 3. Settings → Notifications & emails (em90)
| Section | Rows |
|---|---|
| ON YOUR PHONE | Journey requests · Journey stages and updates · Messages · Guardian activity: each a gold switch, on by default |
| EMAILS | **Journey emails** ("New Journey requests and Journeys that begin"): switch, on by default · **Membership reminders** ("Before a free trial ends and before renewals"): "Always on" · **Account and safety** ("Sign-up, identity check, reports, your data, closing your account"): "Always on" |

Below the sections: "Membership reminders and account and safety emails are always sent, because the law or your safety needs them." The page opens from Settings → NOTIFICATIONS & HAPTICS → Notifications & emails.

## 4. Requirements and dependencies
- Sending needs the email service (server work, Fable). The app line builds the settings page and the switch values only.
- Turning off Journey emails stops em04–em06 for that member. The Main Guardian's switch controls em05 for them.
- Dates in the samples are placeholders.

## 5. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-23 | First version (LOCK 39) |
| V1 correction | 2026-11-24 | QUESTIONS 210: em04 covers both kinds of request and always states the request's real expiry — an ordinary request "Requests wait 7 days" (em04, unchanged); a restart request after an ended Journey uses em04b ("This request waits 30 days"). em05 is the same for both. New master em04b; em00 re-rendered with the extra row (old copy in EMAILS/ARCHIVE/MASTERS_2026-11-24_RESTART). Prototype V339. |
| V1 correction | 2026-11-24 | Pre-flight (question check): prototype paths corrected to the fixed ARCHIVE copies (V307; V339 for em04b). No change of meaning. |
| V1 correction | 2026-11-24 | QUESTIONS 215 (Fable): em07 footer "The invitation is open for 14 days. You choose whether to accept." (Founder 12 Nov, GUARDIAN_CARD V12; the 7 days was leftover text). em15 paragraph 1 "As you asked, your ZYRA account, profile and photos have now been deleted for good." + new paragraph 2 "For everyone's safety, a sealed copy of your Journey and Circle conversations is kept for one year and then deleted. Anything linked to an open safety report is kept until the report is closed." (SERVER brief V4 items 3–4). em14 and LOCK37 h09 unchanged. Masters em07/em15 and the prototype MAILS rows to be re-rendered by the ZYRA chat. |
