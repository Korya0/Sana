# Naming Rules

## 1. Files & folders

| Element | Convention | Example |
|---|---|---|
| Dart file | `snake_case.dart` | `prayer_times_cubit.dart` |
| Feature folder | `snake_case` | `salat_ala_nabi/` |
| Data folders | `repositories/` · `data_sources/` · `models/` · `mappers/` · `services/` · `constants/` | — |
| Domain folders | `entities/` · `repositories/` · `use_cases/` · `params/` · `validators/` · `enums/` · `extensions/` | — |
| Presentation folders | `cubits/` · `views/` · `widgets/` · `utils/` · `extensions/` | — |
| Wiring folders | `di/` · `router/` | `lib/features/azkar/di/` |
| Core cubits folder | `core/app_cubit/<domain>/` (singular) | `core/app_cubit/theme/theme_cubit.dart` |
| DI file | `<feature>_di.dart` | `qibla_di.dart` |
| Router file | `<feature>_router.dart` | `azkar_tasbeeh_router.dart` |
| Asset | `snake_case`, inside a category folder | `assets/images/logo.png` |
| Generated file | follows its generator's convention; never edit by hand | `*.g.dart` |
| Test | `<file>_test.dart` | `prayer_times_cubit_test.dart` |
| Test helper | `<name>_harness.dart` (never `_test.dart`) | `azkar_widget_test_harness.dart` |

- Write `repositories`, not `repos`.
- A file is named after its primary public declaration in `snake_case`: one public concept per file. Secondary classes stay in the file only when they are private or owned by the primary type. A file with no natural class is named after its action (`clipboard_copy.dart` → `copyText`).
- The test tree mirrors `lib/`: `test/<same path as lib>/<file>_test.dart`. Add a concern suffix when one source file needs several suites (`message_card_height_test.dart`). Contracts and implementations are tested separately (`*_test.dart` / `*_impl_test.dart`).
- A test file is renamed when its target is renamed.

## 2. Classes

`PascalCase`. An implementation defaults to `<Contract>Impl`; a descriptive name is
allowed only when it clarifies the technology (`FirebaseAnalyticsServiceImpl`,
`FirestoreDatabaseClient`).

