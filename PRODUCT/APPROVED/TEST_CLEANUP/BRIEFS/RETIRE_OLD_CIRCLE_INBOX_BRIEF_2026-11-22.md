---
id: DOC-ZYRA-0515
type: PLAN
status: CURRENT
feature: PRODUCT BLUEPRINT
purpose: Codex brief - retire the last unused screen of OA-ZYRA-311 (the old Guardian Circle inbox, ZyraGuardianCirclesInboxScreen) with its one test. Code clean-up only, no design change
links: [OA-ZYRA-311, DR-ZYRA-365, AD-AIOS-157]
owner: Fable
---

# BRIEF — RETIRE THE OLD GUARDIAN CIRCLE INBOX SCREEN — 22 NOV 2026

**Founder decision, 22 Nov 2026 (BLACK UMBRELLA GROUP chat, clickable): "Retire it (Recommended)"** (DR-ZYRA-365).
OA-ZYRA-311 listed six screens and four shared widgets that nothing in the app opens. Fable's check on 22 Nov: five
screens and all four widgets are already gone; only `ZyraGuardianCirclesInboxScreen` is left.

| # | Detail |
|---|---|
| Needs | **none** when run through the protected driver (see Checks). No download, no install, no phone. Reissued 23 Nov: may also run on the Founder's daytime GO |
| Order | Any time. No dependency on other lines |
| 1 | In `SOURCE/lib/screens/wali/family_messaging_screens.dart` remove the class `ZyraGuardianCirclesInboxScreen`, its State class, and any private helper, widget or import that only they use. Every other class in the file stays exactly as it is (other files still use them) |
| 2 | In `SOURCE/test/family_circle_preview_authority_test.dart` remove only the test `raw inbox preview request cannot seed sample Circles` (the screen it guarded no longer exists). Every other test in the file stays |
| 3 | Do not touch the planned app (`lib/dev/`), any design, wording, master or LOCK. Comments that only mention already-retired names may stay |
| 4 | If anything in `lib/` turns out to open this screen, or a removed helper is used elsewhere, stop and file a QUESTION - do not rewire anything |

## Checks

- `ZyraGuardianCirclesInboxScreen` appears nowhere in `SOURCE/lib` or `SOURCE/test`.
- Analyzer clean; the full test suite green on the Mac and in CI (no new skips). **Test route (added 23 Nov after the
  first attempt FAILED):** run analysis and tests only through the protected driver named in `SOURCE/README.md` -
  `node tooling/no_git_driver.mjs flutter analyze` and `node tooling/no_git_driver.mjs flutter test --no-pub` - never the
  plain `flutter` command, which writes to the Flutter install and needs an approval. If the driver itself is refused, stop
  as QUESTION and quote the exact command and the exact error line.
- Task note (under 4 KB) with the code-size table before and after (`code_size.py`: all app code / developer and preview
  code / Founder preview / old-app files) and the number of lines removed.
- Public checks A-F before the push. Mark the line BUILT, FAILED or QUESTION.

## Not in this line

Retiring the rest of the old member app (later, after the planned app is connected) · any other clean-up.
