---
id: DOC-ZYRA-FAMILYINTRO-V2
type: SPEC
status: CURRENT
feature: FAMILY INTRODUCTION
purpose: Spec for LOCK 49 - Connect with Guardian becomes a family introduction - both Main Guardians agree with set replies, then both Seekers answer privately
owner: ZYRA chat
---

# FAMILY INTRODUCTION — SPEC — V2 (LOCKED 24 NOV 2026)

V1 is in `../ARCHIVE/FAMILY_INTRODUCTION_SPEC_2026-12-01_V1.md`. **What changed (V2):** nothing in the design. The corrections of 24, 27 and 28 Nov (paired answers, Q227, PF-8) are written into the sections below and the sentences they overruled are removed (Founder 1 Dec, clickable: "Yes, new versions (Recommended)"). Each rule is now stated once.

## Purpose
Guardians should be able to bring two families together without a stranger-to-stranger chat and without either Seeker having to make the first move. Founder 24 Nov (Claude chat): "when I first made the app it was 2 guardians can communicate but not directly speak, just acknowledge"; "both guardians agree… should we reword it for seeker and not use request a journey… like the journey waiting for reply and it don't show answers until both have responded"; "if I'm a guardian to my brother but my dad is main guardian… should my side main guardian also be involved… if you're not the main guardian you don't need the received button". Clickable: **"Main approves first (Recommended)"**, **"Both answer privately (Recommended)"**, **"Lock and queue (Recommended)"**. This replaces the 30 Oct private Guardian chat (GUARDIAN_TABS V9 Connect with Guardian rules). The one-way suggestion to your own Seeker (Introduce to Adam, g07) is unchanged. Prototype V358, fixed copy `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-24_V358.html`.

## 1. Flow
| Step | Who | What happens | Master |
|---|---|---|---|
| 1 | Any of the Seeker's Guardians with Guardian One | Network → **Connect with Guardian** → confirm page → **Send request**. The confirm page's head circle shows the other Seeker's **photo** | fi05 (Main), fi06 (not Main) |
| 2 | The sender's own Seeker's **Main Guardian** — only when the sender is not that Main Guardian | Received card "<name> (<relation>) wants to introduce your family to <her>'s" · "Needs your approval · you are <Seeker>'s Main Guardian" — answer pair at the bottom [**Not now** | **Approve**] (decline left, plain; Approve right, gold). Not now: the sender sees "Not approved" | fi07, fi09 |
| 3 | The other Seeker's **Main Guardian** | Received card "Asks to introduce your families · about <Seeker>" with three set replies: **We're open to this** (gold) · **Let us think about it** · **Not at this time**. No free text, no numbers, no contact details. **After "Let us think about it":** the replying Main Guardian's card reads **You replied: "Let us think about it"** and keeps the two other set replies as the answer pair at the bottom [Not at this time | We're open to this]; either one can be tapped later and works as below. The sender's Sent card reads **They replied: "Let us think about it"** until then. No time limit is added | fi09, fi11, fi12 |
| 4 | Both Seekers — only when both families are open | Introductions shows a gold-outlined card on top: "Both families agree to introduce you"; full profile (title Introduction) shows the same line and **Not for me** / **I'd like to begin** in the tab-bar band. The opened card in Introductions ends with View profile · Ask my Guardians · the answer pair [Not for me | I'd like to begin] | fi01, fi02 |
| 5 | Each Seeker answers privately | After answering: "Your answer is saved · waiting for <first name>" and "<first name> won't see your answer, and you won't see theirs, until you have both answered." Under that line a quiet gold text button **Change my answer**: it reopens the card's answer pair [Not for me | I'd like to begin]; the next tap saves again ("Your answer is saved."). It shows only until the other Seeker has answered — then the result is shown at once and nothing can change | fi03 |
| 6 | Result | **Both yes:** the Journey begins preparing (no Journey request); Introductions → Past "You both said yes · Journey begun". **Any no:** both see "Not taken forward" in Past; nobody learns who said no | fi04 |

