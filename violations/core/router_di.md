# Violations — core: router and DI

Phase 1 (rules audit). Base commit `375022d33446b48446f8790e369be9b108782761`, branch `final/refactor`.

Scope: `lib/core/router/**`, `lib/core/di/**`, and their tests `test/core/router/**`, `test/core/di/**`. Every file in scope was read in full; feature code is cited only where a router or DI file reaches into it. No code was changed.

Second pass (2026-12-11): an independent reviewer's delta was verified against the code and applied. Added `RTD-025` and `RTD-026`; corrected the site count in `RTD-003` and the citations in `RTD-004` and `RTD-009` (pass 3 folded `RTD-004` into `CORE-OVS-039`); narrowed the `app_routes.dart:13` dismissal. The utils half of the same delta is in `utils_foundation.md`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 3 |
| minor | 14 |
| nit | 5 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| RTD-001 | `lib/core/router/views/home_view.dart:8`, `lib/core/router/views/settings_view.dart:11` | `ARCH-FOLD` | major | Two routed views live in `core/router/views/`, a folder the fixed structure does not define (`core/router/` is `app_router.dart`, `app_routes.dart`, route args and `features/<feature>_router.dart`). Screen code has moved into the composition root. | Move both views into a feature (a shell feature, or the home/settings features) and keep `core/router/` to wiring. |
| RTD-002 | `lib/core/router/views/home_view.dart:6`, `lib/core/router/app_router.dart:14`, `:78` | `ARCH-DIR`, `AGENTS-2` | major | A view inside `core/router/` imports a feature widget (`SalawatRepeatHomeCard`) and `app_router` constructs another (`QuranReadingSection()`) and injects it into `HomeView`. The core-to-feature exemption covers the composition-root wiring files, not view composition, so the shell now depends on two features' presentation layers. | Let each feature contribute its own home section through its route or a registered slot, and move `HomeView` out of core. |
| RTD-003 | `lib/core/router/views/home_view.dart:20-38`, `:42-61` | `STYLE-ORG` | minor | The same `Align` + `ConstrainedBox(maxWidth: w640)` + `SizedBox(width: double.infinity)` wrapper is written twice in one build, and the same wrapper is rebuilt at `app_toast.dart:87`, `tasbeeh_view.dart:161`, `tasbeeh_loaded_body.dart:31`, `tasbeeh_reader_skeleton.dart:29`, `tasbeeh_home_card.dart:24`, `qibla_compass_content.dart:29` and `lib/features/qibla/presentation/widgets/loading_skeleton.dart:75`, with `azkar_section.dart:95` and `:117` using `Center` around the same `ConstrainedBox` — eleven max-width sites in all, plus a hand-computed centering offset at `custom_azkar_list_view.dart:97`. | One `AppContentWidth` widget in `core/widgets/layout/`. |
| RTD-005 | `lib/core/router/features/azkar_tasbeeh_router.dart:20` | `DATA-DEEPLINK` | minor | The path parameter is defaulted to `''` rather than validated, so a bad or missing `:categoryKey` opens the reader on an empty category with the generic title. The router parses but never checks. | Validate the key and send an invalid value to the not-found state. |
| RTD-006 | `lib/core/router/features/azkar_tasbeeh_router.dart:21` | `ARCH-ROUTER` | minor | The route carries a display title (`categoryTitle`) as `extra`, so localized copy travels through navigation and the destination cannot re-resolve it after a language change. | Pass the category key only and resolve the title in the cubit. |
| RTD-007 | `lib/core/router/features/azkar_tasbeeh_router.dart:42-44` | `ARCH-ROUTER` | major | A whole `CustomCategoryEntity` travels as route `extra`. The rule is to pass IDs, not objects, so the form now depends on a domain entity surviving navigation. | Pass the category id and load it in the form. |
| RTD-009 | `lib/core/router/app_route_args.dart:30` | `STYLE-SIZE` | nit | `if (extra is T) return extra as T;` casts after a successful type test; the cast is redundant and hides the invariant the `is` already proved. | Return `extra`. |
| RTD-010 | `lib/core/router/app_route_observer.dart:4-8` | `ARCH-DI-1` | minor | The route observer is a hard-coded singleton (`AppRouteObserver.instance`) handed to `GoRouter`, so a second global exists beside the container and cannot be swapped in tests. | Register it in the injector and read it from there in `app_router`. |
| RTD-011 | `lib/core/router/app_route_observer.dart:4` | `STYLE-SIZE` | nit | `RouteObserver<ModalRoute<dynamic>>` leaves the type argument open where `ModalRoute<void>` states the intent. | `RouteObserver<ModalRoute<void>>`. |
| RTD-012 | `lib/core/router/app_routes.dart:4`, `:12` | `STYLE-NAME-REST` | nit | Route holders and their screens have drifted: `customAzkarView` holds `/custom-azkar-list` and opens `CustomAzkarListView`, and `azkarView` opens `AzkarTasbeehHomeView`. | Name each holder after the screen it opens. |
| RTD-013 | `lib/core/di/features/azkar_di.dart:39`, `lib/core/di/features/salawat_repeat_di.dart:12` | `ARCH-DI-1` | minor | Both DI functions call a static `register()` on a feature notification-navigation registry, so wiring creates a second registry of handlers beside the container. | Resolve the handlers through the container, or fold the registry into a service. |
| RTD-014 | `lib/core/di/features/azkar_di.dart:90` | `AGENTS-4` | minor | `CustomAzkarCubit` receives `sl<AzkarRemindersCubit>()` as its `reminderCleaner`, so one cubit holds another and calls it (`custom_azkar_cubit.dart:155`). The capability interface exists (`azkar_reminder_cleaner.dart`); the object handed over is still the cubit. | Implement the cleaner in a small class over the reminder repository. |
| RTD-015 | `test/core/router/app_router_test.dart:7-18` | `TEST-1` | minor | The only router test reads the route table and asserts two absent paths (`reminder`, `/splash`). Nothing asserts that a declared path builds its view, that `mainBottomNavTabs` matches the shell branches in order, or that an unknown path reaches the not-found state. | Test navigation behaviour, including the tab-to-branch match and the error builder. |
| RTD-017 | `test/core/di/` | `TEST-4` | minor | Only `setupQiblaDependencies` has a test; `setupAzkarDependencies`, `setupQuranDependencies`, `setupSalawatRepeatDependencies` and `setupCoreDependencies` have none, so three of the four feature wirings and the whole core container are unverified. | Add the matching DI tests against `GetIt.asNewInstance()`. |
| RTD-018 | `test/core/router/views/settings_view_test.dart:99-121`, `test/core/app_cubit/theme/theme_cubit_test.dart:72-97`, `test/core/widgets/app_icon_binding_test.dart` | `STYLE-NAME-REST` | minor | `_FakeStorage implements HiveKeyValueStore` is copied into three test files, and it fakes the concrete storage technology rather than the contract. | One shared `FakeAppKeyValueStore` in `test/helpers/`. |
| RTD-019 | `test/core/router/views/home_view_test.dart:67-81` | `TEST-PAT-LAYOUT` | minor | The private `_expectRouteNoScroll` re-implements `expectNoExtraScroll`, which already exists in `test/helpers/scroll_assertions.dart:8` and is used elsewhere. | Use the shared helper. |
| RTD-020 | `test/core/router/views/home_view_test.dart:91-101` | `TEST-SCROLL` | minor | The no-needless-scroll sweep runs two viewport sizes (320x640, 400x900); the rule asks for four, and none of them is a tablet width. | Add a small-phone and a tablet viewport. |
| RTD-022 | `lib/core/router/views/settings_view.dart:15-17` | `PERF-4` | minor | The builder subscribes to `ThemeState` and then ignores it, reading `context.read<ThemeCubit>().currentMode` instead, so the rebuild is wired to a value it re-derives. | Use the state, or select `currentMode` directly. |
| RTD-023 | `lib/core/di/app_initializer.dart:38-45` | `ARCH-DI-5` | minor | The fixed startup order is `Bloc.observer` → core DI → notifications → feature DI → pending navigation. The code runs the four feature setups inside `setupCoreDependencies`, so feature DI lands before notification init, and the Quran init sits between notifications and the pending navigation. | Reorder to the recorded sequence, or correct `architecture.md:63` to the order the app actually needs. |
| RTD-024 | `lib/core/router/views/settings_view.dart:3-14`, `lib/core/router/features/azkar_tasbeeh_router.dart:1-11`, `lib/core/di/features/azkar_di.dart:1-36` | `STYLE-IMPORT` | nit | Imports are not sorted in these three files (`core/widgets/slivers` before `core/widgets/layout`; `custom_category_entity` before `views/…`; `custom_category_repository_impl` before `azkar_tasbeeh_settings_repository_impl`). `directives_ordering` is not enabled, so analyze stays clean. | Sort the import blocks. |
| RTD-025 | `test/core/router/` (no `app_route_args_test.dart`) | `TEST-4` | minor | `lib/core/router/app_route_args.dart` has no test. `extraOf<T>()` (`:27-36`), `requireExtra<T>()` (`:39-43`) and `AppRouteArgsException.toString()` (`:20-22`) are the typed-argument contract every route carrying `extra` depends on (`zikrFormView`, `customAzkarFormView`, `tasbeehView`, `zikrListView`), and nothing covers the correct type, a wrong type (the `actual` field) or a missing required extra. `RTD-015` covers the route table; `UTL-024` lists the untested core files and does not reach this one. | Add `test/core/router/app_route_args_test.dart` covering those three cases, driving a small `GoRouter` navigation or a constructed `GoRouterState`. |
| RTD-026 | `lib/core/router/app_routes.dart:9`, `:13` | `ARCH-ROUTER` | nit | The path spells its parameter inline (`'/azkar/:categoryKey'`) while `categoryParam` (`:13`) names the same parameter and is used only on the reading side (`azkar_tasbeeh_router.dart:20`). `architecture.md:66` asks for path parameter names to be constants too, and as written a rename on one side leaves the other silently stale. | `static const String zikrListView = '/azkar/:$categoryParam';` |

