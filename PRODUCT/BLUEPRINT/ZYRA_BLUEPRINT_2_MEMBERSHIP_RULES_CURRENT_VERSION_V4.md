---
id: DOC-ZYRA-0291
type: SPEC
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Blueprint part 2 (Membership and payments) - plans and prices, the joining fee, the trial, Family places, Compatibility Unlocks, what each plan includes, cancelling and billing grace, and what App Store purchases need - each marked built, different or missing, with its decision
links: [OA-ZYRA-309, OA-ZYRA-317, OA-ZYRA-352, DOC-ZYRA-0287, DOC-ZYRA-0289, DR-ZYRA-252, DR-ZYRA-275, DR-ZYRA-344, DR-ZYRA-345, DR-ZYRA-419]
owner: Fable
---

# ZYRA BLUEPRINT — PART 2 — MEMBERSHIP AND PAYMENTS — V4 (CURRENT)

Status: **CURRENT - approved by the Founder, 26 Oct 2026** (all 14 blueprint pages, review pack DOC-ZYRA-0299). Building anything that breaks this page needs a new decision first. Written 26 Oct 2026 from `SOURCE/lib/data/zyra_membership_catalog.dart`,
`zyra_seeker_plan_limits.dart`, `zyra_entitlements.dart`, `zyra_release_gates.dart`, the planned app's membership pages and the
server (`subscriptions`, `family_*`, `unlock_*` tables and functions). Last column: **Built** · **Different** · **Missing**.


> **How to read the server column (added 26 Oct, after the live check DOC-ZYRA-0294):** "Built" here means **in the repository
> files**. Production is about two months behind. Not live today: per-Guardian View/Chat switches and agreed access
> (`zyra_set_guardian_journey_permission`), Family places, the Main-Guardian Journey hold, the Guardian Circle, read receipts,
> the verified trial, Browse ranking (`zyra_browse_ranked_ids`) and the 5 Oct security fixes. Everything else marked Built is live.

## In one paragraph

ZYRA has two plans for each role. **Basic** costs **£4.99 once** (free if you have paid for a membership before) and has no
monthly fee. **One** is monthly — **Seeker One £29.99**, **Guardian One £19.99** — and Seeker One starts with **one 14-day trial
per verified person, for life**. A family plan holds **up to 10 places in total, any mix of Seeker One and Guardian One** (DR-ZYRA-291), with a growing discount.
**Compatibility Unlocks** are separate: £2.99 for one, £6.99 for three, £9.99 for five; Seeker One includes **3 every month** (DR-ZYRA-288). The server already
knows who has paid, handles trials, billing grace and cancellation — but **nothing can be bought yet**: there is no App Store
purchase code, so plans are set by developer functions. What each plan *includes* is decided (§6, DR-ZYRA-282):
Basic - 1 Journey place, 25 profiles every 4 hours, 3 pending requests, 1 Guardian; Seeker One - 3 places, unlimited
browsing, 25 pending requests, up to 10 Guardians. Potential, Paused, Saved and Considers are retired; the code still shows
them until the clean-up.

## 1. Plans and prices

| Plan | Price | Decision | Server |
|---|---|---|---|
| Seeker Basic | £4.99 once; no monthly fee; no trial | DR-ZYRA-252, DR-ZYRA-235 | **Different** — the server today counts Basic as unpaid (0 Journey places); DR-ZYRA-275 says 1 place, so the server must change |
| Guardian Basic | £4.99 once; view permitted linked Journeys and Timeline, Main Guardian reviews, safety; **no chat, no Network** | DR-ZYRA-252, DR-ZYRA-268 | **Different** — same as above |
| Seeker One | £29.99 / month | DR-ZYRA-252, DR-ZYRA-243 | **Built** — `subscriptions.plan_type = 'seeker_premium'` |
| Guardian One | £19.99 / month | DR-ZYRA-252, DR-ZYRA-243 | **Built** — `'wali_premium'` |
| Joining fee waived | No £4.99 if a membership was paid before; trials and Unlock purchases do not count | DR-ZYRA-252 | **Missing** — needs payment history |
| Prices shown | The App Store's local price, rounded up to a supported price point, once purchases exist | — | **Missing** |

## 2. Trial

