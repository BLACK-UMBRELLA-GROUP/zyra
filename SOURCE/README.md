---
id: DOC-ZYRA-0127
type: GUIDE
status: CURRENT
feature: CODE AND TOOLS
purpose: ZYRA — Flutter Source
links: []
owner: ZYRA chat
---

# ZYRA — Flutter Source

Matrimonial platform for a faith community. Specs live in `../APP/`, decisions in
`../SYSTEM/DECISIONS_REGISTER/DECISIONS_V1.md`, session reports in
`../REPORTS/CURRENT/`. Read those before changing anything here.

## Device testing — THE CONFIRMED, CORRECT WAY (2026-07-19, hardened 2026-08-01)

Before running, export `ZYRA_DEVICE_ID` and (for PROFILE or DEBUG) `ZYRA_INTERNAL_FOUNDER_UUID` in your private shell environment. See the root `README.md` and `.env.example`; the script does not load an env file automatically. Actual identifiers are no longer stored in `run.sh`.

**Every AI session giving Shakeel run instructions must use this — and
only this:**

```
cd "/Users/shakeelahmad/Developer/DEVELOPMENT/ZYRA/SOURCE" && ./run.sh
```

ONE LINE, joined with `&&` — corrected 2026-08-14. This block gave two
lines, which is two pastes and two Returns, and directly contradicted
CLAUDE.md §1, where the Founder confirmed the joined form twice on
2026-08-08 ("THIS IS THE CORRECT VERSION", then "THIS IS NEW TERMINAL
CODE"). Two sources of truth for the one instruction that has already
cost two sessions is exactly the failure CLAUDE.md exists to prevent.
CLAUDE.md is the source of truth; this file follows it.

`run.sh` defaults to a profile build (safe untethered) and prints what
to expect. `./run.sh dev` = debug + hot reload, cable must stay in.
Added 2026-08-01 after the debug-mode trap caught a second session —
documentation alone didn't prevent recurrence, so the safe mode is now
the default mechanically.

Raw equivalent, if the script can't be used:

```
flutter run --profile --flavor production --dart-define=ZYRA_INTERNAL_FOUNDER_ACCESS=true --dart-define=ZYRA_INTERNAL_FOUNDER_UUID="$ZYRA_INTERNAL_FOUNDER_UUID" -d "$ZYRA_DEVICE_ID"
```

- `ZYRA_DEVICE_ID` is your local intended device identifier (confirm with
  `flutter devices` if it changes).
- **`--profile` is mandatory for untethered testing.** Plain
  `flutter run` installs a DEBUG build; iOS kills debug (JIT) apps the
  moment the cable is unplugged and refuses to cold-launch them from
  the icon (white screen → instant close, every time, until
  reinstalled). This looked like a mystery crash for hours on
  2026-07-19. It is not an app bug. Never diagnose "crash after
  unplug" or "won't open from icon" without first asking which mode
  the build was.
- Profile builds: survive unplugging, launch from the icon like a real
  app, keep the DevNavOverlay Back/Home buttons (gated `!kReleaseMode`),
  no hot reload — replug and re-run to pick up code changes.
- Plain `flutter run` (debug, hot reload) is fine ONLY while the cable
  stays connected. Avoid iPhone Mirroring during a debug session — the
  two interfere.
- Full background: `../REPORTS/ARCHIVE/ZYRA_FABLE_BUILD_REVIEW_2026-07-19_V1.md` §7.

## Developer panel

The signed-in ZYRA Founder can tap a page heading across the planned Seeker
and Guardian preview to open **Developer** (LOCK 31 V2, queue line 123).
The panel verifies the pinned Founder account, project, server claim, exact
session lifetime and account generation. The sheet opens only after a fresh
check succeeds and the tapped title still belongs to the foreground route.
Covered or retired title callbacks cannot reopen it.

The four **View as** choices switch only local role, plan limits and locks.
Active sample Journeys use Sara, Maryam and Noor; the Journey and Stage
pickers open the chosen Journey at one of the nine canonical preview stages.
The existing request, history and Introduction selectors remain, alongside
My ZYRA presets, Seeker inactivity previews and shared error pages.
Guardian views have no NOTICES section. Samples use the existing local
presentations and actions, with no server writes or product events.

**Unverified** uses the ordinary Profiles or Guardian Network preview with
hidden town and surname, blurred member photos, and verification actions in
place of requests. Guardian linking waits for verification. These remain
local sample states; the preview cannot finalize live verification.
**Setup unfinished** supplies the Request a Journey gate only until line
121 supplies the setup card and continuation. Start sign-up also waits for
line 121; Everything omits the unavailable setup card. If real membership
is missing or unreadable, the approved start and Clear state are local
Seeker One samples, labelled “Viewing as Seeker One · real plan: none”.
No server membership is granted.

App Lock, backgrounding or a temporary verification failure withdraw sample
actions. A fresh check of the same authorized session restores retained
choices. Signing out, session replacement or loss of the server claim clears
them. **Clear sample data** resets the controls and restores the real view,
with the approved local fallback above when needed.

Run the mocked panel, state, entry and local verification regressions through
the protected driver with the pinned SDK:

```sh
node tooling/no_git_driver.mjs flutter test --no-pub test/zyra_developer_panel_test.dart test/zyra_developer_samples_test.dart test/zyra_developer_panel_entry_test.dart test/line123_preview_journey_model_test.dart test/line123_identity_panel_preview_test.dart
```

The [as-built handover](../REPORTS/CURRENT/ZYRA_DEVELOPER_PANEL_AS_BUILT_CURRENT_VERSION_V1.md)
records title coverage, evidence and final verification. This task has no
migration, native build, phone installation or delivery.

## Founder preview Help & safety

LOCK 37 adds Contact support, Report sent, Advanced, Download my data,
Delete my account and Privacy & data to the local Founder preview for Seeker
and Guardian. Contact, report, export request and account closure use sample
state only. LOCK 51 makes the three legal rows open the local sample reader;
hosted documents remain outside this preview. The closed-page Close action exits the preview.
The focused checks are in `test/zyra_help_safety_preview_test.dart` and
`test/browse_options_menu_test.dart`.

## Founder preview email settings and templates

LOCK 39 changes Settings → Notifications & emails to the sample-only em90
page. Its five switches belong to the current preview account session;
only Journey emails can turn off the corresponding email decision. The 16
approved email samples share one HTML, plain-text and Flutter preview source
in `lib/dev/zyra_email_templates.dart`. This code does not send email or set
device notification permissions. The future email service must provide real
member values and approved action links. The focused checks and optional
430 × 932 capture are in `test/zyra_email_preview_test.dart`; the capture runs
with `--dart-define=ZYRA_LINE133_CAPTURE=true` and writes to
`build/line133_preview/em90.png`.

## Founder preview privacy and security

LOCK 40 adds Settings → Hidden and blocked, App lock, and Sign-in & security
for Seeker and Guardian sample accounts. The hidden and blocked list shows only
the member's own choices; Show again and Unblock do not restore old requests or
Journeys. App lock and the two phone privacy switches use account-bound local
device preferences. Existing enabled App lock users retain Straight away;
newly enabled users start at 1 minute. Four sensitive sample actions ask the
phone's native Face ID or passcode check before changing preview state, and a
cancelled check changes nothing. Sign-in devices and the away rules are sample
display only; there is no live device-session or inactivity service here.
The focused checks are in `test/zyra_privacy_security_preview_test.dart`,
`test/zyra_privacy_sensitive_actions_shell_test.dart`, and
`test/visual/line134_privacy_security_capture_test.dart`. The 430 × 932
captures stay under `build/line134/screens`.

## Founder preview account recovery

LOCK 50 adds Can’t sign in? to the sample Welcome screen. The recovery page
returns to Welcome with the sign-up chevron, and Contact support shows the
preview notice. Sign-in & security offers the other provider as a backup for
the current sample profile, including when only this phone is signed in.
The preview records Added locally for the sample. Real support and provider
linking are deferred under OA-ZYRA-402.
Welcome scrolls as one when Larger Text makes its content taller than the
screen; fitting screens keep their existing positions and stay still.
LOCK 14 V9 correction 4b keeps live wordmarks on one line: their resolved
font and tracking grow with Larger Text until the available content width
is full. Fitting wordmarks retain their inherited scale and layout.

The focused checks are in
`test/visual/line148_account_recovery_capture_test.dart` and
`test/visual/line148_lock50_rebase_proof_test.dart`. The latter covers Switch
profile ownership and 375/430 widths at 1.0, 1.3 and 2.0 text scales. Set
`--dart-define=ZYRA_LINE148_CAPTURE=true` to write the 430 × 932 captures to
`build/line148/screens`.

## Founder preview Seeker Journey

The Seeker Journey tab uses the locked Profiles card: a circular portrait,
full name, the other member's ONE pill, stage progress, facts and next step.
Continue Journey uses the shared PF-17 ivory button. Swipe or tap the place
dots to change the current Journey; options and Continue retain their existing
person-bound routes. A free place opens Profiles. Basic keeps one place and
its existing plans card. No layout selector is available.

This is the local Founder preview; membership, admission, no-Journey and
Guardian behavior retain their existing owners. Overflowing card content can
scroll inside its fixed viewport, preserving whole words and reachable actions.
The focused checks are `test/visual/lock13_journey_tab_test.dart`,
`test/visual/lock24_tab_spacing_test.dart`, `test/zyra_photo_text_fade_test.dart`
and the LINE155 cases in `test/zyra_developer_panel_entry_test.dart`.
Run through the protected driver with `--no-pub`; enable
`--dart-define=ZYRA_LINE155_CAPTURE=true` to save the four size/scale replays
and action captures under `build/line155/`.

## Founder preview phone review batch 2

PF-8–PF-20 / Q249 use the existing preview routes. Guardian Network shares
the Profiles card: swipe between families, tap between photo pages. The
selected Seeker and family travel with each action; unverified photos remain
blurred on the card, photo pages and confirmation heads. Seekers cards name
the Seeker whose Circle they open. Guardian choosers show only the name.

Main Guardians always see past summaries. Additional Guardians see the
count-free Past pill and its locked empty state until that Seeker shares.
The Main Guardian card has an Always shared row. Journey requests use one
eligible Main-Guardian Seeker and add read-only Past outcomes about that
Seeker. Ended Journeys opens from Guardian My ZYRA, retaining its tab bar.
Its count and newest-first list use the same authorized rows, with first
names, dates and a history icon only. Missing client history remains empty;
the client currently has no independent Yusuf history reader. Existing rich
compatibility disclosure guards remain separate from summary access.

The shared default action uses ivory chrome and espresso text; disabled
actions fade only their surface and border, keep an opaque label, and reject
taps. Selected/sent controls retain their approved gold treatment. ONE is
centred below the name on the affected cards. The profile-video changes
remove the no-sound labels while retaining the player and trim behavior.

Run the focused `line156_*` suites through the protected driver with
`--no-pub`. `--dart-define=ZYRA_LINE156_CAPTURE=true` saves named captures
under `build/line156/`; the direct text-audit helper records strict rendered
text proof at 375 × 812 and 430 × 932, scales 1.0 and 1.3. Network route tests
use the existing admitted Founder scope with a synthetic local auth client.
These changes add no live readers, device build or phone delivery.

## Founder preview phone review batch 3

PF-22–PF-24 / Q250 restyle the existing Circle options, Guardian Journey
card and Guardian card options. Circle uses the member's shared profile
photo 1 for a Seeker and white initials on each Guardian's own gradient.
Mute actions, report guidance, membership access and the existing removal,
Main Guardian and device-authentication routes keep their current owners.

Profiles, Network, Seeker Journey, Guardian Journeys and Seekers use a
64 pt portrait beside one text block when the measured header content
cannot fit its available height. Larger layouts retain their locked
measurements. This remains the local Founder preview. Phone delivery is
the separate Founder-present step for lines 155, 156 and 157.

Run the focused `test/visual/line157_*_test.dart` suites through the
protected driver with `--no-pub`. `--dart-define=ZYRA_LINE157_CAPTURE=true`
refreshes the named screenshots and strict text reports under `build/line157/`.

## Founder preview full profiles

Profiles and full profiles share the LOCK 4 V5 card, including Main Guardian
and Compatibility rows. Full profiles use the entry's title and current
Journey or request action. Tap the card to step through its photo pages.
At Larger Text, a fact tile takes the full row when a whole word cannot fit
its half-width tile; words, including hyphenated places, stay intact.
These routes use local Founder sample state.

## Founder preview Membership

LOCK 42 replaces Profile → Membership for Seeker One and Guardian One. The
page uses the shared Settings row, page title and floating surfaces. Billing
amounts come from the membership catalogue; the local account's read-only
sample record supplies its date and trial field. No record means no date or
trial wording. There is no new developer control or live purchase reader.

Compatibility Unlocks and Compare plans open their existing pages. In the
Seeker One preview, ZYRA Family places opens the LOCK 55 calculator. Moving
either slider keeps the combined count at ten or fewer. The estimate uses
the catalogue and the button shows a preview message. It cannot start a
purchase or change a membership. Guardian coverage and Restore purchases
keep their preview messages.

Cancel membership opens the LOCK 47 offer for an eligible
sample account. Continue to cancel and ineligible accounts use the existing
App Store subscriptions action. A Family-covered member sees an informational
payer card without a Cancel action. Basic members retain the existing plans
page.

Focused behavior tests are `test/zyra_membership_preview_test.dart`; actual
Profile routes, external-action mocks and rendered-text checks are in
`test/visual/line136_membership_capture_test.dart`. Enable its five master
captures and narrow-screen replay with `--dart-define=ZYRA_LINE136_CAPTURE=true`.
The output stays under `build/line136/`. The as-built record is
`../PRODUCT/APPROVED/MEMBERSHIP_PAGE/BUILT/LINE136/HANDOVER_2026-11-24.md`.

## Founder preview Offers

LOCK 47 adds the Pause card on Seeker Delete, a plan-only Profile header,
Growth and Normal cancellation offers, and the four plan gifts in My ZYRA.
The Developer panel selects the preview offer mode, Eid, and Ramadan state.
Eid gifts and Ramadan entries are local samples. The Ramadan preview is off
until selected. Continue to cancel opens App Store subscriptions.

Replay `test/visual/line142_offers_preview_test.dart` through the protected
driver. Enable the visual run with `--dart-define=ZYRA_LINE142_CAPTURE=true`.
Captures are saved under `build/line142/screens/`.

## Founder preview Edit profile

LOCK 45 replaces the old Edit profile sections with Photos and video,
About you, Journey Bio and Partner preferences. About you uses the existing
sign-up presenters with Done; Journey Bio edits one existing section at a
time. Counts come from the current local draft. Name, age and gender are
locked, and the inline contact support link opens the existing sample form.
No edit reads or writes a member account. The same photo-rules widget appears
under sign-up Photos and Edit profile's Photos row.

The focused route and rendered-text checks are in
`test/visual/line139_edit_profile_capture_test.dart`. Enable the four master
captures and the 375/430, normal/Larger Text replays with
`--dart-define=ZYRA_LINE139_CAPTURE=true` through the protected test driver.
They write to `build/line139/`, turn real shadows on, repaint after auditing
and hash the actual saved PNGs. The underlined-link audit control is
`test/line139_underlined_text_audit_test.dart`.

## Founder preview Help & support

LOCK 43 replaces the Founder Help page for Seeker and Guardian. Settings and
Safety & advice open the same searchable, topic-filtered FAQ page. One answer
opens at a time; Contact us opens the existing local Contact support form.
The identity Privacy guidance link uses the same FAQ page and a guarded local
Contact support route, including its sample confirmation and return to Help.
The title stays visible while the content scrolls, and the contact card follows
the answers or sits at the bottom when there are no results.

`lib/data/help_content.dart` supplies both Founder and retained Help. Its six
topics contain the locked answers first, followed by current retained questions.
The unused request-only list has been retired in queue line 159.
These are bundled answers and local preview actions; no support message is sent.

Focused behavior and rendered-text checks are in
`test/visual/line137_help_support_capture_test.dart`. Run them through the
protected driver with `--dart-define=ZYRA_LINE137_CAPTURE=true` to save the five
states at 375/430 widths and normal/Larger Text under `build/line137/`.

## Founder preview Pause and Private mode

LOCK 44 supplies local sample pages at Settings → PRIVACY → Pause My Profile
and Private mode for Seekers. Guardians have neither row. Pause hides the
sample profile and refuses new outgoing request writes while retaining existing
requests and Journeys. Private mode hides it from discovery, permits outgoing
requests and is restricted to Seeker One; a downgrade turns it off. Settings
and page actions use the existing route/account freshness guards.

Q225 makes Pause a manual break: it stays on until the member chooses
Show my profile again. While paused, the Profiles tab shows the locked calm
card, with its usual navigation, instead of the deck. Ordinary requests,
Introductions and Ended Journey requests share the same pause admission,
including developer samples. Existing requests and Journeys remain available.
There is no server enforcement, member data, native build or phone delivery.

Focused policy/model tests are `test/zyra_pause_private_preview_state_test.dart`
and `test/zyra_pause_private_model_test.dart`. Actual Settings routes and focused
rendered-text replay are in `test/visual/line138_pause_private_capture_test.dart`;
its optional seven master captures use `--dart-define=ZYRA_LINE138_CAPTURE=true`
through the protected driver and write under `build/line138/`.

## Founder preview Profile pages

LOCK 46 replaces Your places, Switch profile, Invite someone to ZYRA,
Request restart and the Make Main Guardian confirmation in the local Founder
preview. Both roles use the shared ivory pages. One-role accounts can start
the other role's sample sign-up; Guardian Basic and accounts with no Seekers
retain the approved Your places page. The Developer state list includes the
three locked one-role and no-Seeker fixtures; selecting another state resets
them.

Copy and Share pass only the displayed sample invite link. Restart retains
membership, age, pause and one-send admission. Make Main presents the approved
B1 sheet before the existing native authentication boundary; cancellation
changes nothing. No member data or server connection is added.

Focused route and native-boundary mocks are in
`test/visual/line140_profile_small_pages_capture_test.dart`. Its bounded replay
uses `--dart-define=ZYRA_LINE140_CAPTURE=true` through the protected driver,
covering 375/430 widths at normal and Larger Text with real shadows. Screens
and audit records stay under `build/line140/`. The as-built record is
`../PRODUCT/APPROVED/PROFILE_SMALL_PAGES/BUILT/LINE140/HANDOVER_2026-11-27.md`.

## Founder preview small-screen fit

LOCK 4 V5 / Q240 reserves a fixed 12 pt gap below the Profiles/full-profile name block, including the introduction byline when present, before the fact tiles. The shared card keeps its existing photo sizing, scroll policy, ink, ONE pill and tile styling.

Journey request and Profile names wrap, and Profile actions flow to another
row when they need space. Guardian Journey access shows the stage number and
name on separate lines and stacks View above Chat below 400 points. The four
quick-access tiles keep equal widths. Video badges, the Guardian Open Journey
button, the Scan caption and unbroken reference codes follow LOCK 14 V9.

## Founder preview build-check corrections

Line 145 carries the approved outlined icons, Main Guardian border, ivory
selected pills, shared avatar placeholder and prepared Guardian Journey photo.
Floating surfaces retain the locked Flutter shadow values. Guardian Journeys
keep the LOCK 24 clearance above the tab bar. Capture tests enable real shadows
and write opt-in evidence under `build/line145/`; ordinary tests leave BUILT
screenshots untouched. These corrections remain local Founder preview behavior.
The g11/g12 goldens follow Q214, with matching SOURCE and SYSTEM manifest rows.

## Founder preview Journey request and profile limits

LOCK 48 shares one limit across Profiles, full profiles, Introductions and
restart requests. Seeker Basic can have five sent requests waiting, and Seeker
One can have twenty. The Sent tab shows the count. Incoming requests have no
cap. Cancellation, acceptance and expiry return a waiting spot. The older
member-app Consider fixtures do not set the Founder preview limit.

Seeker Basic Profiles shows its 25-profile allowance in a four-hour window
starting with the first view. It counts distinct profiles in that window and
shows the refill time. Seeker One does not have the count bar. These are
detached preview rules only. There is no server enforcement in this change.

LOCK 14 V9 / Q241 uses the stronger secondary ink for the purchase disclosure
paragraph reached through the Basic comparison route, for either current role.
Other purchase presenters retain their existing disclosure defaults.

The locked threshold states can be captured without adding any sample people:

```sh
node tooling/no_git_driver.mjs flutter test --no-pub --dart-define=ZYRA_LINE146_CAPTURE=true test/line146_limits_test.dart test/visual/line146_limits_capture_test.dart
```

The fixture seeds the count inside its own shell. It is never passed by the
running app. The test outputs go to `build/line146/`.

## Founder preview family introductions

LOCK 49 replaces the private Guardian connection chat in the authorized sample
preview with Main Guardian approval and set replies. “Let us think about it”
stays open without a deadline; the sender sees that reply and the receiving Main
Guardian can later choose either remaining reply. Both Seekers answer privately.
“Change my answer” reopens only the member's saved answer while the other Seeker
has not answered. Both yes uses the existing Journey-place preparation; any no
produces the same neutral Past result for both.

Ask my Guardians shares each introduction once into the current owner's Circle
Main through its verified preview navigator. All rows, replies, demo transitions
and Circle attachments use fictional local sample state. No message, contact
detail, server write or new identity switch is introduced.

Focused checks are `test/line147_family_introduction_test.dart`,
`test/line147_q227_test.dart`, and the LOCK 49 routes in
`test/zyra_developer_panel_entry_test.dart`. Enable `ZYRA_LINE147_CAPTURE=true`
through the protected driver to write the focused PNGs and raster reports under
`build/line147/`.

## Founder preview legal pages

LOCK 51 opens Privacy policy, Terms of use and How photos are kept safe in the
detached Founder preview. Settings → Privacy & data and the Terms of use and
Privacy policy links in purchase disclosures use the same reader. It keeps its
section navigation visible while the text scrolls, and Read next stays on the
same route. The content comes from the fixed V365 sample table. The web address
is displayed as text. Restore purchases still shows its preview notice.

## Phone review batch 1 (line 151)

Native launch and the app-switcher cover use plain ivory. Configured app entry
paints the existing styled Splash in its first Flutter frame through the normal
startup and account gates. The accepted wordmark size cap is retained.

Profiles and full profiles share an ivory Main Guardian row without a Verified
badge or action. Tapping it leaves the photo page unchanged; the Compatibility
row and ordinary photo regions retain their actions. Common cards retain
`ZyraColors.cardSurface` and the shared soft shadow.

The locked Compatibility page shows the two admitted photos, dotted connection,
three facts, canonical area names and split Unlock balance. Revealed page one
shows admitted Guardian initials and surnames, with up to three existing Strong
areas wherever the revealed reader opens; page two and entitlement guards are
retained. Unverified viewers see the other portrait blurred, first name only,
and Guardian initials with relations. An absent roster omits the Guardian card
and absent photos use monograms. Sample identities enter only through the
protected preview callers. Unlocks examples keep one measured
height across all 14 pages at the current width and text scale.
Compatibility opened from sample Introductions or Circle withdraws its data
and controls when its opening sample lease, profile route, caller admission or
person visibility ends.

Focused checks are `test/line151_card_rows_test.dart`,
`test/line151_launch_store_test.dart`, `test/zyra_startup_routing_test.dart`,
`test/global_dev_overlay_test.dart`, `test/line147_admission_test.dart`, and the two
`test/visual/line151_*_capture_test.dart` files. Run through the protected driver
with `--no-pub`; `--dart-define=ZYRA_LINE151_CAPTURE=true` writes screenshots and
strict rendered-text reports under `build/line151/`. Real iPhone cold-start
proof and delivery are separate authorized steps.

## Rendered text audit

For each local queue line, run the whole-project analyzer, ordinary regression,
and focused rendered-text replay for the screens or fixtures it changes through
`node tooling/no_git_driver.mjs flutter ...`. The focused replay uses the
relevant line 126 capture tests and `test/zyra_rendered_text_audit_controls_test.dart`.
The four full-screen corpus drivers are opt-in and are not a local landing gate.

The `Full text audit` job in `.github/workflows/zyra-ci.yml` runs the full
normal and Larger Text corpus at 375 and 430 widths on each main push and the
nightly schedule. Q239 assigns the 23 registered suites to 19 fixed jobs:
five normal-375, five normal-430, four large-375 and five large-430. Each has
a 20-minute process deadline inside a 25-minute job budget. The normal-375
driver retains its existing `normal` report setting and measures 375 × 667 at 1.0.

Each job attaches its complete audit, per-item raster observations and coverage
manifest, including exact suites, viewport, shard and head/run/attempt identity.
The dedicated union proof requires all 19 matching reports and zero unresolved
coverage gaps in each setting. A fixture failure cannot pass this proof merely
because it wrote JSON. Generic hosted reporting remains nonblocking for other
lines; Q239 requires the actual strict union proof to pass before line 144 is BUILT.

Hosted calls opt into `ZYRA_FULL_TEXT_AUDIT`, `ZYRA_TEXT_AUDIT_ITEM_REPORT` and
the existing `ZYRA_LINE126_REPORT_ONLY` mode. Style findings retain their actual
failed status, ratios and raw evidence. Failed fixture processes still fail. Local default
and focused replay remain strict, with the existing coverage and 4.5:1 / 3:1
thresholds. No product colour pass is implied by a completed hosted report.

## Backend

Supabase project `sxoaxonzjqkgajmlagyk`. Config in
`lib/config/supabase_config.dart` (gitignored, real values in place).
Migrations source-controlled in `supabase/migrations/` — keep them in
sync with the live project (`list_migrations`) after any DB change.

## Chapter 3 bank — line 196

The app asks the retained 72 Chapter 3 questions for brothers and 71 for
sisters. Chapter 4 keeps 70 counterpart questions for brothers and 71 for
sisters. Counts and progress derive from the active bank; retained IDs and
values keep their meaning. Exactly 32 retired IDs remain opaque in restored
answer drafts and checkpoints so a later ordinary save keeps their saved
values. They appear in no active question, progress total or scoring unit.
This app change and the marked SQL test mirror do not update the server’s
question list; SERVER_CATCH_UP row 1 remains open until server work is authorized.
The line 191 inventory covers the retained questions and excludes retired IDs.

Focused checks use the protected driver with `--no-pub`: onboarding structure,
Stage 1 manifest/validation/applicability, compatibility editors and onboarding
checkpoint persistence. No live database or migration is involved.

## Chapter 3 wording and local answers — line 197

The 26 approved question fixes use the frozen
`PRODUCT/APPROVED/QUESTION_BANK/DATA/existing_question_fixes.json` data.
The local Founder preview moves earlier answer words, partner lights and
hard exclusions together with a checkpoint revision. Seven changed meanings
clear their local answer and settings; the removed q38 option clears only
that choice. q37 expands the combined days into two picks. Merged partner
settings retain the stricter choice. Newly offered options remain unset.
The sisters' q26 vocabulary and settings about sisters remain unchanged.

This conversion runs only at explicit local preview restores and saves,
including signup continuation and rollback. It preserves unrelated and
retired saved values outside visible counts. The revision travels in the
detached preview checkpoint; it is never sent to a member row. Ordinary
server-backed restore/save paths retain their existing behavior. Server
catch-up row 3 remains separate. Line 191 includes these 26 changes in
all 24 display catalogs. Historical mappings still use original values.

Focused checks run through the protected driver with `--no-pub`:
`test/line197_question_bank_test.dart`, `test/line197_answer_move_test.dart`,
`test/line197_preview_checkpoint_test.dart` and
`test/visual/line197_question_wording_capture_test.dart`, alongside the
existing onboarding/editor regressions. The capture test writes the actual
question pages to `build/line197/screens/` with
`--dart-define=ZYRA_LINE197_CAPTURE=true`; it checks 430 × 932 and 375 × 667
at normal and Larger Text sizes. No native build or phone delivery is part
of this line.

## Languages and on-device translation — line 191

Every word change goes into all 24 language files in the same change; run the two language checks:

```sh
node tooling/no_git_driver.mjs flutter test --no-pub test/zyra_language_source_scan_test.dart test/zyra_language_catalog_test.dart
```

The hosted Flutter gate runs both checks even when affected-test selection would omit them.

The Founder preview follows the phone language or the saved device choice. Arabic, Urdu, Persian and Pashto use right-to-left layout; numbers and dates follow the phone region. Member text and identity values keep their original content. Translate runs on the phone for supported pairs after a tap. The approved translation libraries require iOS 15.5 or later; Android native integration is held for line 195.
