import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';

/// Zakat data layer constants.
class ZakatConstants {
  ZakatConstants._();

  // Schema
  static const int schemaVersion = 1;

  // JSON keys
  static const String versionKey = 'version';
  static const String entriesKey = 'entries';
  static const String pricesKey = 'prices';
  static const String cashKey = 'cash';
  static const String goldGramsKey = 'gold_grams';
  static const String goldKaratKey = 'gold_karat';
  static const String goldIsJewelryKey = 'gold_is_jewelry';
  static const String includeJewelryKey = 'include_jewelry';
  static const String silverGramsKey = 'silver_grams';
  static const String tradeGoodsKey = 'trade_goods';
  static const String debtsOwedToMeKey = 'debts_owed_to_me';
  static const String debtsIOweKey = 'debts_i_owe';
  static const String cropKgKey = 'crop_kg';
  static const String cropIrrigationKey = 'crop_irrigation';
  static const String cropPricePerKgKey = 'crop_price_per_kg';
  static const String nisabBasisKey = 'nisab_basis';
  static const String gold24Key = 'gold_24';
  static const String gold21Key = 'gold_21';
  static const String gold18Key = 'gold_18';
  static const String silverPriceKey = 'silver';
  static const String updatedAtKey = 'updated_at';
  static const String sourceKey = 'source';
  static const String apiValueKey = 'value';

  // Enum wire values
  static const String goldKarat24 = 'k24';
  static const String goldKarat21 = 'k21';
  static const String goldKarat18 = 'k18';
  static const String nisabGold = 'gold';
  static const String nisabSilver = 'silver';
  static const String irrigationRain = 'rain';
  static const String irrigationPaid = 'paid';
  static const String priceSourceLive = 'live';
  static const String priceSourceManual = 'manual';

  // API
  static const String goldBrokerBaseUrl = 'https://goldbroker.com/api';
  static const String spotPricePath = '/spot-price';
  static const String metalQuery = 'metal';
  static const String currencyQuery = 'currency';
  static const String goldMetal = 'XAU';
  static const String silverMetal = 'XAG';
  static const String egpCurrency = 'EGP';
  static const double gramsPerTroyOunce = 31.1034768;
  static const Duration requestTimeout6s = Duration(seconds: 6);

  // Helpers
  static String goldKaratToWire(GoldKarat value) => switch (value) {
    GoldKarat.k24 => goldKarat24,
    GoldKarat.k21 => goldKarat21,
    GoldKarat.k18 => goldKarat18,
  };

  static GoldKarat goldKaratFromWire(String? value) => switch (value) {
    goldKarat24 => GoldKarat.k24,
    goldKarat18 => GoldKarat.k18,
    _ => GoldKarat.k21,
  };

  static String nisabBasisToWire(NisabBasis value) => switch (value) {
    NisabBasis.gold => nisabGold,
    NisabBasis.silver => nisabSilver,
  };

  static NisabBasis nisabBasisFromWire(String? value) => switch (value) {
    nisabSilver => NisabBasis.silver,
    _ => NisabBasis.gold,
  };

  static String irrigationToWire(IrrigationType value) => switch (value) {
    IrrigationType.rain => irrigationRain,
    IrrigationType.paid => irrigationPaid,
  };

  static IrrigationType irrigationFromWire(String? value) => switch (value) {
    irrigationPaid => IrrigationType.paid,
    _ => IrrigationType.rain,
  };

  static String priceSourceToWire(MetalPriceSource value) => switch (value) {
    MetalPriceSource.live => priceSourceLive,
    MetalPriceSource.manual => priceSourceManual,
  };

  static MetalPriceSource priceSourceFromWire(String? value) => switch (value) {
    priceSourceManual => MetalPriceSource.manual,
    _ => MetalPriceSource.live,
  };
}
