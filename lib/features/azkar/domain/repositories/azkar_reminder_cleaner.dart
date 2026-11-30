abstract interface class AzkarReminderCleaner {
  // Delete by category
  Future<void> deleteByCategory(String categoryId);
}