| Rule | Decision | Server |
|---|---|---|
| Seeker One: **one 14-day trial per verified person, for life**, then monthly unless cancelled | DR-ZYRA-252 | **Built** — `zyra_start_verified_seeker_trial` (server only, ledger per verified person) |
| Taking a Family Seeker place ends the trial | — | **Built** — trigger `zyra_forfeit_seeker_trial_on_family_seat` |
| Basic has no trial | DR-ZYRA-252 | — |

## 3. Family places

| Rule | Decision | Server |
|---|---|---|
| Up to **10 places in total**, any mix of Seeker One and Guardian One, billed monthly; zero places cannot be bought | DR-ZYRA-291 (was 10 of each, DR-ZYRA-252) | **Different** — server allows 10 of each (20); cap to change in OA-ZYRA-317 |
| Price: 1–2 places at full price; from 3 places 5% more off for each extra place, up to **40% off at 10** - the discount counts all places together | DR-ZYRA-252, DR-ZYRA-291 | **Built** — `zyra_family_formula_monthly_pence` (already counts all places together) |
| Include a place for your own role; a place gives One access for its role; giving a place never links anyone | — | **Built** — seat guards |
| A family member must have passed the identity check to take a place | DR-ZYRA-221 | **Built** — `zyra_require_verified_family_seat` |

## 4. Compatibility Unlocks

| Rule | Decision | Server |
|---|---|---|
| £2.99 for one, £6.99 for three, £9.99 for five; separate from membership | DR-ZYRA-250, DR-ZYRA-252 | prices **Missing** (no purchases); credits **Built** — `unlock_credits`, `unlock_balance` |
| Seeker One includes **3 Unlocks every month** while it is active; unused ones do not carry over | DR-ZYRA-288 | **Different** — `grant_zyra_one_credits` gives 3 once per member, ever (unique grant); a monthly grant is OA-ZYRA-317 work |
| An Unlock shows a browsed person's compatibility; scoring follows the six approved policies (twelve categories, strict answers) | DR-ZYRA-250, DR-ZYRA-135 | **Built** — `zyra_unlock_profile`, unlock guards |
| An earlier Unlock stays active for that person later (e.g. in a Journey Bio) | DR-ZYRA-250 | **Built** |

## 5. Who has paid, cancelling and billing grace

| Rule | Decision | Server |
|---|---|---|
| Paid = an active One subscription, or a funded Family place for that role | DR-ZYRA-243, DR-ZYRA-248 | **Built** — `zyra_has_paid_role` |
| Cancelling keeps access until the paid period ends | DR-ZYRA-248 | **Built** — `coverage_ends_at` |
| A failed payment gives up to **3 days** of billing grace (Founder 12 Nov, was 16; the App Store Connect Billing Grace Period is set to 3 days) | DR-ZYRA-248, QUESTIONS 118 item 6 | **Different** — `billing_grace_until` allows 16 days; must become max 3 (OA-ZYRA-317) |
| Monthly billing only | DR-ZYRA-248 | **Built** — check constraint |
| A Seeker's subscription never proves their Guardian paid | DR-ZYRA-268 | **Built** |

## 6. What each Seeker plan includes — DECIDED 26 Oct (DR-ZYRA-282), updated 11 Nov (DR-ZYRA-345)

| | Seeker Basic | Seeker One |
|---|---|---|
| Journey places | 1 | 3 |
| Browsing | 25 profiles every 4 hours | unlimited; also when all places are full |
| Requests waiting at once | 5 (DR-ZYRA-345; was 3) | 20 (LOCK 48, 24 Nov; was 25) |
| How often your profile is shown to others | after Seeker One profiles of a similar match | **shown more**: among similar matches, 4 Seeker One for every 1 Seeker Basic, in Profiles and in Guardian Network (DR-ZYRA-419, 1 Dec; server, not built - Browse rules §2) |
| End a Journey to accept a new request | yes (DR-ZYRA-345) | yes |
| Request restart | no | from the 5 most recent ended Journeys |
| Revisit declined profiles | no | up to 10 |
| Guardians | up to 10 (including Main); at most 1 on Guardian Basic, the rest Guardian One (DR-ZYRA-345, LOCK 19 V7) | up to 10 (including Main), any mix |
| Compatibility | overall score; a bought Unlock opens that person's per-topic breakdown | per topic (LOCK 27) |
| Filters | age, location and basics | also deeper filters, including Nationality and Ethnicity (LOCK 10 V8) |
| Profile ring | photo only | gold ring (DR-ZYRA-345) |
| Profile video | no | one silent 10 s video (LOCK 29, after server line 85) |
| Chaperoned video call (later) | off for both if either Seeker is Basic | yes, optional, inside a Journey |
| Compatibility Unlocks included | 0 | 3 every month (DR-ZYRA-288); unused ones do not carry over, and the terms and App Store description say so (QUESTIONS 118 item 7) |
| Trial | none | 14 days, once per verified person |

