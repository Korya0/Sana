import 'package:flutter/foundation.dart';
import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_field.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';

class ZakatViewActions {
  const ZakatViewActions({
    required this.updateCash,
    required this.updateTradeGoods,
    required this.updateDebtsOwedToMe,
    required this.updateDebtsIOwe,
    required this.updateGoldGrams,
    required this.updateSilverGrams,
    required this.updateCropKg,
    required this.updateCropPricePerKg,
    required this.updateGoldKarat,
    required this.setGoldIsJewelry,
    required this.setIncludeJewelry,
    required this.updateCropIrrigation,
    required this.setNisabBasis,
    required this.updateMetalPrice,
  });

  factory ZakatViewActions.noop() => const ZakatViewActions(
    updateCash: _ignoreString,
    updateTradeGoods: _ignoreString,
    updateDebtsOwedToMe: _ignoreString,
    updateDebtsIOwe: _ignoreString,
    updateGoldGrams: _ignoreString,
    updateSilverGrams: _ignoreString,
    updateCropKg: _ignoreString,
    updateCropPricePerKg: _ignoreString,
    updateGoldKarat: _ignoreGoldKarat,
    setGoldIsJewelry: _ignoreBool,
    setIncludeJewelry: _ignoreBool,
    updateCropIrrigation: _ignoreIrrigation,
    setNisabBasis: _ignoreNisabBasis,
    updateMetalPrice: _ignoreMetalPrice,
  );

  final ValueChanged<String> updateCash;
  final ValueChanged<String> updateTradeGoods;
  final ValueChanged<String> updateDebtsOwedToMe;
  final ValueChanged<String> updateDebtsIOwe;
  final ValueChanged<String> updateGoldGrams;
  final ValueChanged<String> updateSilverGrams;
  final ValueChanged<String> updateCropKg;
  final ValueChanged<String> updateCropPricePerKg;
  final ValueChanged<GoldKarat> updateGoldKarat;
  final ValueChanged<bool> setGoldIsJewelry;
  final ValueChanged<bool> setIncludeJewelry;
  final ValueChanged<IrrigationType> updateCropIrrigation;
  final ValueChanged<NisabBasis> setNisabBasis;
  final void Function(MetalPriceField field, String value) updateMetalPrice;

  static void _ignoreString(String _) {}

  static void _ignoreBool(bool _) {}

  static void _ignoreGoldKarat(GoldKarat _) {}

  static void _ignoreIrrigation(IrrigationType _) {}

  static void _ignoreNisabBasis(NisabBasis _) {}

  static void _ignoreMetalPrice(MetalPriceField _, String _) {}
}
