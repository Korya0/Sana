---
name: testing
description: Plans, writes, and runs unit, widget, and integration tests for a Flutter feature or module per testing.md, and prepares the real-device manual checklist for the developer. Enforces fakes over mocks, deterministic tests, GetIt reset between tests, no golden tests, accessibility checks, and honest reporting of what actually ran. Use when building a feature test suite, adding missing coverage, or preparing verification before review/release. Not for bug root-cause diagnosis (use debugging) or writing production feature code (use coding).
---

# Testing

Goal: verify every acceptance criterion and state transition with fast, deterministic tests, and hand the developer a clear manual checklist for a real device.

## Choose the path
| Situation | Path |
|---|---|
| Full feature or module test pass | Full flow below (Test Plan -> Unit & Widget -> Integration -> Run -> Manual Checklist) |
| Adding tests to an existing class/view | Skip Test Plan file if small; read `references/test-patterns.md`, write tests, run |
| Bug regression test | Start in `debugging` skill (reproduce + failing test first), follow `testing.md` rules |

## Step 0: Intake
1. Read `.agents/standards/project.md` and `.agents/standards/testing.md`.
2. Read the feature `spec.md` (especially Acceptance Criteria, States, and Edge Cases) and `status.md` if present.
3. Inspect existing `test/` helpers (`*_harness.dart`) and the target files in `lib/` so test paths mirror `lib/`.

## Flow
| Stage | Action | Reference / Asset | Exit check |
|---|---|---|---|
| 1 Test Plan | Map each acceptance criterion to unit, widget, integration, or manual check | `assets/test-plan.md` | All criteria and view states covered |
| 2 Fakes & Harnesses | Build or reuse hand-written fakes and `*_harness.dart` | `references/test-patterns.md` | No real network, clock, or disk |
| 3 Unit & Widget | Write Cubit, repo, use case, mapper, and per-state widget tests | `references/test-patterns.md` | Behavior tested; RTL, text scale, and a11y included |
| 4 Integration | Write integration tests for critical user journeys only | `.agents/standards/testing.md` | Few, stable journeys; device requirement noted if unavailable |
| 5 Run & Report | Run `dart format`, `flutter analyze`, and `flutter test` | — | Exact commands, counts, and any skipped/unrun checks reported |
| 6 Manual Checklist | Present the real-device checklist from `testing.md` | `.agents/standards/testing.md` | Developer runs and marks `[x]` |

## Hard rules
1. Follow `.agents/standards/testing.md` strictly: test behavior, not implementation details; mirror `lib/` in `test/<same path>/<file>_test.dart`.
2. **No golden/screenshot tests.** Screenshots are taken manually by the developer for documentation only.
3. Prefer hand-written fakes over mocks; use `mocktail` only when a fake is impractical (`bloc_test` `[VERIFY version]` is allowed for Cubits).
4. Keep tests deterministic: inject clocks, fake storage/network, never use `sleep` or arbitrary delays, and use `pumpAndSettle` deliberately.
5. Reset the `GetIt` container between tests and register fakes.
6. Never weaken, skip, or delete a failing test to get green. Fix the cause or explain why a test expectation is wrong.
7. Never write `[x]` on manual checks or report "tested" for tests that did not execute (e.g. integration tests when no device/emulator is attached).
8. Ask first before adding test dependencies (`pubspec.yaml`) or committing (`AGENTS.md` Boundaries).

## Output checklist
- [ ] Every spec acceptance criterion mapped to an automated test or manual check
- [ ] Unit tests cover Cubit state transitions + failure paths, repositories (with fakes), use cases, validators, and mappers
- [ ] Widget tests cover each view state (loading, empty, error, offline, content), key interactions, RTL, large text scale, and `meetsGuideline` a11y checks
- [ ] `dart format`, `flutter analyze`, and `flutter test` ran after final edits with exact results reported
- [ ] Real-device manual checklist handed to the developer unchecked (`[ ]`)

## Gotchas
- **Testing mocks instead of behavior:** `verify(() => repo.get()).called(1)` without asserting emitted state or rendered UI proves nothing.
- **Missing error/empty/offline states:** agents often test only the happy path; check every `Failure` branch and view state.
- **Leaking GetIt or singletons:** a passing single-file test that fails in `flutter test` usually means missing `setUp`/`tearDown` `GetIt.I.reset()`.
- **Implicit real time/locale:** `DateTime.now()` or unseeded `PumpWidget` locales cause flaky tests; inject a clock and wrap widget tests with `AppLocalizations` + RTL `Directionality`.
- **Unbounded `pumpAndSettle` on infinite animations:** shimmers/spinners time out `pumpAndSettle`; use `pump(duration)` for active loading states.
