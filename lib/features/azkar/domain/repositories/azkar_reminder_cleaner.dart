import 'package:sana/core/error/result.dart';

abstract interface class AzkarReminderCleaner {
  // Delete by category
  Future<Result<void>> deleteByCategory(String categoryId);
}
