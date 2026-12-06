---
id: DOC-ZYRA-0284
type: REPORT
status: CURRENT
feature: CODE HEALTH
purpose: ZYRA code-size tracker - how much code the app has, how much is developer/preview code, and how many old-app files still carry retired features; one row per clean-up step
links: [OA-ZYRA-316, DR-ZYRA-274]
owner: Fable
---

# ZYRA — CODE SIZE TRACKER

Founder request, 25 Oct 2026: show this table whenever we report on cleaning the code. Numbers come from
`SYSTEM/tools/blueprint/code_size.py` (read-only; counts `SOURCE/lib`). "Save" is not counted because the word is too common
to measure honestly by search; it will be counted file by file in the deep review.

## Latest

| What | Size |
|---|---|
| All app code | 185,265 lines in 357 files |
| Developer and preview code inside it | 56,121 lines in 86 files |
| The Founder preview (planned app) | 41,709 lines in 51 files |
| Test code | 259,719 lines in 626 files |
| Test screenshots (goldens) | not counted on 24 Nov (3,061 images, 335 MB on 18 Nov) |
| Old-app files that still mention Pause | 41 |
| Old-app files that still mention Restart | 1 |

Measured after queue line 132 (24 Nov 2026), from Codex's task note.

## History

| Date | Step | All app code | Developer + preview | Founder preview | Test code | Goldens | Pause files | Restart files |
|---|---|---|---|---|---|---|---|---|
| 2026-10-25 | Baseline, before any clean-up (OA-ZYRA-316) | 171,658 / 342 | 46,429 / 87 | 24,701 / 31 | 207,814 / 464 (counted 26 Oct) | 3,984 / 467 MB (counted 26 Oct) | 40 | 2 |
| 2026-10-29 | OA-ZYRA-316 Tier 1: 16 unused files removed; 6 retained by scope/dependencies | 167,819 / 326 | 46,118 / 86 | 24,701 / 31 | 206,100 / 459 | 3,349 / 401 MB | 39 | 2 |
| 2026-10-29 | OA-ZYRA-316 Tier 1 remainder: 5 named files removed; onboarding bank retained | 165,953 / 321 | 44,446 / 82 | 24,701 / 31 | 205,716 / 458 | 3,337 / 399 MB | 39 | 2 |
| 2026-10-29 | OA-ZYRA-316 Tier 2: app-side Journey Pause/Save and obsolete restart stub removed | 165,631 / 321 | 44,178 / 82 | 24,433 / 31 | 205,291 / 458 | 3,337 / 399 MB | 39 | 1 |
| 2026-10-29 | Queued baseline capture: four test files; app source unchanged | 165,631 / 321 | 44,178 / 82 | 24,433 / 31 | 207,177 / 462 | 3,337 / 399 MB | 39 | 1 |
| 2026-10-29 | OA-ZYRA-316 Tier 4: 92 unchosen options removed; selected design retained | 161,734 / 320 | 43,364 / 81 | 24,336 / 31 | 205,723 / 461 | 3,337 / 399 MB | 39 | 1 |
| 2026-10-29 | OA-ZYRA-316 matching tests/screenshots: 28 obsolete cases and 699 old captures retired | 161,734 / 320 | 43,364 / 81 | 24,336 / 31 | 205,402 / 461 | 2,638 / 313 MB | 39 | 1 |
| 2026-10-29 | OA-ZYRA-316 queue5: Original photos mode/picker and 26 matching captures removed; six baseline states added | 161,543 / 320 | 43,282 / 81 | 24,257 / 31 | 205,099 / 461 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-29 | LOCK4 profile-details first-photo avatar (queue8) | 161,645 / 320 | 43,282 / 81 | 24,257 / 31 | 205,672 / 463 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-29 | LOCK5 tab-open attention marker (queue9) | 161,735 / 320 | 43,372 / 81 | 24,344 / 31 | 206,561 / 466 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-29 | Queue10 signup/onboarding capture (app unchanged) | 161,735 / 320 | 43,372 / 81 | 24,344 / 31 | 208,744 / 472 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-29 | LOCK2 Requests/Past/capacity/Main message (queue11) | 162,146 / 320 | 43,769 / 81 | 24,739 / 31 | 210,362 / 475 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-29 | Queue13 LOCK3 preflight failed; app/tests unchanged | 162,146 / 320 | 43,769 / 81 | 24,739 / 31 | 210,362 / 475 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-29 | LOCK6 scoped compact tab bar and matching test fixtures (queue14) | 162,681 / 320 | 43,813 / 81 | 24,783 / 31 | 211,414 / 477 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-29 | Queue15 Basic/Guardian capture; app unchanged | 162,681 / 320 | 43,813 / 81 | 24,783 / 31 | 212,463 / 479 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-29 | Queue16 LOCK7 preflight failed; unfinished source withdrawn | 162,681 / 320 | 43,813 / 81 | 24,783 / 31 | 212,463 / 479 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-29 | Queue17 LOCK8 preflight failed; prerequisite13 incomplete | 162,681 / 320 | 43,813 / 81 | 24,783 / 31 | 212,463 / 479 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-30 | Queue 40 LOCK12 V2 Phone access | 167,772 / 331 | 48,286 / 90 | 29,161 / 40 | 214,692 / 496 | 2,612 / 307 MB | 39 | 1 |

| 2026-10-30 | Queue 18, LOCK3 Guardian information and consent (OA-ZYRA-324 / DR-ZYRA-233) | 163,176 / 322 | 44,292 / 82 | 25,226 / 32 | 212,900 / 481 | 2,612 / 307 MB | 39 | 1 |

| 2026-10-30 | Queue 19, LOCK7 single request pill and Larger Text (DR-ZYRA-305) | 163,373 / 322 | 44,301 / 82 | 25,235 / 32 | 213,304 / 483 | 2,612 / 307 MB | 39 | 1 |

| 2026-10-30 | Queue 22: shared tap haptics across the planned app and OA-ZYRA-314 Journey helper | 163,908 / 323 | 44,464 / 82 | 25,373 / 32 | 213,552 / 484 | 2,612 / 307 MB | 39 | 1 |

| 2026-10-30 | Queue 23: Compatibility pages loop by arrow and swipe (Founder-named brief; DR-ZYRA-288 / OA-ZYRA-286) | 163,937 / 323 | 44,493 / 82 | 25,402 / 32 | 213,776 / 485 | 2,612 / 307 MB | 39 | 1 |

| 2026-10-30 | Queue 29, LOCK8 V2: Guardian five tabs, local Family Review and private Connect (DR-ZYRA-306 / OA-ZYRA-325) | 164,449 / 323 | 44,964 / 82 | 25,859 / 32 | 213,661 / 486 | 2,612 / 307 MB | 39 | 1 |

| 2026-10-30 | Queue 30, LOCK9 V2: shared local Code page and fictional alias adapter (DR-ZYRA-231) | 165,020 / 325 | 45,619 / 84 | 26,514 / 34 | 211,809 / 488 | 2,612 / 307 MB | 39 | 1 |

| 2026-10-30 | Queue 32 LOCK6 V2: planned roots 60%, master idle slot spacing (DR-ZYRA-304) | 165,050 / 325 | 45,619 / 84 | 26,514 / 34 | 211,880 / 488 | 2,612 / 307 MB | 39 | 1 |

| 2026-10-30 | Queue 37 LOCK10 V6: Filters cards, public sets and preferences (AD-AIOS-115 / OA-ZYRA-316) | 165,880 / 326 | 46,408 / 85 | 27,289 / 35 | 212,438 / 490 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-30 | Queue 26 LOCK11: optional coarse foreground area and actual profile hometown (OA-ZYRA-321 / OA-ZYRA-323) | 166,377 / 328 | 46,905 / 87 | 27,784 / 37 | 213,091 / 492 | 2,612 / 307 MB | 39 | 1 |
| 2026-10-30 | Queue 38 LOCK13 V2: Journey place cards and ordinary options page (AD-AIOS-115 / OA-ZYRA-317) | 167,295 / 330 | 47,823 / 89 | 28,698 / 39 | 213,972 / 494 | 2,612 / 307 MB | 39 | 1 |
| 2026-11-24 | Queue 132: old Guardian Circle inbox screen and its one test removed (OA-ZYRA-311, DR-ZYRA-365; commits b90d4e19, 07d2778e) | 185,265 / 357 (was 185,483) | 56,121 / 86 | 41,709 / 51 | 259,719 / 626 (was 259,731) | not counted | 41 | 1 |

| 2026-12-01 | Queue159 scoped cleanup (OA-ZYRA-316, DOC-ZYRA-0536; Q252 keeps onboarding fixtures) | 198,707 / 383 | 66,176 / 102 | 46,023 / 51 | 276,547 / 679 | 3,061 / 335 MB | 41 | 1 |
| 2026-12-01 | Queue161 E1 pure shared move (OA-ZYRA-316, DOC-ZYRA-0538; 1,871 declaration lines; +12 imports/spacing/format) | 198,719 / 386 | 68,114 / 105 | 46,023 / 51 | 276,554 / 679 | 3,061 / 335 MB | 41 | 1 |
| 2026-12-01 | Queue162 E2 pure shared move (OA-ZYRA-316, DOC-ZYRA-0539; 1,045 declaration lines; +3 forwarding-export lines) | 198,722 / 388 | 69,230 / 107 | 46,023 / 51 | 276,554 / 679 | 3,061 / 335 MB | 41 | 1 |

Note: the first count given to the Founder on 25 Oct said 45,620 lines / 84 files of developer code; it missed the three
developer screens in `screens/dev/`. The baseline above is the corrected figure.
| 2026-12-01 | Queue163 E3 pure shared move (OA-ZYRA-316, DOC-ZYRA-0540; 3,460 declaration lines; +3 forwarding-export lines) | 198,725 / 391 | 72,811 / 110 | 46,023 / 51 | 276,554 / 679 | 3,061 / 335 MB | 41 | 1 |

| 2026-12-01 | Queue164 E4 pure shared move (OA-ZYRA-316, DOC-ZYRA-0541; 2,049 declaration lines; +1 forwarding-export line) | 198,726 / 392 | 74,913 / 111 | 46,023 / 51 | 276,554 / 679 | 3,061 / 335 MB | 41 | 1 |

| 2026-12-01 | Queue165 E5 pure shared move (OA-ZYRA-316, DOC-ZYRA-0542; 2,166 declaration lines; +2 forwarding-export lines) | 198,728 / 394 | 77,155 / 113 | 46,023 / 51 | 276,554 / 679 | 3,061 / 335 MB | 41 | 1 |

