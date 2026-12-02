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
    return utf8.decode(response.bodyBytes);
  }
}
