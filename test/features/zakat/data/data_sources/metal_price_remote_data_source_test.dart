import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/zakat/data/constants/zakat_constants.dart';
import 'package:sana/features/zakat/data/data_sources/metal_price_remote_data_source_impl.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';

void main() {
  late _FakeAdapter adapter;
  late Dio dio;
  late MetalPriceRemoteDataSourceImpl dataSource;
  final now = DateTime(2026, 12, 1, 12);

  setUp(() {
    adapter = _FakeAdapter();
    dio = Dio()..httpClientAdapter = adapter;
    dataSource = MetalPriceRemoteDataSourceImpl(
      dio,
      const _SilentLogger(),
      now: () => now,
    );
  });

  test('fetches and calculates prices', () async {
    adapter.handler = (options) {
      final metal = options.queryParameters[ZakatConstants.metalQuery];
      final value = metal == ZakatConstants.goldMetal ? 31103.4768 : 3110.34768;
      return _jsonResponse(options, {'value': value});
    };

    final result = await dataSource.fetchPrices();

    expect(adapter.requests, hasLength(2));
    expect(result.gold24PerGram, closeTo(1000, 0.0001));
    expect(result.gold21PerGram, closeTo(875, 0.0001));
    expect(result.gold18PerGram, closeTo(750, 0.0001));
    expect(result.silverPerGram, closeTo(100, 0.0001));
    expect(result.source, MetalPriceSource.live);
    expect(result.updatedAt, now);

    final metals = adapter.requests
        .map((r) => r.queryParameters[ZakatConstants.metalQuery])
        .toSet();
    expect(metals, {ZakatConstants.goldMetal, ZakatConstants.silverMetal});
    for (final request in adapter.requests) {
      expect(request.path, contains(ZakatConstants.spotPricePath));
      expect(
        request.queryParameters[ZakatConstants.currencyQuery],
        ZakatConstants.egpCurrency,
      );
    }
  });

  test('throws on 500 response', () async {
    adapter.handler = (options) {
      final metal = options.queryParameters[ZakatConstants.metalQuery];
      if (metal == ZakatConstants.goldMetal) {
        return ResponseBody.fromString('error', 500);
      }
      return _jsonResponse(options, {'value': 100});
    };

    await expectLater(dataSource.fetchPrices(), throwsA(isA<DioException>()));
  });

  test('throws on malformed JSON shape', () async {
    adapter.handler = (options) => _jsonResponse(options, [1, 2, 3]);

    await expectLater(
      dataSource.fetchPrices(),
      throwsA(isA<FormatException>()),
    );
  });

  test('throws on missing or zero value', () async {
    adapter.handler = (options) => _jsonResponse(options, {'value': 0});

    await expectLater(
      dataSource.fetchPrices(),
      throwsA(isA<FormatException>()),
    );
  });
}

ResponseBody _jsonResponse(RequestOptions options, Object data) {
  return ResponseBody.fromString(
    jsonEncode(data),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter();

  late ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

class _SilentLogger extends AppLogger {
  const _SilentLogger();

  @override
  void info(String message) {}

  @override
  void warning(String message) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}
