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
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_sort.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_sheet_scaffold.dart';

class MaktabaSortSheet extends StatelessWidget {
  const MaktabaSortSheet({required this.selected, super.key});

  final MaktabaBookSort selected;

  @override
  Widget build(BuildContext context) => MaktabaSheetScaffold(
    title: AppStrings.maktabaSort,
    onDismiss: () => context.pop(),
    children: [
      for (final sort in MaktabaBookSort.values)
        _SortRow(sort: sort, isSelected: sort == selected),
    ],
  );
}

class _SortRow extends StatelessWidget {
  const _SortRow({required this.sort, required this.isSelected});

  final MaktabaBookSort sort;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final label = switch (sort) {
      MaktabaBookSort.original => AppStrings.maktabaSortOriginal,
      MaktabaBookSort.title => AppStrings.maktabaSortByTitle,
      MaktabaBookSort.authorDeath => AppStrings.maktabaSortByDeath,
    };
    return AppPressable(
      onPressed: () => context.pop(sort),
      semanticLabel: label,
      excludeChildSemantics: true,
      child: SizedBox(
        height: AppSize.h48,
        child: Row(
          children: [
            // Sort icon
            Icon(
              AppIcons.maktabaSort,
              size: AppSize.icon20,
              color: context.color.iconNeutral,
            ),
            AppGap.w(AppSize.p8),

            // Label
            Expanded(
              child: Text(
                label,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font13W700Primary(context),
              ),
            ),

            // Selection
            if (isSelected)
              Icon(
                AppIcons.checkCircle,
                size: AppSize.icon20,
                color: context.color.primary,
              ),
          ],
        ),
      ),
    );
  }
}
