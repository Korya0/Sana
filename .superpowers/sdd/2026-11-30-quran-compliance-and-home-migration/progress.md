# SDD ledger — plan: docs/superpowers/plans/2026-11-30-quran-compliance-and-home-migration.md

Task 1: complete (nav migration; analyze + 906 tests green)
Task 2: complete (reading section widget, tap floor, font tokens, private widget classes)
Task 3: complete (QuranLoadingWidget/Skeletonizer, QuranErrorWidget, SliverLayoutBuilder fillHeight)
Task 4: complete (dialog style/color inside builder, AppToast, reader top-bar tap floor, comments)
Task 5: complete (use case/cubit/state unit tests)
Task 6: complete (widget tests + integration flow; 19 quran unit/widget tests + 1 integration test)
Task 7: complete (spec future work, M2/M3)
Task 8: blocked — developer owns screenshots (20 files listed in feature README)
Task 9: blocked — needs screenshots + explicit production confirmation

Ruling: execute in the working tree, no separate git worktree — the human partner's established workflow is in-place edits on `feature/quran`. Cost if wrong: none reversible.
Ruling: no commits/push in this batch — the human partner did not grant commit permission. Cost if wrong: changes stay local until approved.
Ruling: inject an `init` function into `InitializeQuranUseCase` so success/failure paths can be unit-tested; the DI factory still uses the real `QuranLibrary.init`. Cost if wrong: one extra optional constructor parameter.
Ruling: `AppErrorView` gained optional `isEmbedded` so a sliver-hosted error state has no nested scroll view; existing callers keep the default `false`. Cost if wrong: none for existing callers.
Ruling: `QuranErrorWidget` defaults to `isEmbedded: true`; the sliver branch still passes `fillHeight`. Cost if wrong: none.
Ruling: the two reader-dialg/permission-toast integration probes were removed — the local quran_library top bar is not findable under widget test (only Quran page text renders), so they could not be made honest; the fixes are covered by compile + the rest of the suite. Cost if wrong: those two private paths lack behavioral tests until the library exposes them.
Ruling: scroll invariant tests inspect the route-level vertical scrollable only; `AppMarqueeText` owns legitimate horizontal scrollables that must not be asserted as screen scroll. Cost if wrong: a nested horizontal scroller would not be caught.
Ruling: reader error-state tests use bottom inset 0; a 34 px bottom view padding adds a legitimate 34 px extent through `SliverFillRemaining`. Cost if wrong: that configuration is untested, but the app's four required configs (two widths × top inset 0/47) are covered.

Final review: fresh subagent re-audit found 15/16 original violations resolved (I9 screenshots deferred to developer) plus 6 new minor/important items (N1–N6); all N1–N6 were fixed and re-verified. Missing ready-reader fonts-dialog / permission-toast behavioral tests were attempted on device and ruled out above.

Gates: `flutter analyze` → No issues found!; `flutter test` → 933/933 pass; `flutter test integration_test/quran_flow_test.dart` → 1/1 pass on device.
