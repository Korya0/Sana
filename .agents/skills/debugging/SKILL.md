---
name: debugging
description: Diagnoses and fixes bugs in a Flutter project using a strict Reproduce, Isolate, Root Cause, Regression Test First, Fix and Verify flow. Requires proving the cause before editing, writing a failing test first, stopping after failed hypotheses, and reporting exact verification results. Use when investigating crashes, failing tests, wrong state, UI/layout glitches, navigation errors, or regressions. Not for new features (use requirements or coding) or behavior-preserving refactors (use coding).
---

# Debugging

Goal: prove the root cause of a bug, lock it down with a failing regression test first, apply the minimal fix, and verify without regressions.

## Step 0: Intake
1. Read `.agents/standards/project.md` and `.agents/standards/git-and-workflow.md`.
2. Load `.agents/standards/testing.md` and only the other standards the failing area touches (see `AGENTS.md`).
3. Record the exact symptom: expected vs actual behavior, reproduction steps, environment/OS, and recent changes if known.
4. Check git state (`status` / recent commits) if needed, without modifying unrelated work.

## Flow
| Stage | Action | Reference | Exit check |
|---|---|---|---|
| 1 Reproduce | Turn report into a deterministic repro | — | Fails reliably before any code edit |
| 2 Isolate | Narrow to layer, file, and state/input | `references/flutter-diagnostics.md` | Failing code path and stack/log evidence located |
| 3 Root cause | Prove why it fails; check sibling spots | `references/flutter-diagnostics.md` | Cause explained, not just symptom |
| 4 Regression test | Write a failing test covering the bug | `.agents/standards/testing.md` | Test fails for the expected reason |
| 5 Fix & Verify | Apply minimal fix; format, analyze, test | — | New test + related tests + analyze green |

If a bug is purely visual, native, or device-only and cannot be reproduced in a unit or widget test, state why clearly, reproduce via exact steps/logs, and request a manual check from the developer after the fix.

## Hard rules
1. Never edit production code before reproducing the bug (or proving the exact failing path) and identifying the root cause.
2. Every bug fix starts with a failing regression test, then the fix (per `testing.md`).
3. **3-attempt stop rule:** if 3 hypotheses or fix attempts fail, stop. Summarize what was tested and ruled out, and ask the developer instead of stacking speculative patches.
4. Apply the minimal fix. Unrelated cleanups belong in a separate task, not inside a bug fix.
5. Never weaken, skip, or delete an existing test to make a build pass.
6. Never leave `print`, `debugPrint`, temporary logs, or commented-out code behind. Use `AppLogger` only where permanent logging is warranted.
7. Ask first (see `AGENTS.md` Boundaries) before changing dependencies, native/build config, public APIs, or schemas, or before committing.
8. Report exactly what commands ran and their results. Never claim "fixed" or "tested" for checks not executed.

## Output checklist
- [ ] Symptom reproduced and root cause identified with file/line evidence
- [ ] Sibling occurrences in the same module or related features checked
- [ ] Failing regression test written and observed failing before the fix
- [ ] Minimal root-cause fix applied; no temporary debug code left
- [ ] `dart format`, `flutter analyze`, new regression test, and related tests pass
- [ ] Report states root cause, fix, exact test output, and any manual device check needed

## Gotchas
- **Patching the symptom:** adding a null fallback (`??`) or broad `try/catch` hides the bug instead of fixing why the invalid state or unhandled `Failure` occurred.
- **Post-await crashes:** missing `if (isClosed) return;` after `await` in a Cubit, or missing `if (!context.mounted) return;` after `await` with a `BuildContext`.
- **Stale rollback state:** rolling back an optimistic Cubit update using a pre-await captured variable instead of reading the latest `state`.
- **Stale GetIt state in tests:** forgetting to reset `GetIt` and register fakes between tests causes order-dependent failures.
- **Swallowed errors:** ignoring `Result<T>` `Failure` branches or logging without context (`AppLogger` with `report: true` for unexpected errors).
- **Overclaiming UI/platform fixes:** unit tests passing do not prove a scroll, layout, keyboard, or native lifecycle bug is fixed on a real device — ask the developer to verify in the app.
