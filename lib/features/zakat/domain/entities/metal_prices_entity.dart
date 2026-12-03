import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';

class MetalPricesEntity {
  // Creates entity
  const MetalPricesEntity({
    required this.gold24PerGram,
    required this.gold21PerGram,
    required this.gold18PerGram,
    required this.silverPerGram,
    required this.updatedAt,
    required this.source,
  });

  final double gold24PerGram;
  final double gold21PerGram;
  final double gold18PerGram;
  final double silverPerGram;
  final DateTime updatedAt;
  final MetalPriceSource source;

  // Price for karat
  double priceFor(GoldKarat karat) => switch (karat) {
    GoldKarat.k24 => gold24PerGram,
    GoldKarat.k21 => gold21PerGram,
    GoldKarat.k18 => gold18PerGram,
  };

  // Checks positive prices
  bool get hasPositivePrices =>
      gold24PerGram > 0 &&
      gold21PerGram > 0 &&
      gold18PerGram > 0 &&
      silverPerGram > 0;

  // Checks age
  bool isOlderThan(Duration maxAge, DateTime now) =>
      now.difference(updatedAt) >= maxAge;

  // Copies entity
  MetalPricesEntity copyWith({
    double? gold24PerGram,
    double? gold21PerGram,
    double? gold18PerGram,
    double? silverPerGram,
    DateTime? updatedAt,
    MetalPriceSource? source,
  }) => MetalPricesEntity(
    gold24PerGram: gold24PerGram ?? this.gold24PerGram,
    gold21PerGram: gold21PerGram ?? this.gold21PerGram,
    gold18PerGram: gold18PerGram ?? this.gold18PerGram,
    silverPerGram: silverPerGram ?? this.silverPerGram,
    updatedAt: updatedAt ?? this.updatedAt,
    source: source ?? this.source,
  );

  // Compares entities
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MetalPricesEntity &&
          gold24PerGram == other.gold24PerGram &&
          gold21PerGram == other.gold21PerGram &&
          gold18PerGram == other.gold18PerGram &&
          silverPerGram == other.silverPerGram &&
          updatedAt == other.updatedAt &&
          source == other.source;

  // Hashes entity
  @override
  int get hashCode => Object.hash(
    gold24PerGram,
    gold21PerGram,
    gold18PerGram,
    silverPerGram,
    updatedAt,
    source,
  );
}
