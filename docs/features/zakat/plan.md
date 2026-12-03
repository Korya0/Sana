# Zakat Implementation Plan

> **Status:** Draft for developer approval — do not implement until approved.
> **Branch:** `feature/zakat` (created from `rebuild/develop`).
> **Source of truth:** [`spec.md`](spec.md) + [`README.md`](README.md) (decisions D-001…D-012).
> **UI reference:** [`zakat-final.html`](zakat-final.html) — reference only; the app uses its own theme, widgets, and layout rules.
> **Rules:** `docs/FEATURE_DOCS_RULES.md`, `docs/architecture/*`, `docs/ui/*`, `docs/design_system/*`.

---

## How to use this plan

- Execute the four parts in order: **Part 1 Data → Part 2 Domain → Part 3 Views & Widgets → Part 4 Cubit & Linking**.
- One exception is called out in Part 1: the data models extend domain entities, so the domain **enums/entities** from Part 2 must exist before Part 1 compiles. The recommended compile order is: Part 2 enums/entities → Part 1 → rest of Part 2 → Part 3 → Part 4.
- Every task lists the **complete set of files created or modified** and the tests that prove it.
- **No git, GitHub, commit, push, or branch action** without explicit developer permission. Commit checkpoints below are proposals only.
- Do not copy the prototype's HTML/CSS. Build the screen from `AppSectionCard`, `AppSheetBody`, `AppSheetHeader`, `AppBottomSheet`, `CommonSliverAppBar`, `AppStateView`, `AppPressable`, `AppTextField`, `AppIconButton`, `AppGap`, `Skeletonizer`, and the existing theme tokens.
- **One price source only:** `goldbroker` (`https://goldbroker.com/api/spot-price`). No fallback provider. No DNS/connectivity probe. One fetch attempt. On failure: saved prices, otherwise manual entry.
- **Zakat al-Fitr is out of scope** (README D-006). Do not implement the prototype's Fitr card or sheet: no fields, calculation, strings, or tests.
- **All Arabic user-facing text** goes in `AppStrings`. No inline Arabic in widgets.
- **No raw literal keys.** Storage keys → `AppStorageKeys`; JSON/API keys → `lib/features/zakat/data/constants/zakat_constants.dart`.
- **No cross-feature imports.** The home entry is built from core widgets and core constants only.
- **Responsive/no-overflow is an implementer responsibility.** Every screen, sheet, dialog, and visible state must work at 320×640 and 400×900, RTL, text scale 1.5, light/dark, with and without a 47 px top inset where applicable, with no overflow and no unnecessary scroll (`extentAfter == 0` when content fits).
- **Screenshots and animation/motion verification are developer-owned.** The AI adds the tasks and acceptance criteria but does not capture screenshots, does not mark them complete, and does not claim animation verification.

---

## Developer Decisions (all open questions resolved 2026-12-01)

`docs/FEATURE_DOCS_RULES.md` requires every Open Question to be answered before implementation. These were answered by the developer on 2026-12-01; there are no remaining open questions for this scope. If any answer changes, update the affected constant and test **before** coding.

| # | Question | Decision | Where it lives |
|---|---|---|---|
| 1 | Is the silver nisab 595 g confirmed? | **Yes, 595 g.** The gram threshold is fixed; only the silver price per gram comes from the API. | `AppConstants.zakatSilverNisabGrams` |
| 2 | Crop nisab? | **612 kg** for the calculation; no alternate figure is mentioned in the crop info. | `AppConstants.zakatCropNisabKg` |
| 3 | Are debts owed to me added every year? | **Yes** (cautious Hanafi/Hanbali view), field is optional. | `CalculateZakatUseCase` |
| 4 | Trade-goods valuation? | **Market value entered by the user.** | `CalculateZakatUseCase` |

- **Zakat al-Fitr** was removed from scope (README D-006). It is not an open question and must not be implemented.

---

## Shared definitions

### Formula table

| Result | Formula |
|---|---|
| Counted gold grams | `goldIsJewelry && !includeJewelry ? 0 : goldGrams` |
| Gold value | `countedGoldGrams × priceFor(goldKarat)` |
| Silver value | `silverGrams × silverPerGram` |
| Assets | `cash + goldValue + silverValue + tradeGoods + debtsOwedToMe` |
| Net wealth | `max(0, assets − debtsIOwe)` |
| Gold nisab | `85 × gold21PerGram` (null when the price is 0/missing) |
| Silver nisab | `595 × silverPerGram` (null when missing) |
| Wealth zakat | `net > 0 ? ceilToPound(net × 0.025) : 0`; below nisab it is still shown as voluntary; missing nisab shows a warning |
| Crop zakat (kg) | `cropKg × (rain ? 0.10 : 0.05)` |
| Crop zakat (cash) | `cropPricePerKg > 0 ? ceilToPound(cropKg × cropPricePerKg × rate) : 0` |
| Total | `wealthZakat + cropCashZakat` |
| Rounding | `(value - 1e-9).ceilToDouble()`, never below 0 |

- The gram thresholds (85 g gold, 595 g silver, 612 kg crops) are fixed religious values. Only the per-gram metal prices come from the API; the nisab in pounds is calculated from those prices.

### Local schema (`zakat_state`)

```json
{
  "version": 1,
  "entries": {
    "cash": 100000.0,
    "gold_grams": 50.0,
    "gold_karat": "k21",
    "gold_is_jewelry": false,
    "include_jewelry": false,
    "silver_grams": 0.0,
    "trade_goods": 0.0,
    "debts_owed_to_me": 0.0,
    "debts_i_owe": 0.0,
    "crop_kg": 0.0,
    "crop_irrigation": "rain",
    "crop_price_per_kg": 0.0,
    "nisab_basis": "gold"
  },
  "prices": {
    "gold_24": 8000.0,
    "gold_21": 7000.0,
    "gold_18": 6000.0,
    "silver": 100.0,
    "updated_at": "2026-12-01T12:00:00.000",
    "source": "live"
  }
}
```

- Storage keys: `AppStorageKeys.zakatState = 'zakat_state'`, `AppStorageKeys.zakatStateUnreadable = 'zakat_state_unreadable'`.
- Parse defensively: missing fields fall back to defaults, negative numbers clamp to 0, unknown enums fall back to the documented default, `prices` may be null.
- Corrupt JSON: copy the raw string to `zakat_state_unreadable`, delete `zakat_state`, log, return an empty snapshot. Never crash the screen.
- Schema version mismatch: same backup-and-empty behavior; future migrations add a switch here.

### Price source

- `GET https://goldbroker.com/api/spot-price?metal=XAU&currency=EGP`
- `GET https://goldbroker.com/api/spot-price?metal=XAG&currency=EGP`
- Both run in one `Future.wait`; if either request fails, the whole fetch fails (no partial price set).
- Response field: `value` (ounce price in EGP). `gold24PerGram = goldOunce / 31.1034768`; `gold21 = gold24 × 21 / 24`; `gold18 = gold24 × 18 / 24`; `silverPerGram = silverOunce / 31.1034768`.
- Timeouts: 6 s connect + 6 s receive, `Accept: application/json`.
- Success stores all four prices + `updatedAt = now()` + `source = live`.
- Automatic refresh: only when no prices exist, or the saved `updatedAt` is **7 days or older**. Manual refresh is always allowed.
- No fallback provider, no connectivity probe, no offline banner.

### Pricing display

- Money: rounded to the nearest whole pound for display, grouped with `,` (Latin digits; the app uses Latin counters). Amounts render with `textDirection: TextDirection.ltr`.
- Prices: 2 decimals when `< 100`, otherwise whole; strip trailing `.00`.
- Crop kg: up to 2 decimals, strip trailing zeros.
- Dates: `dd/MM/yyyy` (Latin digits).

---

## Part 1 — Data layer

### Complete file list

**Created**

1. `lib/features/zakat/data/constants/zakat_constants.dart`
2. `lib/features/zakat/data/models/metal_prices_model.dart`
3. `lib/features/zakat/data/models/zakat_entries_model.dart`
4. `lib/features/zakat/data/models/zakat_saved_data_model.dart`
5. `lib/features/zakat/data/data_sources/zakat_local_data_source.dart`
6. `lib/features/zakat/data/data_sources/zakat_local_data_source_impl.dart`
7. `lib/features/zakat/data/data_sources/metal_price_remote_data_source.dart`
8. `lib/features/zakat/data/data_sources/metal_price_remote_data_source_impl.dart`
9. `lib/features/zakat/data/repositories/zakat_repository_impl.dart`
10. `lib/features/zakat/data/repositories/metal_price_repository_impl.dart`
11. `test/features/zakat/data/models/metal_prices_model_test.dart`
12. `test/features/zakat/data/models/zakat_entries_model_test.dart`
13. `test/features/zakat/data/models/zakat_saved_data_model_test.dart`
14. `test/features/zakat/data/data_sources/zakat_local_data_source_test.dart`
15. `test/features/zakat/data/data_sources/metal_price_remote_data_source_test.dart`
16. `test/features/zakat/data/repositories/zakat_repository_impl_test.dart`
17. `test/features/zakat/data/repositories/metal_price_repository_impl_test.dart`