| 2026-12-01 | Queue166 E6 pure shared move (OA-ZYRA-316, DOC-ZYRA-0543; 4,052 declaration lines; +3 exports,+2 imports,+1 blank) | 198,734 / 397 | 81,319 / 116 | 46,023 / 51 | 276,554 / 679 | 3,061 / 335 MB | 40 | 1 |
| 2026-12-01 | Queue167 T01 test separation (OA-ZYRA-316, DOC-ZYRA-0544; 26 old cases moved,62 declarations/110cases exact; app unchanged) | 198,734 / 397 | 81,319 / 116 | 46,023 / 51 | 276,597 / 683 | 3,061 / 335 MB | 40 | 1 |
| 2026-12-02 | Queue168 T02 partial separation (OA-ZYRA-316, DOC-ZYRA-0545;29old cases moved,68declarations/99cases exact;2files intact Q261;app unchanged) | 198,734 / 397 | 81,319 / 116 | 46,023 / 51 | 276,659 / 687 | 3,061 / 335 MB | 40 | 1 |
| 2026-12-02 | Queue169 T03 partial separation (OA-ZYRA-316, DOC-ZYRA-0546;3old cases moved,100declarations/129cases exact;2files intact Q262;app unchanged) | 198,734 / 397 | 81,319 / 116 | 46,023 / 51 | 276,672 / 688 | 3,061 / 335 MB | 40 | 1 |

## Tier 1 — 29 Oct 2026 (OA-ZYRA-316 / DR-ZYRA-274)

Removed 16 unreachable source files (3,839 lines), their dedicated tests and only their cases in shared suites. Moved all
retired files into `~/_to_delete/OA-ZYRA-316_TIER1_2026-10-29/`, preserving paths; nothing permanently deleted. Retired
12 active Guardian Detail screenshot baselines and the matching 12 promoted captures, plus 7 unapproved Notifications
captures. The 112 surviving active baselines and all 36 historical baselines retain their original bytes. No screenshot
was regenerated or re-approved. Five visual fixtures (19 render variants) belonged to the removed screens.

Six entries from the original 22-file list remain:

- `SOURCE/lib/dev/journey_experience_lab.dart`, `wali_dashboard_preview.dart`, `dev_app_icon_directions.dart` and
  `dev_splash_lab.dart`: Shakeel explicitly protected `SOURCE/lib/dev/` from Tier 1 changes.
- `SOURCE/lib/services/zyra_dev_app_icon.dart`: imported by the protected app-icon directions screen.
- `SOURCE/lib/data/onboarding_bank_contract.dart`: used by `SOURCE/tool/generate_onboarding_bank_sql_values.dart`,
  which regenerates the onboarding-bank SQL parity suite (OA-ZYRA-196). It is not unused tooling.

The old Seeker/Guardian shells, sign-in/onboarding/recovery routes, the Founder-only sample preview and
`PRODUCT/BLUEPRINT/` are unchanged. Tier 3 waits for OA-ZYRA-317. No server, migration, Tier 2 or Tier 4 change was made.
The developer-code reduction is the unused `screens/dev/moderation_review_queue_screen.dart`; no `lib/dev/` file changed.

Before this step the measured screenshot inventory was 3,380 / 403 MB, rather than the historical 3,984 / 467 MB above.
This step moved exactly 31 images. Pause/Restart counts use the existing broad non-developer-file search; they are not a
feature audit, and legitimate profile Pause may be included. Planned Request restart stays in the Founder preview.

Checks and commit are recorded in the 29 Oct daily task note. The exact source move inventory and hashes are in
`REPORTS/EVIDENCE/OA-ZYRA-316_TIER1_2026-10-29/removed_sources.json` (local evidence, not a source/build copy).
Remaining Tier 1 entries stay under OA-ZYRA-316 for Fable's review; no decision or action register was changed.

## Note 29 Oct 2026 (Fable, from the ZYRA chat note (h))

The historical golden baseline in this tracker (3,984 files / 467 MB) differs from the figure Codex measured before Tier 1 of OA-ZYRA-316 (3,380 files / 403 MB). The difference is the evidence copies moved to `_to_delete` on 27 Oct (OA-AIOS-405) and git-ignored build output; neither is app code. From Tier 1 onwards the tracker uses Codex's measured figures, with the code-size table in each task note (standard §3).


## Tier 1 remainder — 29 Oct 2026

Founder clarified that the protection covers the Founder preview, and explicitly named five further removals: the four
previously retained developer labs/gallery files plus `services/zyra_dev_app_icon.dart`. They and their matching
test/gallery captures moved to `~/_to_delete/OA-ZYRA-316_TIER1_REMAINDER_2026-10-29/`. Removed 1,866 source lines,
one visual suite and 12 candidate PNGs (2,358,031 bytes), plus obsolete cases in six mixed suites. All seven native
icon/asset checks, HomeTools and live splash-motion coverage remain. Native assets/configuration and the icon artwork
generator are unchanged. Only `onboarding_bank_contract.dart` remains from the original 22-file list because active
tooling uses it. Founder preview and old member routes are byte-identical. Analyser clean; 71 focused tests pass.

## Tier 2 — 29 Oct 2026

Removed dormant Journey Pause/Resume state, Save model/storage and hidden UI paths from the Founder preview and shared
presentation files; removed the unreferenced always-throwing restartJourney stub and its unused exception. Live callers
already hid Save. Planned Request restart, End/history, ownership guards, account/profile Pause and ordinary member
sign-in routes remain. No old-app-only file or backend changed. Nine source files lose 322 lines; minimal API fixture
adaptations retain active coverage. Historical photo-dismiss fixtures expecting a direct vertical drag predate this task
and are carried to the separate matching-tests cleanup under OA-ZYRA-316; current edge/back behavior is unchanged.
Preview Timeline examples also exclude the retired Pause/continue events; canonical old-app history vocabulary stays.
Analyser clean (3.7s); 42 focused suites, 21 Timeline cases and two retained photo/delegate cases were checked.
Count correction: the historical 1,055 total included 94 hidden harness events (961 visible cases). The final combined
Tier 4 run below supplies saved passing evidence for the affected Tier 2 suites as well.
No screenshot regenerated. Exact paths/checks are in local Tier2 JSON evidence and the daily task note.

## Queued baseline capture — 29 Oct 2026

Capture-only queue line 2 adds four visual harness/test files (1,886 lines); app source is unchanged. The 301 full-phone
PNG review inputs live in PRODUCT/APPROVED/BASELINE/SCREENSHOTS (260,375,095 bytes), outside this tool's SOURCE/test
golden count. Actual production theme, iOS target, local portraits and platform glyph fallback were verified. The
generated index accounts for all 49 page IDs in both roles and all nine root tabs; legacy Notifications has no opener,
and Saved/Paused are retired. No LOCK or product design is created by this capture.
## Tier 4 — 29 Oct 2026

Kept the selected design in each of 17 sets: 49 of 141 choices, removing 92 unchosen choices. Founder explicitly chose
current Glass Signals over the stale Classic Glass line in DR-ZYRA-276. All ten dark backgrounds, eighteen fonts and
seven navigation styles remain in developer tools. All 31 Founder preview files remain, including the current Portrait
split large-text fallback. Ordinary member routing, account Pause, services and backend are unchanged.

Thirty-one source paths lose 3,897 lines (one retired menu module moved to ~/_to_delete). Required fixture adaptations
and its dedicated visual suite move close removed APIs; PNG retirement follows as a separate task. Full analyser clean
(4.2s). Across 96 affected suites, 1,798 visible cases pass after replacing the stale Browse-label suite with its passing
retry; hidden harness events are excluded. Another 26 manifest/navigation cases pass. All 261 compared chosen PNGs
match the pre-cleanup baseline exactly; 20 changed developer panels are intentionally excluded. All 303 baseline
artifacts remain byte-identical. Source hashes and counts are in local Tier4 evidence. No screenshot regeneration,
backend, Blueprint or Tier3 change. Tier3 still waits for OA-ZYRA-317.

## Matching test and screenshot retirement — 29 Oct 2026

Removed 28 obsolete direct-vertical-drag/Transform photo-dismiss cases and their unused helpers (321 test lines),
retaining both valid photo/delegate cases and current owned-edge/back-route coverage. Moved 699 positively mapped
unchosen captures (90,249,038 bytes): 343 non-Luma onboarding, 21 retired splash, 166 Classic Glass, 78 menu/role/network,
and 91 old light-only outputs. Ambiguous screenshots stay. All 2,638 surviving test PNGs retain their original hashes;
112 active and 36 archived approved baselines and both approval manifests are untouched.

Also moved 20 explicitly unchosen Circle captures from the queued review packet: 301 original, 281 retained. INDEX and
BUILD record retirement while preserving the capture commit and original evidence rows; all retained PNG bytes stay.
The 20 developer-panel pictures are marked historical before the option lists shortened. Total 719 moved PNGs,
102,090,028 bytes, under ~/_to_delete/OA-ZYRA-316_TIER4_TESTS_2026-10-29/. No image regenerated, design approved or
app source changed. Full analyser clean (4.1s); 186 cases across five photo/back-route suites and five approval-manifest
cases pass. Exact inventories, move hashes and audits are in local Tier4_TESTS evidence. Tier3 waits for OA-ZYRA-317.

Historical candidate-only manifest SYSTEM/tools/ui_gate/CANDIDATES/manifest.json still records 87 moved outputs
(66 Classic Glass and 21 light navigation). It is not an active approval record and remains unchanged. The exact
original-path-to-destination mapping and hashes are in
REPORTS/EVIDENCE/OA-ZYRA-316_TIER4_TESTS_2026-10-29/png_move_receipt.json; the candidate-reference audit records these
87 references. This preserves promotion history without presenting retired pictures as active baselines.

## Profiles photo mode cleanup — 29 Oct 2026

Queue5 removes the unused Original photos enum/overlay, developer Profile cards picker and checkpoint mode field.
Details first is the sole behavior; its photo page wrapper, geometry, timing, dots and separate gallery/photo ordinals
remain. Five lib paths lose191lines; tests retire26 obsolete variants while retaining rendering/ownership guards.
Twenty-six visually confirmed unapproved old Profiles overlays and three explicitly retired baseline PNGs moved to
~/_to_delete/OA-ZYRA-316_PROFILES_PHOTOS_2026-10-29/ (29PNG,10,339,295B). Eight manifests and148 approved PNGs have no overlap/drift.
Six new430×932@3x baseline states capture clean photo1/2, icon-only options on Profiles/full-profile, one-unlock reveal,
and selected report reason. Packet284PNG includes278 unchanged survivors. Twenty-eight existing chosen captures
match exactly after cleanup. Full analyser and nine affected suites pass after restoring the existing photo wrapper;
initial capture fixture mistakes (selected person and icon hit target) were corrected. No native build, backend,
Blueprint or Tier3 change. Outside-Profiles overlays flagged unchanged: Seeker full profile, Guardian network profile,
Guardian linked profile. Local evidence: OA-ZYRA-316_PROFILES_PHOTOS_2026-10-29.

## LOCK4 profile details photo — 29 Oct 2026

