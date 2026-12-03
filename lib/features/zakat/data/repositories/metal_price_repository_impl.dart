import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/data/data_sources/metal_price_remote_data_source.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/repositories/metal_price_repository.dart';

/// Repository implementation for metal price fetching.
class MetalPriceRepositoryImpl implements MetalPriceRepository {
  // Creates repository
  MetalPriceRepositoryImpl(this._remote, this._logger);

  final MetalPriceRemoteDataSource _remote;
  final AppLogger _logger;

  // Fetches prices
  @override
  Future<Result<MetalPricesEntity>> fetchPrices() async {
    try {
      final prices = await _remote.fetchPrices();
      return Result.success(prices);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MetalPriceRepository: fetchPrices failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        NetworkFailure(message: AppStrings.zakatPriceFetchError),
      );
    }
  }
}
