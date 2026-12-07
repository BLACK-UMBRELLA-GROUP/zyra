---
id: DOC-ZYRA-0604
type: PLAN
status: CURRENT
feature: QUESTION_BANK
purpose: Codex brief - remove 32 of the 33 "descriptive only" Chapter 3 questions (no partner question, not scored, not shown) from the question bank (ch3_q19 kept, Founder 7 Dec)
links: [DR-ZYRA-459, DOC-ZYRA-0037]
owner: BLACK UMBRELLA GROUP Claude chat
---

# BRIEF — DROP THE 33 "ABOUT YOU ONLY" QUESTIONS — 6 DEC 2026

**Founder, 6 Dec 22:47 Riyadh (BLACK UMBRELLA GROUP Claude chat):** "SO THE QUESTIONS THAT ARE NOT IN CHAPTER 4 THE 33 OF
THEM HOW DOES IT HELP THE APP THEM". The main chat checked: they have `ch4Status` none, so they are not scored
(`onboarding_bank_contract.dart` ch4Scored false), skipped by the compatibility quick check, have no partner question and
are never shown on a profile. Clickable answer: **"Drop them all"** (DR-ZYRA-459).

`Needs: none`. Line budget: 6 hours or 3 failed full runs. Public repo: no private material in any changed file.

## The 32 question ids to remove (Chapter 3 Classification V3, "NONE")

**Amended 7 Dec 2026 (Founder, Chapter 3 review buttons: C3-17 "Add"):** ch3_q19 Mahr expectations is KEPT, not removed. It gets a partner question in a later line; leave it exactly as it is in this line.
ch3_q10, q17, q21, q27, q32, q41, q42, q45, q58, q59, q62, q69, q76, q77, q79, q80, q82, q83, q88, q89, q91, q92,
q93, q94, q96, q98, q99, q100, q101, q102, q103, q104.

## What to build
| # | Build |
|---|---|
| 1 | Remove the 32 listed above from `SOURCE/lib/data/chapter3_categories.dart` (`ch3_q19` stays). Keep every remaining id exactly as it is (no renumbering): ids are saved answer keys. |
| 2 | Everything that counts or lists Chapter 3 questions follows the bank (category counts, progress "n of N", guidance in `onboarding_category_guidance.dart`, `onboarding_bank_contract.dart`, the planned-app compatibility editors, the quick check). Chapter 3 becomes 72 for brothers and 71 for sisters (q19 kept, still without a partner question until its own line) (q39 is men only); Chapter 4 is unchanged (71 in the bank; 70 for brothers, 71 for sisters). No fixed totals: work them out from the bank. |
| 3 | Saved answers to the removed ids are left where they are: no data deletion, no migration, no live server or database change (design-first rule). **Founder 7 Dec (clickable "App now, server list later (Recommended)"): build the app side now.** The test mirror of the bank follows it: remove exactly the 32 rows inside the `-- BEGIN/END DART-GENERATED BANK` block of `supabase/tests/zyra_onboarding_bank_suite.sql` by hand (see Pre-flight), so the focused test proves the block equals the Dart bank. Nothing else under `supabase/` changes. The server's own copy is row 1 of `PRODUCT/APPROVED/SERVER_CATCH_UP/SERVER_CATCH_UP.md`: when this line lands, set that row's "App side" cell to BUILT. |
| 4 | Update `APP/Onboarding/SEEKER ONBOARDING QUESTIONS/Chapter 3 Classification — Ch4 Mapping.md` and `Summary.md`: a dated note at the top saying 32 of the 33 NONE questions were removed on 6 Dec 2026 (DR-ZYRA-459; `ch3_q19` kept, Founder 7 Dec), with the new totals. Do not rewrite their history. |
| 5 | Tests that count or name these questions follow the bank; add one focused test that no Chapter 3 question other than `ch3_q19` has `ch4Status` none (q19 keeps none until its own partner-question line). |

## Checks
Protected driver from SOURCE/README.md: `node tooling/no_git_driver.mjs flutter analyze` clean and the focused tests
for the changed files pass (`flutter test --no-pub` through the driver). No new whole-app test as the gate (lesson S44).
Run `python3 "../BLACK UMBRELLA GROUP/SYSTEM/TOOLS/fable_public_check.py"` on every changed .md file.

