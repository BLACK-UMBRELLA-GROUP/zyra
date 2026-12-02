# Line168 T02 - BUILT - 2 Dec 2026

Built from DOC-ZYRA-0545 current rule11, OA-ZYRA-316; GO, Q254/Q261 ANSWERED08:40UTC. Two exemptions accepted.

|File stem|Before/after|Planned/moved/mixed/fixture|
|---|---|---|
|browse_more_actions_haptics|5/5|2/3/0/0|
|browse_truth|11/11|3/0/2/6|
|chapter2_photo_opening_owner|19/19|0/0/9/10|
|compatibility_product_consolidation|5/5|3/2/0/0|
|compatibility_route_toggle|20/20|0/0/20/0|
|connections_design_defaults|23/23|1/20/2/0|
|dashboard_landing_and_surface_persistence|5/5|4/0/1/0|
|deferred_onboarding_preview_safety|11/11|0/4/7/0|

99 exact historic outcomes,68 declarations,29 unchanged moves; no split/skip. Four same-folder `_old_app_test.dart` siblings: browse_more_actions_haptics, compatibility_product_consolidation, connections_design_defaults, deferred_onboarding_preview_safety. No manifests/support/workflow touched.

LEFT WHOLE - SHARED PRIVATE FIXTURE: browse_truth (first6 below), chapter2_photo_opening_owner (last10). Keep old BrowseScreen/Chapter2Flow imports for R. Exact hashes/imports/private names in FINAL_CHECKS.json; both byte-identical baseline through c14f1bda. Shared Browse: mode, session/flush, browseTest, database/cache lifecycle, hooks/loops. Chapter2: _Backend/_MemoryPicker/_pixels and other private helpers, photoTest/mount/crop, picker/backend/navigation/app/change state, hooks/kind loop.

- failed Browse read shows retry, not all caught up; empty retry is truthful
- a throwing Browse source also leaves a visible retry
- an older in-flight deck cannot overwrite a newer refresh
- account replacement discards pending candidates
- personal-hide unknown state controls real deck
- personal-hide confirmed state controls real deck
- picker cannot open crop or upload after replacement
- picker cannot open crop or upload after account ABA
- picker cannot open crop or upload after SDK ABA
- picker completion under a cover never pushes crop and releases owned busy state
- covered and disposed Add callbacks cannot invoke the picker
- same-key mode ABA cannot release an older picker
- same-key gender ABA cannot release an older picker
- protected authority ABA never converts pending photo selection to live mode
- protected preview session ABA never converts pending photo selection to live mode
- existing six-photo Chapter2 ceiling is unchanged

Rule3 mixed cases stay whole: route20, chapter2crop9, deferred7, browse2, connections2, dashboard1. Exact original assertions/setup remain in historic CASE_PROOF.json.

|Historic code_size.py|Before -> after|
|---|---|
|App|198,734/397 -> same|
|Dev/preview|81,319/116 -> same|
|Planned|46,023/51 -> same|
|Tests|276,597/683 -> 276,659/687|
|Goldens|3,061/335MB -> same|
|Pause/Restart old files|40/1 -> same|

Current c14f1bda integration: protected12suites99PASS/0FAIL/0SKIP, exact file/name/outcome parity; analyzer0. Distinct from historic parity. Current app199,566/398 and tests280,507/695 include later accepted design work. Accepted6f7eded5 Guardian-detail viewport correction preserved. T03 nine paths/four intact suites and both historic receipts unchanged.

Historic exact-source CI46786199500 required jobs PASS, selected8suites44PASS/0SKIP, analyzer0. Overall workflow cancelled; audit/union jobs report-only. Manual full trigger does not apply. E6 broader totals are incomparable; exact historic parity is local JSON.

Commit: source920028f94e1325b548c4aae42a6cbfaff5083f5e; receipt dfee63217106f926e6f99cb70adbf6bd892e6fc0; closure=this commit. Public checks:A owned/outgoing secret scan; B receipt/queue scan reviewed; Cnone; Dnone; Eneutral; Fnone. Actual closureSHA/public results/release in daily note.

Conversation:new11:48UK; start-pack25,900bytes; user-required lessons and named reads. Root count-only checkpoint1,178,798tokens; helper separate. Foreign506staged changes/521path records preserved; working queue only row168 closes, staged queue untouched. SOURCE/owned index released after publication. No line169. Live:no.