**Modified**

1. `pubspec.yaml` — add `dio: ^5.11.1` under dependencies.
2. `pubspec.lock` — generated by `flutter pub get` (never hand-edit).
3. `lib/core/error/failure.dart` — add `NetworkFailure extends Failure`.
4. `lib/core/services/local_storage/app_storage_keys.dart` — add `zakatState`, `zakatStateUnreadable`.
5. `lib/core/constants/app_strings.dart` — add the three data-layer failure messages:
   - `zakatLoadError`, `zakatSaveError`, `zakatPriceFetchError`.

**Prerequisite:** Part 2 tasks **T2.1–T2.4** (enums + entities) must exist first because the models extend domain entities. This is the only compile-order exception.

### T1.1 — Dependency, failure type, storage keys

**Files:** `pubspec.yaml`, `lib/core/error/failure.dart`, `lib/core/services/local_storage/app_storage_keys.dart`, `lib/core/constants/app_strings.dart`.

- Run `flutter pub add dio` (resolves `dio: ^5.11.1`), then `flutter pub get`.
- Add:
  ```dart
  class NetworkFailure extends Failure {
    const NetworkFailure({required super.message});
  }
  ```
- Add `AppStorageKeys.zakatState` and `AppStorageKeys.zakatStateUnreadable` with the exact snake_case values above.
- Add the three failure strings to `AppStrings` (Arabic copy from the prototype where available).

**Verify:** `flutter pub get`, `flutter analyze lib/core/error lib/core/services/local_storage`.

### T1.2 — Data constants

**File:** `lib/features/zakat/data/constants/zakat_constants.dart` (created).

Define one `ZakatConstants` class with private constructor and:

- Schema: `schemaVersion = 1`.
- JSON keys: `versionKey`, `entriesKey`, `pricesKey`, `cashKey`, `goldGramsKey`, `goldKaratKey`, `goldIsJewelryKey`, `includeJewelryKey`, `silverGramsKey`, `tradeGoodsKey`, `debtsOwedToMeKey`, `debtsIOweKey`, `cropKgKey`, `cropIrrigationKey`, `cropPricePerKgKey`, `nisabBasisKey`, `gold24Key`, `gold21Key`, `gold18Key`, `silverPriceKey`, `updatedAtKey`, `sourceKey`.
- Enum wire values: `goldKarat24 = 'k24'`, `goldKarat21 = 'k21'`, `goldKarat18 = 'k18'`; `nisabGold = 'gold'`, `nisabSilver = 'silver'`; `irrigationRain = 'rain'`, `irrigationPaid = 'paid'`; `priceSourceLive = 'live'`, `priceSourceManual = 'manual'`.
- API: `goldBrokerBaseUrl = 'https://goldbroker.com/api'`, `spotPricePath = '/spot-price'`, `metalQuery = 'metal'`, `currencyQuery = 'currency'`, `goldMetal = 'XAU'`, `silverMetal = 'XAG'`, `egpCurrency = 'EGP'`, `gramsPerTroyOunce = 31.1034768`, `requestTimeout6s = Duration(seconds: 6)`.

**Verify:** `flutter analyze lib/features/zakat/data/constants`.

### T1.3 — Models

**Files:** `metal_prices_model.dart`, `zakat_entries_model.dart`, `zakat_saved_data_model.dart` (created).

Follow the existing `Model extends Entity` pattern (see `TasbeehItemModel`).

- `MetalPricesModel extends MetalPricesEntity`
  - `const` constructor forwarding all fields.
  - `factory MetalPricesModel.fromJson(Map<String, dynamic> json)` — reads numbers defensively, parses `updated_at` from ISO string or epoch millis (fallback `DateTime.fromMillisecondsSinceEpoch(0)`), maps `source` with `live`/`manual` fallback.
  - `factory MetalPricesModel.fromEntity(MetalPricesEntity entity)`.
  - `Map<String, dynamic> toJson()`.
- `ZakatEntriesModel extends ZakatEntriesEntity`
  - `fromJson` / `fromEntity` / `toJson`.
  - Maps `gold_karat`, `nisab_basis`, `crop_irrigation` with explicit wire strings and safe fallbacks.
  - Clamps all amounts to `>= 0`; `gold_karat` fallback `GoldKarat.k21`; `nisab_basis` fallback `NisabBasis.gold`; `crop_irrigation` fallback `IrrigationType.rain`.
- `ZakatSavedDataModel extends ZakatSavedDataEntity`
  - `fromJson` reads `entries` and optional `prices`.
  - `toJson` writes `version: ZakatConstants.schemaVersion`, `entries`, and `prices` (null omitted or written as null).
  - `fromEntity` converts nested models.

**Tests**
- `metal_prices_model_test.dart`: round-trip; missing/negative values; ISO and millis dates; unknown source fallback.
- `zakat_entries_model_test.dart`: full round-trip; empty JSON → defaults; Arabic/unknown enum values; negative clamp; `includeJewelry` without jewelry is preserved but ignored by the calculator.
- `zakat_saved_data_model_test.dart`: round-trip with and without prices; missing entries; version written.

**Verify:** `flutter test test/features/zakat/data/models`.

### T1.4 — Local data source

**Files:** `zakat_local_data_source.dart`, `zakat_local_data_source_impl.dart` (created).

```dart
abstract interface class ZakatLocalDataSource {
  Future<ZakatSavedDataModel> read();
  Future<void> write(ZakatSavedDataModel data);
}
```

- Impl constructor: `ZakatLocalDataSourceImpl(AppKeyValueStore storage, AppLogger logger)`.
- `read()`:
  - `storage.read<String>(AppStorageKeys.zakatState)`; null/empty → `ZakatSavedDataModel.fromJson({})` (empty defaults).
  - `jsonDecode` must yield a `Map<String, dynamic>`; otherwise throw `FormatException`.
  - Version check: `version != ZakatConstants.schemaVersion` → backup + empty.
  - On any parse error: write the raw string to `zakatStateUnreadable`, delete `zakatState`, log via `AppLogger.error`, return empty snapshot.
- `write()`: encode `data.toJson()` and `storage.write<String>(AppStorageKeys.zakatState, json)`.
- Do not swallow write errors; the repository maps them.

**Tests (`zakat_local_data_source_test.dart`)**
- Empty store → empty snapshot.
- Write then read → identical entries/prices.
- Corrupt JSON → empty snapshot, raw backed up to the unreadable key, main key deleted.
- Wrong version → empty snapshot + backup.
- Non-map JSON → empty + backup.
- Use a private `_FakeKeyValueStore` in the test (same pattern as other data-source tests).

**Verify:** `flutter test test/features/zakat/data/data_sources/zakat_local_data_source_test.dart`.

### T1.5 — Remote price data source

**Files:** `metal_price_remote_data_source.dart`, `metal_price_remote_data_source_impl.dart` (created).

```dart
abstract interface class MetalPriceRemoteDataSource {
  Future<MetalPricesModel> fetchPrices();
}
```

- Impl constructor: `MetalPriceRemoteDataSourceImpl(Dio dio, AppLogger logger, {DateTime Function() now = DateTime.now})`.
- `fetchPrices()`:
  - `Future.wait` two `dio.get` calls with `metal`/`currency` query parameters and `spotPricePath`.
  - Validate both responses are `Map<String, dynamic>` and `value` is a positive `num`.
  - Invalid response or non-2xx → throw `FormatException`/`DioException` (repository maps to `NetworkFailure`).
  - Build all four prices with the karat ratios, `updatedAt: now()`, `source: MetalPriceSource.live`.
- No fallback call, no connectivity check, no retry loop.

**Tests (`metal_price_remote_data_source_test.dart`)**
- Use a fake `HttpClientAdapter` that returns canned JSON per `metal` query.
- Success → correct per-gram/karat prices, source `live`, injected `now`.
- 500 on gold → throws.
- Malformed JSON → throws.
- Missing/zero `value` → throws.
- Assert the request path/query (`XAU`, `XAG`, `EGP`) and that exactly two requests happen.

**Verify:** `flutter test test/features/zakat/data/data_sources/metal_price_remote_data_source_test.dart`.

### T1.6 — Repositories

**Files:** `zakat_repository_impl.dart`, `metal_price_repository_impl.dart` (created).

```dart
class ZakatRepositoryImpl implements ZakatRepository {
  ZakatRepositoryImpl(this._local, this._logger);
  // load() -> Result<ZakatSavedDataEntity>
  // save(ZakatSavedDataEntity) -> Result<void>
}
```

- `ZakatRepositoryImpl.load`: try `_local.read()`; success returns the model; catch → `CacheFailure(message: AppStrings.zakatLoadError)` + log.
- `ZakatRepositoryImpl.save`: convert entity → model, write; success `Result.success(null)`; catch → `CacheFailure(message: AppStrings.zakatSaveError)` + log.
- `MetalPriceRepositoryImpl.fetchPrices`: try remote; success `Result.success(model)`; catch → `NetworkFailure(message: AppStrings.zakatPriceFetchError)` + log. Do not attempt a fallback or a second fetch.

