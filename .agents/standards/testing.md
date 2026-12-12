# Testing

Load when: writing, running, or reviewing tests; planning verification for a feature.
Base: Flutter testing overview (unit / widget / integration): many unit and widget tests plus enough integration tests for key flows.

## What to test
- **Unit (deep):** cubits/blocs (every state transition and failure path), repositories (with fake data sources), use cases, validators, mappers/parsers, utilities. Fast: no disk, no network, no UI.
- **Widget (by state):** each view state (loading, empty, error, offline, content), key interactions, validation messages, an RTL locale, large text scale, accessibility guidelines.
- **Integration:** only the critical user journeys from the spec, on a device or emulator. Few, stable, valuable.
- Not required: a test for every public method, or a coverage number. Coverage is tracked, not a target.
- Not used in this playbook: golden/screenshot tests. Screenshots are taken manually for documentation.

## Rules
1. Test behavior (what the user or caller observes), not implementation details. Do not assert widget-tree internals (padding values, column alignment, exact placeholder or divider counts); structural snapshots are not a substitute for goldens.
2. Prefer hand-written fakes over mocks for repositories and data sources. Use `mocktail` only when a fake is impractical; for cubits `bloc_test` [VERIFY version] is fine. A test that only verifies mock calls proves little.
3. Deterministic: no real network, no real clock (inject one), no `sleep`/arbitrary delays. Use `pumpAndSettle` deliberately. Exception: temp-directory Hive tests are allowed — mock the `path_provider` channel to a temp dir, `Hive.close()` plus best-effort temp cleanup in `tearDownAll`; no real app storage, no network.
4. `test/` mirrors `lib/` (`test/<same path>/<file>_test.dart`); one `group` per class; names describe behavior ("shows error and retry when load fails"); arrange-act-assert. Test production implementations, never a test double: a test whose subject is a local fake proves nothing. Contracts and `Impl`s are tested separately. Rename a test file when its target is renamed. Helpers are `*_harness.dart`, never `*_test.dart`; shared fake classes live in `test/helpers/` as `fake_*.dart` (e.g. `fake_app_key_value_store.dart`).
5. Every bug fix starts with a failing regression test, then the fix. Tests encode desired behavior; never preserve a known defect as expected behavior.
6. Never weaken, skip, or delete a test to make a build pass. If a test is wrong, say so and change it deliberately with the reason.
7. Accessibility in widget tests: `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline`, `textContrastGuideline`.
8. Reset the GetIt container between tests and register fakes.

## Scroll tests (no unnecessary scrolling)
Every screen or state with a scroll container asserts `ScrollPosition.extentAfter == 0` when content fits. Use the shared helper `expectNoExtraScroll` in `test/helpers/scroll_assertions.dart`; it checks every `ScrollableState` and fails when none exists.
- Run it in the four viewport configurations: `400×900` default, `320×640` floor, `800×1200` Tasbeeh suite, `600` wide Qibla "fits" case.
- Positive tests are the rule: keep a tall-content case asserting `extentAfter > 0`, so legitimate scrolling is not "fixed" away.
- Geometry assertions are token-exact (`AppSize.p8`) or `closeTo`, never a raw magic number.
- Accepted exception: Qibla denied/failed states at text scale `1.5` may scroll; reading text is never shrunk to force a fit.

## Commands
- All: `flutter test`; one file: `flutter test test/path_test.dart`; coverage: `flutter test --coverage`
- Integration (device needed): `flutter test integration_test`

## Reporting (agents)
State exactly what ran and the result. If something could not run (no device, no network), say so. Never write "tested" for tests that were not executed.

## Test plan (per feature)
Derived from the spec's acceptance criteria: each criterion maps to at least one test or one manual check. List: unit targets, widget states, integration journeys, manual checks.

## Manual checklist (real device; the human runs it)
- [ ] Android phone (small + large) and iOS if shipped
- [ ] Light and dark theme (if shipped)
- [ ] Each shipped language, including RTL
- [ ] System text scale at maximum
- [ ] Offline / airplane mode; slow and flaky network
- [ ] App backgrounded and resumed mid-flow; rotation if supported
- [ ] Permissions: granted, denied, permanently denied
- [ ] First install vs upgrade from the previous version (migrations)
- [ ] Screen reader pass on new views
- [ ] Compare with Figma; take documentation screenshots of every state, dialog, and animation
