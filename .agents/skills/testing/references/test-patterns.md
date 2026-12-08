# Flutter Test Patterns Reference

Conventions for writing clean, deterministic tests in this Playbook's stack (`Cubit/Bloc`, `GetIt`, `Result<T>`/`Failure`, `gen-l10n`).

## Layout and naming
- Mirror `lib/`: `lib/features/auth/presentation/cubit/auth_cubit.dart` -> `test/features/auth/presentation/cubit/auth_cubit_test.dart`.
- Shared test builders/fakes live in `*_harness.dart` (never `*_test.dart`).
- One `group` per class; test names describe observable behavior (`"emits ErrorState when repository returns NetworkFailure"`).
- Structure every test as **Arrange -> Act -> Assert**.

## Unit tests
- **Cubits:** test initial state, every valid transition, `Result.failure` paths, and `isClosed` safety when an async call finishes after `close()`.
- **Repositories:** test `Impl` with a hand-written fake `DataSource` (returning canned success or throwing/returning failure), verifying mapping to domain models and `Result<T>` / `Failure`.
- **Use cases / Validators / Mappers / Utils:** pure inputs -> outputs, boundary values, malformed input, and renamed-key read fallbacks.

## Widget tests
- Wrap the view in `MaterialApp` with `localizationsDelegates` / `supportedLocales` (test both default and an RTL locale like `ar`), theme, and `NoSplash`/tokens as needed.
- Test every view state explicitly: `loading`, `empty`, `error` (with retry tap), `offline`, and `content`.
- Test accessibility on key views using `flutter_test` guidelines:
  - `meetsGuideline(androidTapTargetGuideline)`
  - `meetsGuideline(labeledTapTargetGuideline)`
  - `meetsGuideline(textContrastGuideline)`
- Test large text scale via `MediaQuery.withClampedTextScaling` / `TextScaler.linear(2.0)` to catch overflows or clipped labels.
- Use `pump()` instead of `pumpAndSettle()` when testing loading states with continuous animations/shimmers.

## GetIt isolation
- In `setUp` or `tearDown`, reset `GetIt.I.reset()` (or `sl.reset()`) and register only the fakes needed for that test group.
- Never let a test touch real `LocalStorage`, `SecureStorage`, `Dio`/HTTP, or Firebase instances.