**Tests**
- `zakat_repository_impl_test.dart`: load success; load failure maps to `CacheFailure`; save success writes; save failure maps to `CacheFailure`; no double writes.
- `metal_price_repository_impl_test.dart`: success passes the model; datasource exception maps to `NetworkFailure`; only one remote call.

**Verify:** `flutter test test/features/zakat/data/repositories`.

### T1.7 — Part 1 verification

- `flutter analyze`
- `flutter test test/features/zakat/data`
- Confirm no `http` dependency, no fallback URL, no `InternetAddress.lookup`/connectivity probe anywhere under `lib/features/zakat`.

**Proposed commit (only after developer approval):** `feat(zakat): add data layer for prices and saved entries`

---

## Part 2 — Domain layer

### Complete file list

**Created**

1. `lib/features/zakat/domain/enums/gold_karat.dart`
2. `lib/features/zakat/domain/enums/nisab_basis.dart`
3. `lib/features/zakat/domain/enums/irrigation_type.dart`
4. `lib/features/zakat/domain/enums/metal_price_source.dart`
5. `lib/features/zakat/domain/enums/metal_price_field.dart`
6. `lib/features/zakat/domain/entities/zakat_entries_entity.dart`
7. `lib/features/zakat/domain/entities/metal_prices_entity.dart`
8. `lib/features/zakat/domain/entities/zakat_result_entity.dart`
9. `lib/features/zakat/domain/entities/zakat_saved_data_entity.dart`
10. `lib/features/zakat/domain/validators/zakat_amount_parser.dart`
11. `lib/features/zakat/domain/repositories/zakat_repository.dart`
12. `lib/features/zakat/domain/repositories/metal_price_repository.dart`
13. `lib/features/zakat/domain/use_cases/calculate_zakat_use_case.dart`
14. `lib/features/zakat/domain/use_cases/load_zakat_data_use_case.dart`
15. `lib/features/zakat/domain/use_cases/save_zakat_data_use_case.dart`
16. `lib/features/zakat/domain/use_cases/fetch_metal_prices_use_case.dart`
17. `test/features/zakat/domain/entities/zakat_entries_entity_test.dart`
18. `test/features/zakat/domain/entities/metal_prices_entity_test.dart`
19. `test/features/zakat/domain/validators/zakat_amount_parser_test.dart`
20. `test/features/zakat/domain/use_cases/calculate_zakat_use_case_test.dart`

**Modified**

1. `lib/core/constants/app_constants.dart` — add the Zakat block (see T2.1).

### T2.1 — Enums and constants

**Files:** five enum files (created), `lib/core/constants/app_constants.dart` (modified).

- `GoldKarat { k24, k21, k18 }` with `int get value` and `double get factor => value / 24`.
- `NisabBasis { gold, silver }`.
- `IrrigationType { rain, paid }`.
- `MetalPriceSource { live, manual }`.
- `MetalPriceField { gold24, gold21, gold18, silver }` — used by the cubit and price sheet.
- Add to `AppConstants`:
  ```dart
  // Zakat
  static const double zakatWealthRate = 0.025;
  static const double zakatGoldNisabGrams = 85;
  static const int zakatGoldNisabKarat = 21;
  static const double zakatSilverNisabGrams = 595;
  static const double zakatCropNisabKg = 612;
  static const double zakatCropRainRate = 0.10;
  static const double zakatCropPaidRate = 0.05;
  static const int zakatAmountMaxDigits = 12;
  static const int zakatWeightMaxDigits = 7;
  static const int zakatPriceMaxDigits = 9;
  static const int zakatDecimalPlaces = 2;
  static const double zakatRoundingEpsilon = 1e-9;
  static const Duration zakatPriceMaxAge7d = Duration(days: 7);
  static const Duration zakatSaveDebounce400ms = Duration(milliseconds: 400);
  ```

**Verify:** `flutter analyze lib/features/zakat/domain/enums lib/core/constants/app_constants.dart`.

### T2.2 — Entities

**Files:** `zakat_entries_entity.dart`, `metal_prices_entity.dart`, `zakat_result_entity.dart`, `zakat_saved_data_entity.dart` (created).

`ZakatEntriesEntity` (immutable, const defaults, `copyWith`):
- Fields: `cash`, `goldGrams`, `goldKarat` (`k21`), `goldIsJewelry`, `includeJewelry`, `silverGrams`, `tradeGoods`, `debtsOwedToMe`, `debtsIOwe`, `cropKg`, `cropIrrigation` (`rain`), `cropPricePerKg`, `nisabBasis` (`gold`).
- Getters: `countedGoldGrams`, `isEmpty` (entries only, not prices), `hasWealthInputs`, `hasCrop`, `hasGold`.
- `copyWith` supports every field.

`MetalPricesEntity`:
- Fields: `gold24PerGram`, `gold21PerGram`, `gold18PerGram`, `silverPerGram`, `updatedAt`, `source`.
- `double priceFor(GoldKarat karat)`.
- `bool get hasPositivePrices` (all four > 0).
- `bool isOlderThan(Duration maxAge, DateTime now)`.
- `copyWith` supports all fields.

`ZakatResultEntity`:
- Fields with zero/false defaults: `goldValue`, `silverValue`, `assets`, `netWealth`, `nisabValue?`, `wealthDue`, `cropDueKg`, `cropDueMoney`, `total`, `isBelowNisab`, `isNisabMissing`, `isDebtExceedsWealth`, `isCropBelowNisab`, `isCropPriceMissing`.
- Getters: `canShowBreakdown` (`total > 0`), `hasDue` (`total > 0`).

`ZakatSavedDataEntity`:
- `const ZakatSavedDataEntity({required this.entries, this.prices});`
- `final ZakatEntriesEntity entries; final MetalPricesEntity? prices;`

**Tests**
- `zakat_entries_entity_test.dart`: defaults; `copyWith`; `countedGoldGrams` for jewelry on/off; `isEmpty` ignores prices; `hasCrop`.
- `metal_prices_entity_test.dart`: `priceFor` all karats; `hasPositivePrices` with a zero; `isOlderThan` exactly 7 days / 6 days 23 h / future date.

**Verify:** `flutter test test/features/zakat/domain/entities`.

### T2.3 — Number parser

**File:** `lib/features/zakat/domain/validators/zakat_amount_parser.dart` (created).

```dart
class ZakatAmountParser {
  const ZakatAmountParser();
  String normalizeDigits(String raw);
  double? parse(String raw);       // empty -> 0; invalid -> null
}
```

- Normalize Arabic-Indic digits `٠١٢٣٤٥٦٧٨٩` to ASCII.
- Accept `٫` as decimal; remove `٬`, `,`, spaces, and non-breaking spaces.
- Reject multiple decimal points, letters, negative signs.
- Return `null` for invalid non-empty input; `0` for empty/whitespace.

**Tests (`zakat_amount_parser_test.dart`)**
- `'123'` → 123; `'١٢٣'` → 123; `'1,234.56'` → 1234.56; `'١٬٢٣٤٫٥٦'` → 1234.56.
- `''`/`'  '` → 0; `'abc'` → null; `'1.2.3'` → null; `'-5'` → null.

**Verify:** `flutter test test/features/zakat/domain/validators`.

### T2.4 — Repository contracts

**Files:** `zakat_repository.dart`, `metal_price_repository.dart` (created).

```dart
abstract interface class ZakatRepository {
  Future<Result<ZakatSavedDataEntity>> load();
  Future<Result<void>> save(ZakatSavedDataEntity data);
}

abstract interface class MetalPriceRepository {
  Future<Result<MetalPricesEntity>> fetchPrices();
}
```

**Verify:** `flutter analyze lib/features/zakat/domain/repositories`.

### T2.5 — Calculator use case

**File:** `calculate_zakat_use_case.dart` (created).

```dart
class CalculateZakatUseCase {
  const CalculateZakatUseCase();
  ZakatResultEntity call({required ZakatEntriesEntity entries, MetalPricesEntity? prices});
}
```

- Implement exactly the formula table above.
- Use `AppConstants` for every rule value; no magic numbers.
- `nisabValue` is `null` when the selected basis price is missing/zero.
- `wealthDue` is calculated whenever `net > 0`, even below nisab or with missing nisab (the status banner explains).
- `isBelowNisab` only when `nisabValue != null && net > 0 && net < nisabValue`.
- `isNisabMissing = nisabValue == null`.
- `isDebtExceedsWealth = net == 0 && (assets > 0 || debtsIOwe > 0)`.
- `isCropBelowNisab = cropKg > 0 && cropKg < AppConstants.zakatCropNisabKg`.
- `isCropPriceMissing = cropKg > 0 && cropPricePerKg <= 0`.
- `cropDueKg = cropKg × rate`; `cropDueMoney` only when price > 0.
- `total = wealthDue + cropDueMoney`.
- Rounding helper: `double _ceilToPound(double value) => value <= 0 ? 0 : (value - AppConstants.zakatRoundingEpsilon).ceilToDouble();`