Queue8 fills the existing56×56gold-ring details emblem with the caller's first admitted photo, centred cover, with2pt
clear gap inside the border. No-photo/loading/error retains the existing gold person icon; ordinary gallery defaults
remain. Three shared widget paths add102lines; developer/Founder preview counts are unchanged. Six original/new
focused suites plus shared fallback/privacy/gallery checks were run; fixture expectations adapt to the newly admitted
avatar without dropping original cases. Two built1290×2796states and master/built pairs are recorded; outside the56pt
emblem, default Profiles pixels match the preserved baseline exactly. All286baseline artifacts stay byte-identical.
Missing-photo capture is an explicit bounded shared-presenter fixture because the actual editor retains the last photo.
No backend, old-member route, Blueprint, native build or source copies.

## LOCK5 tab attention — 29 Oct 2026

Queue9 adds a detached monotonic received-arrival sequence and tab-open checkpoint marker. Visiting My ZYRA clears
its navigation gold without acknowledging any request or changing the internal New activity rules. Later arrivals,
including a fresh attempt from the same sample person after reset, are newer than the old marker. Three preview paths
add90lines; four test paths cover model isolation, real navigation, restore and stale callback guards. All affected
suites and analyser pass. Two actual-shell captures preserve LOCK4 geometry; no pixels change outside the My ZYRA icon,
and all289 prior baseline/LOCK4 picture artifacts are unchanged. No server, old-member, Blueprint or native change.

## Corrected LOCK2 Requests and Guardians — 29 Oct 2026

Queue11 adds passive indefinite Past requests with original-request and move dates, cancel/decline outcomes, newest-first
ordering and exact30-day Not taken up resend boundary. Requests now has three sections; sent button wording/semantics
match the LOCK. Keep my Journeys leaves the received request intact. The existing local Make Main action opens its
one-time subject-bound notice; first accepted real link remains deferred to OA-ZYRA-317. Nine lib paths add411lines,
including optional shared semantic seams whose defaults preserve other callers. All311 other app files are unchanged.

Four capture cases produce14same-name1290×2796built pictures, visually compared beside masters; unchanged default
Profiles is byte-identical to LOCK4. The prototype's sample identity/layout differs from the actual baseline as recorded
in BUILD; existing fonts, photos, back gestures, report/demo controls and LOCK4/5 behavior stay. Tests cover exact dates,
indefinite retention, cooldown, callbacks, restoration, capacity invariants and compact200% reading. Older regression
fixtures were updated for LOCK4 avatars/LOCK5 attention/current LOCK2 words without dropping cases. No backend, ordinary
member route, Blueprint or native change. Checks and commit are in the daily Task19 note and local LOCK2 evidence.

## LOCK6 tab bar — 29 Oct 2026

The Founder preview roots use the locked gold underline,40% idle bar and expand-only first gesture. Full size lasts
three seconds after release; scrolling collapses it. VoiceOver/Switch Control/Larger Text keep full targets. An owned
250ms ease animation snaps immediately for native or MediaQuery Reduce Motion, including mid-transition toggles while
a pointer remains held. Existing activity gold and callback/route guards remain. Only three lib paths change; the
shared opt-in defaults off, preserving ordinary member bars, developer styles and the Profiles action bar.

Five widget suites pass103cases;31affected Founder suites pass after selective fixture retries (710cases). The
fixtures now expand before selecting and use unchanged page reservations independently of the new idle bar. No cases
were dropped. Two actual-shell capture cases create four1290×2796pictures; Seeker pixels above navigation remain
identical to LOCK2. Existing Guardian four-tab destinations/body stay per the LOCK6 spec. Final recapture after the
animation fix is byte-identical. No backend, Blueprint, old-member route, native build or retired file change.

## Basic plans and Guardian Journey capture — 29 Oct 2026

Queue15 adds two visual suites and52actual1290×2796pictures:21Seeker Basic,18Guardian Basic and13Guardian Journey.
Eight cases pass after correcting one fixture button type and supplying the existing local preview session for Add
Guardian. Visible title/demo-code assertions prevent that frame being accepted blank. All52frames were visually checked;
all320app files and1,113prior PNGs are unchanged. No new golden approvals or app implementation. INDEX/BUILD record
19unreachable requested states and existing policy gaps, including quota/link caps, Basic restart and default credit,
Guardian readers/Family Review and consent-bound past summaries. Capture-only scope explicitly refuses product fixes.


## LOCK3 Guardian information and consent — 30 Oct 2026

Queue 18 adds the Seeker Profile education row and four bounded cards, built from the revised LOCK3 V2.
The device stores only the preview education marker. Existing Profiles details content and bottom pills are shared
without changing their metrics. Guardian Circle past topics and safe archives now require that Guardian’s consent;
revocation invalidates retained callbacks, removal clears the grant, and removed links cannot restore it from a checkpoint.
Shared topics show only first names and dates. The Seeker’s own Circle remains unchanged.

The analyser is clean; 281 focused tests pass, followed by six explicit iOS capture cases. Five 1290 × 2796 captures and
the master-beside-build sheet live in PRODUCT/APPROVED/GUARDIAN_INFO/BUILT/. Existing LOCK4 card/action pixels above
the navigation area are identical; its old full screenshot differs only where the later LOCK6 changed navigation.
No old master or baseline was overwritten. Production remains under OA-ZYRA-317; no migration, native build, installation,
upload or Tier 3 route removal was attempted. The daily task note records the two ZYRA commits and verification commands.


## LOCK7 request pill — 30 Oct 2026

Queue 19 builds the revised locked request row (DOC-ZYRA-0322/0323 V2/0324; DR-ZYRA-305, AD-AIOS-115).
The Seeker Profiles root alone supplies `requestRowLabels` through the sample wrapper. The shared presenter keeps its
three-pill default for other callers, including own-profile inspection; hidden inspection omits feed chrome. Guardian
Network, the options bar and navigation are unchanged. The row is one glass surface, 390 × 56 at the 430-point viewport,
with 68 × 56 arrow targets, two 28-point dividers and the locked gold border/sent treatment. At 200% text the tested
430/393/320-point widths all wrap the request label to two lines, with an 88-point stable height for all four root labels.
The layout reserve and rendered row use the same text measurement, so changing labels does not move the card.

Live files: `SOURCE/lib/widgets/zyra_profiles_components.dart` owns presentation and measurement;
`SOURCE/lib/widgets/zyra_browse_designs.dart` preserves caller eligibility and semantics while selecting the opted-in row;
`SOURCE/lib/dev/zyra_one_journey_browse_designs.dart` forwards the opt-in;
`SOURCE/lib/dev/zyra_one_journey_concept_shell.dart` opts in only the existing Seeker root.
No request state, persistence, transport, role admission or callback authority moved into the row. Existing keys,
request/cancel callbacks, labels and the member-controlled feedback remain. No migration or retired source is involved.
The feature remains sample-only in the Founder preview; ordinary members wait for OA-ZYRA-317.

The analyser is clean. Seven focused/regression suites pass 111 cases, including actual-shell send/cancel and stale
callback checks, shared gallery, own preview, options and LOCK6 navigation. Three explicit iOS capture cases pass and
produce the three 1290 × 2796 pictures in `PRODUCT/APPROVED/REQUEST_ROW/BUILT/`, beside their masters and the comparison
sheet. `SOURCE/test/request_row_lock7_test.dart` covers six new geometry/accessibility/guard cases; the capture suite is
`SOURCE/test/visual/lock7_request_row_capture_test.dart`. No approved baseline was overwritten.

Comparison is scoped: row measurements and states match the V2 specification; the complete prototype masters and actual
screens are not pixel-identical. The existing actual app has LOCK4 photos, smaller identity typography, different details
spacing/viewport and pagination, the sent-card Glass Signals outline, an unframed screen and current LOCK6 navigation.
Written refusal: do not redraw these unrelated surfaces or overwrite masters to imitate the older prototype. Fable and
the ZYRA design chat own independent comparison/verification; Founder acceptance remains separate.

Supplementary UI gate: PASS-WITH-FINDINGS (354 advisory findings: 0 critical/high, 13 medium, 341 low). The older static
checker exits 1 on 106 heuristic findings, including existing named-constructor/export false positives; no broken import
or new dangling document reference is reported. Written refusal: checker repair and unrelated legacy findings are outside
row 19. Clean Flutter analysis and compiled regression/capture tests are the measured implementation checks. Scratch
reports are moved to `/Users/shakeelahmad/_to_delete/ZYRA_QUEUE19_2026-10-30/`; only screenshots/JSON/BUILD.json remain as
evidence. The daily Task 5 note records exact commands, source/evidence commits and disk measurements.


## Queue 22 — shared tap haptics — 30 Oct 2026

Built from `PRODUCT/APPROVED/HAPTICS/BRIEFS/HAPTICS_BRIEF_2026-10-30.md` and blueprint part 5 §6
(DOC-ZYRA-0282; Founder: "ensure this and all buttons have haptic feedback"). Shared tap callbacks read the
current preview session or member device level, preserve disabled controls, and own one pulse through delegated
callbacks. Photo/page swipes, navigation dragging, scrolling and typing stay silent. The four direct phone calls in
`journey_flow_screen.dart` now use the shared setting helper (OA-ZYRA-314 item a only). The old member app remains.
No visual, relationship-rule, server, migration, sign-in or Tier 3 change was made. No pictures are required by this brief.

Headless validation: 302 tests across 19 focused suites pass, including every current tab root in both roles, actual
request pills and sheets, Off, disabled/revoked controls, immediate Personalisation selection, photo editors and compact
navigation geometry. The task note lists commands and the complete control-family inventory. Fable's independent
verification remains separate; no native build/install/upload was attempted.


## Queue 23 — Compatibility loop — 30 Oct 2026

Built from `PRODUCT/APPROVED/COMPATIBILITY_LOOP/BRIEFS/COMPATIBILITY_LOOP_BRIEF_2026-10-30.md`: the Founder asked
for page 7 → 1 and page 1 → 7 by arrow and swipe, keeping the existing design. Both arrows stay gold and enabled.
The shared reader keeps seven logical pages and uses duplicate end pages to travel one adjacent page at each wrap,
then silently recentres on the identical content. A reentrancy guard prevents scroll-end notifications recursively
recentering. The existing reduced-motion/accessibility direct jump and person/value reset remain. No new state is saved.

Live files: `SOURCE/lib/dev/zyra_draft_compatibility_score_designs.dart` owns the pagination; its shared caller remains
`zyra_draft_compatibility_presentation.dart`. Profiles after an Unlock, Journey after reveal and the Ended Journey archive
all use that caller and retain their access guards. No scoring, unlock spending, person loading, persistence or route
authority moved into the reader. The Founder preview still uses sample people; ordinary member adoption waits for
OA-ZYRA-317. No migration, native build, installation, upload, old member route or Blueprint change was made.

