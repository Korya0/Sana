class ZakatResultEntity {
  // Creates entity
  const ZakatResultEntity({
    this.goldValue = 0,
    this.silverValue = 0,
    this.assets = 0,
    this.netWealth = 0,
    this.nisabValue,
    this.wealthDue = 0,
    this.cropDueKg = 0,
    this.cropDueMoney = 0,
    this.total = 0,
    this.isBelowNisab = false,
    this.isNisabMissing = false,
    this.isDebtExceedsWealth = false,
    this.isCropBelowNisab = false,
    this.isCropPriceMissing = false,
  });

  final double goldValue;
  final double silverValue;
  final double assets;
  final double netWealth;
  final double? nisabValue;
  final double wealthDue;
  final double cropDueKg;
  final double cropDueMoney;
  final double total;
  final bool isBelowNisab;
  final bool isNisabMissing;
  final bool isDebtExceedsWealth;
  final bool isCropBelowNisab;
  final bool isCropPriceMissing;

  // Shows breakdown
  bool get canShowBreakdown => total > 0;

  // Has due
  bool get hasDue => total > 0;

  // Copies entity
  ZakatResultEntity copyWith({
    double? goldValue,
    double? silverValue,
    double? assets,
    double? netWealth,
    double? Function()? nisabValue,
    double? wealthDue,
    double? cropDueKg,
    double? cropDueMoney,
    double? total,
    bool? isBelowNisab,
    bool? isNisabMissing,
    bool? isDebtExceedsWealth,
    bool? isCropBelowNisab,
    bool? isCropPriceMissing,
  }) => ZakatResultEntity(
    goldValue: goldValue ?? this.goldValue,
    silverValue: silverValue ?? this.silverValue,
    assets: assets ?? this.assets,
    netWealth: netWealth ?? this.netWealth,
    nisabValue: nisabValue != null ? nisabValue() : this.nisabValue,
    wealthDue: wealthDue ?? this.wealthDue,
    cropDueKg: cropDueKg ?? this.cropDueKg,
    cropDueMoney: cropDueMoney ?? this.cropDueMoney,
    total: total ?? this.total,
    isBelowNisab: isBelowNisab ?? this.isBelowNisab,
    isNisabMissing: isNisabMissing ?? this.isNisabMissing,
    isDebtExceedsWealth: isDebtExceedsWealth ?? this.isDebtExceedsWealth,
    isCropBelowNisab: isCropBelowNisab ?? this.isCropBelowNisab,
    isCropPriceMissing: isCropPriceMissing ?? this.isCropPriceMissing,
  );

  // Compares entities
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZakatResultEntity &&
          goldValue == other.goldValue &&
          silverValue == other.silverValue &&
          assets == other.assets &&
          netWealth == other.netWealth &&
          nisabValue == other.nisabValue &&
          wealthDue == other.wealthDue &&
          cropDueKg == other.cropDueKg &&
          cropDueMoney == other.cropDueMoney &&
          total == other.total &&
          isBelowNisab == other.isBelowNisab &&
          isNisabMissing == other.isNisabMissing &&
          isDebtExceedsWealth == other.isDebtExceedsWealth &&
          isCropBelowNisab == other.isCropBelowNisab &&
          isCropPriceMissing == other.isCropPriceMissing;

  // Hashes entity
  @override
  int get hashCode => Object.hash(
    goldValue,
    silverValue,
    assets,
    netWealth,
    nisabValue,
    wealthDue,
    cropDueKg,
    cropDueMoney,
    total,
    isBelowNisab,
    isNisabMissing,
    isDebtExceedsWealth,
    isCropBelowNisab,
    isCropPriceMissing,
  );
}