**Tests (`calculate_zakat_use_case_test.dart`)** — hand-checked reference cases:
1. Gold nisab reached: cash 600,000; gold21 7,000; nisab 595,000; due 15,000.
2. Below gold nisab: cash 50,000 → due 1,250, `isBelowNisab` true.
3. Silver basis: 595 g × 100 = 59,500; cash 60,000 → due 1,500.
4. Gold 18/21/24 selects the matching stored price.
5. Jewelry excluded by default; `includeJewelry` counts it.
6. Debts reduce net and never go below 0; debts ≥ assets → total 0 + `isDebtExceedsWealth`.
7. Trade goods and debts owed add; no double counting.
8. Rounding: 100,001 × 2.5% → 2,501; 100,000 × 2.5% → 2,500.
9. Crop rain 10% / paid 5%; 1,000 kg × 20 EGP rain → 2,000 EGP + 100 kg.
10. Crop 500 kg → 50 kg, `isCropBelowNisab` true; price missing → `cropDueMoney = 0`, `isCropPriceMissing` true.
11. Missing prices → `isNisabMissing` true; gold/silver values 0; `wealthDue` still computed from cash.
12. Zero entries → all zero, no flags except `isNisabMissing` when prices null.

**Verify:** `flutter test test/features/zakat/domain/use_cases/calculate_zakat_use_case_test.dart`.

### T2.6 — Thin use cases

**Files:** `load_zakat_data_use_case.dart`, `save_zakat_data_use_case.dart`, `fetch_metal_prices_use_case.dart` (created).

- Each is a `const` class with one dependency and `call` delegating to the repository; follow `SaveTasbeehItemUseCase`.
- `LoadZakatDataUseCase.call() → Future<Result<ZakatSavedDataEntity>>`.
- `SaveZakatDataUseCase.call(ZakatSavedDataEntity) → Future<Result<void>>`.
- `FetchMetalPricesUseCase.call() → Future<Result<MetalPricesEntity>>`.

**Verify:** `flutter analyze lib/features/zakat/domain/use_cases`.

### T2.7 — Part 2 verification

- `flutter analyze`
- `flutter test test/features/zakat/domain`
- Re-run the hand-checked cases against `spec.md` Part 4/5.

**Proposed commit (only after developer approval):** `feat(zakat): add domain entities, parser, and calculator`

---

## Part 3 — Views and widgets

Part 3 is intentionally **cubit-agnostic**: the screen content receives a `ZakatReady` state and a `ZakatViewActions` callback bundle. This lets every widget and sheet be tested without the cubit, and keeps the cubit implementation for Part 4.

### Complete file list

**Created**

1. `lib/features/zakat/presentation/cubits/zakat/zakat_state.dart`
2. `lib/features/zakat/presentation/views/zakat_screen_content.dart`
3. `lib/features/zakat/presentation/widgets/zakat_view_actions.dart`
4. `lib/features/zakat/presentation/widgets/zakat_total_card.dart`
5. `lib/features/zakat/presentation/widgets/zakat_status_banner.dart`
6. `lib/features/zakat/presentation/widgets/zakat_prices_card.dart`
7. `lib/features/zakat/presentation/widgets/zakat_price_chip.dart`
8. `lib/features/zakat/presentation/widgets/zakat_nisab_card.dart`
9. `lib/features/zakat/presentation/widgets/zakat_segmented_control.dart`
10. `lib/features/zakat/presentation/widgets/zakat_switch_row.dart`
11. `lib/features/zakat/presentation/widgets/zakat_item_tile.dart`
12. `lib/features/zakat/presentation/widgets/zakat_items_grid.dart`
13. `lib/features/zakat/presentation/widgets/zakat_skeleton.dart`
14. `lib/features/zakat/presentation/widgets/zakat_sheet_launcher.dart`
15. `lib/features/zakat/presentation/widgets/sheets/zakat_sheet_scaffold.dart`
16. `lib/features/zakat/presentation/widgets/sheets/zakat_amount_sheet.dart`
17. `lib/features/zakat/presentation/widgets/sheets/zakat_gold_sheet.dart`
18. `lib/features/zakat/presentation/widgets/sheets/zakat_silver_sheet.dart`
19. `lib/features/zakat/presentation/widgets/sheets/zakat_crops_sheet.dart`
20. `lib/features/zakat/presentation/widgets/sheets/zakat_prices_sheet.dart`
21. `lib/features/zakat/presentation/widgets/sheets/zakat_breakdown_sheet.dart`
22. `lib/features/zakat/presentation/widgets/sheets/zakat_info_sheet.dart`
23. `lib/features/zakat/presentation/widgets/sheets/zakat_help_sheet.dart`
24. `lib/features/zakat/presentation/widgets/sheets/zakat_nisab_sheet.dart`
25. `lib/features/zakat/presentation/utils/zakat_number_formatter.dart`
26. `lib/features/zakat/presentation/utils/zakat_input_formatters.dart`
27. `lib/features/zakat/presentation/utils/zakat_status_builder.dart`
28. `lib/features/zakat/presentation/utils/zakat_breakdown_builder.dart`
29. `lib/features/zakat/presentation/utils/zakat_info_content_builder.dart`
30. `lib/features/zakat/presentation/enums/zakat_info_topic.dart`
31. `lib/features/zakat/presentation/enums/zakat_status_tone.dart`
32. `test/features/zakat/presentation/widgets/zakat_widget_harness.dart`
33. `test/features/zakat/presentation/utils/zakat_number_formatter_test.dart`
34. `test/features/zakat/presentation/utils/zakat_input_formatters_test.dart`
35. `test/features/zakat/presentation/utils/zakat_status_builder_test.dart`
36. `test/features/zakat/presentation/utils/zakat_breakdown_builder_test.dart`
37. `test/features/zakat/presentation/views/zakat_screen_content_test.dart`
38. `test/features/zakat/presentation/widgets/zakat_total_card_test.dart`
39. `test/features/zakat/presentation/widgets/zakat_item_tile_test.dart`
40. `test/features/zakat/presentation/widgets/sheets/zakat_item_sheets_test.dart`
41. `test/features/zakat/presentation/widgets/sheets/zakat_info_sheets_test.dart`
42. `test/features/zakat/presentation/widgets/zakat_skeleton_test.dart`
43. `test/features/zakat/presentation/views/zakat_responsive_test.dart`

**Modified**

1. `lib/core/widgets/overlays/app_sheet_header.dart` — add optional `saveLabel` (default `AppStrings.save`); use it for the save button.
2. `lib/core/constants/app_strings.dart` — add the complete **Zakat** strings block.
3. `test/core/widgets/overlays/app_sheet_header_test.dart` — add a custom-label test.

### T3.1 — App strings (do this first)

**Files:** `lib/core/constants/app_strings.dart` (modified).

Add a `// Zakat` block after the Qibla section. The Arabic copy is ported **verbatim** from `zakat-final.html` and `spec.md`; keep the keys in English. Required keys:

- **Screen/actions:** `zakatTitle`, `zakatHomeSubtitle`, `zakatOpenCalculator`, `zakatTotalLabel`, `zakatTotalTapHint`, `zakatCurrency`, `zakatGrams`, `zakatKg`, `zakatAdd`, `zakatDone`, `zakatCopyTotal`, `zakatCopySuccess(amount)`, `zakatCopyError`, `zakatClearTitle`, `zakatClearMessage`, `zakatClearConfirm`, `zakatClearCancel`. The three failure strings (`zakatLoadError`, `zakatSaveError`, `zakatPriceFetchError`) were already added in T1.1; reuse them here. Use `AppStrings.tryAgain` for retry.
- **Prices:** `zakatPricesTitle`, `zakatPricesHint`, `zakatPricesUpdating`, `zakatPricesUpdatedToday`, `zakatPricesUpdatedAt(date)`, `zakatPricesManual`, `zakatPricesManualAt(date)`, `zakatPricesMissing`, `zakatPricesFetchFailed`, `zakatPricesEstimateNotice`, `zakatRefreshPrices`, `zakatPriceGold24`, `zakatPriceGold21`, `zakatPriceGold18`, `zakatPriceSilver`, `zakatPricePerGram`, `zakatPriceGoldMissing`, `zakatPriceSilverMissing`.
- **Nisab:** `zakatNisabTitle`, `zakatNisabGold`, `zakatNisabSilver`, `zakatNisabGoldBasis`, `zakatNisabSilverBasis`, `zakatNisabMissing`, `zakatNisabInfo`.
- **Sections/items:** `zakatWealthSection`, `zakatCropsSection`, `zakatCash`, `zakatGold`, `zakatSilver`, `zakatTradeGoods`, `zakatDebtsOwedToMe`, `zakatDebtsIOwe`, `zakatCrops`, `zakatJewelry`, `zakatJewelryHint`, `zakatIncludeJewelry`, `zakatGoldWeight`, `zakatSilverWeight`, `zakatKarat`, `zakatGoldEstimate(amount)`, `zakatSilverEstimate(amount)`, `zakatJewelryNotCounted`, `zakatCropWeight`, `zakatCropIrrigation`, `zakatIrrigationRain`, `zakatIrrigationPaid`, `zakatCropPrice`, `zakatCropEstimate(kg, amount)`, `zakatCropEstimateKg(kg)`, `zakatCropBelowNisab`.
- **Status:** `zakatStatusMissingPrices`, `zakatStatusBelowNisab`, `zakatStatusDue`, `zakatStatusDebtExceeds`, `zakatStatusCropBelowNisab`, `zakatStatusCropPriceMissing`, `zakatStatusCropDue`, `zakatStatusIdle`.
- **Breakdown:** `zakatBreakdownTitle`, `zakatBreakdownAssets`, `zakatBreakdownDebts`, `zakatBreakdownNet`, `zakatBreakdownNisab`, `zakatBreakdownWealthDue`, `zakatBreakdownCropDue`, `zakatBreakdownTotal`.
- **Info/help:** `zakatInfoCashTitle/Body`, `zakatInfoGoldTitle/Body`, `zakatInfoSilverTitle/Body`, `zakatInfoTradeTitle/Body`, `zakatInfoDebtsOwedTitle/Body`, `zakatInfoDebtsIOweTitle/Body`, `zakatInfoCropsTitle/Body`, `zakatHelpTitle`, `zakatHelpWealthTitle/Body`, `zakatHelpCropsTitle/Body`, `zakatHelpHawlTitle/Body`, `zakatHelpRoundingBody`, `zakatNisabSheetTitle`, `zakatNisabSheetGoldSilver`, `zakatNisabSheetViews`, `zakatInfoHawl`, `zakatInfoConsult`.
- **Inputs/validation:** `zakatAmountHint`, `zakatWeightHint`, `zakatPriceHint`, `zakatOptional`, `zakatInvalidAmount`, `zakatInvalidWeight`, `zakatPriceFocusHint(field)`.