Validation: seven focused/regression suites pass 75 cases before the final additional rapid-tap case; the final reader
suite passes all 12 cases, making 76 distinct cases across those suites. Coverage includes both arrow/swipe wraps,
repeated wraps, always-enabled arrows, exact counters and screen-reader labels, one-page animation in both directions,
a second arrow during a wrap, person reset, rebuild retention, 200% text, haptic level and Off, and bounded Guardian
LOCK3 cards. The analyser is clean. `SOURCE/test/zyra_draft_compatibility_score_designs_test.dart` adds wrap coverage;
`zyra_draft_compatibility_presentation_test.dart` updates only the superseded endpoint/count expectations.

The explicit iOS capture suite `SOURCE/test/visual/compatibility_loop_capture_test.dart` renders the real local Profiles
reveal at 430 × 932 @3x. Before frames are in local evidence; page 7 after a previous-arrow wrap and page 1 after a
left-swipe wrap are in `PRODUCT/APPROVED/COMPATIBILITY_LOOP/BUILT/`. Before/built comparison sheets sit alongside them.
Both complete frames are pixel-identical outside the newly enabled endpoint arrow: page 7 changes only physical pixels
(1099, 2516)–(1144, 2559), and page 1 only (146, 2516)–(191, 2559). The brief explicitly needs no new design master;
existing actual frames are the reference. No approved master or baseline was overwritten. BUILD.json records code SHA,
Flutter 3.44.2, headless test mode/target, timestamps, file hashes and capture scope. Fable and the ZYRA designer own
independent verification and Founder acceptance; no product finding beyond this requested change was introduced.

## Guardian tabs LOCK8 V2 — queue 29, 30 October 2026

Replaced the old Guardian presenter with the locked five-tab pages and local Family Review / private Connect samples. The removed presenter and obsolete cases moved to /Users/shakeelahmad/_to_delete/ZYRA_LOCK8_GUARDIAN_TABS_2026-10-30/. The new presenter follows the existing zyra_one_journey_* naming so the planned-app count includes it. Existing member/sign-in routes, backend, personal Journey Pause retirement and the screenshot inventory stay unchanged. Default shared Circle/navigation behavior is retained; Guardian navigation alone opts into current LOCK6 V2 geometry. Thirteen affected suites and the twelve-case LOCK8 capture/behavior suite are recorded with exact measured results in Task 14 and its JSON evidence. Five starting-code test failures are separately reproduced and refused as unrelated OA-ZYRA-316 work, rather than counted as passing. The twenty feature captures are beside the masters, outside the SOURCE/test golden count. Fable's independent verification is pending.

Queue 30: the two shared files follow the planned-app naming pattern and are counted above. The replaced local UI suites moved to the global _to_delete; ordinary member routes remain. Details, guards and measured scope: `ZYRA_CODE_PAGE_AS_BUILT_CURRENT_VERSION_V1.md`.


## Queue 38 — Journey tab LOCK13 V2 — 30 October 2026

Built from `PRODUCT/APPROVED/JOURNEY_TAB/BRIEFS/BUILD_BRIEF_2026-10-30.md`,
`RECORD/LOCK_RECORD.md`, `RECORD/JOURNEY_TAB_SPEC_CURRENT_VERSION_V2.md` and all eight `MASTERS/j01–j08` pictures
under that feature folder. Queue 38 was freshly checked as WAITING. The sample Seeker tab now has one swipe card per
place, Journeys ordered by actual local activity before free places, non-looping shared LOCK7 arrows/pill and Profiles dots,
an explicit empty state, Basic's one-place upsell, and the seven-row options page. The options page retains LOCK6 navigation
and has no inner ellipsis. Existing shared pill/dot defaults and ordinary `zyra_one_journey_options.dart` remain.

Live implementation: `SOURCE/lib/dev/zyra_one_journey_tab.dart` owns presentation; `zyra_one_journey_options_page.dart`
composes the 104-pixel photo, 41-pixel painted Continue action with a 44-pixel hit area, and seven rows of at least 60 pixels.
`zyra_one_journey_concept_shell.dart` owns selection, ordering, fresh callbacks and all existing destinations. Its Continue
Journey body is byte-identical to the starting index; the only message-content hook records a successful local message's
activity. `zyra_view_request_draft_model.dart` stores immutable local activity times on successful existing actions without
changing relationship states, permissions or stages. `zyra_preview_navigation_checkpoint.dart` adds only a bounded detached
place index, clamped again to current capacity and omitted by the existing long-return location-reset path.

Actual preview state remains authoritative. Preparing uses the existing “Preparing together · place reserved” copy and
shows no begun stage/progress; readiness and Begin still use the unchanged Journey page. The Seeker model has no open
Family Review/deadline source. Therefore the built Sara frames truthfully show the current question action, not the master's
illustrative 41-hour timer. This existing preview gap belongs to OA-ZYRA-317; no timer, answers, server workflow or relationship
state was invented. Blocked occupied places redact identity/photo/VoiceOver and retain End. Bio and Compatibility retain
their current gates and explanatory destinations; unlocked pages use the existing disclosure handlers.

Validation and limits are recorded in daily Task 22 and JSON evidence. Nine focused suites passed 171 cases; the final local bottom-clearance and outline-button adjustments were checked by the final 14-case actual-shell capture suite and clean analyser. Normal body-to-bar clearance is 14 pixels; small-phone clearance is 28 at normal text and 20 at 200% text. The existing global tab bar is unchanged. All eight actual
430×932 @3x renders and master-beside-build comparisons sit in `PRODUCT/APPROVED/JOURNEY_TAB/BUILT/`. These are headless
Flutter renders with local photos and real shell routes, not an iPhone delivery or a pixel-identical claim. The current actual
navigation/glyph/font metrics and unframed app viewport differ from the prototype's frame. No master was changed.

Written refusal: no whole-suite cleanup or claim, no queue 39/35 work, no Blueprint edit/generated inventory rewrite, no
old member/sign-in retirement, new dependency, backend/migration, native build/install, upload or publication. Fable owns
inventory maintenance and independent verification; Founder acceptance remains separate.


## Queue 40 — Phone access LOCK12 V2 — 30 October 2026

Added the admitted Settings entry, education receipt, exact five-row permission page, native metadata/request/Settings adapter and three locked purpose strings. The actual App lock owns the Face ID pill; this page never enables it. No new dependency, location fix, photo fetch, camera session, remote push-token registration, backend or migration. Existing member routes and LOCK11 rounded location class remain. Seven focused suites passed 95 distinct cases and final analysis is clean; two real Flutter renders and two comparisons sit beside the masters. Mocked permission behaviour is separate from native/device proof (OA-ZYRA-323). Source/render manifest and exact commands are in LOCK12_PHONE_ACCESS_V2 evidence; current as-built handover is ZYRA_PHONE_ACCESS_AS_BUILT_CURRENT_VERSION_V1.md. No whole-suite or pixel-parity claim. Fable's existing oversized-history/archive and protected inventory maintenance remain out of this row's scope.


## Queue 42 — Ivory LOCK14 V5 — 31 October 2026

Built the locked Ivory roles, separate small-gold text and text-bearing gold fill, shared warm floating surfaces, sole member palette and matching icon/launch/splash assets. Existing content/navigation, permission ownership and member preferences remain; Background picker removed. The source pack contains the single live V5 spec and its related archive trace. Rows 43/44 remain separate.

| Scope | Before | After |
|---|---:|---:|
| All app code | 167,772 lines / 331 files | 168,386 lines / 332 files |
| Developer/preview | 48,286 / 90 | 48,626 / 90 |
| Founder planned app | 29,161 / 40 | 29,504 / 40 |
| Tests | 214,692 / 496 | 215,160 / 498 |

Measured with SYSTEM/tools/blueprint/code_size.py. Goldens remain 2,612 images / 307 MB; old Pause/Restart file counts 39/1 unchanged. Validation: 297 distinct targeted cases (18 suites, V5 expectation rerun); final render/colour and footer checks also rerun after the final paint-only fixes. Analyzer and protected SDK checks clean. Fourteen master/build pairs plus 17 enlarged-text/high-contrast states are in APP_COLOURS/BUILT; bound JSON evidence is REPORTS/EVIDENCE/LOCK14_IVORY_V5_2026-10-31. These are headless Flutter renders and native asset projection, not an iPhone launch/install or pixel-parity claim. Existing current-layout/fixture/stencil differences are enumerated in evidence. Old member-route retirement remains OA-ZYRA-317, device acceptance OA-ZYRA-323, independent build review OA-ZYRA-328. No backend, migration, native build/install, dependency change or row43/44 implementation. Seven obsolete Background-only test snippets (11,366 bytes) moved to ~/_to_delete/ZYRA_QUEUE42_IVORY_V4/retired_background_tests; no member data removed.


## Queue 43 — My ZYRA Focus LOCK15 V2 — 31 October 2026

Built the locked Seeker and Guardian Focus presentation with one addressed item, bounded paging/swipe, actual status chips and four quick tiles. Focus consumption is separate from request attention; immutable outgoing-acceptance provenance, dated ending events and event tie ordering survive restore. Undated history creates no new event. Guardian review identity uses a revision, not countdown hours. Existing review/Connect rules and Basic locks remain. Extra Guardian kinds without an addressed local source remain absent; details are in MY_ZYRA/BUILT/SOURCE_LIMITS.json.

| Scope | Before | After |
|---|---:|---:|
| All app code | 168,386 lines / 332 files | 169,360 lines / 334 files |
| Developer/preview | 48,626 / 90 | 49,600 / 92 |
| Founder planned app | 29,504 / 40 | 30,423 / 42 |
| Tests | 215,160 / 498 | 215,310 / 501 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py, explicitly including the two new Founder-only Focus files in both preview categories; historical classifications are unchanged. Validation: 224 cases across 14 targeted suites; full analyser clean; protected SDK 3.44.2 and format checks pass. Eleven 430×932 @3x master/build pairs, two 430pt enlarged-text renders and two end-scrolled 320pt/200% renders are in MY_ZYRA/BUILT. The compact checks prove 8pt clearance above the unchanged navigation, including Guardian Basic locked labels; pager hit and semantics rectangles are 44×44. Existing widget/font/icon and inherited navigation differences are recorded, without a pixel-parity or device claim. Two obsolete Founder dashboard integration tests and generic activity-detail code moved to ~/_to_delete/ZYRA_QUEUE43_FOCUS_V2; replacement coverage preserves model/permission invariants. Five legacy pale-text expectations in my_zyra_attention_dot_test.dart now use the locked foreground token; all 19 cases there pass. No native build/install/upload, backend, migration or row44/45 work.


## Queue 46 — conversation unread badge LOCK17 — 31 October 2026

