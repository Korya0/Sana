import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';

/// Model for zakat entries persistence mapping.
class ZakatEntriesModel extends ZakatEntriesEntity {
  // Creates model
  const ZakatEntriesModel({
    super.cash,
    super.goldGrams,
    super.goldKarat,
    super.goldIsJewelry,
    super.includeJewelry,
    super.silverGrams,
    super.tradeGoods,
    super.debtsOwedToMe,
    super.debtsIOwe,
    super.cropKg,
    super.cropIrrigation,
    super.cropPricePerKg,
    super.nisabBasis,
  });

  // Maps json
  factory ZakatEntriesModel.fromJson(Map<String, dynamic> json) {
    return ZakatEntriesModel(
      cash: _readNonNegative(json[ZakatConstants.cashKey]),
      goldGrams: _readNonNegative(json[ZakatConstants.goldGramsKey]),
      goldKarat: ZakatConstants.goldKaratFromWire(
        json[ZakatConstants.goldKaratKey] as String?,
      ),
      goldIsJewelry: json[ZakatConstants.goldIsJewelryKey] as bool? ?? false,
      includeJewelry: json[ZakatConstants.includeJewelryKey] as bool? ?? false,
      silverGrams: _readNonNegative(json[ZakatConstants.silverGramsKey]),
      tradeGoods: _readNonNegative(json[ZakatConstants.tradeGoodsKey]),
      debtsOwedToMe: _readNonNegative(json[ZakatConstants.debtsOwedToMeKey]),
      debtsIOwe: _readNonNegative(json[ZakatConstants.debtsIOweKey]),
      cropKg: _readNonNegative(json[ZakatConstants.cropKgKey]),
      cropIrrigation: ZakatConstants.irrigationFromWire(
        json[ZakatConstants.cropIrrigationKey] as String?,
      ),
      cropPricePerKg: _readNonNegative(json[ZakatConstants.cropPricePerKgKey]),
      nisabBasis: ZakatConstants.nisabBasisFromWire(
        json[ZakatConstants.nisabBasisKey] as String?,
      ),
    );
  }

  // Maps entity
  factory ZakatEntriesModel.fromEntity(ZakatEntriesEntity entity) =>
      ZakatEntriesModel(
        cash: entity.cash,
        goldGrams: entity.goldGrams,
        goldKarat: entity.goldKarat,
        goldIsJewelry: entity.goldIsJewelry,
        includeJewelry: entity.includeJewelry,
        silverGrams: entity.silverGrams,
        tradeGoods: entity.tradeGoods,
        debtsOwedToMe: entity.debtsOwedToMe,
        debtsIOwe: entity.debtsIOwe,
        cropKg: entity.cropKg,
        cropIrrigation: entity.cropIrrigation,
        cropPricePerKg: entity.cropPricePerKg,
        nisabBasis: entity.nisabBasis,
      );

  // Maps json
  Map<String, dynamic> toJson() => {
    ZakatConstants.cashKey: cash,
    ZakatConstants.goldGramsKey: goldGrams,
    ZakatConstants.goldKaratKey: ZakatConstants.goldKaratToWire(goldKarat),
    ZakatConstants.goldIsJewelryKey: goldIsJewelry,
    ZakatConstants.includeJewelryKey: includeJewelry,
    ZakatConstants.silverGramsKey: silverGrams,
    ZakatConstants.tradeGoodsKey: tradeGoods,
    ZakatConstants.debtsOwedToMeKey: debtsOwedToMe,
    ZakatConstants.debtsIOweKey: debtsIOwe,
    ZakatConstants.cropKgKey: cropKg,
    ZakatConstants.cropIrrigationKey: ZakatConstants.irrigationToWire(
      cropIrrigation,
    ),
    ZakatConstants.cropPricePerKgKey: cropPricePerKg,
    ZakatConstants.nisabBasisKey: ZakatConstants.nisabBasisToWire(nisabBasis),
  };

  static double _readNonNegative(Object? raw) {
    final value = switch (raw) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s),
      _ => null,
    };
    if (value == null || value.isNaN || value.isInfinite || value < 0) {
      return 0;
    }
    return value;
  }
}