**Verify:** `flutter analyze lib/core/constants/app_strings.dart`; `flutter test test/core/constants/app_strings_test.dart` (add formatter tests for any new functions).

### T3.2 — State and actions contracts

**Files:** `zakat_state.dart`, `zakat_view_actions.dart` (created).

`ZakatState`:
```dart
sealed class ZakatState { const ZakatState(); }
final class ZakatInitial extends ZakatState { const ZakatInitial(); }
final class ZakatLoading extends ZakatState { const ZakatLoading(); }
final class ZakatFailure extends ZakatState {
  const ZakatFailure(this.message);
  final String message;
}
final class ZakatReady extends ZakatState {
  const ZakatReady({
    required this.entries,
    required this.result,
    this.prices,
    this.isRefreshingPrices = false,
    this.priceFetchFailed = false,
    this.persistenceFailed = false,
  });
  final ZakatEntriesEntity entries;
  final MetalPricesEntity? prices;
  final ZakatResultEntity result;
  final bool isRefreshingPrices;
  final bool priceFetchFailed;
  final bool persistenceFailed;
  ZakatReady copyWith({...});
  bool get hasEntries => !entries.isEmpty;
}
```

`ZakatViewActions` (callback bundle):
- `ValueChanged<String>` for cash, trade goods, debts owed, debts I owe, gold grams, silver grams, crop kg, and crop price/kg.
- `ValueChanged<GoldKarat> updateGoldKarat`
- `ValueChanged<bool> setGoldIsJewelry`, `setIncludeJewelry`
- `ValueChanged<IrrigationType> updateCropIrrigation`
- `ValueChanged<NisabBasis> setNisabBasis`
- `Future<void> Function() refreshPrices`
- `void Function(MetalPriceField field, String value) updateMetalPrice`
- `factory ZakatViewActions.noop()` for tests and the skeleton.

**Tests:** compile-only in Part 3; behavior is covered in Part 4 cubit tests.

### T3.3 — Core sheet header label

**Files:** `lib/core/widgets/overlays/app_sheet_header.dart` (modified), `test/core/widgets/overlays/app_sheet_header_test.dart` (modified).

- Add `final String saveLabel;` defaulting to `AppStrings.save`.
- Use `label: saveLabel` on the save `AppTextButton`.
- Existing callers (`AppFormSheet`, azkar sheets) keep the default.
- Test: pass `saveLabel: 'DONE'`, expect `find.text('DONE')` and no `AppStrings.save`.

**Verify:** `flutter test test/core/widgets/overlays/app_sheet_header_test.dart`.

### T3.4 — Formatting utilities

**Files:** `zakat_number_formatter.dart`, `zakat_input_formatters.dart` (created), tests.

`ZakatNumberFormatter`:
- `String amount(num value)` → grouped whole number, Latin digits, no currency.
- `String withCurrency(num value)` → `amount(value) + ' ' + AppStrings.zakatCurrency`.
- `String price(num value)` → 2 decimals when `< 100`, else whole; strip trailing zeros.
- `String kg(num value)` → up to 2 decimals, strip trailing zeros.
- `String date(DateTime date)` → `dd/MM/yyyy`.

Use `withCurrency` anywhere the UI shows an EGP amount; keep `amount` for copy/breakdown numeric fields where the unit is separate.

`ZakatDecimalInputFormatter`:
- Normalizes Arabic-Indic digits, accepts one decimal separator (`٫`/`.`), strips `٬`/`,`/spaces, enforces at most 2 decimals and `AppConstants.zakatAmountMaxDigits` integer digits, keeps the caret at the end on replacement.

Tests:
- Formatter: 0, 2.5, 1000, 1234567, 99.999, 100.0, 100.5, dates.
- Input formatter: Arabic digits, comma thousands, two decimals, third decimal rejected, multiple dots, letters, max digits.

**Verify:** `flutter test test/features/zakat/presentation/utils/zakat_number_formatter_test.dart test/features/zakat/presentation/utils/zakat_input_formatters_test.dart`.

### T3.5 — Status, breakdown, info builders

**Files:** `zakat_status_builder.dart`, `zakat_breakdown_builder.dart`, `zakat_info_content_builder.dart`, `zakat_info_topic.dart`, `zakat_status_tone.dart` (created), tests.

- `ZakatStatusTone { normal, success, warning }`.
- `ZakatStatus { String message; ZakatStatusTone tone; }`.
- `ZakatStatusBuilder.build(ZakatReady state)` priority: missing prices → below nisab → due/hawl notice → debts ≥ wealth → crop below nisab → crop price missing → crop due → idle. Use `ZakatNumberFormatter` in messages that need an amount.
- `ZakatBreakdownBuilder.rows(ZakatReady state)`:
  - Only entered asset rows (cash, gold, silver, trade, debts owed).
  - Debts I owe as a negative row.
  - Net, nisab (if known), wealth due.
  - Crop row (kg + money or kg only).
  - Total.
- `ZakatBreakdownBuilder.copyTotal(ZakatResultEntity result)` → `result.total.round().toString()` (raw digits, for sharing).
- `ZakatInfoTopic { cash, gold, silver, tradeGoods, debtsOwedToMe, debtsIOwe, crops, nisab, calculation }`.
- `ZakatInfoContentBuilder.forTopic(topic)` → `ZakatInfoContent(title, intro, sections)` using AppStrings; no inline text outside AppStrings.

Tests:
- Status priority for each condition and tone.
- Breakdown rows only for entered items; zero rows omitted.
- Copy total is raw digits.
- Every topic returns a non-empty title and at least one section.

**Verify:** `flutter test test/features/zakat/presentation/utils`.

### T3.6 — Shared small widgets

**Files:** `zakat_segmented_control.dart`, `zakat_switch_row.dart`, `zakat_price_chip.dart` (created).

- `ZakatSegmentedControl<T>`: two/three options, selected `surfaceSelected` + brand text, unselected transparent + secondary text; `AppPressable` per option with `semanticLabel`; height ≥ tap target; works at 320 and text scale 1.5.
- `ZakatSwitchRow`: title + optional subtitle + `Switch`; row tap toggles; uses `context.color.primary`.
- `ZakatPriceChip`: label, price value, edit icon; missing value shows `—`; wrapped in `AppPressable`; uses `AppSectionCard` (compact padding) with `surfaceDisabled` when missing and a brand-selected surface when a price exists; no custom card reimplementation.

**Verify:** covered by the screen/sheet tests.

### T3.7 — Total, status, prices, nisab cards

**Files:** `zakat_total_card.dart`, `zakat_status_banner.dart`, `zakat_prices_card.dart`, `zakat_nisab_card.dart` (created).

- `ZakatTotalCard`: brand `AppSectionCard` (`backgroundColor: context.color.surfaceBrand`), label, amount + currency (`TextDirection.ltr`), copy `AppIconButton` only when `result.total > 0`, breakdown hint only when `result.canShowBreakdown`, amount area is an `AppPressable` that opens the breakdown. All text/icons on the brand surface use `context.color.textOnPrimary` / `iconOnPrimary` for contrast. Status banner inside the card.
- `ZakatStatusBanner`: text/icon use `context.color.textOnPrimary` on the brand surface, icon by tone (`checkCircle` success, `info` otherwise), max 3 lines, no overflow at 1.5 scale.
- `ZakatPricesCard`: title + refresh action; four `ZakatPriceChip`s in a responsive wrap (2 columns at 320/400); status line (`updating` / `manual` / `updated today` / date / missing / fetch failed); estimate notice. Tapping a chip opens the prices sheet focused on that field. Refresh disabled while `isRefreshingPrices`.
- `ZakatNisabCard`: title + info icon; `ZakatSegmentedControl<NisabBasis>`; nisab amount or `—`; basis text; missing-price hint.

