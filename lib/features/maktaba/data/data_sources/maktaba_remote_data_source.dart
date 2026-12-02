abstract interface class MaktabaRemoteDataSource {
  // Downloads raw text, optionally through the jsDelivr mirror
  Future<String> fetchText(String url, {required bool useJsDelivr});
}

class MaktabaDownloadException implements Exception {
  const MaktabaDownloadException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'Maktaba download failed with status $statusCode';
}