## Dismissed

| Location | Rule | Why it is not a violation |
|---|---|---|
| `lib/core/router/app_router.dart:52-63` | `ARCH-ROUTER` | Qibla and salawat each have one route and are registered directly in `app_router`, which is what the rule asks. |
| `lib/core/router/app_router.dart:66-98` | `ARCH-ROUTER` | `StatefulShellRoute.indexedStack` with three fixed branches, and `mainBottomNavTabs` (`main_view.dart:9`) lists the same three in the same order. |
| `lib/core/router/app_router.dart:23-43` | `UI-LAYOUT` | The not-found state is a `CustomScrollView` with `SliverLayoutBuilder` feeding `remainingPaintExtent`, so a fitting state cannot scroll and no `LayoutBuilder` sits inside `SliverFillRemaining`. |
| `lib/core/router/app_router.dart:18-19` | `ARCH-ROUTER` | `initialLocation` and `observers` come from constants and the observer instance, no magic strings. |
| `lib/core/router/app_routes.dart:13` | `STYLE-NAME-REST` | The read side names the path parameter through the constant (`categoryParam`), as required. The path string itself still spells the name inline, which is `RTD-026`. |
| `lib/core/router/app_route_args.dart:4-6` | `STYLE-NAME-REST` | `AppRouteArgs` is `abstract class`, correct for a marker that args extend. |
| `lib/core/router/features/azkar_tasbeeh_router.dart:14`, `:64` | `ARCH-ROUTER` | A feature with several routes exposes `List<RouteBase>` plus exactly one tab route, and the DI file keeps the slice name. |
| `lib/core/di/app_injector.dart:28` | `ARCH-DI-1` | One container, `GetIt.instance` aliased `sl`, wiring in `app_injector.dart`. |
| `lib/core/di/app_injector.dart:41-89` | `ARCH-DI-3` | Services, platforms and stores are lazy singletons; only `HiveKeyValueStore` is eager because it must be opened. |
| `lib/core/di/app_injector.dart:92` | `ARCH-DI-3` | `ThemeCubit` is a lazy singleton, one of the two recorded exceptions. |
| `lib/core/di/features/azkar_di.dart:95` | `ARCH-DI-3` | `AzkarRemindersCubit` is a lazy singleton, the other recorded exception; every other cubit is a factory. |
| `lib/core/di/features/*.dart` | `ARCH-DI-2` | Each feature with more than about four registrations has its own `setup<Feature>Dependencies(GetIt sl)` returning `void`. |
| `lib/core/di/app_initializer.dart:30-36` | `AGENTS-6`, `PROJ-OVR-5` | Edge-to-edge is set once at startup and portrait is locked, both as recorded. |
| `lib/core/di/app_initializer.dart:45` | `DATA-DEEPLINK` | The notification tapped while the app was closed is consumed at startup, and each handler falls back to `AppRouter.router` when no router is passed. |
| `lib/main.dart:13-34` | `ARCH-DI-5` | `FlutterError.onError` and `PlatformDispatcher.onError` are both routed to the logger sink, as the logging rule requires. |

## Notes for the next auditor

- `app_injector.dart:30-101` is a 70-line function that mixes core service wiring with four feature setups. `STYLE-SIZE` puts a function at about 40 lines; recorded here once for the DI file rather than per feature.
- `android/app/src/main/AndroidManifest.xml:101-115` holds `<queries>` entries for `https`/`http` (package visibility for launching links), not a `VIEW` intent-filter, so the app declares no deep links at all, while `architecture.md:65` asks for deep-link readiness from day one. The platform auditor owns the manifest; if deep links are intended, the missing intent-filter is the finding and RTD-005 becomes the reachable validation gap.
- `lib/core/widgets/navigation/main_view.dart:40` constructs a fresh `const AppLogger()` inside a callback to log a tab switch. Out of my scope (core-widgets auditor), recorded once.
