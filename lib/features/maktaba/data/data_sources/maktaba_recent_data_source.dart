/// Stores the ids of the books the user opened, newest first.
abstract interface class MaktabaRecentDataSource {
  // Reads the stored ids as a fresh mutable list
  List<String> readIds();

  // Persists the whole id list
  Future<void> writeIds(List<String> ids);
}
