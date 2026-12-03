import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/data/data_sources/metal_price_remote_data_source.dart';
import 'package:sana/features/zakat/data/models/metal_prices_model.dart';
import 'package:sana/features/zakat/data/repositories/metal_price_repository_impl.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';

void main() {
  group('MetalPriceRepositoryImpl', () {
    test('returns prices on success', () async {
      final model = MetalPricesModel(
        gold24PerGram: 8000,
        gold21PerGram: 7000,
        gold18PerGram: 6000,
        silverPerGram: 100,
        updatedAt: DateTime(2026, 12, 1),
        source: MetalPriceSource.live,
      );
      final remote = _FakeRemoteDataSource(result: model);
      final repository = MetalPriceRepositoryImpl(
        remote,
        const _SilentLogger(),
      );

      final result = await repository.fetchPrices();

      final success = result as Success<MetalPricesEntity>;
      expect(success.data, model);
      expect(remote.callCount, 1);
    });

    test('maps exception to NetworkFailure with one call', () async {
      final remote = _FakeRemoteDataSource(throwError: true);
      final repository = MetalPriceRepositoryImpl(
        remote,
        const _SilentLogger(),
      );

      final result = await repository.fetchPrices();

      final failure = result as FailureResult<MetalPricesEntity>;
      expect(failure.failure, isA<NetworkFailure>());
      expect(failure.failure.message, AppStrings.zakatPriceFetchError);
      expect(remote.callCount, 1);
    });
  });
}

class _FakeRemoteDataSource implements MetalPriceRemoteDataSource {
  _FakeRemoteDataSource({this.result, this.throwError = false});

  final MetalPricesModel? result;
  final bool throwError;
  int callCount = 0;

  @override
  Future<MetalPricesModel> fetchPrices() async {
    callCount++;
    if (throwError) throw Exception('network');
    return result!;
  }
}

class _SilentLogger extends AppLogger {
  const _SilentLogger();

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}