**Tests:**
- `zakat_total_card_test.dart`: copy hidden at zero/visible above zero; breakdown callback only when allowed; long amount no overflow at 320 + 1.5.
- `zakat_screen_content_test.dart`: prices card status variants; refresh callback; chip tap opens sheet; nisab switch calls action; info opens nisab sheet.

### T3.8 — Item tile and responsive grid

**Files:** `zakat_item_tile.dart`, `zakat_items_grid.dart` (created).

- `ZakatItemTile`: `AppSectionCard` with active background `surfaceSelected`; `AppPressable` for the main area; info `AppIconButton` positioned at the top end (outside the input area); icon + title + value; value uses `FittedBox(scaleDown)` and LTR for numbers; missing value shows `AppStrings.zakatAdd`.
- `ZakatItemsGrid`: `LayoutBuilder` + rows of `IntrinsicHeight` + `Expanded` tiles. Columns: 1 when width < 360, 2 when width < 600, 3 otherwise. Gap `AppSize.p12`. This is a fixed, small 7-tile grid with variable text scale; it intentionally avoids a fixed aspect ratio so 1.5 text scale grows the row instead of overflowing. Use `AppSize` gaps and no raw numbers.

**Tests (`zakat_item_tile_test.dart`)**
- Active/inactive colors; info tap does not call the tile tap; value fallback; long amount/LTR; tile semantics.
- Grid at 320/400/700 widths: expected column count and no overflow.

### T3.9 — Sheet scaffold and item sheets

**Files:** `zakat_sheet_scaffold.dart`, `zakat_amount_sheet.dart`, `zakat_gold_sheet.dart`, `zakat_silver_sheet.dart`, `zakat_crops_sheet.dart` (created).

`ZakatSheetScaffold`:
- `AppSheetHeader` (close + title + `saveLabel: AppStrings.done`, `onSave: pop`) + `AppDivider` + `AppSheetBody(children)`.
- No footer outside `AppSheetBody`. Any action row (for example the prices refresh row) is the last child inside `AppSheetBody`.
- No nested scroll; `AppSheetBody` owns the ceiling.
- No section titles inside the body beyond field labels.

`ZakatAmountSheet`:
- Single `AppTextField` (amount, decimal formatter, suffix currency), helper/hint text, `onChanged` live.
- Used for cash, trade goods, debts owed, debts I owe (title/hint passed in).

`ZakatGoldSheet`:
- Weight field (decimal formatter).
- Karat segmented control (21/24/18).
- Type control: savings/bullion vs jewelry (`ZakatSegmentedControl<bool>`).
- If jewelry: hint explaining the majority view + `ZakatSwitchRow` “include in zakat”.
- Estimated gold value (or missing-price hint); the value updates live.
- Info link at the bottom (`AppTextButton`) opening the gold info topic.
- Debts/trade/cash info links likewise.

`ZakatSilverSheet`: weight + estimated value + missing-price hint + info link.

`ZakatCropsSheet`:
- Crop kg field (decimal), irrigation segmented control (rain/paid), optional price/kg field.
- Live result: kg due; cash due when price entered; below-nisab notice.
- Info link.

**Tests (`zakat_item_sheets_test.dart`)**
- Each sheet renders fields, calls callbacks on change, shows the right estimated value/missing hint, and closes with the done label.
- Gold jewelry default excludes; include toggle calls the action.
- Crops: rain/paid changes the displayed kg; price empty → kg-only; price entered → money.
- Sheets survive text scale 1.5 and 320 width.

### T3.10 — Prices, breakdown, info, help, nisab sheets

**Files:** `zakat_prices_sheet.dart`, `zakat_breakdown_sheet.dart`, `zakat_info_sheet.dart`, `zakat_help_sheet.dart`, `zakat_nisab_sheet.dart` (created).

- `ZakatPricesSheet`: four price fields prefilled from `state.prices` (plain decimal, not grouped), focused field autofocus, live `updateMetalPrice`, source/date line, refresh row as the last `AppSheetBody` child that awaits `actions.refreshPrices()` then pops (guarded by `context.mounted`); no fallback text.
- `ZakatBreakdownSheet`: rows from `ZakatBreakdownBuilder`; total emphasized; empty rows omitted.
- `ZakatInfoSheet`: title + intro + sections from `ZakatInfoContentBuilder`; scrollable via `AppSheetBody`; no nested scroll.
- `ZakatHelpSheet`: uses the calculation topic; sections for wealth, crops, hawl, rounding, consult-a-fatwa-authority.
- `ZakatNisabSheet`: gold/silver comparison, current values (if available), Dar al-Ifta view, other views, wealth-between-the-two explanation.

**Tests (`zakat_info_sheets_test.dart`)**
- Prices sheet: 4 fields, edits call the action with the right field, refresh footer calls refresh and pops.
- Breakdown: only entered rows and total; long rows no overflow.
- Info/help/nisab: title + at least one section; open/close; no overflow at 320 + 1.5.

### T3.11 — Sheet launcher

**File:** `zakat_sheet_launcher.dart` (created).

- Static methods `openCash`, `openTradeGoods`, `openDebtsOwedToMe`, `openDebtsIOwe`, `openGold`, `openSilver`, `openCrops`, `openPrices({MetalPriceField? focused})`, `openBreakdown`, `openInfo`, `openHelp`, `openNisab`.
- Each calls `AppBottomSheet.show(context: context, child: ...)` and passes the right initial values + callbacks from `ZakatReady`/`ZakatViewActions`.
- No cubit import; the launcher is pure presentation wiring.

**Verify:** compile via the screen tests.

### T3.12 — Screen content

**File:** `zakat_screen_content.dart` (created).

- `ZakatScreenContent({required ZakatReady state, required ZakatViewActions actions})`.
- Horizontal padding `AppSize.shp`; vertical gaps via `AppGap`.
- Order: total card → prices card → nisab card → “wealth” header → 6 tiles → “crops” header → 1 tile → bottom `AppSize.sbp`.
- Tile values:
  - Cash/trade/debts: money or the add-label fallback.
  - Gold: excluded → “not counted”; price missing → grams; else money.
  - Silver: price missing → grams; else money.
  - Crops: kg (and maybe cash? keep kg; the sheet shows money).
- Total copy uses `copyText(context, amount, errorMessage: AppStrings.zakatCopyError)` and, on success, shows `AppToast.show(context, AppStrings.zakatCopySuccess(amount), type: AppToastType.success)`; breakdown via launcher; every info icon opens the matching topic; nisab info; help.
- No cubit import.

### T3.13 — Skeleton

**File:** `zakat_skeleton.dart` (created).

- `ZakatSkeleton` wraps a static fake `ZakatReady` in `Skeletonizer` + `IgnorePointer` + `ZakatScreenContent(actions: ZakatViewActions.noop())`.
- Fake state has plausible values so the bones match the real layout; no real data.
- Used by Part 4 while `ZakatInitial`/`ZakatLoading`.

**Test (`zakat_skeleton_test.dart`):** pumps at 320 + 1.5, finds `Skeletonizer`, no exceptions/overflow.

### T3.14 — Part 3 verification

- `flutter analyze`
- `flutter test test/features/zakat/presentation`
- `flutter test test/core/widgets/overlays/app_sheet_header_test.dart`

### T3.15 — Responsive and scroll regression tests (AI/implementer-owned)

**Files:** `test/features/zakat/presentation/views/zakat_responsive_test.dart` (created), and responsive assertions added to `zakat_screen_content_test.dart`, `zakat_item_sheets_test.dart`, `zakat_info_sheets_test.dart` where useful.

- Cover route-level Zakat content and all visible states: loading skeleton, failure, ready empty, ready populated, below-nisab, missing prices, debts-exceed-wealth, crop-below-nisab, crop-price-missing.
- Viewports: `320×640` and `400×900`, with top inset `0` and `47` where the route app bar is present. Text scaler `1.5`. Light and dark themes. RTL remains enabled.
- For the route scroll view, assert `ScrollPosition.extentAfter == 0.0` when content fits. Include one positive test with deliberately tall content/constrained height proving scroll remains possible when content does not fit.
- For bottom sheets and dialogs, pump at 320×640 and text scale 1.5; assert no `RenderFlex` overflow and that interactive controls remain reachable.
- Do not use `SingleChildScrollView` inside a sliver; do not wrap `CustomScrollView` in `SafeArea`/`Padding`.
- This is an implementer task; it is not optional.

**Verify:**
- `flutter test test/features/zakat/presentation/views/zakat_responsive_test.dart`
- `flutter test test/features/zakat/presentation`

