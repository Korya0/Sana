import 'package:dio/dio.dart';

abstract interface class MaktabaRemoteDataSource {
  // Downloads a text, optionally through the jsDelivr mirror. The token lets a
  // closing reader cancel the request it started.
  Future<String> fetchText(
    String url, {
    required bool useJsDelivr,
    CancelToken? cancelToken,
  });
}

class MaktabaFetchException implements Exception {
  const MaktabaFetchException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'Maktaba fetch failed with status $statusCode';
}
