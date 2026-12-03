import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';
import 'package:sana/features/zakat/domain/use_cases/calculate_zakat_use_case.dart';

void main() {
  group('CalculateZakatUseCase', () {
    const useCase = CalculateZakatUseCase();

    MetalPricesEntity prices({
      double gold24 = 8000,
      double gold21 = 7000,
      double gold18 = 6000,
      double silver = 100,
    }) => MetalPricesEntity(
      gold24PerGram: gold24,
      gold21PerGram: gold21,
      gold18PerGram: gold18,
      silverPerGram: silver,
      updatedAt: DateTime(2026, 12, 1),
      source: MetalPriceSource.live,
    );

    test(
      '1. gold nisab reached: cash 600000, gold21 7000, nisab 595000, due 15000',
      () {
        final result = useCase(
          entries: const ZakatEntriesEntity(cash: 600000),
          prices: prices(),
        );

        expect(result.nisabValue, 595000);
        expect(result.netWealth, 600000);
        expect(result.wealthDue, 15000);
        expect(result.total, 15000);
        expect(result.isBelowNisab, isFalse);
        expect(result.isNisabMissing, isFalse);
      },
    );

    test('2. below gold nisab: cash 50000 -> due 1250, isBelowNisab true', () {
      final result = useCase(
        entries: const ZakatEntriesEntity(cash: 50000),
        prices: prices(),
      );

      expect(result.nisabValue, 595000);
      expect(result.wealthDue, 1250);
      expect(result.isBelowNisab, isTrue);
    });

    test('3. silver basis: 595g * 100 = 59500, cash 60000 -> due 1500', () {
      final result = useCase(
        entries: const ZakatEntriesEntity(
          cash: 60000,
          nisabBasis: NisabBasis.silver,
        ),
        prices: prices(silver: 100),
      );

      expect(result.nisabValue, 59500);
      expect(result.wealthDue, 1500);
      expect(result.isBelowNisab, isFalse);
    });

    test('4. gold 18/21/24 selects the matching stored price', () {
      final goldPrices = prices(gold24: 8000, gold21: 7000, gold18: 6000);

      final k24 = useCase(
        entries: const ZakatEntriesEntity(
          goldGrams: 10,
          goldKarat: GoldKarat.k24,
        ),
        prices: goldPrices,
      );
      final k21 = useCase(
        entries: const ZakatEntriesEntity(
          goldGrams: 10,
          goldKarat: GoldKarat.k21,
        ),
        prices: goldPrices,
      );
      final k18 = useCase(
        entries: const ZakatEntriesEntity(
          goldGrams: 10,
          goldKarat: GoldKarat.k18,
        ),
        prices: goldPrices,
      );

      expect(k24.goldValue, 80000);
      expect(k21.goldValue, 70000);
      expect(k18.goldValue, 60000);
    });

    test('5. jewelry excluded by default; includeJewelry counts it', () {
      final excluded = useCase(
        entries: const ZakatEntriesEntity(
          goldGrams: 10,
          goldKarat: GoldKarat.k21,
          goldIsJewelry: true,
        ),
        prices: prices(),
      );
      final included = useCase(
        entries: const ZakatEntriesEntity(
          goldGrams: 10,
          goldKarat: GoldKarat.k21,
          goldIsJewelry: true,
          includeJewelry: true,
        ),
        prices: prices(),
      );

      expect(excluded.goldValue, 0);
      expect(excluded.assets, 0);
      expect(included.goldValue, 70000);
      expect(included.assets, 70000);
    });

    test(
      '6. debts reduce net and never below 0; debts >= assets -> total 0 + isDebtExceedsWealth',
      () {
        final reduced = useCase(
          entries: const ZakatEntriesEntity(cash: 100000, debtsIOwe: 20000),
          prices: prices(),
        );
        final exceeds = useCase(
          entries: const ZakatEntriesEntity(cash: 50000, debtsIOwe: 60000),
          prices: prices(),
        );
        final equal = useCase(
          entries: const ZakatEntriesEntity(cash: 50000, debtsIOwe: 50000),
          prices: prices(),
        );

        expect(reduced.netWealth, 80000);
        expect(exceeds.netWealth, 0);
        expect(exceeds.total, 0);
        expect(exceeds.isDebtExceedsWealth, isTrue);
        expect(equal.netWealth, 0);
        expect(equal.total, 0);
        expect(equal.isDebtExceedsWealth, isTrue);
      },
    );

    test('7. trade goods and debts owed add; no double counting', () {
      final result = useCase(
        entries: const ZakatEntriesEntity(
          cash: 10000,
          tradeGoods: 20000,
          debtsOwedToMe: 30000,
        ),
        prices: prices(),
      );

      expect(result.assets, 60000);
      expect(result.netWealth, 60000);
      expect(result.wealthDue, 1500);
      expect(result.total, 1500);
    });

    test('8. rounding: 100001 * 2.5% -> 2501; 100000 * 2.5% -> 2500', () {
      final roundedUp = useCase(
        entries: const ZakatEntriesEntity(cash: 100001),
        prices: prices(),
      );
      final exact = useCase(
        entries: const ZakatEntriesEntity(cash: 100000),
        prices: prices(),
      );

      expect(roundedUp.wealthDue, 2501);
      expect(exact.wealthDue, 2500);
    });

    test(
      '9. crop rain 10% / paid 5%; 1000kg * 20 EGP rain -> 2000 EGP + 100kg',
      () {
        final rain = useCase(
          entries: const ZakatEntriesEntity(
            cropKg: 1000,
            cropIrrigation: IrrigationType.rain,
            cropPricePerKg: 20,
          ),
          prices: prices(),
        );
        final paid = useCase(
          entries: const ZakatEntriesEntity(
            cropKg: 1000,
            cropIrrigation: IrrigationType.paid,
            cropPricePerKg: 20,
          ),
          prices: prices(),
        );

        expect(rain.cropDueKg, 100);
        expect(rain.cropDueMoney, 2000);
        expect(rain.total, 2000);
        expect(paid.cropDueKg, 50);
        expect(paid.cropDueMoney, 1000);
        expect(paid.total, 1000);
      },
    );

    test(
      '10. crop 500kg -> 50kg, isCropBelowNisab true; price missing -> cropDueMoney=0, isCropPriceMissing true',
      () {
        final belowNisab = useCase(
          entries: const ZakatEntriesEntity(cropKg: 500),
          prices: prices(),
        );

        expect(belowNisab.cropDueKg, 50);
        expect(belowNisab.cropDueMoney, 0);
        expect(belowNisab.isCropBelowNisab, isTrue);
        expect(belowNisab.isCropPriceMissing, isTrue);
      },
    );

    test(
      '11. missing prices -> isNisabMissing true; gold/silver values 0; wealthDue still computed from cash',
      () {
        final result = useCase(
          entries: const ZakatEntriesEntity(
            cash: 100000,
            goldGrams: 10,
            silverGrams: 100,
          ),
        );

        expect(result.isNisabMissing, isTrue);
        expect(result.nisabValue, isNull);
        expect(result.goldValue, 0);
        expect(result.silverValue, 0);
        expect(result.assets, 100000);
        expect(result.netWealth, 100000);
        expect(result.wealthDue, 2500);
      },
    );

    test(
      '12. zero entries -> all zero, no flags except isNisabMissing when prices null',
      () {
        final withNullPrices = useCase(entries: const ZakatEntriesEntity());
        final withPrices = useCase(
          entries: const ZakatEntriesEntity(),
          prices: prices(),
        );

        expect(withNullPrices.goldValue, 0);
        expect(withNullPrices.silverValue, 0);
        expect(withNullPrices.assets, 0);
        expect(withNullPrices.netWealth, 0);
        expect(withNullPrices.nisabValue, isNull);
        expect(withNullPrices.wealthDue, 0);
        expect(withNullPrices.cropDueKg, 0);
        expect(withNullPrices.cropDueMoney, 0);
        expect(withNullPrices.total, 0);
        expect(withNullPrices.isBelowNisab, isFalse);
        expect(withNullPrices.isNisabMissing, isTrue);
        expect(withNullPrices.isDebtExceedsWealth, isFalse);
        expect(withNullPrices.isCropBelowNisab, isFalse);
        expect(withNullPrices.isCropPriceMissing, isFalse);

        expect(withPrices.isNisabMissing, isFalse);
        expect(withPrices.nisabValue, 595000);
        expect(withPrices.total, 0);
      },
    );
  });
}
