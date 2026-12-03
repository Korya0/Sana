import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/data/models/metal_prices_model.dart';
import 'package:sana/features/zakat/data/models/zakat_entries_model.dart';
import 'package:sana/features/zakat/domain/entities/zakat_saved_data_entity.dart';

/// Model for persisted zakat snapshot.
class ZakatSavedDataModel extends ZakatSavedDataEntity {
  // Creates model
  const ZakatSavedDataModel({required super.entries, super.prices});

  // Maps json
  factory ZakatSavedDataModel.fromJson(Map<String, dynamic> json) {
    final rawEntries = json[ZakatConstants.entriesKey];
    final entries = rawEntries is Map<String, dynamic>
        ? ZakatEntriesModel.fromJson(rawEntries)
        : rawEntries is Map
        ? ZakatEntriesModel.fromJson(Map<String, dynamic>.from(rawEntries))
        : ZakatEntriesModel.fromJson(const <String, dynamic>{});

    final rawPrices = json[ZakatConstants.pricesKey];
    final prices = rawPrices is Map<String, dynamic>
        ? MetalPricesModel.fromJson(rawPrices)
        : rawPrices is Map
        ? MetalPricesModel.fromJson(Map<String, dynamic>.from(rawPrices))
        : null;

    return ZakatSavedDataModel(entries: entries, prices: prices);
  }

  // Maps entity
  factory ZakatSavedDataModel.fromEntity(ZakatSavedDataEntity entity) =>
      ZakatSavedDataModel(
        entries: ZakatEntriesModel.fromEntity(entity.entries),
        prices: entity.prices == null
            ? null
            : MetalPricesModel.fromEntity(entity.prices!),
      );

  // Maps json
  Map<String, dynamic> toJson() => {
    ZakatConstants.versionKey: ZakatConstants.schemaVersion,
    ZakatConstants.entriesKey: ZakatEntriesModel.fromEntity(entries).toJson(),
    ZakatConstants.pricesKey: prices == null
        ? null
        : MetalPricesModel.fromEntity(prices!).toJson(),
  };
}
