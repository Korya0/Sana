# Project specifics

Loaded every session. Fill in per project; keep it short. Anything here overrides the Global standards; every override carries a reason.
Fixed for every project (do not ask): Cubit/Bloc, GetIt, go_router, Clean Architecture feature-first, `View` naming, gen-l10n from the start.

Playbook version copied from: `2c613b2e` (2026-12-08)

## Identity
- App name / bundle id: Sana (سَـنَـا) / `com.sana.muslim.app`
- Platforms shipped: [x] Android  [ ] iOS  [x] Web  [ ] Desktop  *(ios/ is configured in pubspec but absent from the repo; web/ exists)*
- Minimum OS versions: Android `flutter.minSdkVersion` (compileSdk 36); iOS TBD
- Flutter / Dart version (pinned): Dart `^3.8.1`; Flutter not pinned (no FVM config)
- Shipped languages (default first): [x] ar   RTL: yes

## Per-project decisions
| Topic | Choice | Reason |
|---|---|---|
| Backend / Firebase | Firebase (`firebase_core`, `firebase.json`) | Notifications and platform config |
| HTTP client | n.a. | No http/dio dependency; no remote API layer |
| JSON / models | manual | No json_serializable/freezed |
| Local storage | Hive (`hive_flutter`) + `AppStorageKeys` | Fast local key-value storage |
| Themes | light + dark (default `ThemeMode.system`) | Follows the OS by default |
| Fonts (cover every shipped script) | Cairo variable (UI, wght 200–900) + Amiri Quran w400 (Quran text) | One variable file; static Quran font |
| Generated files committed? | n/a | No code generation in use |
| Route isolation | app-layer only (`lib/core/router/`) | Single `app_router.dart` tree |
| Optional widget test for no-needless-scroll | yes | Every scroll screen/state is tested |

## Design tokens (values)
- Seed/primary color: light `#2E7D32`, dark `#D4AF37`   secondary: light `#246B3B`, dark `#18624B`   error: text light `#D32F2F`, dark `#EF5350`; fixed `AppColorsCommon.errorColor` for destructive surfaces
- Spacing scale: `AppSize.p2…p64` (scaled by shortest side / 375, clamped 0.8×–1.3×)   Radius scale: `r4…r26` + `circularRadius` (99)
- Breakpoints (compact / medium / expanded): 600 / 900 / 1200 (`bpMobile`, `bpTablet`, `bpDesktop`) — defined, not used for layouts (portrait locked)
- Figma file link: TBD
- Figma deviations that always apply: Row child order is reversed relative to Figma in RTL; `CrossAxisAlignment.end` is forbidden; a right-aligned Figma element is `.start`.

## Commands
```
Run:        flutter run
Codegen:    not used
Flavors:    none (single applicationId)
Build:      see the Build and Release skill
```
(Format, analyze, test are in `AGENTS.md`.)

## Dependencies in use
- Routing: `go_router ^18.1.0` · State: `flutter_bloc ^9.1.1` · DI: `get_it ^9.2.1`, `get ^4.7.3`
- Storage: `hive_flutter ^1.1.0` · Firebase: `firebase_core ^4.5.0`
- Platform: `geolocator`, `sensors_plus`, `permission_handler`, `flutter_local_notifications`, `timezone`, `flutter_timezone`
- UI: `flutter_svg`, `solar_icons_flutter`, `flutter_islamic_icons`, `skeletonizer`, `toastification`, `flutter_animate`
- Local package: `quran_library` (`packages/quran_library`)
- Dev: `flutter_lints`, `flutter_launcher_icons`, `flutter_native_splash`

## Environments and config
No flavors and no dart-define config files. Firebase config via `firebase.json` and platform files; OTA updates via Shorebird (`shorebird.yaml`). Secrets never committed.

## Domain terminology (if any)
- **Zikr** — one item · **Azkar** — the feature/collection · **Tasbeeh** — the counter. Never `Adhkar`.
- **Qibla** — the direction feature · **Quran** — the reader/library feature.

## Copy and strings
- Arabic copy is Modern Simplified Fusha in `AppStrings` (no dialect). Punctuation: ASCII `.` ends guidance sentences, `؟` only in dialog questions, `،` sparingly, `«»` around quoted labels; never `!` or `…`.
- Shorten by dropping filler, one word for a phrase, passive -> direct, or reusing an existing string. No aliases, no dead strings, reuse before adding, name after meaning.

