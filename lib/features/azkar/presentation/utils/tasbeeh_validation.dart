import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';

abstract final class TasbeehValidation {
  // Validates an optional target count before it reaches storage.
  static String? targetError(int? target) {
    if (target == null) return null;
    if (target <= 0) return AppStrings.targetCountGreaterThanZero;
    if (target > tasbeehMaxCount) {
      return AppStrings.tasbeehTargetMaxError(tasbeehMaxCount);
    }
    return null;
  }
}
