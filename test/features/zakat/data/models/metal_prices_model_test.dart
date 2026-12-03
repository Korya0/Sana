import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/data/models/metal_prices_model.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';

void main() {
  group('MetalPricesModel', () {
    final updatedAt = DateTime(2026, 12, 1, 12);

    test('round-trips through JSON', () {
      final model = MetalPricesModel(
        gold24PerGram: 8000,
        gold21PerGram: 7000,
        gold18PerGram: 6000,
        silverPerGram: 100,
        updatedAt: updatedAt,
        source: MetalPriceSource.live,
      );

      final decoded = MetalPricesModel.fromJson(model.toJson());

      expect(decoded.gold24PerGram, 8000);
      expect(decoded.gold21PerGram, 7000);
      expect(decoded.gold18PerGram, 6000);
      expect(decoded.silverPerGram, 100);
      expect(decoded.updatedAt, updatedAt);
      expect(decoded.source, MetalPriceSource.live);
    });

    test('uses safe defaults for missing or negative values', () {
      final model = MetalPricesModel.fromJson({
        ZakatConstants.gold24Key: -1,
        ZakatConstants.gold21Key: 'bad',
        ZakatConstants.silverPriceKey: null,
      });

      expect(model.gold24PerGram, 0);
      expect(model.gold21PerGram, 0);
      expect(model.gold18PerGram, 0);
      expect(model.silverPerGram, 0);
    });

    test('parses ISO and millis dates', () {
      final iso = MetalPricesModel.fromJson({
        ZakatConstants.updatedAtKey: updatedAt.toIso8601String(),
      });
      final millis = MetalPricesModel.fromJson({
        ZakatConstants.updatedAtKey: updatedAt.millisecondsSinceEpoch,
      });

      expect(iso.updatedAt, updatedAt);
      expect(millis.updatedAt, updatedAt);
    });

    test('falls back for unknown source and invalid date', () {
      final model = MetalPricesModel.fromJson({
        ZakatConstants.sourceKey: 'unknown',
        ZakatConstants.updatedAtKey: 'not-a-date',
      });

      expect(model.source, MetalPriceSource.live);
      expect(model.updatedAt, DateTime.fromMillisecondsSinceEpoch(0));
    });

    test('fromEntity copies all fields', () {
      final entity = MetalPricesModel(
        gold24PerGram: 1,
        gold21PerGram: 2,
        gold18PerGram: 3,
        silverPerGram: 4,
        updatedAt: updatedAt,
        source: MetalPriceSource.manual,
      );

      final model = MetalPricesModel.fromEntity(entity);

      expect(model, entity);
    });
  });
}
