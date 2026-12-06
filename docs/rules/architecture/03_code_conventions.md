# Code Conventions

## Shared code

- Any reusable logic, utility, constant, extension or helper used in **2+ places**
  goes in `core/`.
- Check `core/` before writing new shared code — never duplicate across features.
- **No cross-feature imports:** each feature is an isolated vertical slice; only
  `core/` is shared.
- A one-shot action with feedback (copy, share) gets a shared helper — `copyText` —
  not a Cubit: Cubit state is for what the UI must remember, and an identical
  repeated state is dropped.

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

## Feature wiring

A feature plugs into the app through its own files. The shared entry points only
call them — they never hold feature code themselves.

| Concern | File | Exposed name |
|---|---|---|
| Dependencies | `core/di/features/<feature>_di.dart` | `setup<Feature>Dependencies(sl)` |
| Routes | `core/router/features/<feature>_router.dart` | `<feature>Routes` (+ `<feature>TabRoute` only for tabbed features) |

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

## Comments

- Extremely short and consistent: a label or 1–4 words.
- **No comments above class declarations, including `View` classes.**
- In UI trees, label the `Header`, `Body`, and major sections.
- For widgets, use hierarchical comments to identify the widget and its main
  contents when useful, e.g. `// Info (title + subtitle + price)`, followed by
  `// Title`, `// Subtitle`, and `// Price` for the nested elements when needed.
- In data and domain, put a short purpose comment above each method.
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
- Revert failed optimistic updates from the latest `state`, not a snapshot.
- Derive values (progress, selection, titles) in the cubit/state, not in `build`.

## Tests

- Every public method must be covered — directly or through a tested caller.
  Leave no gap.
- Test success and failure paths and assert the effect, not just the state type.
