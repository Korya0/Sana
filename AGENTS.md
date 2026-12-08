# AGENTS.md

Flutter/Dart: Clean Architecture, feature-first, Cubit/Bloc, GetIt, go_router. Read `.agents/standards/project.md` first (specs/overrides); load others only when needed.

## Commands
- Format: `dart format .`
- Analyze: `flutter analyze` (zero warnings)
- Test: `flutter test`
- Run, codegen, flavors, build: see `.agents/standards/project.md`

## Definition of done
Spec criteria met; format & analyze clean; relevant tests pass (stated honestly); independent review, feature docs, and changelog updated.

## Load before you act
| Doing | Read |
|---|---|
| Structure, Cubit/Bloc, DI, routing, errors | `.agents/standards/architecture.md` |
| Writing any Dart, naming, logging | `.agents/standards/code-style.md` |
| Views, themes, tokens, l10n/RTL, a11y, scrolling | `.agents/standards/ui.md` |
| API, storage, auth, permissions, packages | `.agents/standards/data-and-integration.md` |
| Writing or running tests | `.agents/standards/testing.md` |
| Lists, animation, startup, slowness | `.agents/standards/performance.md` |
| Commit, branch, PR, handoff | `.agents/standards/git-and-workflow.md` |
| Specs, feature docs, screenshots, decisions | `.agents/standards/documentation.md` |
| Starting feature, large change, multi-step flow | skill: `orchestrator` |
| Requirements or feature spec | skill: `requirements` |
| Implementing spec, integration, refactor | skill: `coding` |
| Diagnosing/fixing a bug or regression | skill: `debugging` |
| Test plan, writing tests, verification | skill: `testing` |
| Reviewing a diff, PR, or completed feature | skill: `code-review` |
| Profiling/optimizing slowness, memory, size | skill: `performance` |
| Release builds (APK/AAB/IPA) or store check | skill: `build-and-release` |
| Closing feature docs, READMEs, decisions | skill: `documentation` |

## Rules that override your defaults
- Views are `FooView`, never `FooScreen`. No logic, HTTP, storage, raw numbers, or raw strings in widgets (use tokens/l10n).
- Features never import other features. `core/` imports no feature except `core/di/` and `core/router/`. Shared code goes to `core/`.
- One GetIt container: resolve only in `core/di/`, route builders, and `BlocProvider.create`; never in `build()` or data/domain.
- In Cubit/Bloc, check `isClosed` before `emit` after `await`. Cubits never call other cubits.
- Directional geometry only (`EdgeInsetsDirectional`, `TextAlign.start`). No `SafeArea` around scrollables. Disable overscroll via `AppScrollBehavior`.
- Use `AppPressable` for taps and `AppToast` for toasts (no `SnackBar`). Centralize `edgeToEdge` and tap-to-unfocus at the app root.
- Secrets and tokens: never in code, assets, or logs. Tokens go in secure storage.
- Verify every package exists on pub.dev before adding it.
- Never weaken, skip, or delete a test to get green. A bug fix starts with a failing regression test.
- Do not hand-edit generated files.
- If scope outgrows the spec, stop and update it; do not patch around. Small tweaks (color, spacing, text) skip the full cycle.
- If a decision is missing from `project.md`, ask; do not choose.
- Never mark spec `[x]` or write Goal, Out of Scope, or Open Questions yourself; ask.

## Boundaries
- **Allowed without asking:** read files; edit in `lib/`, `test/`, `docs/`, `screenshots/`; run format, analyze, and tests.
- **Ask first:** add/upgrade/remove a dependency; edit `android/`, `ios/`, `pubspec.yaml`, CI, or build config; delete files; change public APIs or the data schema; commit.
- **Never:** push; force-push; rewrite history; edit lockfiles by hand; commit secrets; run destructive commands; disable lints or tests to get green.

## Where things live
Features: `docs/modules/features/<feature>/`. Decisions: `docs/decisions.md`. Backlog: `docs/backlog.md`. Screenshots (developer): `screenshots/<feature>/`. Update `status.md` each session.
