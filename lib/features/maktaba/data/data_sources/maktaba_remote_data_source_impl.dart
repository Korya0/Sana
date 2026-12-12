import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';

class MaktabaRemoteDataSourceImpl implements MaktabaRemoteDataSource {
  const MaktabaRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<String> fetchText(
    String url, {
    required bool useJsDelivr,
    CancelToken? cancelToken,
  }) async {
    final target = useJsDelivr ? MaktabaConstants.mirrorUrl(url) : url;
    final response = await _dio.get<List<int>>(
      target,
      cancelToken: cancelToken,
      options: Options(
        // Browsers refuse to let script set User-Agent, so it is only sent on
        // the platforms that allow it.
        headers: kIsWeb
            ? null
            : <String, String>{'User-Agent': MaktabaConstants.userAgent},
        responseType: ResponseType.bytes,
        receiveTimeout: MaktabaConstants.requestTimeout,
        validateStatus: (_) => true,
      ),
    );
    final statusCode = response.statusCode ?? 0;
    if (statusCode != 200) throw MaktabaFetchException(statusCode);
    return utf8.decode(response.data ?? const <int>[]);
  }
}
