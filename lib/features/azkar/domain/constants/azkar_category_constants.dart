import 'package:sana/features/azkar/domain/enums/azkar_category_type.dart';
import 'package:sana/features/azkar/domain/extensions/custom_category_id_extension.dart';

/// Category identity and reminder-eligibility policy owned by the domain.
abstract final class AzkarCategoryConstants {
  AzkarCategoryConstants._();

  /// Maximum number of distinct categories that may carry a reminder.
  static const int maxCategoriesWithReminder = 5;

  /// Built-in categories eligible for a reminder.
  static const Set<AzkarCategoryType> eligibleBuiltInCategoryTypes = {
    AzkarCategoryType.morning,
    AzkarCategoryType.evening,
    AzkarCategoryType.wakingUp,
    AzkarCategoryType.sleep,
  };

  /// Whether [categoryId] may carry a reminder: any custom category, or
  /// one of the eligible built-ins.
  static bool isCategoryEligible(String categoryId) =>
      categoryId.isNotEmpty &&
      (categoryId.isCustomCategoryId ||
          eligibleBuiltInCategoryTypes.any(
            (type) => type.key == categoryId,
          ));
}