Shared gold badge on the Seeker Guardian header's existing Circle icon; its count is projected from the same admitted Circle fixture as the reader. Opening marks only that Circle/viewer/message/sender read in the account-owned memory checkpoint. Focus consumption remains separate. Other preview conversation icons have no existing unread-count source and receive no invented count. The gold box is16pt plus an external2pt page ring; paint order prevents the adjacent Add shadow shading it. Existing member header paint order is retained when no preview decorator is supplied.

| Scope | Before | After |
|---|---:|---:|
| All app code | 169,360 lines / 334 files | 169,530 lines / 335 files |
| Developer/preview | 49,600 / 92 | 49,741 / 93 |
| Founder planned app | 30,423 / 42 | 30,559 / 43 |
| Tests | 215,310 / 501 | 215,980 / 504 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured by SYSTEM/tools/blueprint/code_size.py; the new Founder-only badge is explicitly counted in both preview categories without reclassifying historical files. Final scoped validation:139 cases across8 complete suites plus5 selected actual Circle ownership/admission guards; analyser clean. Wider run:145 passed/37 failed, with29 Founder white-canvas/internal-hold,5 Journey-title/slot and3 Circle-control/old-slot cases enumerated in UNREAD_BADGE/BUILT/REGRESSION_LIMITS.json under existing OA-ZYRA-328 review linkage. The two composer-loss cases also reproduce with both badge decoration and read clearing disabled; exact transient denial cause remains unproven. Those behaviours were not changed under LOCK17. Actual local sample count1 is retained (master illustrates2). Six renders and u01 comparison/geometry are in UNREAD_BADGE/BUILT; no device/native/server work. Current Guardian layout and page dots await queue47.


## Queue 52 — Profile tab Monogram LOCK21 — 31 October 2026

Seeker and Guardian One/Basic now share the locked centred header, wrapping pills and four floating card groups. Existing account actions stay shell-owned; Basic membership selects the existing role upgrade section, Your Seekers selects its tab, Safety stays on the existing page, and Invite stays held. Removed the former Profile-only row/info/balance widgets and duplicate Guardian Profile presentation. No new Founder-only file or classifier exception was needed.

| Scope | Before | After |
|---|---:|---:|
| All app code | 169,530 lines / 335 files | 169,252 lines / 335 files |
| Developer/preview | 49,741 / 93 | 49,463 / 93 |
| Founder planned app | 30,559 / 43 | 30,281 / 43 |
| Tests | 215,980 / 504 | 216,633 / 506 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. Validation: 107 distinct scoped cases across seven suites; final capture and retained-route cases rerun after their final fixture/API repairs; analyser/format/protected driver clean. Six 430×932 @3x states, four 200% text states and six master/build pairs are in PROFILE_TAB/BUILT. QA.json records the actual two-Seeker summary, Basic balance1, existing tab attention, photo crop and native-widget/frame differences; no pixel-parity or device claim. Existing old member routes remain under OA-ZYRA-317, parent verification under OA-ZYRA-328. No queue48/49/50/51/64, native delivery or server work.


## Queue 53 — Filters Monogram LOCK10 V7 — 31 October 2026

Replaced the old bare card head with the locked 92pt ring,36pt icon,28pt light title and11pt live current choice. Age/Location center their full intrinsic content when it fits; taller content scrolls without negative minimum-height constraints. Nationality/Ethnicity retain their existing top placement. No filter model, Location permissions/origin/cancel, full-list search, chip, haptic, swipe, arrow or bottom-pill behavior changed. No new app source file or classifier exception.

| Scope | Before | After |
|---|---:|---:|
| All app code | 169,252 lines / 335 files | 169,323 lines / 335 files |
| Developer/preview | 49,463 / 93 | 49,534 / 93 |
| Founder planned app | 30,281 / 43 | 30,352 / 43 |
| Tests | 216,633 / 506 | 216,995 / 507 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. Validation:52 distinct scoped cases across6 suites; analyser/format/protected SDK clean. Ten430×932 @3x renders, four200% text renders and an all-ten master/build sheet are in FILTERS/BUILT/V7. QA.json records actual full-content centering and raster head-anchor differences, inherited paint/pill/font/footer differences, London sample origin versus Manchester illustration, and headless keyboard-inset limits. Written refusal to redesign inherited surfaces/footer or build failed queue49 under this head-only row; parent visual review remains OA-ZYRA-328. Existing37 wider failures were not rerun or claimed green. Old member routes remain under OA-ZYRA-317. No native delivery, server, dependency or other queue work.

Parent-requested footer triage: two actual-shell diagnostic runs at430×932/200% Poppins reproduced identical18pt clipping with V7 enabled and with only the old head/top placement restored in memory. Intrinsic label68pt is constrained to50pt at y795; following pill starts845. Exact source restored in finally (matching SHA). FOOTER_DIAGNOSTIC.json records method/assertions and written refusal under OA-ZYRA-328; no exact old whole-baseline claim, no all-Larger-Text-clean claim.


## Queue 55 — Unity pass LOCK22 V1 — 31 October 2026

Replaced the locked Compatibility, Unlocks catalogue and account Safety layouts with the retained V1 Monogram specification. Removed the old locked big-ring layouts, balance strip, information dialog and Safety's disabled submission action. Existing catalogue prices, eight examples, unlock/debit/reveal ownership, report-profile flow and ordinary routes remain; unknown ordinary balances remain undisclosed. Existing plan data supplies both header variants; stale pack/pager/terms delegates reject before haptics. No new source file or classifier exception.

| Scope | Before | After |
|---|---:|---:|
| All app code | 169,323 lines / 335 files | 168,980 lines / 335 files |
| Developer/preview | 49,534 / 93 | 49,190 / 93 |
| Founder planned app | 30,352 / 43 | 30,008 / 43 |
| Tests | 216,995 / 507 | 216,034 / 508 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. Validation:97 distinct scoped cases across8 suites; analyser and format clean. Four standard and seven200% text actual-shell frames plus four full-size master/build pairs and contact sheet are in UNITY_PASS/BUILT/V1. QA.json records native Flutter typography, safe-area/frame, shadow and anchor differences; no pixel-parity or full-app/a11y-clean claim. Two unrelated Profile-row fixture failures from the broader Membership visual suite are refused under OA-ZYRA-328; full inherited37 failures not rerun. Obsolete ring-specific store test moved to /Users/shakeelahmad/_to_delete/ZYRA_QUEUE55_UNITY_V1_2026-10-31/, replaced with catalogue/ownership/reachability checks. Ordinary member routes remain under OA-ZYRA-317; parent visual/contract review remains OA-ZYRA-328. No later UNITY V2–V5 build, native delivery or backend work.


## Queue 57 — Journey options LOCK13 V3 — 31 October 2026

Replaced only the V2 Journey options page with its locked round identity head, full-width gold Continue and three floating cards. All seven V2 destinations, real stage/profile fields, readiness/disclosure/entitlement/account/route/epoch guards, shared feedback and End confirmation remain. Removed the page's single-card layout; the old 38-circle icons remain in still-used inline/sheet menus. No new source file or classifier exception.

| Scope | Before | After |
|---|---:|---:|
| All app code | 168,980 lines / 335 files | 169,082 lines / 335 files |
| Developer/preview | 49,190 / 93 | 49,292 / 93 |
| Founder planned app | 30,008 / 43 | 30,110 / 43 |
| Tests | 216,034 / 508 | 216,511 / 509 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. Validation: 73 distinct scoped cases across six suites (five complete, eight selected prior-Compatibility cases); analyser, format and protected SDK check clean. Three430×932 @3x actual-shell renders, four200% head/end frames, three master/build pairs and contact sheet are in JOURNEY_TAB/BUILT/V3. CASE_LEDGER.json excludes loading/setup events and names two stale My ZYRA entry fixtures that fail before options; written refusal under OA-ZYRA-328 to repair those in this row. QA.json records retained Poppins/icon/shadow/frame differences and the actual Sara stage4 Compatibility unlock versus illustrative locked masters. No pixel-parity, full-app, whole-suite or all-accessibility claim; inherited wider37 failures not rerun. Parent visual/contract verification remains OA-ZYRA-328, old member retirement OA-ZYRA-317. No native delivery/backend work. Source3341baf.


## Queue 64 — Seeker Safety & advice LOCK22 V5 — 31 October 2026

Added the locked Seeker advice page, with the five exact tips, separate report-instructions and existing Help destinations, and emergency line. Profile Basic/One enters advice; Guardian Safety remains unchanged for queue66. Account, role, route, controls and disposal guards own its callbacks; restored advice stacks clear stale peer targets. The new dev/zyra_draft_safety_advice_presentation.dart is counted in both developer/preview and Founder planned app by the existing wildcard; no classifier change.

| Scope | Before | After |
|---|---:|---:|
| All app code | 169,082 lines / 335 files | 169,327 lines / 336 files |
| Developer/preview | 49,292 / 93 | 49,537 / 94 |
| Founder planned app | 30,110 / 43 | 30,355 / 44 |
| Tests | 216,511 / 509 | 216,863 / 511 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py (before = queue57 recorded baseline). 107 distinct scoped cases across10 suites pass; CASE_LEDGER.json names each case and selected Browse subset. Standard430×932 advice has zero scroll extent and both actions plus the complete emergency line visible;200% at430×932 and320×568 reaches all tips/actions/footer without layout exceptions. Three actual x07 frames and the full-size master/build pair are in UNITY_PASS/BUILT/V5; prior V1 evidence retained. QA.json records native typography, shadow and frame differences; no pixel-parity or full-app claim. Known older Membership/My ZYRA fixtures and wider37 failures not rerun or repaired; written scope refusal under OA-ZYRA-328. Parent visual/contract verification remains OA-ZYRA-328, ordinary member retirement OA-ZYRA-317. Local Founder sample only; no backend/native delivery.


## Queue 65 — Requests capacity LOCK2 V2 — 31 October 2026

Added local accepted-waiting and exact-attempt held endings, the neutral received waiting cards, sent accepted Choose a place/Let it go, Focus routing, and guarded End confirmation. Both people must have space before preparation; waiting takes no place. Capacities1–3 retain their existing limit and Browse entitlement. Begin still requires mutual readiness, Main leadership and the existing paid Additional Guardian agreement. Only sent Not-taken-up requests receive the unchanged30-day sender cooldown. No new timeout or server rule. Existing files remain in both preview classifications; no classifier change.

| Scope | Before | After |
|---|---:|---:|
| All app code | 169,327 lines / 336 files | 169,736 lines / 336 files |
| Developer/preview | 49,537 / 94 | 49,946 / 94 |
| Founder planned app | 30,355 / 44 | 30,764 / 44 |
| Tests | 216,863 / 511 | 217,931 / 513 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. 320 distinct scoped cases across14 suites pass, with the final14 actual-shell cases recaptured after the final model change. Analyser, format and protected SDK checks clean.12 standard430×932 frames,7 at200% text,12 full-size master/build pairs and contacts are in REQUESTS_AND_GUARDIANS/BUILT/V2. CASE_LEDGER.json names every case and122 observed failures in3 wider older widget suites; their repair is refused under OA-ZYRA-328, with no pre-change attribution or whole-app pass claim. The relevant17-case capacity route suite is current and passes. QA.json states retained component/frame and Past fixture differences, actual large-text hit-test paths, source hashes, reading costs and limits. Only queue65 changes; parent questions/queue edits preserved. Ordinary member retirement remains OA-ZYRA-317 and parent visual/contract verification OA-ZYRA-328. No backend or native delivery.


