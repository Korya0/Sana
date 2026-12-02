abstract interface class MaktabaDownloadedDataSource {
  // Ids of the books whose text is saved on the device, newest first
  List<String> readIds();

  // Replaces the stored id list
  Future<void> writeIds(List<String> ids);
}
