import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/data/models/zakat_entries_model.dart';
import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';

void main() {
  group('ZakatEntriesModel', () {
    test('round-trips through JSON', () {
      const model = ZakatEntriesModel(
        cash: 100000,
        goldGrams: 50,
        goldKarat: GoldKarat.k24,
        goldIsJewelry: true,
        includeJewelry: true,
        silverGrams: 10,
        tradeGoods: 20,
        debtsOwedToMe: 30,
        debtsIOwe: 40,
        cropKg: 500,
        cropIrrigation: IrrigationType.paid,
        cropPricePerKg: 15,
        nisabBasis: NisabBasis.silver,
      );

      final decoded = ZakatEntriesModel.fromJson(model.toJson());

      expect(decoded, model);
    });

    test('uses defaults for empty JSON', () {
      final model = ZakatEntriesModel.fromJson(const <String, dynamic>{});

      expect(model.cash, 0);
      expect(model.goldGrams, 0);
      expect(model.goldKarat, GoldKarat.k21);
      expect(model.goldIsJewelry, isFalse);
      expect(model.includeJewelry, isFalse);
      expect(model.silverGrams, 0);
      expect(model.tradeGoods, 0);
      expect(model.debtsOwedToMe, 0);
      expect(model.debtsIOwe, 0);
      expect(model.cropKg, 0);
      expect(model.cropIrrigation, IrrigationType.rain);
      expect(model.cropPricePerKg, 0);
      expect(model.nisabBasis, NisabBasis.gold);
    });

    test('maps unknown enum values to safe fallbacks', () {
      final model = ZakatEntriesModel.fromJson({
        ZakatConstants.goldKaratKey: 'unknown',
        ZakatConstants.nisabBasisKey: 'unknown',
        ZakatConstants.cropIrrigationKey: 'unknown',
      });

      expect(model.goldKarat, GoldKarat.k21);
      expect(model.nisabBasis, NisabBasis.gold);
      expect(model.cropIrrigation, IrrigationType.rain);
    });

    test('clamps negative amounts to zero', () {
      final model = ZakatEntriesModel.fromJson({
        ZakatConstants.cashKey: -10,
        ZakatConstants.goldGramsKey: -1,
        ZakatConstants.silverGramsKey: -2,
        ZakatConstants.tradeGoodsKey: -3,
        ZakatConstants.debtsOwedToMeKey: -4,
        ZakatConstants.debtsIOweKey: -5,
        ZakatConstants.cropKgKey: -6,
        ZakatConstants.cropPricePerKgKey: -7,
      });

      expect(model.cash, 0);
      expect(model.goldGrams, 0);
      expect(model.silverGrams, 0);
      expect(model.tradeGoods, 0);
      expect(model.debtsOwedToMe, 0);
      expect(model.debtsIOwe, 0);
      expect(model.cropKg, 0);
      expect(model.cropPricePerKg, 0);
    });

    test('preserves includeJewelry without jewelry', () {
      final model = ZakatEntriesModel.fromJson({
        ZakatConstants.goldIsJewelryKey: false,
        ZakatConstants.includeJewelryKey: true,
      });

      expect(model.goldIsJewelry, isFalse);
      expect(model.includeJewelry, isTrue);
      expect(model.countedGoldGrams, 0);
    });
  });
}