## Queue 66 — Guardian Safety & advice LOCK22 V6 — 31 October 2026

Guardian One and Basic now open advice from Profile through the existing shared Seeker presenter, with the five locked Guardian tips, Monogram88, Report instructions, Help and emergency line. Fresh callbacks and Profile-only checkpoint admission apply to both roles; report remains draft-only. The original Seeker pixels are unchanged in all three recaptured frames. Existing dev/zyra_draft_* classification includes the changed presenter in both preview categories; no classifier change or new product source file.

| Scope | Before | After |
|---|---:|---:|
| All app code | 169,736 lines / 336 files | 169,780 lines / 336 files |
| Developer/preview | 49,946 / 94 | 49,990 / 94 |
| Founder planned app | 30,764 / 44 | 30,808 / 44 |
| Tests | 217,931 / 513 | 218,462 / 515 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py (before = queue65). 204 distinct scoped cases across12 complete suite files pass, including34 new Guardian contract cases and6 actual Guardian viewport cases. Analyser, format and protected SDK checks pass. At430×932 with59/34pt insets, all copy/actions/footer fit unscrolled: emergency rect ends890, safe boundary898. Only Guardian lower spacing contracts16pt on short viewports; text/icons/rows remain shared, bottom SafeArea retained. At200% and320-wide, all content is reachable without overflow. Both x08/x09 normal/200% head/end captures and full-size master/build pairs are in UNITY_PASS/BUILT/V6 with source/render/metadata manifests and CASE_LEDGER.json. Existing native font/shadow/frame and responsive-gap differences are recorded in QA.json; no pixel-parity or whole-app claim. Wider65 failures not rerun/repaired; written scope refusal under OA-ZYRA-328. Ordinary member retirement remains OA-ZYRA-317; parent visual/contract review OA-ZYRA-328. No backend or native delivery.


## Queue 69 — Journey Block/Hide LOCK16 V2 — 31 October 2026

Added the locked warning to every person-level Hide/Block dispatcher for current preparing/active attempts. Keep/dismiss preserves state; Confirm synchronously ends the exact occupied attempt then hides/blocks, returns to Journey and shows the exact toast. Accepted Waiting retains its held other Journey. Reporting stays draft-only; Guardian connection Block is unchanged. Only the two authorised older Hidden Profiles strings changed. The new dev/zyra_draft_* presenter is counted in both developer/preview and Founder preview; no classifier change.

| Scope | Before | After |
|---|---:|---:|
| All app code | 169,780 lines / 336 files | 170,170 lines / 337 files |
| Developer/preview | 49,990 / 94 | 50,380 / 95 |
| Founder planned app | 30,808 / 44 | 31,198 / 45 |
| Tests | 218,462 / 515 | 219,553 / 518 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. All 375 distinct cases across16 complete suites pass, including33 atomic model cases,28 real-route/ownership/feedback cases and17 actual-shell flow/render cases. Analyser, format and pinned SDK checks pass. b01–b03,4 Larger Text frames,3 full-size master/build pairs, contact sheet, source/input/render/metadata manifests and exact CASE_LEDGER are in JOURNEY_BLOCK_HIDE/BUILT/V2. QA records the native shared-surface/font/shadow/device-frame differences,21pt higher sheet edge, existing Journey layout and required transient toast. Parent visual/contract verification remains OA-ZYRA-328; no pixel-parity or whole-app pass claim. Known broader65 failures were not rerun or repaired; ordinary member retirement remains OA-ZYRA-317. No native delivery or backend work.

## Queue 59 — Report profile LOCK22 V2 — 31 October 2026

Built the subject Report page from x05/x06: 72 pt gold-ring photo, 22 Light name, gold reason label, one floating card with seven mandatory radio choices, first selected by default, neutral disabled Submit, muted Hide and red Block. Removed separate reason pills. Existing local safety flows and queue69 owned-modal guards remain; selection survives Keep/dismiss, resets on subject/account ownership change, and stale physical callbacks are rejected before feedback. Only Report receives the new action styling; Scan and no-subject Safety retain their presentation. No new lib file or classifier change.

| Scope | Before | After |
|---|---:|---:|
| All app code | 170,170 lines / 337 files | 170,215 lines / 337 files |
| Developer/preview | 50,380 / 95 | 50,425 / 95 |
| Founder planned app | 31,198 / 45 | 31,243 / 45 |
| Tests | 219,553 / 518 | 220,224 / 519 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. 279 passed, 5 failed across 15 complete scoped suites (14 entirely passing); all Report, owner, warning, model, no-subject Safety and advice cases pass. The five browse_options_menu_test cases fail before Report/Scan is reached: held Filters x2, My ZYRA request entry, old nationality entry and compatibility-card text. These were not in queue69's CASE_LEDGER; no historical attribution. Written refusal to change those routes under59 is in BUILT/V2/QA.json with exact names/first assertions and execution trace. Analyser, format and protected SDK checks pass. Eight actual frames, both full-size master/build pairs, contact sheet, CASE_LEDGER and allowlisted source/input/render/metadata manifests live in UNITY_PASS/BUILT/V2. Native font/surface/radio/device-frame differences and higher footer are disclosed there; no pixel-parity or whole-app pass claim. Parent visual/contract review remains OA-ZYRA-328. No native delivery or backend work.

## Queue 70 — Guardian chat LOCK8 V4 — 31 October 2026

Built only the accepted Guardian connection chat: floating 44-point monogram header, private empty state, actual local own-message bubble, shared private Circle composer and Report / immediate Block / Done sheet. Existing report target and connection-only Block retained. Actual transcript/draft isolation passes after same-host account-generation rebuild, connection replacement and same-host reset; the exact accepted connection owns ephemeral widget state. Captured guards expire before physical/semantic feedback and cannot revive after a denial. No Circle/default composer or server authority change.

| Measure | Before | After |
|---|---:|---:|
| All app code | 170,215 / 337 | 170,574 / 337 |
| Developer/preview | 50,425 / 95 | 50,784 / 95 |
| Founder planned app | 31,243 / 45 | 31,606 / 45 |
| Tests | 220,224 / 519 | 221,257 / 521 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. No new app file/classifier needed. Nineteen complete scoped suites: 353 passed, 2 wider Circle colour assertions failed, 0 skipped; 18 suites entirely passing. Final spacing/owner-key checks: all 70 cases in four complete chat/tab/send suites passed, with actual standard/200%/320-point captures. Analyser clean; eight-file format and protected SDK checks passed. QUEUE70-R1 refuses unrelated Circle colour/test changes and records exact first assertions without claiming historical origin. Ten actual frames, three full-size master/build pairs, CASE_LEDGER and explicit source/input/render/metadata manifests: PRODUCT/APPROVED/GUARDIAN_TABS/BUILT/V4. Queue54 refusal preserved. Parent visual/contract verification remains OA-ZYRA-328; no native delivery/backend work.


## Queue 71 — Ivory bottom pill and Filters Larger Text — 31 October 2026

The shared three-part Profiles/Journey/Filters pill now uses the LOCK14 ivory surface and soft warm shadow in every sent/unsent and enabled/disabled state, normal ink #2B2420 per the explicit V7FIX brief, and gold enabled arrows. Existing navigation, request/cancel callbacks, disabled semantics, border strengths and dividers remain. The sent-label helper accepts a local colour override while other callers retain LOCK14 V5 gold text. Filters retains its 50-point minimum at normal text and expands naturally to 68 points at 200%; the text bottom and pill top are both y=845 (zero clipping/overlap). Ordinary standalone gold CTA source is untouched.

| Measure | Before | After |
|---|---:|---:|
| All app code | 170,574 / 337 | 170,567 / 337 |
| Developer/preview | 50,784 / 95 | 50,782 / 95 |
| Founder planned app | 31,606 / 45 | 31,604 / 45 |
| Tests | 221,257 / 521 | 221,583 / 522 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py; queue70 baseline confirmed by the exact -7 app/-2 preview line delta before test edits. No new app file or classifier change. Ten complete scoped suites: 124 passed, zero failed/skipped. Analyser clean; ten-file format and pinned protected-driver check pass. Real Poppins at 430/393/320 points and 200% validates all four Filters footers. Actual route labels contrast at least 13.79:1. Test fixtures now use bundled Poppins; stale V4/V5 gold expectations corrected without changing CTA source. Five actual frames and five full-size master/build pairs, geometry, case ledger and explicit allowlisted manifests are in PRODUCT/APPROVED/FILTERS/BUILT/V7FIX.

QUEUE71-R1 (written refusal, OA-ZYRA-328): full-screen prototype geometry/surface and sample-content differences visible in the pairs are outside these two authorised fixes and were preserved. In particular c06 predates the V7 Monogram head and uses Manchester; the real sample uses London. Gold labels in c01/Filters masters are intentionally superseded by the newer explicit normal-ink V7FIX brief. No full-screen pixel-equality claim, native install, backend change or keyboard/VoiceOver device verification. Historical V7 handover and FOOTER_DIAGNOSTIC remain unchanged. Parent visual/contract verification follows.


## Queue 48 — Guardian cards LOCK19 V2 — 31 October 2026

The Seeker Guardian tab now uses Monogram front/access cards, Main/date order, preview-only Omar then Add, two face dots and an ivory three-part pager. Ends use 35% opacity; the parent corrected its earlier shorthand: 35% is not a swipe-distance requirement. Horizontal drags use Flutter touch slop. Existing per-Guardian history, permission, Main/Remove confirmation and checkpoint data remain the authority. Basic and paid-agreement/Main restrictions fail closed. Local Family price/invite/cancel steps never grant entitlement or call a store/server; the unresolved Family allocation uses the brief's NoFamily fallback. Question5 ANSWERED A routes Omar's pill to unchanged local LOCK9. Earlier preflight JSON stays historical.

| Measure | Before | After |
|---|---:|---:|
| All app code | 170,567 / 337 | 172,102 / 339 |
| Developer/preview | 50,782 / 95 | 52,199 / 97 |
| Founder planned app | 31,604 / 45 | 33,021 / 47 |
| Tests | 221,583 / 522 | 223,589 / 526 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. Both new app files match the existing zyra_one_journey_* classifier and are counted in developer/preview and Founder categories; no classifier change. The replaced shell layout/caches are removed; the shared old member presenter stays because member routes still use it. The card adapter reuses existing inline Cancel/Confirm actions with a guard before haptics; affected LOCK3 and paid-agreement shell tests use the replacement presenter.