Guardian plans (DR-ZYRA-345): Guardian One has a **14-day** free trial once per person (Founder 12 Nov, was 7; same as Seeker One), sees per-topic compatibility for
Journeys it can view, wears the gold monogram ring and is the only Guardian who can join a chaperoned call. The upgrade
pages show every One difference; rows for features not built stay hidden (LOCK 25). Declined: Journey guidance packs,
introduction note, priority requests, a boost or featured place that is bought, a One-only verified badge. Being shown more
is a standing part of Seeker One (DR-ZYRA-419, 1 Dec), not a boost.

Retired from every plan: Potential Journeys, Paused Journeys, Saved profiles, Considers. The plan text and limit files
(`zyra_seeker_plan_limits.dart`, `zyra_entitlements.dart`) still show the old list until they are rewritten after the freeze;
server limits are in the OA-ZYRA-317 design.

## 7. Payments — what must exist before anything can be bought (OA-ZYRA-317 item 7)

| Need | Today |
|---|---|
| App Store products for Seeker/Guardian Basic, Seeker/Guardian One, Family places, Unlock packs | Not created |
| In-app purchase code (StoreKit) | None — no package in the app |
| Server check of every purchase receipt before access is granted | None — plans set by developer functions (`zyra_dev_set_seeker_plan`, `mock_set_wali_plan`) |
| Payment history (for the joining-fee waiver) | None |
| Release switch `paidOnlyMembershipEnforced` | Off |

## 8. Decided 26 Oct (DR-ZYRA-282)

| # | Question | Decision |
|---|---|---|
| Q1 | Guardians per Seeker | **Up to 10 for every Seeker; Seeker Basic at most 1 on Guardian Basic** (DR-ZYRA-345, 11 Nov - replaces "Basic 1, One up to 10"); a Guardian supports at most 10 Seekers (replaces DR-ZYRA-281's "5") |
| Q2 | What each plan includes | **The table in §6** |

## Change log

| Date | Version | Change |
|---|---|---|
| 2026-10-26 | V1 | First draft (OA-ZYRA-309) |
| 2026-10-26 | V1 | §6 and §8 decided (DR-ZYRA-282) |
| 2026-10-26 | V1 | Summary paragraph brought in line with §6 (DR-ZYRA-282) |
| 2026-10-26 | V1 | Founder: Seeker One's 3 Unlocks are monthly (DR-ZYRA-288) |
| 2026-10-26 | V1 | Family plan: 10 places in total, any mix (DR-ZYRA-291); monthly Unlocks do not carry over (DR-ZYRA-288) |
| 2026-10-26 | V1 | Approved by the Founder ("a" - all 14 pages); status CURRENT |
| 2026-11-12 | V2 | §6 and §8 Q1 brought in line with DR-ZYRA-344/345 (Basic sends 5 and may end a Journey; 10 Guardians with one Guardian Basic place for Basic; One extras; Guardian One trial and ring) - Fable, 04:15 maintenance (OA-ZYRA-352). V1 archived by rename |
| 2026-11-12 | V3 | Billing grace 3 days; Guardian One trial 14 days; plan contents, trial and renewal stated in the terms (UK subscription rules, legal check) (Founder 12 Nov time-rules review, QUESTIONS 117-119) - Fable. V2 archived by rename |
| 2026-12-01 | V4 | DR-ZYRA-419 (Founder 1 Dec): §6 new row - Seeker One profiles are shown more (4 : 1 among similar matches); "boost / featured" stays declined only as something bought. Seeker One requests waiting at once 20 (LOCK 48), was 25. V3 archived by rename. Fable |
