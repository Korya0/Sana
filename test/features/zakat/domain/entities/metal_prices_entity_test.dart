import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/enums/gold_karat.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';

void main() {
  group('MetalPricesEntity', () {
    MetalPricesEntity entity({
      double gold24 = 8000,
      double gold21 = 7000,
      double gold18 = 6000,
      double silver = 100,
      DateTime? updatedAt,
    }) => MetalPricesEntity(
      gold24PerGram: gold24,
      gold21PerGram: gold21,
      gold18PerGram: gold18,
      silverPerGram: silver,
      updatedAt: updatedAt ?? DateTime(2026, 12, 1),
      source: MetalPriceSource.live,
    );

    test('priceFor all karats', () {
      final prices = entity();

      expect(prices.priceFor(GoldKarat.k24), 8000);
      expect(prices.priceFor(GoldKarat.k21), 7000);
      expect(prices.priceFor(GoldKarat.k18), 6000);
    });

    test('hasPositivePrices with a zero', () {
      expect(entity().hasPositivePrices, isTrue);
      expect(entity(gold24: 0).hasPositivePrices, isFalse);
      expect(entity(gold21: 0).hasPositivePrices, isFalse);
      expect(entity(gold18: 0).hasPositivePrices, isFalse);
      expect(entity(silver: 0).hasPositivePrices, isFalse);
    });

    test('isOlderThan exactly 7 days / 6 days 23h / future date', () {
      final updatedAt = DateTime(2026, 12, 1, 12);
      final prices = entity(updatedAt: updatedAt);
      const maxAge = Duration(days: 7);

      expect(
        prices.isOlderThan(maxAge, updatedAt.add(const Duration(days: 7))),
        isTrue,
      );
      expect(
        prices.isOlderThan(
          maxAge,
          updatedAt.add(const Duration(days: 6, hours: 23)),
        ),
        isFalse,
      );
      expect(
        prices.isOlderThan(maxAge, updatedAt.subtract(const Duration(days: 1))),
        isFalse,
      );
    });
  });
}
