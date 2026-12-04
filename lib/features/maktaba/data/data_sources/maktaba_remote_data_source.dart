abstract interface class MaktabaRemoteDataSource {
  // Downloads raw text, optionally through the jsDelivr mirror
  Future<String> fetchText(String url, {required bool useJsDelivr});

  // Downloads one byte range of a large text. [partial] is false when the
  // server ignored the Range header and returned the whole file instead.
  Future<MaktabaTextChunk> fetchChunk(
    String url, {
    required int start,
    required int end,
    required bool useJsDelivr,
  });
}

class MaktabaTextChunk {
  const MaktabaTextChunk({
    required this.bytes,
    required this.totalBytes,
    required this.partial,
  });

  final List<int> bytes;
  final int? totalBytes;
  final bool partial;
}

class MaktabaDownloadException implements Exception {
  const MaktabaDownloadException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'Maktaba download failed with status $statusCode';
}
