import 'package:sana/core/error/result.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';

abstract interface class MetalPriceRepository {
  // Fetches prices
  Future<Result<MetalPricesEntity>> fetchPrices();
}