**Proposed commit (only after developer approval):** `feat(zakat): add zakat screen, cards, sheets, and formatters`

---

## Part 4 — Cubit and linking

### Complete file list

**Created**

1. `lib/features/zakat/presentation/cubits/zakat/zakat_cubit.dart`
2. `lib/features/zakat/presentation/views/zakat_view.dart`
3. `lib/core/di/features/zakat_di.dart`
4. `test/features/zakat/presentation/cubits/zakat/zakat_cubit_test.dart`
5. `test/core/di/features/zakat_di_test.dart`
6. `test/features/zakat/presentation/views/zakat_view_test.dart`
7. `integration_test/zakat_flow_test.dart`

**Modified**

1. `lib/core/di/app_initializer.dart` — call `setupZakatDependencies(sl);`.
2. `lib/core/router/app_routes.dart` — add `zakatView = '/zakat'`.
3. `lib/core/router/app_router.dart` — add the inline `GoRoute` above the shell (single-screen pushed feature exception, same as Qibla).
4. `lib/core/widgets/views/home_view.dart` — add the Zakat home section/tile.
5. `lib/core/theme/icons/app_icons.dart` — add `zakat = FlutterIslamicIcons.solidZakat`.
6. `test/core/widgets/views/home_view_test.dart` — expect the tile + push to `/zakat`; keep the no-scroll assertions.
7. `docs/features/zakat/README.md` — link this plan; after verification update status/verification/screenshots.
8. `docs/features/README.md` — update the Zakat status only after developer verification.

### T4.1 — Cubit

**File:** `zakat_cubit.dart` (created).

Constructor:
```dart
ZakatCubit({
  required LoadZakatDataUseCase loadZakatData,
  required SaveZakatDataUseCase saveZakatData,
  required FetchMetalPricesUseCase fetchMetalPrices,
  required CalculateZakatUseCase calculateZakat,
  DateTime Function() now = DateTime.now,
  Duration saveDebounce = AppConstants.zakatSaveDebounce400ms,
}) : super(const ZakatInitial());
```

Public API:
- `Future<void> initialize()`
- `Future<void> refreshPrices()`
- `void updateCash(String)`, `updateTradeGoods(String)`, `updateDebtsOwedToMe(String)`, `updateDebtsIOwe(String)`
- `void updateGoldGrams(String)`, `updateGoldKarat(GoldKarat)`, `setGoldIsJewelry(bool)`, `setIncludeJewelry(bool)`
- `void updateSilverGrams(String)`
- `void updateCropKg(String)`, `updateCropIrrigation(IrrigationType)`, `updateCropPricePerKg(String)`
- `void setNisabBasis(NisabBasis)`
- `void updateMetalPrice(MetalPriceField, String)`
- `Future<void> clearEntries()` — keeps prices.
- `void acknowledgePersistenceError()`, `void acknowledgePriceFetchError()`
- `Future<void> close()` — flush pending save.

Behavior:
- `initialize`: emit `ZakatLoading`; load; failure → `ZakatFailure(message)`; success → `ZakatReady` with computed result; then, if prices are null or `prices.isOlderThan(AppConstants.zakatPriceMaxAge7d, _now())`, `unawaited(refreshPrices())`.
- `refreshPrices`: guard `isRefreshingPrices`; set flag; fetch; on success update prices + source live + clear `priceFetchFailed` + save immediately; on failure keep old prices + set `priceFetchFailed`; never emit `ZakatLoading` here.
- Entry updates: parse via `ZakatAmountParser`; invalid → ignore (the input formatter already prevents most); empty → 0. Recompute result on every valid change; emit; schedule a debounced save.
- Manual price update: parse; create a zeroed manual `MetalPricesEntity` when none exists; update the field; mark `source = manual`, `updatedAt = now`; recompute; emit; schedule a debounced save (the same 400 ms timer, so typing four fields does not cause four writes per keystroke).
- `clearEntries`: replace entries with `const ZakatEntriesEntity()`, keep prices, recompute, emit, save immediately.
- Save: read the current `ZakatReady`, call `SaveZakatDataUseCase` with `ZakatSavedDataEntity(entries, prices)`. On failure set `persistenceFailed = true` and log. Guard every post-await `emit` with `if (!isClosed)`. On `close`, cancel the timer and flush once.
- Do not save `ZakatInitial`/`ZakatFailure`.
- Clock injection: use `_now` everywhere; tests pass a fixed clock.

**Tests (`zakat_cubit_test.dart`)** — fakes for both repositories, real use cases:
- initial → loading → ready with loaded entries/prices.
- load failure → failure state with the repository message.
- no prices → auto refresh; success stores prices and saves.
- fresh prices → no auto refresh.
- stale prices (7 days) → auto refresh.
- fetch failure with saved prices → ready keeps prices + `priceFetchFailed`; no data loss.
- fetch failure with no prices → ready with null prices + flag.
- manual refresh success clears the flag and saves.
- cash/gold/silver/trade/debts updates recalculate and persist after the debounce.
- karat switch changes the result.
- jewelry on/off changes counted gold.
- crop irrigation rain/paid changes kg/cash; crop price missing keeps kg only.
- manual price marks source manual + timestamp and saves.
- clear entries keeps prices.
- save failure sets `persistenceFailed`; acknowledge clears it.
- `close()` flushes a pending save.
- Use `saveDebounce: Duration.zero` in tests.

### T4.2 — Zakat view

**File:** `zakat_view.dart` (created).

- `BlocProvider<ZakatCubit>(create: (context) { final cubit = sl<ZakatCubit>(); unawaited(cubit.initialize()); return cubit; }, child: const _ZakatViewContent())`.
- `_ZakatViewContent`:
  - `BlocListener` for `ZakatReady.persistenceFailed` → `AppToast.show(context, AppStrings.zakatSaveError, type: AppToastType.error)` then `acknowledgePersistenceError()`.
  - `BlocBuilder` around a `CustomScrollView`:
    - `CommonSliverAppBar(title: AppStrings.zakatTitle, showBack: true, onBackPressed: () => context.pop(), actions: [info, clear])`.
    - Clear disabled when `state is! ZakatReady || state.entries.isEmpty`; on press show `CustomConfirmationDialog.show(...)`; on confirm `await cubit.clearEntries()`.
    - Info opens `ZakatSheetLauncher.openHelp(context)`.
    - Body: loading → `ZakatSkeleton` wrapped in slivers (no extra scroll container); failure → `SliverLayoutBuilder` + `SliverFillRemaining(hasScrollBody: false, child: AppErrorView(message: message, onRetry: () => unawaited(cubit.initialize()), isEmbedded: true))`; ready → `ZakatScreenContent(state, actions)` wrapped in `SliverPadding`/`SliverToBoxAdapter` as needed.
  - Build `ZakatViewActions` from cubit method tear-offs each build.
  - Do not place `AppStateView`/`AppErrorView`/`AppEmptyView` in a sliver without `isEmbedded: true`; no nested scroll views inside slivers.
- `ZakatScreenContent` owns horizontal padding; the view adds only the top gap.

**Tests (`zakat_view_test.dart`)**
- Register a `ZakatCubit` factory with fakes on `GetIt.instance` (reset in tearDown).
- Pump `MaterialApp(theme: AppTheme.light, home: const ZakatView())` with `AppSize.init` + RTL.
- Ready state renders the content; loading renders `ZakatSkeleton`; failure renders `AppErrorView`.
- Info opens the help sheet.
- Clear: disabled with empty entries; with entries opens the confirmation; confirm clears and keeps prices.
- Back pops.

### T4.3 — DI

**File:** `lib/core/di/features/zakat_di.dart` (created), `lib/core/di/app_initializer.dart` (modified).

```dart
void setupZakatDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<Dio>(() => Dio(BaseOptions(
      baseUrl: ZakatConstants.goldBrokerBaseUrl,
      connectTimeout: ZakatConstants.requestTimeout6s,
      receiveTimeout: ZakatConstants.requestTimeout6s,
      headers: {'Accept': 'application/json'},
    )))
    ..registerLazySingleton<ZakatLocalDataSource>(
      () => ZakatLocalDataSourceImpl(sl(), sl()),
    )
    ..registerLazySingleton<MetalPriceRemoteDataSource>(
      () => MetalPriceRemoteDataSourceImpl(sl(), sl()),
    )
    ..registerLazySingleton<ZakatRepository>(
      () => ZakatRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<MetalPriceRepository>(
      () => MetalPriceRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => const CalculateZakatUseCase())
    ..registerLazySingleton(() => LoadZakatDataUseCase(sl()))
    ..registerLazySingleton(() => SaveZakatDataUseCase(sl()))
    ..registerLazySingleton(() => FetchMetalPricesUseCase(sl()))
    ..registerFactory(() => ZakatCubit(
      loadZakatData: sl(),
      saveZakatData: sl(),
      fetchMetalPrices: sl(),
      calculateZakat: sl(),
    ));
}
```

