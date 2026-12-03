import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/irrigation_type.dart';
import 'package:sana/features/zakat/domain/enums/nisab_basis.dart';

class ZakatEntriesEntity {
  // Creates entity
  const ZakatEntriesEntity({
    this.cash = 0,
    this.goldGrams = 0,
    this.goldKarat = GoldKarat.k21,
    this.goldIsJewelry = false,
    this.includeJewelry = false,
    this.silverGrams = 0,
    this.tradeGoods = 0,
    this.debtsOwedToMe = 0,
    this.debtsIOwe = 0,
    this.cropKg = 0,
    this.cropIrrigation = IrrigationType.rain,
    this.cropPricePerKg = 0,
    this.nisabBasis = NisabBasis.gold,
  });

  final double cash;
  final double goldGrams;
  final GoldKarat goldKarat;
  final bool goldIsJewelry;
  final bool includeJewelry;
  final double silverGrams;
  final double tradeGoods;
  final double debtsOwedToMe;
  final double debtsIOwe;
  final double cropKg;
  final IrrigationType cropIrrigation;
  final double cropPricePerKg;
  final NisabBasis nisabBasis;

  // Counted gold grams
  double get countedGoldGrams =>
      goldIsJewelry && !includeJewelry ? 0 : goldGrams;

  // Checks empty
  bool get isEmpty =>
      cash == 0 &&
      goldGrams == 0 &&
      silverGrams == 0 &&
      tradeGoods == 0 &&
      debtsOwedToMe == 0 &&
      debtsIOwe == 0 &&
      cropKg == 0 &&
      cropPricePerKg == 0;

  // Checks wealth inputs
  bool get hasWealthInputs =>
      cash > 0 ||
      goldGrams > 0 ||
      silverGrams > 0 ||
      tradeGoods > 0 ||
      debtsOwedToMe > 0 ||
      debtsIOwe > 0;

  // Checks crop
  bool get hasCrop => cropKg > 0;

  // Checks gold
  bool get hasGold => goldGrams > 0;

  // Copies entity
  ZakatEntriesEntity copyWith({
    double? cash,
    double? goldGrams,
    GoldKarat? goldKarat,
    bool? goldIsJewelry,
    bool? includeJewelry,
    double? silverGrams,
    double? tradeGoods,
    double? debtsOwedToMe,
    double? debtsIOwe,
    double? cropKg,
    IrrigationType? cropIrrigation,
    double? cropPricePerKg,
    NisabBasis? nisabBasis,
  }) => ZakatEntriesEntity(
    cash: cash ?? this.cash,
    goldGrams: goldGrams ?? this.goldGrams,
    goldKarat: goldKarat ?? this.goldKarat,
    goldIsJewelry: goldIsJewelry ?? this.goldIsJewelry,
    includeJewelry: includeJewelry ?? this.includeJewelry,
    silverGrams: silverGrams ?? this.silverGrams,
    tradeGoods: tradeGoods ?? this.tradeGoods,
    debtsOwedToMe: debtsOwedToMe ?? this.debtsOwedToMe,
    debtsIOwe: debtsIOwe ?? this.debtsIOwe,
    cropKg: cropKg ?? this.cropKg,
    cropIrrigation: cropIrrigation ?? this.cropIrrigation,
    cropPricePerKg: cropPricePerKg ?? this.cropPricePerKg,
    nisabBasis: nisabBasis ?? this.nisabBasis,
  );

  // Compares entities
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZakatEntriesEntity &&
          cash == other.cash &&
          goldGrams == other.goldGrams &&
          goldKarat == other.goldKarat &&
          goldIsJewelry == other.goldIsJewelry &&
          includeJewelry == other.includeJewelry &&
          silverGrams == other.silverGrams &&
          tradeGoods == other.tradeGoods &&
          debtsOwedToMe == other.debtsOwedToMe &&
          debtsIOwe == other.debtsIOwe &&
          cropKg == other.cropKg &&
          cropIrrigation == other.cropIrrigation &&
          cropPricePerKg == other.cropPricePerKg &&
          nisabBasis == other.nisabBasis;

  // Hashes entity
  @override
  int get hashCode => Object.hash(
    cash,
    goldGrams,
    goldKarat,
    goldIsJewelry,
    includeJewelry,
    silverGrams,
    tradeGoods,
    debtsOwedToMe,
    debtsIOwe,
    cropKg,
    cropIrrigation,
    cropPricePerKg,
    nisabBasis,
  );
}
