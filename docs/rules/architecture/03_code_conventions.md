# Code Conventions

## Shared code

- Any reusable logic, utility, constant, extension or helper used in **2+ places**
  goes in `core/`.
- Check `core/` before writing new shared code — never duplicate across features.
- **No cross-feature imports:** each feature is an isolated vertical slice; only
  `core/` is shared.
- `core/` is a technical library with layered responsibilities and a one-way
  arrow: `core/` must not import features except in DI/router wiring.
- A one-shot action with feedback (copy, share) gets a shared helper — `copyText` —
  not a Cubit: Cubit state is for what the UI must remember, and an identical
  repeated state is dropped.
- Every service is its own folder: contract + platform adapter + impl +
  constants.
- Code shared inside a feature lives in `presentation/widgets/common/`.
- Extensions follow their layer: `domain/extensions/` for logic,
  `presentation/extensions/` for UI mapping.
- Every animation respects `context.shouldReduceMotion`.

## Constants and keys

- **No raw string literals as keys in code.** Every fixed key — storage keys,
  map/JSON field names, channel ids, preference keys — lives in a constants file
  and is referenced by name. Use `core/constants/` for app-wide values and a
  `<service>_constants.dart` / `data/constants/` file inside a feature or shared
  service for its own values.
- Example: a notifications service keeps `channelId`, `storageKey` and every
  JSON field (`keyId`, `keyOwner`, …) in `notification_constants.dart`; the store
  and the platform adapter use those names instead of `'id'`, `'owner'`, ….
- User-facing text always goes in `AppStrings` (see `ui/03_text.md`); numbers and
  sizes go in `AppSize` / `AppConstants` (see `design_system/02_tokens.md`).
- Never introduce a magic string just because it appears once — a named constant
  is required from the first use, not after a second one.
- Persisted lists use the `{version, items}` envelope through
  `VersionedListStore`, with a one-time backup of data it cannot read.
- A renamed persisted key is read from the new name with a read-only fallback to
  the old one; writes use the new name only.
- Constant keys are pinned by tests that assert the literal persisted value.

## Feature wiring

A feature plugs into the app through its own files. The shared entry points only
call them — they never hold feature code themselves.

| Concern | File | Exposed name |
|---|---|---|
| Dependencies | `features/<feature>/di/<feature>_di.dart` | `setup<Feature>Dependencies(sl)` |
| Routes | `features/<feature>/router/<feature>_router.dart` | `<feature>Routes` (+ `<feature>TabRoute` only for tabbed features) |

- `app_initializer.dart` calls every `setup<Feature>Dependencies(sl)`.
- `app_router.dart` spreads every `<feature>Routes` above the shell and, for
  tabbed features, puts each `<feature>TabRoute` in its own `StatefulShellBranch`;
  the shell keeps the tab order.
- Exception for a single-screen pushed feature: it may declare its `GoRoute`
  inline in `app_router.dart` with no `<feature>_router.dart` file, no
  `<feature>TabRoute`, and no `StatefulShellBranch`. Qibla is the example (see
  `docs/modules/features/qibla/README.md`, decision D-004).
- Keep names in step: `azkar_tasbeeh_router.dart` exports `azkarTasbeehRoutes` and
  `azkarTasbeehTabRoute`. The DI file keeps the slice name — `azkar_di.dart`.
- `sl` is resolved inside presentation only; data and domain never touch it.
- Lifetimes: long-lived dependencies are `registerLazySingleton`, Cubits are
  `registerFactory` (`ThemeCubit` and `AzkarRemindersCubit` are the exceptions).
- The DI file is one cascade split by layer comments; `setup<Feature>Dependencies`
  returns `void` (only core setup returns `Future<void>`).
- Startup order is fixed in `AppInitializer`: core DI → notifications → feature
  DI → pending navigation → Bloc observer.
- Route files are a flat list; every `GoRoute` has `path: AppRoutes.x, name:
  AppRoutes.x`, and a tabbed feature declares one tab route.
- `AppRoutes` is the single source of paths, and path parameter names are
  constants.
- The shell is `StatefulShellRoute.indexedStack` with fixed branches;
  `mainBottomNavTabs` must match them in order.

## Comments

- Extremely short and consistent: a label or 1–4 words.
- **No comments above class declarations, including `View` classes.**
- In UI trees, label the `Header`, `Body`, and major sections.
- For widgets, use hierarchical comments to identify the widget and its main
  contents when useful, e.g. `// Info (title + subtitle + price)`, followed by
  `// Title`, `// Subtitle`, and `// Price` for the nested elements when needed.
- In data and domain, put a short purpose comment above each method.
- Constructors take a `// Creates <thing>` label; entity fields and boilerplate
  (`copyWith`, `==`, `hashCode`) take a short label.
- `///` in `core/`, `//` in features.
- Comments are English, occupy a full line, and never contain
  `TODO` / `FIXME` / `HACK`.
- Longer comments are allowed only when necessary to explain complex behavior or
  non-obvious decisions.
- Never use banners, separators, decorative blocks, or comments that merely
  restate the code.

```dart
// Header
const PrayerHeader(),

// Body
Expanded(child: ...),
```

```dart
// Info (title + subtitle + price)
const InfoCard(
  child: Column(
    children: [
      // Title
      TitleWidget(),

      // Subtitle
      SubtitleWidget(),

      // Price
      PriceWidget(),
    ],
  ),
),
```

```dart
// Prayer times
Future<void> loadPrayerTimes() async {}
```

## State management

- Check `isClosed` after every `await`, especially before a chained `load*`
  that emits first.
- Optimistic update protocol: emit the optimistic state → `await` → return when
  `isClosed` → on failure read the latest `state` and revert only the affected
  part, never a snapshot.
- Loading and error states keep the last known data.
- The loaded state owns its derived getters and `copyWith`; nullable fields use
  `T? Function()?` so an explicit "set to null" is possible.
- The Cubit owns streams and lifecycle (`WidgetsBindingObserver`, subscriptions,
  a `close()` override); widgets own debounce/throttle and cancel timers in
  `dispose`.
- Features load lazily from a `BlocProvider` in the view with
  `unawaited(cubit.load())`.
- Use `unawaited()` for fire-and-forget futures.
- Derive values (progress, selection, titles) in the cubit/state, not in `build`.

## Tests

- Every public method must be covered — directly or through a tested caller.
  Leave no gap.
- Test success and failure paths and assert the effect, not just the state type.
- The `test/` tree mirrors `lib/` by feature and layer; widget tests are flat
  (no `common/`), and extra behavior files take a topic suffix.
- Shared helpers live in `test/helpers/`; a feature harness sits beside its
  tests.
- No mocking library: hand-written fakes and stubs (`FakeX` shared, `_FakeX`
  local, `_StubX`, `_RecordingX`).
- Logger doubles subclass `AppLogger` instead of using a mock library:
  `_SilentLogger` overrides `error` only, `_RecordingLogger` collects.
- Test names are English behavior sentences in lowercase, grouped by topic.
- Cubit tests assert the emission sequence plus the last state; success and
  failure tests assert the type, the message and the effect (`callCount`,
  `logger.errorCount`, the repository). Prefer `addTearDown`, and use
  table-driven tests, not goldens.
- Widget tests share one wrapper: `AppTheme.light` + `AppSize.init(context)` +
  `Directionality.rtl`.
- Wiring is tested: DI registration for each layer and the flat routes table.
- DI is cleaned in tests with `GetIt.asNewInstance()` + `reset()` in `tearDown`.
