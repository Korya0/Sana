import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/data/models/metal_prices_model.dart';
import 'package:sana/features/zakat/data/models/zakat_entries_model.dart';
import 'package:sana/features/zakat/data/models/zakat_saved_data_model.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';

void main() {
  group('ZakatSavedDataModel', () {
    final prices = MetalPricesModel(
      gold24PerGram: 8000,
      gold21PerGram: 7000,
      gold18PerGram: 6000,
      silverPerGram: 100,
      updatedAt: DateTime(2026, 12, 1),
      source: MetalPriceSource.live,
    );

    test('round-trips with prices', () {
      final model = ZakatSavedDataModel(
        entries: const ZakatEntriesModel(cash: 10),
        prices: prices,
      );

      final decoded = ZakatSavedDataModel.fromJson(model.toJson());

      expect(decoded.entries.cash, 10);
      expect(decoded.prices?.gold24PerGram, 8000);
      expect(decoded.prices?.source, MetalPriceSource.live);
    });

    test('round-trips without prices', () {
      const model = ZakatSavedDataModel(entries: ZakatEntriesModel(cash: 5));

      final decoded = ZakatSavedDataModel.fromJson(model.toJson());

      expect(decoded.entries.cash, 5);
      expect(decoded.prices, isNull);
    });

    test('handles missing entries and writes version', () {
      final model = ZakatSavedDataModel.fromJson(const <String, dynamic>{});
      final json = model.toJson();

      expect(model.entries.cash, 0);
      expect(json[ZakatConstants.versionKey], ZakatConstants.schemaVersion);
      expect(json[ZakatConstants.entriesKey], isA<Map<String, dynamic>>());
    });
  });
}
