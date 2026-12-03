import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';

/// Model for metal prices persistence and API mapping.
class MetalPricesModel extends MetalPricesEntity {
  // Creates model
  const MetalPricesModel({
    required super.gold24PerGram,
    required super.gold21PerGram,
    required super.gold18PerGram,
    required super.silverPerGram,
    required super.updatedAt,
    required super.source,
  });

  // Maps json
  factory MetalPricesModel.fromJson(Map<String, dynamic> json) {
    return MetalPricesModel(
      gold24PerGram: _readNonNegative(json[ZakatConstants.gold24Key]),
      gold21PerGram: _readNonNegative(json[ZakatConstants.gold21Key]),
      gold18PerGram: _readNonNegative(json[ZakatConstants.gold18Key]),
      silverPerGram: _readNonNegative(json[ZakatConstants.silverPriceKey]),
      updatedAt: _readDate(json[ZakatConstants.updatedAtKey]),
      source: ZakatConstants.priceSourceFromWire(
        json[ZakatConstants.sourceKey] as String?,
      ),
    );
  }

  // Maps entity
  factory MetalPricesModel.fromEntity(MetalPricesEntity entity) =>
      MetalPricesModel(
        gold24PerGram: entity.gold24PerGram,
        gold21PerGram: entity.gold21PerGram,
        gold18PerGram: entity.gold18PerGram,
        silverPerGram: entity.silverPerGram,
        updatedAt: entity.updatedAt,
        source: entity.source,
      );

  // Maps json
  Map<String, dynamic> toJson() => {
    ZakatConstants.gold24Key: gold24PerGram,
    ZakatConstants.gold21Key: gold21PerGram,
    ZakatConstants.gold18Key: gold18PerGram,
    ZakatConstants.silverPriceKey: silverPerGram,
    ZakatConstants.updatedAtKey: updatedAt.toIso8601String(),
    ZakatConstants.sourceKey: ZakatConstants.priceSourceToWire(source),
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

  static DateTime _readDate(Object? raw) => switch (raw) {
    final String value =>
      DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0),
    final int value => DateTime.fromMillisecondsSinceEpoch(value),
    final num value => DateTime.fromMillisecondsSinceEpoch(value.toInt()),
    _ => DateTime.fromMillisecondsSinceEpoch(0),
  };
}
