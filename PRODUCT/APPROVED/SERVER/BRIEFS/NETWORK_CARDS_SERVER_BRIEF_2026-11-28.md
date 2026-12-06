---
id: DOC-ZYRA-0517
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex server brief - Guardian Network cards get the other Seeker's photos and full name from the server (LOCK 8 V9 correction 28 Nov, PF-8), throw-away databases only
links: [AD-AIOS-115, OA-ZYRA-317]
owner: Fable
---

# SERVER BRIEF — NETWORK CARDS — 28 NOV 2026

**Founder-named task.** Founder 28 Nov (phone review PF-8, Claude chat, clickable answer): "lets remove the intials only rule - and yeh tap to view photo is active". Founder to the Fable chat, 28 Nov: "Network now shows other families' photos and full names. The server will need to send those for Network cards."
LOCK: GUARDIAN_TABS V9 correction 28 Nov (PF-8) + LOCK_RECORD row; masters g06, g06b, g07; FAMILY_INTRODUCTION V1 correction (fi05, fi06).
**Throw-away databases only - no live apply.** No downloads, no installs. **Needs: none** (local migration and tests only; going live is a separate Founder GO).

Today the Network tab in the app runs on preview families (`lib/screens/wali/wali_gn_shared.dart`, `familiesFor`). This brief adds the server side the app will read once the Network screen is connected (a later app line).

| Step | Detail |
|---|---|
| 1 | New migration after the current head: one read function for a Guardian browsing Network **for one of the Seekers they are linked to** (the "for <Seeker> ▾" choice). Caller must be an active linked Guardian of that Seeker; anything else returns nothing. **Who appears is unchanged** (spec: Guardian-Basic-only Seekers are not shown; existing blocks, hides, pauses, private mode and limits keep applying exactly as they do for Profiles). |
| 2 | Each card returns what g06 shows: the other Seeker's id, first name, **surname**, age, town, nationality, ethnicity, Seeker One flag, the Main Guardian's relation, and the ordered list of photos. |
| 3 | **Same rules as Profiles, no second route.** Photos come through the same photo access the Profiles feed already uses, with the same treatment for a viewer who is not yet verified (spec: "Anyone not yet verified sees them blurred"). For a not-yet-verified viewer also follow SIGN_UP V2: first name only (no surname) and no town (the app shows "Verify to see"). Do not create a looser path than Profiles. |
| 4 | No change to Connect with Guardian / Introduce to <Seeker> (they keep their existing server functions). |
| 5 | Tests on throw-away databases: a linked Guardian gets cards with photos + full name; a Guardian not linked to the chosen Seeker gets nothing; a not-yet-verified viewer gets no surname, no town and the Profiles-style photo treatment; Guardian-Basic-only Seekers never appear; a blocked, hidden, paused or private Seeker never appears; ordering of photos matches the Seeker's own order. |
| 6 | Task note; commit within core rule 2; BUILT, FAILED or QUESTION. If the Profiles feed's photo rule cannot be reused as-is, stop with a QUESTION (For Fable) - do not invent a new rule. |
