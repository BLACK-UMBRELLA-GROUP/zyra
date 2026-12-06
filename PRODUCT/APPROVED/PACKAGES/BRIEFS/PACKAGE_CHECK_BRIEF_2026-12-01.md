---
id: DOC-ZYRA-0518
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex brief - monthly package check for December 2026 (read-only report of outdated and flagged packages); copies the steps of DOC-ZYRA-0509
links: [AD-AIOS-149, DOC-BUG-0027, DOC-ZYRA-0509, OA-ZYRA-386]
owner: Fable
---

# BRIEF — MONTHLY PACKAGE CHECK — 1 DEC 2026

`Needs: none` (read-only commands; no approval at the Mac expected).

**Why.** ZYRA audit F-30 (Founder 13 Nov, "Yes, file them all"; OA-ZYRA-386): a monthly check so security fixes are
not missed. Daily report standard V5 §4b step 9: a new dated brief and queue line on the 1st of each month. This brief
copies the steps of the November brief (DOC-ZYRA-0509, line 112) and is never reused.

**Rules.** No package is upgraded, added or removed - and during the unattended period (21 Nov - 14 Dec 2026) no
update or install of any kind (daily report standard V5 notice). No download beyond the registry's JSON metadata
needed to compare versions (F33; the same data `flutter pub outdated` reads). If a command would change `pubspec.lock` or install anything, stop and file a QUESTION.
Disk stop line 15 GB free (AD-AIOS-149). Test route: not needed - nothing in the app changes.

## Steps

1. **Route corrected 1 Dec (QUESTIONS 251; the protected driver does not run `flutter --version` or `pub outdated`,
   and it stays as it is).**
   - Flutter version: read `SOURCE/.flutter-version` and `frameworkVersion` in `SOURCE/tooling/sdk_pins.json`, and run
     `node tooling/no_git_driver.mjs check`. Report the three values.
   - Packages: read `SOURCE/pubspec.yaml` and `SOURCE/pubspec.lock`. For each `hosted` package, read-only HTTPS GET
     `https://pub.dev/api/packages/<name>` (newest version, retracted flag of the version in use, discontinued,
     replaced by) and `https://pub.dev/api/packages/<name>/advisories`. JSON metadata only: no package archive,
     no `pub get`, nothing installed, nothing written under `SOURCE/` or the Pub cache. A missing field or failed
     request is written as "not reported" and listed at the top of the report.
   - Keep `pubspec.yaml`, `pubspec.lock` and `.flutter-version` unchanged; SHA-256 before and after in the task note.
2. Compare the Flutter version with `SOURCE/.flutter-version` (written by line 112). If they differ, say so in the
   report; do not change the file.
3. Write the report `REPORTS/CURRENT/PACKAGE_CHECK_2026-12.md`, one table: package · in use · newest ·
   discontinued or retracted (yes/no) · direct or transitive. Top lines: Flutter version, count of outdated direct
   packages, every discontinued or retracted package named, and what changed since `PACKAGE_CHECK_2026-11.md`.
4. For each discontinued, retracted or security-flagged direct package, file one QUESTION row (For Fable) with the
   package and what replaces it. Do not fix it in this line.

## Done when

The report exists; `pubspec.yaml`, `pubspec.lock` and `.flutter-version` are unchanged; any flagged package has a
QUESTION row. Task note: start_pack bytes, the version values, the count of packages read and of requests that failed, files written.
