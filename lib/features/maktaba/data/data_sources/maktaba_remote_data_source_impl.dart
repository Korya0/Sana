import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';

class MaktabaRemoteDataSourceImpl implements MaktabaRemoteDataSource {
  MaktabaRemoteDataSourceImpl({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<String> fetchText(String url, {required bool useJsDelivr}) async {
    final response = await _get(url, useJsDelivr: useJsDelivr);
    return utf8.decode(response.bodyBytes);
  }

  @override
  Future<MaktabaTextChunk> fetchChunk(
    String url, {
    required int start,
    required int end,
    required bool useJsDelivr,
  }) async {
    final target = useJsDelivr ? MaktabaConstants.mirrorUrl(url) : url;
    final response = await _client
        .get(
          Uri.parse(target),
          headers: <String, String>{
            'User-Agent': MaktabaConstants.userAgent,
            'Range': 'bytes=$start-$end',
          },
        )
        .timeout(MaktabaConstants.downloadTimeout);

    // Some mirrors ignore Range and answer 200 with the whole file. That is
    // still a usable answer, just not a partial one.
    if (response.statusCode == 200) {
      return MaktabaTextChunk(
        bytes: response.bodyBytes,
        totalBytes: response.bodyBytes.length,
        partial: false,
      );
    }
    if (response.statusCode != 206) {
      throw MaktabaDownloadException(response.statusCode);
    }
    return MaktabaTextChunk(
      bytes: response.bodyBytes,
      totalBytes: _totalBytes(response.headers['content-range']),
      partial: true,
    );
  }

  Future<http.Response> _get(String url, {required bool useJsDelivr}) async {
    final target = useJsDelivr ? MaktabaConstants.mirrorUrl(url) : url;
    final response = await _client
        .get(
          Uri.parse(target),
          headers: const {'User-Agent': MaktabaConstants.userAgent},
        )
        .timeout(MaktabaConstants.downloadTimeout);
    if (response.statusCode != 200) {
      throw MaktabaDownloadException(response.statusCode);
    }
    return response;
  }

  // "bytes 0-524287/1234567" -> 1234567
  int? _totalBytes(String? contentRange) {
    if (contentRange == null) return null;
    final match = RegExp(r'bytes\s+\d+-\d+/(\d+)|\*/(\d+)')
        .firstMatch(contentRange);
    if (match == null) return null;
    return int.tryParse(match.group(1) ?? match.group(2) ?? '');
  }
}