| Element | Rule | Example |
|---|---|---|
| Screen-level view | `View` suffix, never `Screen` | `PrayerTimesView` |
| Widget | named by responsibility; `Widget` suffix not required | `PrayerCard` |
| Cubit | `Cubit` suffix | `PrayerTimesCubit` |
| State | `<Feature>State`, variants `extends` it | `PrayerTimesState` → `PrayerTimesLoaded` |
| State variant | `<Feature><Condition>`, no `State` suffix | `QiblaState` → `QiblaDenied` |
| Entity | `Entity` suffix on the aggregate root | `PrayerTimeEntity` |
| Value object | descriptive name, no `Entity` suffix | `QiblaLocation`, `CompassSensorData` |
| Model | `Model` suffix; extends its domain type | `PrayerTimeModel` |
| Repository | no `I`, full `Repository`, impl `Impl` | `QiblaRepository` → `QiblaRepositoryImpl` |
| Data source | no `I`, `Local`/`Remote` + `DataSource`, impl `Impl` | `QiblaLocalDataSource` → `QiblaLocalDataSourceImpl` |
| Use case | `UseCase` suffix | `GetQiblaDirectionUseCase` |
| Service | no `I`, `Service` suffix, impl `Impl` | `AnalyticsService` → `AnalyticsServiceImpl` |
| Platform wrapper | `Platform` suffix; wraps one plugin/OS API | `NotificationPlatform`, `GeolocatorLocationPlatform` |
| Storage abstraction | `Store` suffix; impls are prefixed by the storage technology | `NotificationStore` → `KeyValueNotificationStore` |
| Capability interface | role suffix instead of `Repository` | `AzkarReminderCleaner` |
| Constant / theme class | `App` prefix | `AppSize`, `AppTextStyles` |
| Service constants | `<Service>Constants` beside the service; `AppConstants` scope follows `design_system/02_tokens.md` (app-wide constants, per-feature numeric groups allowed) | `NotificationConstants`, `AppIconConstants` |
| ThemeExtension | `App` prefix for new classes | `AppColors` |
| DI function | `setup<Name>Dependencies(GetIt sl)` | `setupQiblaDependencies(sl)` |
| Route class | `PascalCase` | `AppRouter`, `AppRoutes` |
| Route args | `Args` suffix, extends `AppRouteArgs` | `ZikrFormViewArgs` |
| API client | `ApiClient` suffix | `LocationApiClient` |
| Interceptor | `Interceptor` suffix | `AuthInterceptor` |
| Failure | `<Cause>Failure`, extends sealed `Failure` | `PermissionFailure` |
| Result | `Result<T>` with `Success<T>` / `FailureResult<T>` | `Result.success(data)` |
| Flow | `Flow` suffix for multi-step UI orchestration | `TasbeehActionsFlow` |
| Skeleton | `Skeleton` suffix for loading placeholders | `QiblaLoadingSkeleton` |
| Painter | `Painter` suffix for `CustomPainter` | `CompassDialPainter` |
| Content | `Content` suffix for a widget rendering one state or a view body | `QiblaCompassContent` |
| Section | `Section` suffix for an embedded feature block | `QuranReadingSection` |
| Card / Tile | `Card` for a card surface, `Tile` for one option/list row | `TasbeehCard`, `OptionTile` |
| Sheet | `BottomSheet` suffix for modal sheet content | `TasbeehOptionsBottomSheet` |
| Dialog | `<Purpose>Dialog` with a static `show(BuildContext)` | `QiblaHelpDialog` |

- Use an abstract contract (and an `Impl`) only when substitution or testing
  requires it.
- A pure contract is `abstract interface class`; use plain `abstract class` only
  when the contract carries implementation or state (`VersionedListStore<T>`).
- States: don't force four — allow the real conditions (empty, pagination,
  playback …). `Loaded` and `Success` are not interchangeable.
- The base state is `sealed class` and its variants are `final class` in the
  same `<feature>_state.dart` file. Variants name the real condition
  (`Initial`, `Loading`, `Loaded`, `Empty`, `Error`, `Ready`, `Failed`, `Denied`,
  `Unsupported`, `Permission`) or the data they expose (`QiblaCompass`).
- A cubit lives in `presentation/cubits/<name>/` as `<name>_cubit.dart` +
  `<name>_state.dart`. Types shared by several cubits go to `cubits/common/`.
- An enum that belongs to a class API is named `<Owner><Aspect>` and lives in
  the owner's file. A persisted enum carries `final String key` (snake_case
  value) and `static X? fromKey(String key)`.
- Extensions: `*Extensions` on a collection, `*Extension` otherwise, or
  `<Target><Capability>` for UI mappings (`AzkarCategoryTypeIcon`). Lookup
  helpers may be `byId(...)`.
- Do not repeat the owner's name in its members (`QiblaCompass.entity`, not
  `qiblaEntity`).
- Do not reuse a class name across layers. If a third-party type collides, use
  `hide`/`show`; if an alias is unavoidable, use `<domain>_widget`.
- Test doubles: `_Fake<Type>` (implements), `_Recording<Type>` (spy),
  `_Testable<Type>` (subclass exposing protected API), `_<Behavior><Type>`
  (`_IdleRepository`, `_MemoryKeyValueStore`). Shared fakes are `Fake<Type>` in
  `test/helpers/`.

## 3. Variables & identifiers

- **Private:** `_lowerCamelCase` — `_repository`, `_box`.
- **Variables, functions, getters, parameters:** `lowerCamelCase`; a function
  starts with a verb — `calculateNextPrayer()`. Design-token getters are the
  exception: they are noun tokens, not actions (`AppSize.p16`,
  `AppTextStyles.font14W500Secondary`).
