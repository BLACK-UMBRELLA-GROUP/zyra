---
id: DOC-ZYRA-0586
type: SPEC
status: CURRENT
feature: JOURNEY INSIDE
purpose: LOCK 53 - inside the Journey - the Seeker's eight-stage Journey scene and the Guardian's view of the same Journey (stages 1-8, the Main Guardian hold, ended)
links: [DOC-ZYRA-0587, DR-ZYRA-447, DR-ZYRA-433, DR-ZYRA-434, DR-ZYRA-435, DR-ZYRA-436, DR-ZYRA-444, DR-ZYRA-446, DOC-ZYRA-0283]
owner: BLACK UMBRELLA GROUP Claude chat
---

# JOURNEY INSIDE — SPEC V1 (LOCK 53)

Founder, 3 Dec 2026 (BLACK UMBRELLA GROUP Claude chat): "id say get codex ready to give me a app update please with all
these build", then clicked **"Lock both now (Recommended)"** (Seeker and Guardian Journey, exactly as they look in the
prototype today) and **"When I type GO"**. LOCK record: `RECORD/LOCK_RECORD.md`.

Prototype: fixed copy `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-12-03_V518.html`
(main page version 1796328945-2971). Masters (430 × 932 @3x, stand-in photos, demo links hidden) in `../MASTERS/`:
**sj01-sj26** (Seeker, Seeker One, Journey with Aisha) and **gj01-gj25** (Guardian, Hassan Khan, Adam's Journey with Sara).
Where the prototype shows a "Demo: …" link or a "Demo · …" chip row, it is a prototype control only: not in the app.

Rules used (unchanged by this spec): BLUEPRINT_2 JOURNEY_RULES V4 §4-§7 (DOC-ZYRA-0283), GUARDIAN_RULES V5 §3-§5,
MESSAGING_RULES V2 §1-§2; DESIGN_RULES V4 (LOCK 52) for text sizes, buttons, sheets and colours; JOURNEY_TAB V5 for the
Journey card (Begin / Continue Journey, DR-ZYRA-433/434/435); DR-ZYRA-446 for the Journey options page.

## 1. The scene (both roles)

Tapping **Begin Journey** (both have begun) or **Continue Journey** on the Journey card steps *inside* the Journey: the tab
bar, the page title and the cards fall away (a short fade-in; reduced motion = no animation). One scene for every stage:

| Part | Content |
|---|---|
| Top row | ✕ round button (leave, back to the card where it was) left · ••• right (Journey options, JOURNEY_TAB V5 j10-j12 + DR-ZYRA-446; Guardian: §4.9) |
| Pair | Two round photos with the ONE ring when that person is on a One plan, the link between them (filled once the stage step is done by both), a small gold tick badge on a person who has done their part, name under each, a short status under each ("Salam sent", "Chosen", "Bio shared", "Answers sealed", "Main Guardian here"…). The other family's Guardians are shown by initial only (photo-safety rule) |
| Stage line | Gold small caps "STAGE n OF 8 · <STAGE NAME>" and the 8-step bar (62% wide) |
| Middle | One headline (light, about 28 pt, two balanced lines at most), one plain sentence under it, then at most one panel (rows inside one card) |
| Foot | One main button (default button style; a waiting state is the same button disabled with the waiting words) · one small line with the shield icon (who is with you / your role) |
| First entry | The first time a Seeker enters a Journey at stage 1, a short title card "Your Journey with <name> · Eight stages, taken together." shows and fades (prototype `jx-title`) |

## 2. Seeker stages (masters sj01-sj26)

| Stage | States (master) | Main button | Moves on when |
|---|---|---|---|
| 1 · Salam Exchange | Begin with Salam (sj01) · Your Salam is with <name> (sj02) · Salam exchanged (sj03). Greeting bubbles: Arabic on top, the user's own language under it ("Assalamu alaikum wa rahmatullahi wa barakatuh" / "Wa alaikum assalam wa rahmatullahi wa barakatuh"); an Arabic-language user sees the Arabic line only | Send Salam → Waiting for <name> → Continue to Compatibility | both sent Salam |
| 2 · Compatibility Reveal | See how you match (sj04, lock ring, WHAT YOU'LL BOTH SEE) · revealed (sj05: photo · score ring counting up · photo, STRONGEST AREAS, "See every area ›" opens the locked reader). An earlier Unlock is private and never counts as a choice | Reveal compatibility → Waiting → Continue to Journey Bio | both chose to reveal |
| 2b · Journey Bio | Share your Journey Bios (sj06) · open (sj07: her About me as a quote, outline "Read <name>'s Bio →" opens the Journey Bio page) | Share my Journey Bio → Continue to Meet the Guardians | both shared, then both continued |
| 3 · Meet the Guardians | Send Salam to <name>'s Guardians (sj08) · <Guardian> sent Salam back (sj09). Two panels YOUR GUARDIANS / <NAME>'S GUARDIANS; "Salam back" chip on a Guardian who replied | Send Salam to <name>'s Guardians → Moves on in 48 hours → Continue to Faith & Values | both families replied, or 48 hours passed |
| 4-6 · Faith & Values · Building a Life · Navigating Life | Intro with HOW THIS STAGE WORKS (sj10) · one question per page, 400 characters, counter, back arrow (sj11) · Read yours once more (sj12, tap a row to edit) · sealed (sj13) · opened together, both answers + private note Reassured me / Discuss further / Concerns me (sj14) · Family Review (sj15, 48 hours, both Main Guardians Reviewing) · paused (sj16) · reviewed (sj17) | Begin the questions → Next · Question n of N → Seal my answers → Waiting for <name> → Next · n of N → Close this chapter → Moves on in N hours → Continue to <next stage> | both sealed, both closed the chapter, then the 48-hour Family Review passes with no pause (silence = continue) |
| 7 · Family Compatibility | Intro (sj18) · questions from <name>'s family (sj19) · sealed, WHO HAS FINISHED with all four (sj20) · opened: THE FAMILIES ASKED YOU BOTH / YOU BOTH ASKED THE FAMILIES (sj21) · Family Review as 4-6 | as 4-6 | all four sealed, then as 4-6 |
| 8 · Open Conversation | Head with her photo, name, "STAGE 8 OF 8 · OPEN CONVERSATION", bar; always-visible line "<Main>, <her Main> and N more can read this conversation ›" (DR-ZYRA-444) opening Who can read this conversation (sj24); empty "Your conversation is open." (sj22) · conversation (sj23, bubbles, time, "Seen") · chat box 14 with Send | Send | — |
| Hold (any stage) | Your Main Guardian missing: "Choose a Main Guardian to continue." + YOUR GUARDIANS with No Main Guardian, other Guardians, Invite a new Guardian; button Make <name> my Main Guardian → confirm sheet (sj25). Hers missing: "Waiting for <name>'s Main Guardian." (sj26). Stage line ends "· ON HOLD". End still works from ••• (DR-ZYRA-236) | Make … / Invite a Guardian / disabled Waiting | a Main Guardian is set |

The Journey card's NEXT STEP tile follows the stage state (JOURNEY_TAB V5 §NEXT STEP).

## 3. Guardian — the Journeys tab card (gj01, gj24)

Guardian Journeys tab: the same card as the Seeker Journey card. Head photo of the other person, "Adam & Sara", ONE tag,
"STAGE n OF 8 · <STAGE>" (Family Review / Paused by family while a review is open), bar; tiles WITH · LOCATION · YOU
(Main Guardian · View and Chat / Main Guardian · View only / Guardian · View and Chat / Guardian · View only) · NEXT STEP;
button **Open Journey**. A Journey the Seeker has not shared with an Additional Guardian: label "SHARED WITH ADAM'S MAIN
GUARDIAN", empty bar, NEXT STEP "Adam has not shared this Journey with you", disabled button "Not shared with you" (gj24).
Ended Journeys stay in My ZYRA (unchanged).

## 4. Guardian — inside the Journey (masters gj02-gj25)

Same scene as §1, seen from the Guardian's side: the pair is **Adam** (their Seeker) and **Sara**; the title card reads
"Adam's Journey with Sara" with "You are with Adam as his Main Guardian." or "Adam has shared this Journey with you.";
the foot line is the role: "You are Adam's Main Guardian." · "You are Adam's Main Guardian · view only." (Guardian Basic) ·
"Adam shared this Journey with you · view and chat." · "Adam shared this Journey with you · view only."
A Guardian never moves the Seekers' steps; their main button is a disabled status unless the row says otherwise.

| # | Stage | Guardian sees (master) | Guardian can |
|---|---|---|---|
| 4.1 | 1 · Salam | "Adam and Sara begin with Salam." → "Adam has sent Salam." → "Adam and Sara have exchanged Salam." with both bubbles labelled Adam / Sara (gj02, gj03) | — (Waiting for Adam and Sara / Waiting for Sara / Compatibility is next) |
| 4.2 | 2 · Compatibility | Lock ring until both chose; then "Adam and Sara" + OVERALL COMPATIBILITY ring + STRONGEST AREAS (gj04) | — |
| 4.3 | 2b · Journey Bio | Until both shared: WHAT'S IN A JOURNEY BIO; then "Their Journey Bios are open." + SARA'S JOURNEY BIO quote (gj05) | — |
| 4.4 | 3 · Meet the Guardians | "Sara sent Salam to your family." ADAM'S GUARDIANS (the viewer marked "(you)") and SARA'S GUARDIANS by initial (gj06); after replying "Your Salam is with Sara." with the "Salam back" chip on the viewer (gj07); "Both families have exchanged Salam." | **Send Salam back to Sara** — optional, within 48 hours, any Guardian who can view the Journey (same decision as the My ZYRA Needs-you item "Sara sent Salam to your family") |
| 4.5 | 4-6 · questions | Writing: HOW THIS STAGE WORKS (gj08) · Adam sealed · "Their answers are open." (gj09) · **Read their answers**: reader, "<STAGE> · n OF N", the question, ADAM and SARA answers, back / Next, "Done reading" (gj10); foot "You read these as Adam's Guardian. Only Adam and Sara add private notes." No private-note buttons for Guardians | read the answers once opened |
| 4.6 | Family Review (4-7) | FAMILY REVIEW panel: hours left · You · Adam's Main Guardian · <initial> · Sara's Main Guardian, each Reviewing / Continued / Paused (gj11); after Continue "You chose Continue. If Sara's family does not pause, the Journey moves on to <next>." (gj12); paused "You paused the Family Review." with Reopen (gj13); "Read their answers ›" link | **Main Guardian only:** Pause (outline) · Continue, then Reopen the review when paused (fresh 48 hours). Stage 4's review is the same decision as the My ZYRA Family Review item. Additional Guardians see the same panel with "Hassan and <initial> have N hours to continue or pause…" and a disabled "Moves on in N hours" (gj22) |
| 4.7 | 7 · Family Compatibility | Intro: "You answer 4 questions from Sara · Adam answers 4 from Sara's family · Sara and her family do the same · sealed until all four have finished · then you can read them · then you have 48 hours to review" (gj14) · question "FROM SARA · QUESTION n OF 4", 400 characters (gj15) · Read yours once more (gj16) · sealed, WHO HAS FINISHED (gj17) · opened: reader over all eight (Adam and Sara's four, then the two families' four: "<initial> · TO ADAM" and "YOU · TO SARA") · Family Review as 4.6 | **Main Guardian:** Begin your questions → answer → Seal my answers. Additional: disabled "Waiting for Hassan, Adam and Sara" |
| 4.8 | 8 · Open Conversation | Head: both photos overlapped, "Adam & Sara", "STAGE 8 OF 8 · OPEN CONVERSATION", bar; line "You can read and write here ›" / "You can read this conversation ›" opening Who can see this Journey; bubbles with the writer's name over each group (Adam, Sara, You — yours on the right) (gj18) | **Write** only with Guardian One **and** Chat switched on for them by Adam (Main Guardian on Guardian One always): chat box "Message Adam and Sara". Otherwise a card with a lock: "You can read this conversation. Adam has not switched Chat on for you." (gj23) / "… Writing comes with Guardian One." (Guardian Basic, gj25) |
| 4.9 | ••• | Sheet "Adam's Journey with Sara": Talk about it in the Guardian Circle (opens the Circle topic) · Who can see this Journey (gj20: Main Guardians always; others when Adam or Sara allow them; the viewer marked "(you)") · note "Only Adam or Sara can end this Journey." · Close (gj19) | — |
| 4.10 | Ended | Pair with "Ended it" under the person who ended it, "STAGE n OF 8 · JOURNEY ENDED", empty bar, "Adam's Journey with Sara has ended." "It is now read-only. Adam's Journey place is free again." HOW IT ENDED: Ended by · Reason (a safety concern shows as "Prefer not to say") · Journey dates · Reached; button Back to Journeys; foot "Main Guardians always see ended Journeys, in My ZYRA." (gj21) | — |
| 4.11 | Hold | If Sara has no Main Guardian, the Guardian sees the Seeker hold page's "Waiting for Sara's Main Guardian." wording with Adam's name in place of "You" (no master; same layout as sj26) | — |

## 5. Where the data comes from (preview first)

This LOCK is built in the **preview app on sample data** first (BUILT = preview; route cutover OA-ZYRA-317 connects real
accounts). Server today (BLUEPRINT_2 JOURNEY_RULES V4): stages 1-3, 4-7 and 8 Built; the both-ready Begin step, Journey Bio
(2b), the Meet-the-Guardians Salam and 48-hour wait, read receipts and per-Guardian switches are not live — they stay
sample-data in the preview and are not server work in these lines (server work waits for "DESIGN COMPLETE", QUESTIONS 246).

## 6. Change log

| Date | Version | Change |
|---|---|---|
| 2026-12-03 | V1 | LOCK 53 (Founder "Lock both now (Recommended)"): Seeker scene of 1-2 Dec (prototype V422-V482, DR-ZYRA-433-436, 444) and the Guardian side of 3 Dec (V517-V518). 51 masters |
