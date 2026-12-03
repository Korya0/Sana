import 'package:sana/core/error/result.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/repositories/metal_price_repository.dart';

class FetchMetalPricesUseCase {
  // Creates use case
  const FetchMetalPricesUseCase(this._repository);

  final MetalPriceRepository _repository;

  // Runs use case
  Future<Result<MetalPricesEntity>> call() => _repository.fetchPrices();
}
