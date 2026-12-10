import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';

class MaktabaRemoteDataSourceImpl implements MaktabaRemoteDataSource {
  MaktabaRemoteDataSourceImpl({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  @override
  Future<String> fetchText(String url, {required bool useJsDelivr}) async {
    final target = useJsDelivr ? MaktabaConstants.mirrorUrl(url) : url;
    final response = await _dio.get<List<int>>(
      target,
      options: _options(const <String, String>{}),
    );
    final statusCode = response.statusCode ?? 0;
    if (statusCode != 200) throw MaktabaDownloadException(statusCode);
    return utf8.decode(response.data ?? const <int>[]);
  }

  @override
  Future<MaktabaTextChunk> fetchChunk(
    String url, {
    required int start,
    required int end,
    required bool useJsDelivr,
  }) async {
    final target = useJsDelivr ? MaktabaConstants.mirrorUrl(url) : url;
    final response = await _dio.get<List<int>>(
      target,
      options: _options(<String, String>{'Range': 'bytes=$start-$end'}),
    );
    final statusCode = response.statusCode ?? 0;
    final bytes = response.data ?? const <int>[];

    // Some mirrors ignore Range and answer 200 with the whole file. That is
    // still a usable answer, just not a partial one.
    if (statusCode == 200) {
      return MaktabaTextChunk(
        bytes: bytes,
        totalBytes: bytes.length,
        partial: false,
      );
    }
    if (statusCode != 206) {
      throw MaktabaDownloadException(statusCode);
    }
    return MaktabaTextChunk(
      bytes: bytes,
      totalBytes: _totalBytes(response.headers.value('content-range')),
      partial: true,
    );
  }

  Options _options(Map<String, String> headers) => Options(
    headers: <String, String>{
      'User-Agent': MaktabaConstants.userAgent,
      ...headers,
    },
    responseType: ResponseType.bytes,
    sendTimeout: MaktabaConstants.downloadTimeout,
    receiveTimeout: MaktabaConstants.downloadTimeout,
    validateStatus: (_) => true,
  );

  // "bytes 0-524287/1234567" -> 1234567
  int? _totalBytes(String? contentRange) {
    if (contentRange == null) return null;
    final match = RegExp(
      r'bytes\s+\d+-\d+/(\d+)|\*/(\d+)',
    ).firstMatch(contentRange);
    if (match == null) return null;
    return int.tryParse(match.group(1) ?? match.group(2) ?? '');
  }
}
