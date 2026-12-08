# Code style

Load when: writing or reviewing any Dart code.
Base: Effective Dart + `flutter_lints`. This file lists only what we add, tighten, or what agents commonly get wrong.

## Tooling (enforced, not advisory)
- `dart format .` always applied. Formatting is never discussed in review.
- `analysis_options.yaml` starting point:
```yaml
include: package:flutter_lints/flutter.yaml
analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
linter:
  rules:
    - always_declare_return_types
    - avoid_dynamic_calls
    - directives_ordering
    - prefer_final_locals
    - prefer_single_quotes
    - unawaited_futures
```
- `flutter analyze` is clean (zero warnings) before any task is done. No deprecated APIs in new code.

## Naming
Files, folders, packages: `snake_case`. Types: `PascalCase`. Members, variables, parameters, constants: `lowerCamelCase` (never `UPPER_SNAKE_CASE`, no `k` prefix). Acronyms over 2 letters read as words (`HttpClient`). Booleans read as conditions (`isLoading`, `hasError`, `canSubmit`). Functions start with a verb. Do not repeat the owner's name in its members (`QiblaCompass.entity`, not `.qiblaEntity`). Do not reuse a class name across layers.

| Element | Rule | Example |
|---|---|---|
| Screen-level view | `View` suffix, never `Screen` | `PrayerTimesView` |
| Widget | named by responsibility | `PrayerCard` |
| Cubit / Bloc | `Cubit` / `Bloc` suffix | `PrayerTimesCubit` |
| State | `<Feature>State`; variants `<Feature><Condition>`, no `State` suffix | `QiblaState` -> `QiblaDenied` |
| Entity | `Entity` suffix on the aggregate root | `PrayerTimeEntity` |
| Model | `Model` suffix; extends its domain type when a domain exists | `PrayerTimeModel` |
| Repository | no `I` prefix; impl `Impl` | `QiblaRepository` -> `QiblaRepositoryImpl` |
| Data source | `Local`/`Remote` + `DataSource`; impl `Impl` | `QiblaLocalDataSource` |
| Use case | `UseCase` suffix | `GetQiblaDirectionUseCase` |
| Service | no `I`; `Service` suffix; impl `Impl` | `AnalyticsService` |
| Failure / Result | `<Cause>Failure` extends sealed `Failure`; `Result<T>` with `Success<T>` / `FailureResult<T>` | `PermissionFailure` |
| Route args | `Args` suffix | `ZikrFormViewArgs` |
| DI function | `setup<Feature>Dependencies(GetIt sl)` in `<feature>_di.dart` | `setupQiblaDependencies(sl)` |
| Constants / theme holder | `App` prefix | `AppDurations`, `AppIcons` |
| Dialog / sheet | `<Purpose>Dialog` with static `show`; `BottomSheet` suffix | `QiblaHelpDialog` |
| Loading / painter / content | `Skeleton` / `Painter` / `Content` suffix | `QiblaLoadingSkeleton` |
- Contracts: an abstract contract (plus `Impl`) is the default for repositories. For services and data sources only when substitution or testing needs one. A pure contract is `abstract interface class`.
- Static-only utility classes use a private constructor (`AppSize._()`).
- Storage keys: members of `AppStorageKeys` (camelCase) with `snake_case` values. Renaming a stored value breaks existing data.
- Callbacks `on<Event>`; private handlers `_handle<Event>`.
- Test doubles: shared fakes `Fake<Type>` in `test/helpers/`; file-local `_Fake<Type>`.
- Widget `ValueKey`: `snake_case` `<owner>_<part>` (e.g. `'tasbeeh_counting'`).

## Imports
Order: `dart:`, `package:`, relative. Relative imports inside the package's `lib`. Never import another package's `lib/src`.

## Comments and docs
- Code says what; comments say why. No comments that restate code; no commented-out code.
- `///` on public classes and methods in data and domain, and on anything non-obvious. First line: one-sentence summary. Not required for trivial widgets, getters, or overrides.
- `// TODO(name): what - link` only. None left at feature-done unless also in `docs/backlog.md`.
- Language: English.

## Size and shape
- Function about 40 lines max; `build()` about 80 (extract widget classes); file about 300. Over 4 parameters: named parameters or a parameter object. Early returns; max 3 nesting levels.
- `final` by default. No `!` unless the invariant is proven nearby (add a short comment). No `dynamic`, no unchecked casts. `late` only for guaranteed initialization.

## Errors and logging
- One place logs an error: the catch site at the data boundary. It logs, converts to a `Failure`, returns `Result`. Cubits do not log (stream `onError` handlers are the exception).
- At that boundary use `on Object catch (error, stackTrace)` (never a bare `catch`, never `on Exception`); log `error:` and `stackTrace:` together. Everywhere else catch specific types; no empty catch; `rethrow` to propagate.
- All logging goes through `AppLogger`. No `print` / `debugPrint`. Message: `'<ClassNameWithoutImpl>: <operation> failed'`. Never log PII, tokens, or secrets. Suppress console output in release builds inside `AppLogger`.
- Crash reporting sits behind a small `ErrorReporter` sink interface inside `AppLogger`. Expected/handled failures (invalid input, 401/404, timeout, offline) pass `report: false`; unexpected errors pass `report: true` with stack trace. `FlutterError.onError` and `PlatformDispatcher.onError` route to it.
- No user-facing text inside exceptions or logs.

## Async
- Every `Future` is awaited or deliberately `unawaited(...)` with a comment.
- An action that can fire twice (submit, pop, purchase) is guarded by a flag or disabled state; a pop after an async step happens once.
- After an `await` using a `BuildContext`: check `context.mounted`. After an `await` in a Cubit: check `isClosed`.
- Cancel timers and subscriptions in `close`/`dispose`. Expose typed `Stream<T>`; broadcast only when needed.

## Modern Dart
Records, patterns, sealed classes with exhaustive `switch`, enhanced enums. A persisted enum carries `final String key` and `static X? fromKey(String key)`.

## Generated code
Never hand-edit. Regenerate with the project command. Whether it is committed: `project.md`.

## Third-party packages
Wrap a package behind our own interface when it would otherwise spread across many files. Adding policy: `data-and-integration.md`.