Thirteen complete scoped suites: 161 passed, 3 wider Circle/Journey cases failed, no skipped cases; 12 suites pass completely. All new card/Family/actual-shell, paid-agreement, code-route lifetime, unread and LOCK3 cases pass. Analyser clean; 12-file format and pinned protected-driver checks pass. Actual k01–k19 captures and nineteen master/build pairs, 200%/320-point frames, separate real-shell samples and allowlisted manifests are in PRODUCT/APPROVED/GUARDIAN_CARD/BUILT/V2. Golden count is unchanged; these are handover screenshots. At320points/200%, the header and View/Chat/management controls stack and cards grow; rendered-line assertions keep Guardian, Ibrahim, View and Remove as whole words.

QUEUE48-R1 (written refusal, OA-ZYRA-328): the Circle regression's Seeker and Guardian cases reach the unchanged Circle, send a message and retain the same Circle state, then cannot find its composer after existing page-option/held-pull steps (first source assertion test/guardian_circle_close_integration_test.dart:552, StateError No element). Guardian-role routing bypasses the replaced Seeker cards. A third case returns from Circle, navigates Journey tab 1 and expects three legacy “Awaiting a Journey” slots (:723); it finds zero. This task replaces Seeker Guardian tab 3, and does not change the Circle presentation/options or Journey-tab empty presentation. Cause is not claimed historical. Those wider repairs are refused in this row; exact diagnostics and changed-site analysis are in CASE_LEDGER/QA. The directly affected old access-heading assertion was migrated and passes. No whole-suite or full-screen pixel-equality claim; parent visual/contract review follows.


## Queue 68 — Page dots LOCK18 V2 — 31 October 2026

Every current Founder page pager now uses one shared 30×6 active pill, 6×6 dots, six-point gaps and 35% ink. Tappable targets are 24 points high and reject revoked/replaced admission before haptics. My ZYRA Seeker/Guardian dots move below the title/greeting; their old bottom arrows are removed. Photos (including Add), current subscription profile/Family pages, peer Guardians, Filters, Journey, Guardian information and row48 Details/Access faces preserve their real counts and existing actions. Roster/wallet arrows remain; full-screen vertical photo dots and step bars remain untouched.

| Measure | Before | After |
|---|---:|---:|
| All app code | 172,102 / 339 | 172,093 / 339 |
| Developer/preview | 52,199 / 97 | 52,151 / 97 |
| Founder planned app | 33,021 / 47 | 32,973 / 47 |
| Tests | 223,589 / 526 | 224,074 / 527 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. No new app file or classifier change. 233 focused regressions, two wallet layout cases and five actual-route/lifetime/capture cases pass (240 total); 430/320-point, 200% text and actual tap/swipe/scroll paths. Image providers are explicitly decoded before capture. Analyser/20-file format and protected pinned-driver checks pass. PAGE_DOTS/BUILT/V2 holds d01–d04 beside masters, other real screens, narrow action/bottom frames, case/refusal details, hashes and text BUILD metadata. No whole-screen pixel-match claim: d03 preserves newer LOCK19 cards; request/stage data and existing framing differ.

Written refusals QUEUE68-R1–R4 (OA-ZYRA-328), detailed in QA.json: twelve wider photo-navigation haptic timing/count cases and two unchanged Profile-row lookup cases remain failures; no historical cause claimed. A representative haptic case also fails alone (3 expected, 1 actual). Explicit baseline/current comparisons prove the photo pager implementation, excluded full-screen sources, feedback helpers and Profile presenter unchanged. Profiles header grows 16→24 for the target, reducing its available photo budget by eight; this geometry change is disclosed. At320/200%, existing Focus tile text splits words and the revealed Photos Adjust label clips in the unchanged54-point tray; tiles/actions are reachable, not claimed visually flawless. Those wider layout/feedback changes need their own authorised scope. Row48's three wider Circle failures remain disclosed and were not rerun. No native/backend/upgrade action.

## Queue 51 — Guardian Circle Topics LOCK20 V2 — 1 November 2026

Built the locked All/current-Journey/Past presentation on the retained local Circle controller and transcript. Q6 Answer A corrects only the Founder preview per-member writing guard: Seeker One/Basic and Guardian One write; Guardian Basic reads and never blocks them. Shared Guardian Past keeps summary/date icons without Seeker photos. Existing Family/membership routes and old member paths remain; server/admission/release/retention policy is unchanged. Route/source/modal/render/send leases reject stale and replayed actions before feedback.

| Measure | Before | After |
|---|---:|---:|
| All app code | 172,093 / 339 | 173,794 / 341 |
| Developer/preview | 52,151 / 97 | 53,790 / 99 |
| Founder planned app | 32,973 / 47 | 34,581 / 49 |
| Tests | 224,074 / 527 | 225,743 / 530 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py; exact new presenter classifier added, new state part uses existing Founder glob. Seven complete scoped suites pass: 145 actual cases, zero failures/skips, including the three previously disclosed Circle regression failures after affected Topics fixture/key migration. Ten-file format, analyser and protected pinned-driver checks pass on Flutter 3.44.2. Day30/day31, mixed Basic/One, sharing, malformed archives, stale/replaced source and route/sheet callbacks, pending replay, feedback, drafts, transcript, unread and legacy authority are covered. No full-repository test claim.

GUARDIAN_CIRCLE/BUILT/V2 contains 42 master-fixture captures (14 normal, 14 at 1.3 text, 14 at 320 points/1.3), four real-source shell captures, 42 original-master/build pairs and twelve contact sheets; source/input/render hashes, case ledger, comparison/QA and text BUILD metadata. Photos are decoded before capture; no overflow exception. Normal type metrics, wraps, bubble/card spacing, scroll position and rectangular frame differ modestly; larger/narrow controls stack. No pixel-equality or Founder visual-approval claim; parent review follows. Native/backend/install/release changes and old path removal remain outside this row (OA-ZYRA-317). Historical Q6 preflight/refusal retained. Trace: OA-ZYRA-335; AD-AIOS-115/116/118.

## Queue 56 — Guardian Journeys photo card LOCK 8 V5 — 1 November 2026

Reused the Seeker Journey photo surface without changing its photo, fade, border, overlay defaults or stage renderer. Guardian cards use Adam's existing permitted active projection in Seeker activity order; Yusuf retains his existing no-current-Journey state. Sara alone uses the local Family Review mapping. Captions retain actual Main/Additional and View/Chat/Basic facts; selection and Open Journey validate the permitted person and keep existing owner/admission guards. Ended Journeys keeps its held sharing target. Default requests do not create cards or mutate the Seeker model.

| Measure | Before | After |
|---|---:|---:|
| All app code | 173,794 / 341 | 174,038 / 341 |
| Developer/preview | 53,790 / 99 | 54,034 / 99 |
| Founder planned app | 34,581 / 49 | 34,825 / 49 |
| Tests | 225,743 / 530 | 226,191 / 531 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. All app changes are in existing Founder preview files and remain counted in both preview categories; row 51's explicit Circle presenter classifier is unchanged. Thirteen new actual-shell/fixture checks plus 84 existing Seeker renderer, dot lease, Guardian tab and chat-owner checks pass (97 cases). Five-file analyser/format and protected Flutter 3.44.2 pin checks pass. No whole-repository test claim.

GUARDIAN_TABS/BUILT/V5 contains ten actual captures, including the three locked master cases, continued review, Additional View/Chat, multiple Journeys, actual default-empty and 200% text, with five master/build pairs. Master cases explicitly seed active Sara in detached test models; the actual default remains empty. Current shared shadows/navigation, portrait crop, type metrics and vertical card/footer geometry differ from the masters; gold-button ink follows LOCK 14 V5. At 200%, title/switcher stack, overlay text wraps and scrolls, and the action stays reachable. The same fade extends behind expanded text, with worst-white-photo contrast at least 4.5:1; all three normal PNG hashes remain unchanged and Seeker fade defaults remain equivalent. A denied card lease cannot revive after admission returns. No pixel-equality, visual-accessibility perfection or Founder visual-approval claim. These inherited renderer/palette differences are recorded as QUEUE56-R1 under OA-ZYRA-335; no unapproved surface redesign. Source/input/render hashes and BUILD/QA trace accompany the captures. Questions 8/9 answered A and retained as history; no new question, authority or server/native change.

## Queue 58 — Guardian Seeker page LOCK 8 V6 — 1 November 2026

Built the g11/g12 monogram head and two floating cards from the V6 row in the current Guardian Tabs spec. The cards grow 5:2 above their content heights; Larger Text stacks facts and scrolls. Main/Additional values and dates remain the existing sample values. The admitted shell supplies gender and Current Journey from row 56's existing `_guardianTabJourneyPeople` projection, which filters the chosen Seeker's active Journeys through `_permittedGuardianJourneys`. The selected permitted person determines both the label and guarded destination. Yusuf retains his isolated Circle and no current Journey. No new active-state, View/Chat or admission rule.

| Measure | Before | After |
|---|---:|---:|
| All app code | 174,038 / 341 | 174,295 / 342 |
| Developer/preview | 54,034 / 99 | 54,291 / 100 |
| Founder planned app | 34,825 / 49 | 35,082 / 50 |
| Tests | 226,191 / 531 | 226,494 / 532 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py; the new presenter matches the existing Founder glob and is counted in both preview categories. No classifier change. Ten new behavior/render cases and 121 affected regressions pass; six-file analyser/format and protected Flutter 3.44.2 pin checks pass. Main/Additional values, gender, selected and denied targets, stale actions, isolated Circle and 430/320-point 200% text are covered. The old paused-Sara assertion in an unseeded request-only fixture now expects No current Journey because row 56's existing projection is empty; seeded g11 is explicitly labelled. No second data-policy change or synthetic Journey.

GUARDIAN_TABS/BUILT/V6 holds nine actual captures, two full-size master/build pairs, contact sheet, case/check/QA records and explicit source/input/render/metadata hashes. Current shared shadows, type metrics, frame and canonical Journey icon differ from the original masters (QUEUE58-R1 / OA-ZYRA-335); no shared renderer redesign, pixel-equality or Founder visual-approval claim. Default-empty evidence is separate from the explicit active-Sara master fixture. Historical queue refusal remains in the row text. No native/server/BLUEPRINT/global/schedule change. Trace: OA-ZYRA-335; AD-AIOS-115/118/120.

## Queue 60 — Guardian action pages LOCK 8 V7 — 1 November 2026

Built only g07/g08: 96-point gold-ring monogram, 24-point light title, gold eyebrow, three icon/text rows and gold action with secondary back. Chosen Network family and supported Seeker names come from existing state; the existing sample Hassan attribution remains. The shell handlers, Basic-only family filter, membership/link checks and account/route/View callback leases are unchanged. No admission, private-chat, backend or native change.

