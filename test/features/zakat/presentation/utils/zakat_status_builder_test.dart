import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/enums/zakat_status_tone.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_status_builder.dart';

void main() {
  group('ZakatStatusBuilder', () {
    test('returns missing prices when wealth inputs exist without prices', () {
      final status = ZakatStatusBuilder.build(
        _ready(
          entries: const ZakatEntriesEntity(cash: 1000),
          result: const ZakatResultEntity(isNisabMissing: true),
        ),
      );

      expect(status.message, AppStrings.zakatStatusMissingPrices);
      expect(status.tone, ZakatStatusTone.warning);
    });

    test('returns below nisab when wealth is below nisab', () {
      final status = ZakatStatusBuilder.build(
        _ready(
          entries: const ZakatEntriesEntity(cash: 1000),
          prices: _prices(),
          result: const ZakatResultEntity(
            netWealth: 1000,
            nisabValue: 5000,
            isBelowNisab: true,
            wealthDue: 25,
          ),
        ),
      );

      expect(status.message, AppStrings.zakatStatusBelowNisab);
      expect(status.tone, ZakatStatusTone.warning);
    });

    test('returns due/hawl notice when wealth reaches nisab', () {
      final status = ZakatStatusBuilder.build(
        _ready(
          entries: const ZakatEntriesEntity(cash: 10000),
          prices: _prices(),
          result: const ZakatResultEntity(
            netWealth: 10000,
            nisabValue: 5000,
            wealthDue: 250,
            total: 250,
          ),
        ),
      );

      expect(status.message, AppStrings.zakatStatusDue);
      expect(status.tone, ZakatStatusTone.success);
    });

    test('returns debt exceeds wealth when debts consume wealth', () {
      final status = ZakatStatusBuilder.build(
        _ready(
          entries: const ZakatEntriesEntity(cash: 1000, debtsIOwe: 2000),
          prices: _prices(),
          result: const ZakatResultEntity(
            assets: 1000,
            netWealth: 0,
            nisabValue: 5000,
            isDebtExceedsWealth: true,
          ),
        ),
      );

      expect(status.message, AppStrings.zakatStatusDebtExceeds);
      expect(status.tone, ZakatStatusTone.warning);
    });

    test('returns crop below nisab when crop is below nisab', () {
      final status = ZakatStatusBuilder.build(
        _ready(
          entries: const ZakatEntriesEntity(cropKg: 100),
          prices: _prices(),
          result: const ZakatResultEntity(
            nisabValue: 5000,
            cropDueKg: 10,
            isCropBelowNisab: true,
            isCropPriceMissing: true,
          ),
        ),
      );

      expect(status.message, AppStrings.zakatStatusCropBelowNisab);
      expect(status.tone, ZakatStatusTone.warning);
    });

    test('returns crop price missing when crop needs a price', () {
      final status = ZakatStatusBuilder.build(
        _ready(
          entries: const ZakatEntriesEntity(cropKg: 700),
          prices: _prices(),
          result: const ZakatResultEntity(
            nisabValue: 5000,
            cropDueKg: 70,
            isCropPriceMissing: true,
          ),
        ),
      );

      expect(status.message, AppStrings.zakatStatusCropPriceMissing);
      expect(status.tone, ZakatStatusTone.warning);
    });

    test('returns crop due when crop reaches nisab', () {
      final status = ZakatStatusBuilder.build(
        _ready(
          entries: const ZakatEntriesEntity(cropKg: 700, cropPricePerKg: 10),
          prices: _prices(),
          result: const ZakatResultEntity(
            nisabValue: 5000,
            cropDueKg: 70,
            cropDueMoney: 700,
            total: 700,
          ),
        ),
      );

      expect(status.message, AppStrings.zakatStatusCropDue);
      expect(status.tone, ZakatStatusTone.success);
    });

    test('returns idle when there are no entries', () {
      final status = ZakatStatusBuilder.build(
        _ready(
          prices: _prices(),
          result: const ZakatResultEntity(nisabValue: 5000),
        ),
      );

      expect(status.message, isEmpty);
      expect(status.tone, ZakatStatusTone.normal);
    });
  });
}

ZakatReady _ready({
  ZakatEntriesEntity entries = const ZakatEntriesEntity(),
  MetalPricesEntity? prices,
  ZakatResultEntity result = const ZakatResultEntity(),
}) => ZakatReady(entries: entries, prices: prices, result: result);

MetalPricesEntity _prices() => MetalPricesEntity(
  gold24PerGram: 8000,
  gold21PerGram: 7000,
  gold18PerGram: 6000,
  silverPerGram: 100,
  updatedAt: DateTime(2026, 12, 1),
  source: MetalPriceSource.live,
);
