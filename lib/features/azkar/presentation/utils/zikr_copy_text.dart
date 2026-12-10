import 'package:sana/core/constants/app_strings.dart';

// Builds the share text copied from a zikr card
String buildZikrCopyText({
  required String categoryTitle,
  required String zikrText,
  String? description,
}) {
  final trimmedDescription = description?.trim();
  final sections = [
    '«$categoryTitle»',
    '«$zikrText»',
    if (trimmedDescription != null && trimmedDescription.isNotEmpty)
      '«${AppStrings.zikrVirtue}: $trimmedDescription»',
  ];
  return sections.join('\n\n');
}