- **Boolean:** reads as a condition — `isEnabled`, `hasReminder`, `canPlayAudio`,
  `shouldReduceMotion`.
- **Constant:** `lowerCamelCase`, never `UPPER_SNAKE_CASE` — `defaultPageSize`.
  `const` for compile-time, `final` for assigned once at runtime.
- **Duration constant:** a value token in `AppDurations`, exactly like
  `AppSize.p16` — `AppDurations.ms200`, `AppDurations.s2`. Never encode the use
  case in the name (`timeout`, `animationFast`, `toastDuration`). `Duration`
  parameters/fields keep their role name (`fadeIn`, `duration`) because they are
  configured by the caller.
- **Other measured constant:** keep the value + unit suffix
  (`qiblaLocationDistanceFilter10m`, `qiblaMagStrengthMin15uT`,
  `qiblaHeadingSmoothing025` for a ratio).
- **Route holder:** `lowerCamelCase` + `View` — `prayerTimesView`; its value is the
  `kebab-case` path — `'/prayer-times'`.
- **Path parameter:** `lowerCamelCase` + `Param` — `categoryParam` (`':categoryKey'`).
- **Storage key:** `snake_case` — `hijri_adjustment`. Renaming a key breaks access
  to already-stored data. All persisted keys live in `AppStorageKeys` as
  camelCase members whose values are `snake_case`.
- **Map/JSON key:** `<feature><Field>Key` constant in the feature's
  `data/constants/` file (or a `<Service>Constants` class) whose value equals
  the serialized field name.
- **Enum:** type `PascalCase`, values `lowerCamelCase` — `PrayerType.fajr`.
- **Mixin / extension / typedef:** `PascalCase` — `DateTimeFormatting`,
  `PrayerTimeCallback`.
- **Callback:** `on<Event>` — `onTap`, `onPresetSelected`.
- **Private handler:** `_handle<Event>` for callbacks, `_open<Destination>` for
  navigation, `_<verb><Thing>` for direct mutations.
- **JSON key constant:** `<feature><Field>Key`; schema version
  `current<Feature>SchemaVersion`; prefix `<thing>Prefix`.
- **MethodChannel:** channel `sana/<feature_snake>`, methods `lowerCamelCase`,
  payload strings lowercase (`'light'`, `'up'`).
- **Widget/test key:** `snake_case` string `<owner>_<part>`
  (`'tasbeeh_counting'`), never kebab-case.
- **String key in `AppStrings`:** `<feature><Element><Qualifier>`
  (`qiblaPermissionStep1`). A string with parameters is a static function
  (`qiblaDegreesLabel(int degrees)`).
- **Persisted id prefix:** `snake_case` (`custom_`, `tasbeeh_`, `azkar_`).
- **Log message:** `'<ClassNameWithoutImpl>: <operation> failed'`.

## 4. Constructor

- A static-only utility class uses a private constructor to prevent
  instantiation:

```dart
class AppSize {
  AppSize._();

  static double get p16 => _scaled(16);
}
```

- Two tiers of static-only classes: a pure namespace/behaviour helper is
  `abstract final class` (`AppRoutes`, `NotificationBudget`); a constant/theme
  holder is a plain `class` with a private constructor (`AppSize`,
  `AppConstants`, `AppDurations`).
- An instantiable class gets a private constructor only for a specific reason.

## 5. Layers & terminology

- Domain must not import data models. `Model` types stay at the data boundary
  and are never exposed by domain contracts.
- A `Model` extends its domain type and converts with `fromJson` / `toJson` /
  `fromEntity`; never `toEntity` (a model already is an entity).
- Terminology: `Zikr` for one item, `Azkar` for the feature/collection,
  `Tasbeeh` for the counter. Do not introduce `Adhkar` in new identifiers.
- `Result` is reserved for success/failure; value objects use a domain noun
  (`LocationFix`, not `LocationResult`).
