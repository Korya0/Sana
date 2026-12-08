# Flutter Diagnostics Reference

Use this during **Isolate** and **Root Cause** to narrow down the failing layer quickly without guessing.

## By symptom / layer
| Symptom | First places to inspect | Common root causes in this stack |
|---|---|---|
| **Render / Overflow / Layout crash** | Widget tree at crash line, parent `Constraints`, `Sliver*` | `RenderFlex` overflow; `LayoutBuilder` inside `SliverFillRemaining(hasScrollBody: false)`; `SafeArea` around scrollable instead of `SliverSafeArea` / `MediaQuery.paddingOf`; unconstrained `Row`/`Column` child |
| **Scroll / Overscroll / Keyboard** | `MaterialApp.scrollBehavior`, `Scaffold`, `Focus` | Missing `AppScrollBehavior` (no overscroll); per-screen `GestureDetector` unfocus fighting root unfocus; `SingleChildScrollView` without `keyboardDismissBehavior` |
| **Wrong / stale UI state** | Cubit `emit` calls, `Equatable`/value equality, `BlocBuilder` `buildWhen` | Mutating list/map in place; missing `T? Function()?` nullable `copyWith` wrapper; `Loading`/`Error` state dropping existing data; `emit` after `await` without `isClosed` |
| **Network / Data / Mapping failure** | `DataSource` -> `RepositoryImpl` -> `Result<T>` / `Failure` | Unhandled HTTP/JSON shape mismatch; `Failure` swallowed or mapped to generic error; missing fallback when reading renamed persisted key; `SecureStorage` vs `LocalStorage` mixup |
| **Navigation / Deep link error** | `core/router/`, route params, `StatefulNavigationShell`, `go_router` redirect | Missing/invalid path or extra param; `pop()` when stack cannot pop instead of `context.popOnce()`; redirect loop between auth state and route |
| **DI / Initialization error** | `core/di/`, registration order, `BlocProvider.create` | Accessing `sl<T>()` outside `core/di/`, route builders, or `BlocProvider.create`; Cubit registered as singleton instead of factory; unawaited async init |
| **Async / Lifecycle / Leak** | `dispose()`, `StreamSubscription`, `Timer`, `AnimationController` | Undisposed controller/subscription; `Timer` or stream firing after Cubit/State disposed; missing `TickerMode`/reduced-motion handling |
| **RTL / Localization / A11y** | `l10n` `.arb` files, `EdgeInsetsDirectional`, `AlignmentDirectional` | Hardcoded `Left`/`Right` instead of `Start`/`End`; hardcoded user-facing string; missing semantics or tap target < 48dp |

## Diagnostic commands
- Static check first: `flutter analyze`
- Run single failing test fast: `flutter test test/<path>/<file>_test.dart`
- Run specific test by name: `flutter test test/<path>/<file>_test.dart --plain-name "<name>"`
- Check formatting drift: `dart format --output=none --set-exit-if-changed .`

## Evidence rules
- Read the **first** error in the console/stack trace — later errors (e.g. `hasSize`) are often cascades from an earlier layout exception.
- Inspect the actual data/response/state at the boundary rather than assuming what a method returns.
- Never add `Future.delayed` / `sleep` to "fix" timing or flaky tests; inject a clock or synchronize on real state transitions.