Guardian status lines on the Sent card: "Waiting for <Seeker>'s Main Guardian to approve" → "Waiting for a response" → "Both families are open · <Seeker> and <her> are each asked privately" → "<Seeker> and <her> both said yes · Journey preparing" (fi07, fi08, fi10). A Guardian never sees which Seeker said no.

## 2. Rules
- **Only Main Guardians receive** family-introduction requests and approvals. A Guardian who is nobody's Main Guardian sees Connect with Guardian with **Sent** only (no Received tab).
- "Let us think about it" keeps the request open for the sender; "Not at this time" closes it ("Not taken up" for the sender, as other requests).
- The Seekers' answers follow the Journey's "Choose to begin, together" idea: neither answer is shown until both exist; a Seeker may change their answer until the other has answered.
- Both Seekers need a free Journey place for "Journey begun"; if a place is full, the LOCK 48 / REQUESTS_AND_GUARDIANS §2.5 place rules apply at the moment both said yes.
- Network still shows only Seekers whose Main Guardian is Guardian One (GUARDIAN_TABS spec).
- **Answer pairs (app-wide rule for request-type cards):** the two answers sit **side by side at the bottom** of the opened card — the decline on the left (plain), the positive on the right (gold outline, gold text), no icons in that pair. Order on the card: View profile · (Ask my Guardians on introductions) · the pair. The pairs: [Decline | Request a Journey] on introductions · [Not for me | I'd like to begin] on family introductions · [Not now | Approve] on the approval card · [Decline | Accept request] on Journey requests → Received.
- Guardian Basic: Connect with Guardian stays locked (unchanged).
- The 30 Oct private Guardian chat (g19, g21, g22) and Accept / Not now (g17, g18) are retired; their masters are in `GUARDIAN_TABS/ARCHIVE/MASTERS_2026-11-24_SUPERSEDED/`.

## 3. Masters (430 × 932 @3x, `FAMILY_INTRODUCTION/MASTERS/`)
fi01_introductions__families_agree · fi02_profile__families_agree · fi03_introductions__answer_saved · fi04_introductions_past__journey_begun · fi05_connect__confirm_main · fi06_connect__confirm_needs_approval · fi07_connect_sent__waiting_approval · fi08_connect_sent__both_open · fi09_connect_received__set_replies_and_approval · fi10_connect_received__families_open · fi11_connect_sent__thinking · fi12_connect_received__thinking_reply_later

## 3b. Ask my Guardians (24 Nov (Founder, introductions in the Circle — "A · Share into Main")
Every introduction card (Seeker Introductions, including family introductions) has **Ask my Guardians**. It opens the Guardian Circle on **Main** and posts the Seeker's message: a small introduction card (photo, name, "Introduction · put forward by <Guardian>" or "Family introduction", **View** opens the full profile) with "What do you all think?", tagged "About <first name>" like other topic messages. Posted once per introduction; tapping again just opens Main. No new tabs. Masters `FAMILY_INTRODUCTION/MASTERS/ci01_introductions__ask_my_guardians.png`, `ci02_guardian_circle__introduction_shared.png` (prototype V360). Built with queue line 147.

## 4. Version history
| Version | Date | Change |
|---|---|---|
| V1 | 2026-11-24 | First version (LOCK 49); §3b Ask my Guardians (Founder "A · Share into Main") |
| V1 corrections | 2026-11-24 | Paired answers side by side at the bottom (Founder artifact comment + "yeh lock that in"; prototype V364) |
| V1 corrections | 2026-11-27 | Q227, Founder clickable: "A · 'Change my answer' (Recommended)"; "A · Sender sees it (Recommended)"; approval card pair. Masters fi01–fi12 (prototype `BLACK UMBRELLA GROUP/BUSINESS/ZYRA/PROTOTYPE/ARCHIVE/ZYRA_PROTOTYPE_2026-11-27_V375.html`) |
| V1 corrections | 2026-11-28 | PF-8: confirm pages fi05, fi06 show the other Seeker's photo (prototype V391) |
| V2 | 2026-12-01 | The corrections written into §1–§3. No change of meaning |
