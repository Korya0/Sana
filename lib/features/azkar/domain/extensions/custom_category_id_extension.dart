/// Prefix marking a user-created (custom) category id.
const String customCategoryIdPrefix = 'custom_';

// Checks a custom category id
extension CustomCategoryIdExtension on String {
  bool get isCustomCategoryId => startsWith(customCategoryIdPrefix);
}
