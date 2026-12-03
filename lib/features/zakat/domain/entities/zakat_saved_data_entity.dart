import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';

class ZakatSavedDataEntity {
  // Creates entity
  const ZakatSavedDataEntity({required this.entries, this.prices});

  final ZakatEntriesEntity entries;
  final MetalPricesEntity? prices;

  // Compares entities
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZakatSavedDataEntity &&
          entries == other.entries &&
          prices == other.prices;

  // Hashes entity
  @override
  int get hashCode => Object.hash(entries, prices);
}
