import 'package:sana/features/zakat/data/models/metal_prices_model.dart';

/// Remote data source for metal prices.
abstract interface class MetalPriceRemoteDataSource {
  // Fetches prices
  Future<MetalPricesModel> fetchPrices();
}
