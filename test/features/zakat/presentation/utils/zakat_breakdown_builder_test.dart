import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_breakdown_builder.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';

void main() {
  group('ZakatBreakdownBuilder', () {
    test('includes only entered rows and total', () {
      const entries = ZakatEntriesEntity(
        cash: 1000,
        tradeGoods: 500,
        debtsIOwe: 200,
      );
      const result = ZakatResultEntity(
        assets: 1500,
        netWealth: 1300,
        nisabValue: 5000,
        wealthDue: 33,
        total: 33,
      );

      final rows = ZakatBreakdownBuilder.rows(
        _ready(entries: entries, result: result),
      );

      expect(rows.map((row) => row.label), [
        AppStrings.zakatCash,
        AppStrings.zakatTradeGoods,
        AppStrings.zakatDebtsIOwe,
        AppStrings.zakatBreakdownNet,
        AppStrings.zakatBreakdownNisab,
        AppStrings.zakatBreakdownWealthDue,
        AppStrings.zakatBreakdownTotal,
      ]);
      expect(rows.last.isEmphasized, isTrue);
      expect(rows[2].isNegative, isTrue);
    });

    test(
      'omits zero rows and formats crop with kg only when price missing',
      () {
        const entries = ZakatEntriesEntity(cropKg: 700);
        const result = ZakatResultEntity(
          nisabValue: 5000,
          cropDueKg: 70,
          isCropPriceMissing: true,
        );

        final rows = ZakatBreakdownBuilder.rows(
          _ready(entries: entries, result: result),
        );

        expect(rows.map((row) => row.label), [
          AppStrings.zakatBreakdownCropDue,
          AppStrings.zakatBreakdownTotal,
        ]);
        expect(rows.first.value, '70 ${AppStrings.zakatKg}');
      },
    );

    test('formats crop row with money and kg when price is present', () {
      const entries = ZakatEntriesEntity(cropKg: 700, cropPricePerKg: 10);
      const result = ZakatResultEntity(
        nisabValue: 5000,
        cropDueKg: 70,
        cropDueMoney: 700,
        total: 700,
      );

      final rows = ZakatBreakdownBuilder.rows(
        _ready(entries: entries, result: result),
      );

      expect(
        rows.first.value,
        '${ZakatNumberFormatter.withCurrency(700)} (70 ${AppStrings.zakatKg})',
      );
    });

    test('copyTotal returns raw digits', () {
      const result = ZakatResultEntity(total: 1234.56);

      expect(ZakatBreakdownBuilder.copyTotal(result), '1235');
    });
  });
}

ZakatReady _ready({
  ZakatEntriesEntity entries = const ZakatEntriesEntity(),
  ZakatResultEntity result = const ZakatResultEntity(),
}) => ZakatReady(
  entries: entries,
  prices: MetalPricesEntity(
    gold24PerGram: 8000,
    gold21PerGram: 7000,
    gold18PerGram: 6000,
    silverPerGram: 100,
    updatedAt: DateTime(2026, 12, 1),
    source: MetalPriceSource.live,
  ),
  result: result,
);
