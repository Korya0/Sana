import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_sheet_scaffold.dart';

/// One selectable chapter or hadith section.
class MaktabaSectionEntry {
  const MaktabaSectionEntry({
    required this.title,
    this.name,
    this.number,
    this.isLatin = false,
  });

  final String title;

  /// OpenITI chapter name; null for the "whole book" entry.
  final String? name;

  /// Hadith section number.
  final int? number;

  /// True when the source title is English and should render left to right.
  final bool isLatin;
}

class MaktabaSectionSheet extends StatelessWidget {
  const MaktabaSectionSheet({
    required this.entries,
    super.key,
    this.selectedName,
    this.selectedNumber,
    this.description,
  });

  final List<MaktabaSectionEntry> entries;
  final String? selectedName;
  final int? selectedNumber;
  final String? description;

  @override
  Widget build(BuildContext context) => MaktabaSheetScaffold(
    title: AppStrings.maktabaSectionsSheetTitle,
    description: description,
    onDismiss: () => context.pop(),
    children: [
      for (final entry in entries)
        _SectionRow(
          entry: entry,
          isSelected: selectedNumber != null
              ? entry.number == selectedNumber
              : entry.name == selectedName,
        ),
    ],
  );
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({required this.entry, required this.isSelected});

  final MaktabaSectionEntry entry;
  final bool isSelected;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: () => context.pop(entry),
    semanticLabel: entry.title,
    excludeChildSemantics: true,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: AppSize.p8),
      child: Row(
        children: [
          // Section number
          if (entry.number != null) ...[
            SizedBox(
              width: AppSize.w24,
              child: Text(
                '${entry.number}',
                textAlign: TextAlign.center,
                maxLines: AppConstants.maxOneLine,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ),
            AppGap.w(AppSize.p8),
          ],

          // Section title
          Expanded(
            child: Text(
              entry.title,
              textDirection: entry.isLatin ? TextDirection.ltr : null,
              textAlign: entry.isLatin ? TextAlign.left : null,
              maxLines: AppConstants.maxTwoLines,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font13W700Primary(context),
            ),
          ),

          // Selection
          if (isSelected) ...[
            AppGap.w(AppSize.p8),
            Icon(
              AppIcons.checkCircle,
              size: AppSize.icon20,
              color: context.color.primary,
            ),
          ],
        ],
      ),
    ),
  );
}
