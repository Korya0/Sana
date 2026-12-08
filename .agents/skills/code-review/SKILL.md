---
name: code-review
description: Reviews a Flutter diff, PR, or implemented feature in a fresh context against project standards, the approved spec, correctness, and security, performance, and resource risks. Classifies findings as Must fix, Should fix, or Optional, with deeper scrutiny on auth, payments, permissions, and user data. Use after coding and testing before merging or handoff. Not for implementing features (use coding) or diagnosing bugs (use debugging).
---

# Code Review

Goal: catch standard violations, spec drift, correctness bugs, and security/performance/resource risks before merge, using an independent fresh-context review.

## Step 0: Fresh Context & Intake
1. Run as a separate agent with a fresh context (do not rely on the author session's assumptions).
2. Read `.agents/standards/project.md` and `.agents/standards/git-and-workflow.md`.
3. Read the feature `spec.md` (and `docs/decisions.md` if deviations exist) and inspect the exact `git diff` / changed files.
4. Load only the standards touched by the diff (see `AGENTS.md` table).

## Review Passes
| Pass | Focus | Reference |
|---|---|---|
| 1 Standards Compliance | Architecture boundaries, naming, UI/l10n/a11y, code style | `references/review-checklist.md` |
| 2 Spec Compliance | All In-Scope criteria and states present; no unapproved scope | Feature `spec.md` |
| 3 Correctness & Tests | Edge cases, `Result<T>`/`Failure`, async safety, real test assertions | `references/review-checklist.md` |
| 4 Risks (Security, Perf, Resources) | Secrets/PII, disposal, rebuild/list cost, high-sensitivity gate | `references/review-checklist.md` |

If the diff touches **auth, payments, permissions, or sensitive user data**, apply the **High-sensitivity gate** in `references/review-checklist.md`.

## Output Format
1. **Verdict:** `Approve`, `Approve with suggestions`, or `Request changes`.
2. **Findings** grouped by severity:
   - **Must fix:** correctness bug, security/privacy risk, spec or standard violation, missing or weakened test.
   - **Should fix:** edge-case hardening, maintainability, clarity, or performance improvement.
   - **Optional:** minor polish clearly marked as optional.
   Every finding must cite `file:line`, explain the concrete issue, and give a specific fix.
3. **Verification status:** state which commands (`dart format`, `flutter analyze`, `flutter test`) were actually observed vs unverified.

## Hard rules
1. Review only — do not edit production code during the review unless explicitly asked afterward.
2. Verify every file path, line number, and symbol against the actual diff/files you read; never cite from memory.
3. Do not invent personal style rules not backed by `standards/`, the spec, or a concrete bug/risk.
4. Never approve if `flutter analyze` or tests are failing, or if tests were weakened/skipped to pass.
5. Never mark `[x]` on manual checks or spec verification; the developer reviews the diff and decides.

## Gotchas
- **Rubber-stamping happy paths:** check error, empty, offline, and retry paths in both Cubit and View.
- **Missing boundary leaks:** verify features do not import each other, `sl<T>()` stays in allowed places, and no `lib/app/` folder was reintroduced.
- **Silent async/state bugs:** look for `emit` after `await` without `isClosed`, `BuildContext` after `await` without `context.mounted`, and optimistic rollback reading stale state.
- **UI/scroll regressions:** flag `GestureDetector`/`InkWell` for taps instead of `AppPressable`, `SnackBar` instead of `AppToast`, `SafeArea` wrapping scrollables, `LayoutBuilder` inside `SliverFillRemaining(hasScrollBody: false)`, or `context.isDark` in widgets.
- **Fake green tests:** verify tests assert observable behavior and reset `GetIt`, rather than only asserting mock calls.