## Data, DI and errors
- Persisted lists use the `{version, items}` envelope via `VersionedListStore`, with a one-time backup of unreadable data; constant keys are pinned by tests.
- Failure types stay short: `CacheFailure`, `LocationFailure`, `SensorFailure`, `PermissionFailure`, `GeneralFailure`, `UnknownFailure`.

## Core widget inventory (search `lib/core/widgets/` before building)
- States: `AppStateView` (empty/error/permission/guidance via named constructors) + `AppStateStrip` retry strip.
- Overlays: `AppDialog`, `AppBottomSheet` (+ `AppFormSheet`, `AppSheetHeader`, `AppSheetBody`), `AppTimePicker`, `AppDropdownButton`, `CustomConfirmationDialog`, `AppToast`.
- Cards: `AppInsetCard` is the card identity; `AppSectionCard` is its section wrapper.
- Pressable: `AppPressable` (shared tap feedback).
- Buttons: `AppButton` (primary/secondary/destructive), `AppIconButton`, `AppTextButton`.
- Inputs: `AppTextField`, `AppTextAreaField`.
- Slivers: `AppSliverList`, `CommonSliverAppBar` (grids use `SliverGrid` directly).
- Layout: `AppSectionHeader`, `AppGap`, `AppDivider` (plain rule, ~20 sites), `CustomAppDivider` (ornamented rule, 1 site).

## Overlay identity owners
| Overlay | Owner |
|---|---|
| Dialog | `AppDialog` |
| Modal bottom sheet | `AppBottomSheet` |
| Toast | `AppToast` |
| Time picker | `AppTimePicker` |
| Tooltip | `AppTheme` |
| Dropdown popup | `AppDropdownButton` |
| Anchored card menu | `CardActionMenu` |

## Overrides
- `Override: ui.md l10n (gen-l10n, ARB, context.l10n, ICU plurals)` -> `AppStrings` class, Arabic only, no ARB and no plural layer -> single-language app; strings centralised in one class. (Developer decision, 2026-12-08)
- `Override: ui.md size tokens are const` -> `AppSize` values are scaled getters (shortest side / 375, clamped 0.8×–1.3×), resolved after `AppSize.init(context)` in `MaterialApp.builder` -> responsive visual scale on every device.
- `Override: ui.md respect text scale, never lock it` -> text scale is pinned at 1.0 via `context.preventTextScaling` in `SanaApp`; 1.5 is used only as a test stress value -> stable layout. (Developer decision, 2026-12-08)
- `Override: ui.md ListView.builder is fine for simple lists` -> `AppSliverList` only for lists (grids use `SliverGrid` directly); `ListView`/`GridView` are forbidden.
- `Override: ui.md breakpoints define compact/medium/expanded behavior` -> portrait locked; breakpoints exist but no breakpoint layout is built.
- `Override: ui.md shared widgets live in core/widgets` -> feature-shared widgets live in `features/<feature>/presentation/widgets/common/`; app-wide shared widgets in `core/widgets/`.
- `Override: ui.md names` -> the repo keeps `lib/core/theme/fonts/app_fonts_family.dart` and `context.shouldReduceMotion` (not `font/app_font_family.dart` / `context.reduceMotion`).
- `Override: ui.md direction follows the locale` -> `AppTextField` forces `TextDirection.rtl` on its input; numeric rows force LTR.
- `Override: ui.md use AppPressable for taps` -> native form controls (`Switch`, `Slider`, themed `DropdownButton`) keep their own handling.

## Known gotchas (add a line each time an agent fails the same way)
- RTL: Flutter's `Row` places its first child at the right edge, so copy Figma order reversed (Figma leftmost = last child).
- `AppSize.h48` alone can fall below the 48 px tap target on small screens; use `max(AppSize.h48, AppConstants.minTapTarget)`.
- `AppSize` tokens cannot be used in `const` defaults or `const` widgets.
- A raw `p16` on the screen edge is a bug; the gutter is `shp` / `stp` / `sbp`.
- A `Text` inside a `Row` must be wrapped in `Expanded` or `Flexible`.
- Never create `TextEditingController`, `AnimationController` or `FocusNode` inside `build()`.
