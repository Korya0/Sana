import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_saved_data_entity.dart';
import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_field.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';
import 'package:sana/features/zakat/domain/repositories/metal_price_repository.dart';
import 'package:sana/features/zakat/domain/repositories/zakat_repository.dart';
import 'package:sana/features/zakat/domain/use_cases/calculate_zakat_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/fetch_metal_prices_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/load_zakat_data_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/save_zakat_data_use_case.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_cubit.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';

void main() {
  group('ZakatCubit', () {
    late _FakeZakatRepository zakatRepository;
    late _FakeMetalPriceRepository metalPriceRepository;
    late DateTime now;

    setUp(() {
      now = DateTime(2026, 1, 1, 12);
      zakatRepository = _FakeZakatRepository();
      metalPriceRepository = _FakeMetalPriceRepository();
    });

    ZakatCubit buildCubit({
      DateTime Function()? nowFn,
      Duration saveDebounce = Duration.zero,
    }) {
      return ZakatCubit(
        loadZakatData: LoadZakatDataUseCase(zakatRepository),
        saveZakatData: SaveZakatDataUseCase(zakatRepository),
        fetchMetalPrices: FetchMetalPricesUseCase(metalPriceRepository),
        calculateZakat: const CalculateZakatUseCase(),
        logger: const AppLogger(),
        now: nowFn ?? () => now,
        saveDebounce: saveDebounce,
      );
    }

    MetalPricesEntity freshPrices({DateTime? updatedAt}) => MetalPricesEntity(
      gold24PerGram: 8000,
      gold21PerGram: 7000,
      gold18PerGram: 6000,
      silverPerGram: 100,
      updatedAt: updatedAt ?? now,
      source: MetalPriceSource.live,
    );

    test('load success emits loading then ready', () async {
      final prices = freshPrices();
      zakatRepository.loadResult = Result.success(
        ZakatSavedDataEntity(
          entries: const ZakatEntriesEntity(cash: 1000),
          prices: prices,
        ),
      );
      final cubit = buildCubit();
      final states = <ZakatState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      expect(states[0], isA<ZakatLoading>());
      expect(states[1], isA<ZakatReady>());
      final ready = states[1] as ZakatReady;
      expect(ready.entries.cash, 1000);
      expect(ready.prices, prices);
      expect(ready.result.netWealth, 1000);
      expect(metalPriceRepository.fetchCalls, 0);

      await sub.cancel();
      await cubit.close();
    });

    test('load failure emits failure', () async {
      zakatRepository.loadResult = const Result.failure(
        CacheFailure(message: 'load failed'),
      );
      final cubit = buildCubit();
      final states = <ZakatState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      expect(states, [isA<ZakatLoading>(), isA<ZakatFailure>()]);
      expect((states[1] as ZakatFailure).message, 'load failed');

      await sub.cancel();
      await cubit.close();
    });

    test('refresh success updates prices and clears failure', () async {
      final oldPrices = freshPrices();
      zakatRepository.loadResult = Result.success(
        ZakatSavedDataEntity(
          entries: const ZakatEntriesEntity(cash: 1000),
          prices: oldPrices,
        ),
      );
      metalPriceRepository.fetchResult = const Result.failure(
        NetworkFailure(message: 'network'),
      );
      final cubit = buildCubit();
      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      // Trigger failed refresh to set flag
      await cubit.refreshPrices();
      expect((cubit.state as ZakatReady).priceFetchFailed, isTrue);

      final newPrices =
          freshPrices(updatedAt: now.add(const Duration(hours: 1))).copyWith(
            gold21PerGram: 7100,
          );
      metalPriceRepository.fetchResult = Result.success(newPrices);
      await cubit.refreshPrices();

      final ready = cubit.state as ZakatReady;
      expect(ready.priceFetchFailed, isFalse);
      expect(ready.prices?.gold21PerGram, 7100);
      expect(ready.isRefreshingPrices, isFalse);

      await cubit.close();
    });

    test(
      'refresh failure preserves old prices and sets priceFetchFailed',
      () async {
        final oldPrices = freshPrices();
        zakatRepository.loadResult = Result.success(
          ZakatSavedDataEntity(
            entries: const ZakatEntriesEntity(cash: 1000),
            prices: oldPrices,
          ),
        );
        final cubit = buildCubit();
        await cubit.initialize();
        await Future<void>.delayed(Duration.zero);

        metalPriceRepository.fetchResult = const Result.failure(
          NetworkFailure(message: 'network'),
        );
        await cubit.refreshPrices();

        final ready = cubit.state as ZakatReady;
        expect(ready.priceFetchFailed, isTrue);
        expect(ready.prices, oldPrices);
        expect(ready.result.netWealth, 1000);

        await cubit.close();
      },
    );

    test('invalid amount ignored', () async {
      zakatRepository.loadResult = Result.success(
        ZakatSavedDataEntity(
          entries: const ZakatEntriesEntity(cash: 500),
          prices: freshPrices(),
        ),
      );
      final cubit = buildCubit();
      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      cubit.updateCash('abc');
      final ready = cubit.state as ZakatReady;
      expect(ready.entries.cash, 500);
      expect(zakatRepository.saveCalls, 0);

      await cubit.close();
    });

    test('jewelry exclusion and inclusion recomputes', () async {
      final prices = freshPrices();
      zakatRepository.loadResult = Result.success(
        ZakatSavedDataEntity(
          entries: const ZakatEntriesEntity(
            goldGrams: 100,
            goldKarat: GoldKarat.k21,
          ),
          prices: prices,
        ),
      );
      final cubit = buildCubit();
      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      final initial = cubit.state as ZakatReady;
      expect(initial.result.goldValue, 700000);

      cubit.setGoldIsJewelry(true);
      final excluded = cubit.state as ZakatReady;
      expect(excluded.result.goldValue, 0);

      cubit.setIncludeJewelry(true);
      final included = cubit.state as ZakatReady;
      expect(included.result.goldValue, 700000);

      await cubit.close();
    });

    test('nisab basis switch recomputes', () async {
      final prices = freshPrices(); // gold21=7000, silver=100
      zakatRepository.loadResult = Result.success(
        ZakatSavedDataEntity(
          entries: const ZakatEntriesEntity(cash: 100000),
          prices: prices,
        ),
      );
      final cubit = buildCubit();
      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      final goldBasis = cubit.state as ZakatReady;
      expect(goldBasis.result.nisabValue, 595000); // 85*7000
      expect(goldBasis.result.isBelowNisab, isTrue);

      cubit.setNisabBasis(NisabBasis.silver);
      final silverBasis = cubit.state as ZakatReady;
      expect(silverBasis.result.nisabValue, 59500); // 595*100
      expect(silverBasis.result.isBelowNisab, isFalse);

      await cubit.close();
    });

    test('crop rain/paid switch recomputes', () async {
      zakatRepository.loadResult = Result.success(
        ZakatSavedDataEntity(
          entries: const ZakatEntriesEntity(cropKg: 1000, cropPricePerKg: 10),
          prices: freshPrices(),
        ),
      );
      final cubit = buildCubit();
      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      final rain = cubit.state as ZakatReady;
      expect(rain.result.cropDueKg, 100); // 10%
      expect(rain.result.cropDueMoney, 1000); // 1000*10*0.10

      cubit.setCropIrrigation(IrrigationType.paid);
      final paid = cubit.state as ZakatReady;
      expect(paid.result.cropDueKg, 50); // 5%
      expect(paid.result.cropDueMoney, 500);

      await cubit.close();
    });

    test('manual price edit sets source manual and recomputes', () async {
      zakatRepository.loadResult = Result.success(
        ZakatSavedDataEntity(
          entries: const ZakatEntriesEntity(cash: 600000),
          prices: freshPrices(),
        ),
      );
      final cubit = buildCubit(nowFn: () => DateTime(2026, 2, 1));
      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      cubit.updateMetalPrice(MetalPriceField.gold21, '8000');
      final ready = cubit.state as ZakatReady;
      expect(ready.prices?.gold21PerGram, 8000);
      expect(ready.prices?.source, MetalPriceSource.manual);
      expect(ready.prices?.updatedAt, DateTime(2026, 2, 1));
      expect(ready.result.nisabValue, 680000); // 85*8000

      await cubit.close();
    });

    test('clearAll resets entries and keeps prices', () async {
      final prices = freshPrices();
      zakatRepository.loadResult = Result.success(
        ZakatSavedDataEntity(
          entries: const ZakatEntriesEntity(cash: 1000, goldGrams: 10),
          prices: prices,
        ),
      );
      final cubit = buildCubit();
      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      await cubit.clearAll();
      final ready = cubit.state as ZakatReady;
      expect(ready.entries, const ZakatEntriesEntity());
      expect(ready.prices, prices);
      expect(ready.result.total, 0);

      await cubit.close();
    });

    test('save failure surfaces persistenceFailed', () async {
      zakatRepository.loadResult = Result.success(
        ZakatSavedDataEntity(
          entries: const ZakatEntriesEntity(),
          prices: freshPrices(),
        ),
      );
      zakatRepository.saveResult = const Result.failure(
        CacheFailure(message: 'save failed'),
      );
      final cubit = buildCubit();
      await cubit.initialize();
      await Future<void>.delayed(Duration.zero);

      cubit.updateCash('100');
      await Future<void>.delayed(Duration.zero);

      final ready = cubit.state as ZakatReady;
      expect(ready.persistenceFailed, isTrue);
      expect(ready.entries.cash, 100);

      await cubit.close();
    });
  });
}

class _FakeZakatRepository implements ZakatRepository {
  Result<ZakatSavedDataEntity> loadResult = const Result.success(
    ZakatSavedDataEntity(entries: ZakatEntriesEntity()),
  );
  Result<void> saveResult = const Result.success(null);
  int saveCalls = 0;
  ZakatSavedDataEntity? lastSaved;

  @override
  Future<Result<ZakatSavedDataEntity>> load() async => loadResult;

  @override
  Future<Result<void>> save(ZakatSavedDataEntity data) async {
    saveCalls++;
    lastSaved = data;
    return saveResult;
  }
}

class _FakeMetalPriceRepository implements MetalPriceRepository {
  Result<MetalPricesEntity> fetchResult = Result.success(
    MetalPricesEntity(
      gold24PerGram: 8000,
      gold21PerGram: 7000,
      gold18PerGram: 6000,
      silverPerGram: 100,
      updatedAt: DateTime(2026, 1, 1),
      source: MetalPriceSource.live,
    ),
  );
  int fetchCalls = 0;

  @override
  Future<Result<MetalPricesEntity>> fetchPrices() async {
    fetchCalls++;
    return fetchResult;
  }
}
