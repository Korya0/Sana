# Architecture

Load when: creating features, moving code, choosing state/DI/routing, reviewing structure.
Base: Flutter's app-architecture guide (docs.flutter.dev/app-architecture; it calls itself "guidelines, not steadfast rules") adapted to Clean Architecture feature-first with Cubit/Bloc and GetIt. Any deviation goes in `project.md` as an Override.

## Folder structure (fixed across projects)
```
lib/
  main.dart                  calls AppInitializer, runs App
  app.dart                   MaterialApp.router, global providers, theme, l10n
  core/                      cross-cutting; imports no feature except di/ & router/ wiring
    app_cubit/<domain>/      theme, locale
    constants/               assets, durations, keys, sizes, storage keys
    di/                      app_initializer.dart, app_injector.dart, features/<feature>_di.dart
    error/                   failure, result
    router/                  app_router.dart, app_routes.dart, route args base, features/<feature>_router.dart
    services/                local storage, location, microphone, notification...
    theme/                   colors, extensions, font, icons
    utils/                   validators, context extensions, logger, bloc observer
    widgets/                 shared widgets
  features/<feature>/
    data/{repositories, data_sources, models}
    domain/{entities, repositories, use_cases}     optional, per feature
    presentation/{cubits, views, widgets}
  l10n/                      gen-l10n ARB files and output
```
Extra folders only when needed: data `mappers/ services/ constants/`; domain `params/ validators/ enums/ extensions/`; presentation `utils/ extensions/`. One public class per file, `snake_case`.
Shared widgets inside a feature live in `presentation/widgets/common/`. A service is its own folder: contract + platform adapter + impl + constants.

## Dependency direction
- `presentation -> domain <- data`. With no domain: `presentation -> data`.
- Domain is pure Dart (no Flutter, no data imports). A `Model` never leaks through a domain contract.
- `core` imports no feature except the composition-root wiring files in `core/di/` and `core/router/`. Features import `core` and themselves only. **No feature imports another feature.** If two features need the same thing, move it to `core` (if infrastructure) or reconsider the boundary.

## Domain layer: decided per feature
Official guidance: the domain layer is optional because "not all applications or features within an application" need it. Add use cases only when logic (1) merges several repositories, (2) is complex, or (3) is reused by several cubits. Repositories must never know each other.
- **Without domain:** `data/` holds models plus the repository (abstract `interface class` and `Impl`); the Cubit calls the repository directly.
- **With domain:** `domain/` holds entities, the repository contract, and use cases; `data/` holds `Impl`s and models. A Model extends its entity; convert with `fromJson/toJson/fromEntity`.
- Record the choice and why in the feature spec. Start without; add when the triggers appear. Do not add a use case per call "for consistency".

## State: Cubit / Bloc
- Cubit by default. Bloc only when events need transformers (debounce, concurrency) or event traceability.
- State: `sealed class <Feature>State`; variants are `final class` in the same file, named for the real condition (`Initial`, `Loading`, `Loaded`, `Empty`, `Failed`...). Explicit states, not scattered booleans.
- Layout: `presentation/cubits/<name>/<name>_cubit.dart` + `<name>_state.dart`. Cubits and Blocs share the folder.
- After any `await`, check `isClosed` before `emit`.
- The Cubit owns streams and lifecycle (`WidgetsBindingObserver`, subscriptions, a `close()` override); widgets own debounce/throttle and cancel timers in `dispose`.
- Optimistic update rollback reads the latest `state` and reverts only the affected part, never a snapshot. `Loading` and `Error` states keep last known data when useful. Nullable `copyWith` fields use `T? Function()?` so explicit set-to-null works.
- One-shot actions with feedback (`copyText`, share) use a shared helper, not a Cubit.
- Cubits do not hold `BuildContext`, do not call other cubits (coordinate in the view with `BlocListener`, or through a repository stream), and never call GetIt.
- Views use `BlocBuilder` with `buildWhen`, or `BlocSelector`, scoped to the smallest subtree; `BlocListener` for one-off effects (navigation, snackbars).
- Features load lazily from a `BlocProvider` in the view (`create` resolves the cubit and kicks `unawaited(cubit.load…())`); use `unawaited()` for fire-and-forget futures.
- Derive values (progress, selection, titles) in the cubit/state, not in `build`.
- A `BlocObserver` is installed in `AppInitializer` (`core/utils`).
- Cubits shared across the app (theme, locale) live in `core/app_cubit/<domain>/` and are provided in `app.dart`.
- Types shared by several cubits go to `cubits/common/`.