- Call `setupZakatDependencies(sl);` in `AppInitializer.initialize()` after Qibla/Quran.
- `Dio` is registered only here (no other Dio registration exists).
- `ZakatLocalDataSourceImpl` gets `AppKeyValueStore` + `AppLogger` from core.
- Test (`zakat_di_test.dart`) uses `GetIt.asNewInstance()`, registers `AppLogger` + a fake `AppKeyValueStore`, calls `setupZakatDependencies`, verifies every contract/use case/cubit resolves.

### T4.4 — Routes and home entry

**Files:** `app_routes.dart`, `app_router.dart`, `home_view.dart`, `app_icons.dart` (modified).

- `AppRoutes.zakatView = '/zakat';`
- `app_router.dart`: add inline above the shell:
  ```dart
  GoRoute(
    path: AppRoutes.zakatView,
    name: AppRoutes.zakatView,
    builder: (context, state) => const ZakatView(),
  ),
  ```
  (Single-screen pushed feature exception; no `zakat_router.dart`.)
- `AppIcons.zakat = FlutterIslamicIcons.solidZakat`.
- `HomeView`: after the Quran reading section, add:
  - `AppGap.h(AppSize.p24)`
  - `AppSectionHeader(title: AppStrings.zakatTitle)`
  - `AppGap.h(AppSize.p8)`
  - `AppSectionCard(padding: EdgeInsets.zero, child: AppPressable(key: const ValueKey('zakat_home_tile'), onPressed: () => context.push(AppRoutes.zakatView), child: Padding(padding: EdgeInsets.all(AppSize.p16), child: Row([...icon, title/subtitle, arrow...]))))`
  - Use only core widgets/constants; no import from `lib/features/zakat`.
- Keep the existing `AppGap.h(AppSize.sbp)` bottom gap.
- Test `home_view_test.dart`:
  - Still finds `QuranReadingSection`.
  - Still no extra scroll at 320/400 and insets 0/47; text scale 1.5.
  - Finds the Zakat tile; tapping it pushes `/zakat`; the test router includes a stub `/zakat` route returning `Text('zakat')`.
  - Keep the existing "start reading" test (the Quran action is still first).

### T4.5 — Integration test (AI/implementer-owned code; developer runs on device)

**File:** `integration_test/zakat_flow_test.dart` (created).

- Cover the end-to-end happy path: home tile → `/zakat`, enter/load data, see total update, open a sheet, refresh/manual price path as feasible with test harness/fakes, clear confirmation, and back navigation.
- The test must be deterministic: inject/fake price and storage dependencies through the app DI/test harness; do not hit the real goldbroker network.
- Include at least one assertion that the Zakat route renders without overflow in the integration harness configuration used by the repo.
- Developer owns running it on a physical device/emulator and confirming the result before marking the spec QA integration item complete.

**Verify:** `flutter test integration_test/zakat_flow_test.dart` (device/emulator as available; document environment if not run).

### T4.6 — Developer-owned verification tasks (AI must not implement or mark complete)

These tasks are required by the spec and project rules. They are added here for completeness, but **the developer executes them personally**. The AI must not capture screenshots, must not claim animation/motion verification, and must not mark these checklist items as `[x]`.

- **[Developer-owned] Screenshots:** capture every Zakat screen and state, including dialogs and bottom sheets, covering all possible cases, in light and dark. Store them under `screenshots/zakat/` using the naming convention from `docs/FEATURE_DOCS_RULES.md` Section 6.7: `screenshots/zakat/<screen>_<state>_<light|dark>.png`. Replace stale screenshots, do not accumulate them. Reference them from `docs/features/zakat/README.md` and the root `README.md`.
  - Minimum capture matrix: home tile, loading/skeleton, ready empty, ready populated, below-nisab, missing prices, stale/manual prices, fetch-failed-with-saved-prices, debts-exceed-wealth, crop-below-nisab, crop-price-missing, breakdown sheet, prices sheet, each item sheet (cash/gold/silver/trade/debts-owed/debts-owe/crops), nisab info sheet, item info sheets, help sheet, clear confirmation dialog, light and dark for each relevant state.
- **[Developer-owned] Animation/motion verification:** verify complete animation and motion behavior, including transitions and gesture-driven interactions, across every Zakat screen and state. Confirm AppPressable fade behavior (cards fade content, not surface), bottom sheet open/close transitions, skeletonizer/shimmer behavior, and that motion remains acceptable with reduced motion (`context.reduceMotion` / platform accessibility settings). No custom animation is required by this plan unless the developer adds it; if added, document it and test it.
- **[Developer-owned] Final production confirmation:** after implementation, run the app, verify the spec checklist by actual use, then update spec/README statuses and checkboxes per `docs/FEATURE_DOCS_RULES.md`.

### T4.7 — Part 4 verification

- `flutter analyze`
- `flutter test test/features/zakat`
- `flutter test test/core/di/features/zakat_di_test.dart`
- `flutter test test/core/widgets/views/home_view_test.dart`
- `flutter test test/core/widgets/overlays/app_sheet_header_test.dart`

**Proposed commit (only after developer approval):** `feat(zakat): wire zakat cubit, DI, route, and home entry`

---

## Final verification (all parts)

```powershell
flutter pub get
flutter analyze
flutter test
```

- No errors/warnings from `flutter analyze`.
- All tests pass, including the new Zakat data/domain/presentation/DI tests and responsive regression tests.
- Integration test file exists and passes in the available test environment; device/emulator run is developer-confirmed.
- No `dio` usage outside the Zakat remote data source.
- `rg "gold-api|open.er-api|InternetAddress|lookup" lib/features/zakat` returns nothing.
- `rg "Text\('|'[^']*[ء-ي][^']*'" lib/features/zakat/presentation` returns no inline Arabic (outside `AppStrings`); all strings come from `AppStrings`.
- `rg "AppStorageKeys\.zakat|ZakatConstants\."` confirms no raw key literals.
- `rg "features/(azkar|qibla|quran)" lib/features/zakat` returns nothing (no cross-feature imports).

## Manual QA checklist

- [ ] Home shows the Zakat tile; tapping opens `/zakat`; back returns home.
- [ ] First launch online: skeleton → prices load; prices card shows “updated today”; only goldbroker requests.
- [ ] First launch offline: no prices; prices card asks for manual entry; entering prices calculates.
- [ ] Reopen with saved data: entries and prices restored; no fetch when prices are fresh (< 7 days).
- [ ] Stale prices: one automatic attempt; failure keeps saved prices + date; no offline banner.
- [ ] Manual edit of any of the four prices: source becomes manual; result recalculates.
- [ ] Nisab gold/silver: amount and basis update; info sheet explains both.
- [ ] Cash/gold/silver/trade/debts: live totals; 24/21/18 price selection; jewelry excluded by default and includable.
- [ ] Debts equal/exceed wealth: net 0, “not obligatory” message.
- [ ] Crops: rain 10% / paid 5%; below/above 612 kg; no price → kg only; price → cash added.
- [ ] Rounding: 100,001 → 2,501; 100,000 → 2,500.
- [ ] Total card: breakdown only when there is something; copy hidden at zero; copy shows success toast.
- [ ] Clear: confirmation; clears entries only; prices remain.
- [ ] RTL, 320×640 and 400×900, top inset 0/47, text scale 1.5, light/dark: no overflow; route `extentAfter == 0` when content fits.
- [ ] Sheets/dialogs are keyboard-safe and have no overflow at 320×640 and text scale 1.5.
- [ ] **[Developer-owned]** Animation/motion verified: AppPressable fades, bottom-sheet transitions, skeletonizer/shimmer, and reduced-motion behavior.
- [ ] **[Developer-owned]** Screenshots captured for every screen/state/dialog/sheet in light and dark and referenced from docs.
- [ ] All UI copy is Arabic from `AppStrings`; numbers are LTR; no inline text.

## Docs updates after developer verification

Per `docs/FEATURE_DOCS_RULES.md`, mark `[x]` only after developer-verified use.

1. `docs/features/zakat/README.md`
   - Add the implementation plan link now (Part 4 T4.4 or earlier).
   - After verification: update status, add the verification checklist, add screenshots under `screenshots/zakat/`, and reference them from the feature README and root `README.md`.
2. `docs/features/zakat/spec.md`
   - Keep status `Draft`/`In progress` as appropriate during implementation. When the developer confirms production use, update per feature-doc rules. Do not check QA items until actually verified.
3. `docs/features/README.md`
   - Keep `Zakat | In development` until the developer verifies; then update the status and one-line description.
4. Root `README.md`
   - Add/update Zakat screenshots and feature reference only after the developer captures them.
5. Do not add any other feature doc files without a clear reason.

## Out of scope

- Currencies other than EGP; currency picker.
- Wizard, separate result screen, hawl date tracking.
- Livestock, minerals, gemstones, stocks; donation/payment links.
- Fallback price provider; connectivity probe; offline banner.
- Zakat al-Fitr: no card, sheet, fields, calculation, or strings; the prototype's Fitr section is ignored (README D-006).
- User-editable rates/nisab grams.
- Settings screen or bottom-nav tab for Zakat.
