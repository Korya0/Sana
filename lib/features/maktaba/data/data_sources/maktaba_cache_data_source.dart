abstract interface class MaktabaCacheDataSource {
  // Returns a previously downloaded text, or null
  Future<String?> readText(String url);

  // Stores a downloaded text under its source URL
  Future<void> writeText(String url, String text);

  // Whether a text is stored under its source URL
  Future<bool> hasText(String url);

  // Deletes one stored text, leaving the rest of the cache in place
  Future<void> deleteText(String url);

  // Total size of the stored texts in megabytes
  Future<double> sizeMegabytes();

  // Deletes every stored text
  Future<void> clear();
}