## Dependency injection: GetIt
There is no single official standard for GetIt layout, so this is a community-practice decision: one container and one composition root. (Do not add a second DI container.)
1. One container, `GetIt.instance` aliased `sl`. Wiring lives in `core/di/app_injector.dart`.
2. Per-feature registration: if the feature has more than about 4 registrations, a `setup<Feature>Dependencies(GetIt sl)` function in `core/di/features/<feature>_di.dart` that `app_injector` calls. Otherwise register directly in `app_injector`. Core services register in the injector too. `setup<Feature>Dependencies` returns `void`; only the core setup returns `Future<void>`.
3. Lifetimes: services, data sources, repositories: lazy singleton. Cubits/Blocs: factory (new per view). App-wide cubits: singleton. Exceptions: `ThemeCubit` and `AzkarRemindersCubit` are lazy singletons.
4. Constructor injection everywhere. `sl<T>()` is called only in the injector, route builders, and `BlocProvider(create: ...)`. Data and domain never resolve it. The one sanctioned fourth site is the `main()` bootstrap, which resolves from the container before `runApp` only: the error handlers resolve `AppLogger` before DI completes (guarded by `isRegistered`) so startup errors are caught, `_tryInitialize` checks registration before resetting the container for a manual retry, and `_runApp` resolves `AppIconService` after successful initialization to pass into `SanaApp`. Never in `build()`, data, or domain.
5. Order: initializer runs async setup, then injector, then `runApp`. Tests reset the container and register fakes. Startup order in `AppInitializer` is fixed: `Bloc.observer` → core DI (feature registrations included, lazy) → notifications init → Quran init → pending navigation.

## Routing: go_router
- Path/name constants in `core/router/app_routes.dart`; no magic strings. A route with arguments uses typed args extending a base in `core/router`. Every `GoRoute` uses `path: AppRoutes.x, name: AppRoutes.x`; path parameter names are constants too.
- A feature with 2+ routes exposes `List<RouteBase>` from `core/router/features/<feature>_router.dart`; a feature with one route is registered directly in `core/router/app_router.dart`. `app_router` aggregates them. A feature never imports `app_router` or another feature's routes; cross-feature navigation uses path constants from `core/router`. Views never import other views; route-argument classes (`...Args`) live in their own file, not inside a view. Router files are a flat list of `GoRoute`s, and a tabbed feature declares exactly one tab route. Names stay in step: `azkar_tasbeeh_router.dart` exports `azkarTasbeehRoutes` / `azkarTasbeehTabRoute`, while its DI file keeps the slice name (`azkar_di.dart`).
- Bottom navigation uses `StatefulNavigationShell` and a `const List<BottomNavTabConfig>`; the bottom bar is presentational only (no router or cubit logic). The shell is `StatefulShellRoute.indexedStack` with fixed branches; `mainBottomNavTabs` must match them in order.
- Auth redirects live in the router `redirect`. Deep-link ready from day one. App-level destinations never use raw `Navigator.push`. Pass IDs, not whole objects.
- Stricter alternative (multi-package monorepos, Very Good Ventures): all route definitions in the app layer and features report events via callbacks. Choose it per project in `project.md` if features must be fully isolated.

## Errors across layers
- Repositories and services return `Result<T>`: `Success<T>` / `FailureResult<T>`, consumed with pattern matching. Failures extend a sealed `Failure`: `CacheFailure`, `NetworkFailure`, `PermissionFailure`, `LocationFailure`, `GeneralFailure`, `UnknownFailure` (extend as needed).
- The data boundary catches, logs, and converts to `Failure`. Deliberate choice: `Failure` carries a `message` resolved to `AppStrings` at the data boundary; states may carry the failure or its mapped message string, and views render it. Cubits translate a failure to a state and do not log. A raw exception never reaches an upper layer.
- Logging rules: `code-style.md`.

## Environments
Abstract repository contracts plus flavors (dev/staging/prod) selected through config in the composition root. No scattered `kDebugMode` forks inside business logic.

## Checklist: new feature
- [ ] Folders per structure; domain decision recorded in the spec
- [ ] Repository contract + Impl + fake for tests
- [ ] Registered in GetIt (own `_di` only if over the threshold); route registered
- [ ] All states modeled: loading, empty, error, offline, content
- [ ] No cross-feature imports; `core` imports no feature
- [ ] Decisions logged in `docs/decisions.md`

Verify: reviewer checks import direction, that no widget touches data classes or `sl`, and `isClosed` after awaits.