## Not in this line
Server, database or live data changes (the test mirror in step 3 is not one: it follows the bank); new partner questions; any change to the 72 kept questions or their wording (the other 7 Dec Chapter 3 review changes - merges, deletions, new questions, deal-breakers - come in their own lines).

## Pre-flight 7 Dec (question check, 09:57 UK)

Corrected, meaning unchanged: the 32 (not 33) in the purpose and steps 1 and 4; step 5's new test allows `ch3_q19` (kept
with `ch4Status` none until its partner-question line); kept total 72 (71 for sisters).

| Check | Finding |
|---|---|
| Spec, LOCK, masters | None of its own: Founder-named task (DR-ZYRA-459; q19 from the 7 Dec Chapter 3 review). No master: no page changes its look - questions go and counts follow the bank |
| States and sizes | Unchanged, shared: the sign-up Values pages, Your Preferences, the compatibility editors and the quick check keep their current empty, loading and error states and their 375 × 667 and Larger Text behaviour; nothing gets longer. All 11 groups keep at least 2 questions (Personality & Connection 2; Communication & Conflict, Digital Life and Education & Career 4 each), so no group goes empty |
| Files that read the bank | `lib/data/chapter3_categories.dart`, `onboarding_bank_contract.dart`, `onboarding_category_guidance.dart` (descriptions only, no counts), `lib/dev/zyra_planned_compatibility_editors.dart`, `lib/screens/onboarding/compatibility_category_intro_screen.dart`, `lib/screens/onboarding/values_preferences_flow.dart`, `lib/screens/profile/compatibility_result_quick_check.dart`, research tool `tools/compatibility_stage1/bank_adapter.dart`. No fixed totals in `lib/` |
| Tests that count or name the 32 (step 5) | `test/onboarding_structure_test.dart` (104 and 103 per gender, 105 rows, ids 1-104; its drift sample `ch3_q104` moves to a kept row), `test/compatibility_stage1_manifest_test.dart` (105 / 72 / 71, ids 1-104), `test/compatibility_stage1_validation_test.dart` (information-only sample `ch3_q62` moves to `ch3_q19`, the only one left). Preference counts do not change (71 and 70, `test/compatibility_stage1_applicability_test.dart`). Other tests that read `chapter3Categories` follow the bank |
| History, unchanged | Migrations, `supabase/production/001_baseline.sql`, `test/zyra_oa198_replay_bridge_artifact_test.dart` and its fixture name these ids as history: do not change them |
| Order | Line 191 (LOCK 54 §4: every app word in language files): if it is BUILT first, the 32 questions' entries in the language files go with them (step 2); no other translation changes |
| **Step 3 server stop: answered 7 Dec (app now, server list later)** | The server keeps its own copy of the bank: `public.zyra_onboarding_questions` holds all 104, and the sign-up completeness check counts a Seeker as finished only when every question on that list that applies to them is answered (migration `20260811173212`); `private.zyra_question_area` (Q92) lists them too. `supabase/tests/zyra_onboarding_bank_suite.sql` lists all 105 bank rows, and `test/onboarding_structure_test.dart` ("SQL question-bank suite is generated from the Dart bank", OA-ZYRA-196) compares it exactly with the Dart bank - so removing the 32 from the app alone turns that focused test red, and step 3 forbids changing the suite. **Answered by the Founder, 7 Dec 10:28 UK: "App now, server list later (Recommended)" - step 3 now says what to do.** For the record, the method: remove exactly the 32 rows inside the suite's `-- BEGIN/END DART-GENERATED BANK` block by hand (the generator `dart run tool/generate_onboarding_bank_sql_values.dart --write-suite` is not on the protected driver - its `dart` mode allows only format and analyze); the focused test then proves the block equals the Dart bank; nothing else under `supabase/` changes |


## Languages (Founder, 7 Dec 2026 20:31 Riyadh - firm rule, DR-ZYRA-462)
Every word this line adds, changes or removes (on pages, sheets, buttons, states, questions, answers, emails, pushes) is changed in all 24 language files in this same line: English first, then the other 23, faith terms as LANGUAGES spec §4; a changed word is translated again, a removed word leaves every file. If line 191 is not BUILT yet, add nothing to language files: line 191 takes a fresh inventory on the day it is built and includes this line's words. Checks: the untranslated-literal scan and the same-keys check across all 24 files (no missing, extra or empty key) must pass before BUILT. See LANGUAGES spec V2 §4a and the BUILD_QUEUE rule.
