import 'package:dio/dio.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/data/data_sources/metal_price_remote_data_source.dart';
import 'package:sana/features/zakat/data/models/metal_prices_model.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';

/// GoldBroker remote data source for metal prices.
class MetalPriceRemoteDataSourceImpl implements MetalPriceRemoteDataSource {
  // Creates data source
  MetalPriceRemoteDataSourceImpl(
    this._dio,
    this._logger, {
    DateTime Function() now = DateTime.now,
  }) : _now = now;

  final Dio _dio;
  final AppLogger _logger;
  final DateTime Function() _now;

  // Fetches prices
  @override
  Future<MetalPricesModel> fetchPrices() async {
    final responses = await Future.wait<Response<dynamic>>([
      _fetchMetal(ZakatConstants.goldMetal),
      _fetchMetal(ZakatConstants.silverMetal),
    ]);

    final goldValue = _readOunceValue(responses[0].data);
    final silverValue = _readOunceValue(responses[1].data);

    final gold24PerGram = goldValue / ZakatConstants.gramsPerTroyOunce;
    final gold21PerGram = gold24PerGram * 21 / 24;
    final gold18PerGram = gold24PerGram * 18 / 24;
    final silverPerGram = silverValue / ZakatConstants.gramsPerTroyOunce;

    final model = MetalPricesModel(
      gold24PerGram: gold24PerGram,
      gold21PerGram: gold21PerGram,
      gold18PerGram: gold18PerGram,
      silverPerGram: silverPerGram,
      updatedAt: _now(),
      source: MetalPriceSource.live,
    );

    _logger.info(
      'MetalPriceRemoteDataSource: fetched gold24=$gold24PerGram silver=$silverPerGram',
    );
    return model;
  }

  Future<Response<dynamic>> _fetchMetal(String metal) {
    return _dio.get<dynamic>(
      '${ZakatConstants.goldBrokerBaseUrl}${ZakatConstants.spotPricePath}',
      queryParameters: <String, dynamic>{
        ZakatConstants.metalQuery: metal,
        ZakatConstants.currencyQuery: ZakatConstants.egpCurrency,
      },
    );
  }

  double _readOunceValue(dynamic data) {
    if (data is! Map) {
      throw const FormatException('Metal price response must be a JSON object');
    }
    final map = Map<String, dynamic>.from(data);
    final rawValue = map[ZakatConstants.apiValueKey];
    if (rawValue is! num || rawValue <= 0) {
      throw const FormatException(
        'Metal price value must be a positive number',
      );
    }
    return rawValue.toDouble();
  }
}