| Measure | Before | After |
|---|---:|---:|
| All app code | 174,295 / 342 | 174,547 / 344 |
| Developer/preview | 54,291 / 100 | 54,543 / 102 |
| Founder planned app | 35,082 / 50 | 35,334 / 52 |
| Tests | 226,494 / 532 | 226,713 / 533 |
| Test goldens | 2,612 / 307 MB | 2,612 / 307 MB |
| Old Pause / Restart files | 39 / 1 | 39 / 1 |

Measured with SYSTEM/tools/blueprint/code_size.py. Old paragraph implementation removed. The existing LOCK19 ring implementation is extracted as ZyraGoldRingMonogram with its original dimensions, scaling, type weight and ring colour retained at that caller. V7 uses it through ZyraMonogramHead; ZyraMonogramCard reuses the floating surface. These public presenters are available to queue 67 without copying widgets; their exact API is in BUILT/V7/BUILD.json.

Eight V7 tests pass: both normal pages, actual Noor/Yusuf selection, actions/back, stale callbacks after View/route changes, and 430/390-point 200% text. The 73 existing cases across LOCK8 tabs, V6 Seeker page and three Guardian card suites passed in the combined run; that run failed only the eight new cases because the shadow-test flag was restored too late. Restoring it in each test body fixed the eight final cases. Five-file analyser/format and protected Flutter 3.44.2 pins/exec-denial pass. No whole-suite claim.

Ten actual captures (two normal, eight Larger Text top/action views), master-beside-build pairs and exact source/input/render hashes are in GUARDIAN_TABS/BUILT/V7. Normal frames/type metrics, icon glyphs, decorative ring and shared floating shadows differ from prototype masters (QUEUE60-R1 / OA-ZYRA-335); approved LOCK14 V5 ink-on-gold is retained. No pixel equality or Founder visual-approval claim. Trace: OA-ZYRA-335; AD-AIOS-115/118/120. Preflight efficiency finding, including actual byte count, is recorded once in Task14 under OA-AIOS-419.


## Queue 61 — Shared Monogram empty states LOCK22 V3 + LOCK8 V8 — 1 November 2026

One production ZyraEmptyState layout now serves existing member calls and Founder/request wrappers:96pt ring/34pt icon,21pt light title,12.5pt muted body and optional40pt outline action. Existing ZyraAddCircle invitation API delegates to it and keeps its ring tap. Obsolete custom Journey, Circle, Help search and Guardian empty layouts removed. Existing copy/actions retained, explicit Seeker Ended wording applied to both paths, and new locked g23 rendered on existing held_action. Only Guardian Sent and Introductions gain Open Network via existing leased action. Loading, status facts, V6 Current Journey fact row, Focus, placeholders and Tier3 flows retained.

| Measure | Before | After |
|---|---:|---:|
| All app code |174,547 /344|174,564 /344|
| Developer/preview |54,543 /102|54,537 /102|
| Founder planned app |35,334 /52|35,328 /52|
| Tests |226,713 /533|226,994 /534|
| Test goldens |2,612 /307 MB|2,612 /307 MB|
| Old Pause / Restart files |39 /1|39 /1|

Measured with code_size.py; no classifier change or attribution delta. Shared production state widgets remain in all-app totals, not newly attributed wholesale to Founder. Existing monogram module was already classified as preview; its optional child reuses the ring rather than duplicating it.

BUILT/V3 and BUILT/V8 hold twelve actual normal/200% captures, twelve master/build pairs, contact sheet, semantic callsite inventory, geometry/QA records and exact trace manifest. Initial normal vertical offset corrected in callers only; six final ring-centre differences are -5.8 to+3.2pt.96pt ring retained; native type/icon glyphs, frame and existing segments still differ from prototype (QUEUE61-R1/OA-ZYRA-335). Larger Text scrolls and actions remain reachable. No pixel equality or Founder visual-approval claim. Current affected checks and additional legacy-fixture failures are distinguished in QA/task note; no navigation/data rewrite to satisfy old fixtures. Efficiency overruns disclosed once in Task15 under OA-AIOS-419. No native/backend/admission/BLUEPRINT/schedule change. AD-AIOS-115/118/120.


## Queue 62 — Settings and Edit profile LOCK22 V4 — 1 November 2026

Founder Settings uses the standard large left title and existing shell back control; only duplicate bottom Membership removed. Shared Edit profile has its corrected title, three floating cards, gold master icons, dividers and right-aligned locked facts. Existing row destinations, dynamic counts, intro/note (including “cannot”), DOB/Gender locks and owner/support guards retained. Old flat answer/fixed labels and icon bubbles removed. Pause My Profile retained under separate OA-ZYRA-337; no Tier3 or classifier change.

| Measure | Before | After |
|---|---:|---:|
| All app code |174,564 /344|174,633 /344|
| Developer/preview |54,537 /102|54,545 /102|
| Founder planned app |35,328 /52|35,336 /52|
| Tests |226,994 /534|227,311 /535|
| Test goldens |2,612 /307 MB|unchanged|
| Old Pause / Restart files |39 /1|unchanged|

Measured with code_size.py; classifier and attribution delta0. Shared profile screen remains in app totals, not reclassified as Founder. 62 affected cases and47 additional cases pass; one older Guardian fixture fails before reaching Settings (QUEUE62-R2/OA-ZYRA-335), with no full-suite claim. Four-item analyser clean; format0; protected3.44.2 pins/exec-denial checks pass. Seven actual normal/200% captures, seven master/build pairs and contact sheet in UNITY_PASS/BUILT/V4. Existing Settings surface fills and native frame/font differences are shown and scoped in QUEUE62-R1; no pixel equality or visual approval claim. AD-AIOS-115/118/120.

Back verification: the full capture includes the shared member-owned nonvisual Back semantics/dismiss action and44pt left-edge sensor. Exactly one active owner/edge and real Back callbacks pass at100%/200%; no painted Back icon is outside the boundary. Preserve this member return before queue44; no duplicate or redesign added.

## Queue 63 — Network gold-ring monogram LOCK8 V9 — 1 November 2026

Network now reuses the LOCK19/21 ZyraGoldRingMonogram: public initial only, 110pt ring, 1pt rgba(169,121,46,.7), 52pt weight200 gold initial, 34pt light name/age. Old nested dark avatar removed; shared widget unchanged. Existing card/details/actions/filter/privacy and owner leases retained. No photo, surname or hidden full name in Network semantics.

| Measure | Before | After |
|---|---:|---:|
| All app code |174,633 /344|174,614 /344|
| Developer/preview |54,545 /102|54,526 /102|
| Founder planned app |35,336 /52|35,317 /52|
| Tests |227,311 /535|227,562 /536|
| Test goldens |2,612 /307 MB|unchanged|
| Old Pause / Restart files |39 /1|unchanged|

Measured with code_size.py; classifier/attribution delta0. Fifteen scoped cases pass (5 V9, 2 existing Network geometry/boundary, 8 V7 action and stale-owner cases). Four-item analyser clean, format0, protected Flutter3.44.2/five pins/both exec-denial proofs pass. Five actual normal/200% captures and native-size master/build pairs in GUARDIAN_TABS/BUILT/V9; pairs preserve build pixels exactly. Existing frame/surface/navigation/font-metric differences and heavy Larger Text title/action wrapping are shown (QUEUE63-R1/OA-ZYRA-335); reachable by scrolling with no overflow exception. Per avatar/name-only brief, broader layout redesign is refused here and deferred to queue44 visual review. No full-suite, device, pixel-equality or Founder visual-approval claim. AD-AIOS-115/118/120.

## Queue 67 — Guardian accepts/declines Family place LOCK19 V3 — 1 November 2026

Local sheet invitations now survive the owned role switch/checkpoint and feed the Guardian Basic Needs-you item and shared full page. Names, pronouns, role, relationship and seven-day deadline come from that invite. Existing isolated identity-check Continue precedes local Guardian One acceptance; developer skip grants nothing. Profile shows the Family payer; Seeker card shows funded access with Chat off (including Main), existing View retained. Decline/cancel/expiry release the local place once. No charge, service, admission-guard or live account change. Existing row60 head/card reused.

| Measure | Before | After |
|---|---:|---:|
| All app code |174,614 /344|175,146 /345|
| Developer/preview |54,526 /102|55,058 /103|
| Founder planned app |35,317 /52|35,846 /53|
| Tests |227,562 /536|228,324 /538|
| Test goldens |2,612 /307 MB|unchanged|
| Old Pause / Restart files |39 /1|unchanged|

Measured with code_size.py. Its only classifier addition is the new `zyra_guardian_family_preview.dart`, explicitly counted in both developer/preview and Founder categories; no historical files reclassified. Twelve-file scoped run271 passes, final eight acceptance cases (including added checkpoint assertions) pass; full SOURCE analyser clean,11-file format0, protected3.44.2/five pins/exec-denial checks pass. No full-suite claim.

GUARDIAN_CARD/BUILT/V3 holds nine actual normal/200% captures, nine native-size master/build pairs (build pixels preserved exactly), contact sheet, QA and exact manifests. Shared frame/type/icon/shadow differences, source notification/linked-summary facts and existing 200% dashboard/Profile/nav limits remain visible (QUEUE67-R1/R2, OA-ZYRA-335). Scoped offer actions and payer row reachable by scrolling; no pixel equality, full accessibility-quality or Founder visual-approval claim. Read-cost caveat, including parent guard-helper overrun, is in QA and the single task note under OA-AIOS-419. AD-AIOS-115/118/120; DR-ZYRA-291/221.


## Queue 120 — Remove recovery email — 18 November 2026

Founder removal brief: `PRODUCT/APPROVED/PHONE_ACCESS/BRIEFS/FIX_BRIEF_2026-11-18_REMOVE_RECOVERY_EMAIL.md` (AD-AIOS-149; OA-ZYRA-316). Measured after line 119 commit `7ac11bc8` and the bounded removal.

| Measure | After |
|---|---:|
| All app code | 175,663 lines / 344 files |
| Developer and preview code | 48,992 lines / 76 files |
| Founder planned app | 39,052 lines / 50 files |
| Test code | 241,095 lines / 589 files |
| Test goldens | 3,061 images / 335 MB |
| Old Pause / Restart files | 41 / 1 |

Client code decreased by 1,183 lines and one file. Four recovery-only test files were retired; useful provider tests from the mixed file remain in `welcome_provider_entry_test.dart`. The five retired files were moved to the sole `~/_to_delete/ZYRA_LINE120_RECOVERY_EMAIL_2026-11-18/`, retaining their original paths. No migrations or server changes. Exact checks, source hashes and retirement destinations: `PRODUCT/APPROVED/PHONE_ACCESS/BUILT/LINE120/LINE120_AS_BUILT.json` and `LINE120_CHECKS.json`. Live: no; no phone install.
