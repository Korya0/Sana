import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';

void main() {
  group('ZakatEntriesEntity', () {
    test('defaults', () {
      const entity = ZakatEntriesEntity();

      expect(entity.cash, 0);
      expect(entity.goldGrams, 0);
      expect(entity.goldKarat, GoldKarat.k21);
      expect(entity.goldIsJewelry, isFalse);
      expect(entity.includeJewelry, isFalse);
      expect(entity.silverGrams, 0);
      expect(entity.tradeGoods, 0);
      expect(entity.debtsOwedToMe, 0);
      expect(entity.debtsIOwe, 0);
      expect(entity.cropKg, 0);
      expect(entity.cropIrrigation, IrrigationType.rain);
      expect(entity.cropPricePerKg, 0);
      expect(entity.nisabBasis, NisabBasis.gold);
    });

    test('copyWith', () {
      const entity = ZakatEntriesEntity();

      final copy = entity.copyWith(
        cash: 100,
        goldGrams: 50,
        goldKarat: GoldKarat.k24,
        goldIsJewelry: true,
        includeJewelry: true,
        silverGrams: 200,
        tradeGoods: 300,
        debtsOwedToMe: 40,
        debtsIOwe: 10,
        cropKg: 700,
        cropIrrigation: IrrigationType.paid,
        cropPricePerKg: 20,
        nisabBasis: NisabBasis.silver,
      );

      expect(copy.cash, 100);
      expect(copy.goldGrams, 50);
      expect(copy.goldKarat, GoldKarat.k24);
      expect(copy.goldIsJewelry, isTrue);
      expect(copy.includeJewelry, isTrue);
      expect(copy.silverGrams, 200);
      expect(copy.tradeGoods, 300);
      expect(copy.debtsOwedToMe, 40);
      expect(copy.debtsIOwe, 10);
      expect(copy.cropKg, 700);
      expect(copy.cropIrrigation, IrrigationType.paid);
      expect(copy.cropPricePerKg, 20);
      expect(copy.nisabBasis, NisabBasis.silver);
    });

    test('countedGoldGrams for jewelry on/off', () {
      const jewelryExcluded = ZakatEntriesEntity(
        goldGrams: 50,
        goldIsJewelry: true,
      );
      const jewelryIncluded = ZakatEntriesEntity(
        goldGrams: 50,
        goldIsJewelry: true,
        includeJewelry: true,
      );
      const notJewelry = ZakatEntriesEntity(goldGrams: 50);

      expect(jewelryExcluded.countedGoldGrams, 0);
      expect(jewelryIncluded.countedGoldGrams, 50);
      expect(notJewelry.countedGoldGrams, 50);
    });

    test('isEmpty ignores prices', () {
      const empty = ZakatEntriesEntity();
      const withCash = ZakatEntriesEntity(cash: 1);

      expect(empty.isEmpty, isTrue);
      expect(withCash.isEmpty, isFalse);
    });

    test('hasCrop', () {
      expect(const ZakatEntriesEntity().hasCrop, isFalse);
      expect(const ZakatEntriesEntity(cropKg: 1).hasCrop, isTrue);
    });
  });
}
