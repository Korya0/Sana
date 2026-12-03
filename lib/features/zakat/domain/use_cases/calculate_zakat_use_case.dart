import 'dart:math';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';

class CalculateZakatUseCase {
  // Creates use case
  const CalculateZakatUseCase();

  // Calculates zakat
  ZakatResultEntity call({
    required ZakatEntriesEntity entries,
    MetalPricesEntity? prices,
  }) {
    final countedGoldGrams = entries.countedGoldGrams;
    final goldValue = prices == null
        ? 0.0
        : countedGoldGrams * prices.priceFor(entries.goldKarat);
    final silverValue = prices == null
        ? 0.0
        : entries.silverGrams * prices.silverPerGram;
    final assets =
        entries.cash +
        goldValue +
        silverValue +
        entries.tradeGoods +
        entries.debtsOwedToMe;
    final netWealth = max(0.0, assets - entries.debtsIOwe);

    final nisabValue = _nisabValue(entries: entries, prices: prices);
    final isNisabMissing = nisabValue == null;
    final isBelowNisab =
        nisabValue != null && netWealth > 0 && netWealth < nisabValue;
    final isDebtExceedsWealth =
        netWealth == 0 && (assets > 0 || entries.debtsIOwe > 0);

    final wealthDue = netWealth > 0
        ? _ceilToPound(netWealth * AppConstants.zakatWealthRate)
        : 0.0;

    final hasCrop = entries.cropKg > 0;
    final isCropBelowNisab =
        hasCrop && entries.cropKg < AppConstants.zakatCropNisabKg;
    final isCropPriceMissing = hasCrop && entries.cropPricePerKg <= 0;
    final cropRate = entries.cropIrrigation == IrrigationType.rain
        ? AppConstants.zakatCropRainRate
        : AppConstants.zakatCropPaidRate;
    final cropDueKg = hasCrop ? entries.cropKg * cropRate : 0.0;
    final cropDueMoney = hasCrop && entries.cropPricePerKg > 0
        ? _ceilToPound(entries.cropKg * entries.cropPricePerKg * cropRate)
        : 0.0;

    final total = wealthDue + cropDueMoney;

    return ZakatResultEntity(
      goldValue: goldValue,
      silverValue: silverValue,
      assets: assets,
      netWealth: netWealth,
      nisabValue: nisabValue,
      wealthDue: wealthDue,
      cropDueKg: cropDueKg,
      cropDueMoney: cropDueMoney,
      total: total,
      isBelowNisab: isBelowNisab,
      isNisabMissing: isNisabMissing,
      isDebtExceedsWealth: isDebtExceedsWealth,
      isCropBelowNisab: isCropBelowNisab,
      isCropPriceMissing: isCropPriceMissing,
    );
  }

  // Calculates nisab value
  double? _nisabValue({
    required ZakatEntriesEntity entries,
    required MetalPricesEntity? prices,
  }) {
    if (prices == null) return null;
    return switch (entries.nisabBasis) {
      NisabBasis.gold =>
        prices.gold21PerGram > 0
            ? AppConstants.zakatGoldNisabGrams * prices.gold21PerGram
            : null,
      NisabBasis.silver =>
        prices.silverPerGram > 0
            ? AppConstants.zakatSilverNisabGrams * prices.silverPerGram
            : null,
    };
  }

  // Rounds up to pound
  double _ceilToPound(double value) => value <= 0
      ? 0
      : (value - AppConstants.zakatRoundingEpsilon).ceilToDouble();
}
