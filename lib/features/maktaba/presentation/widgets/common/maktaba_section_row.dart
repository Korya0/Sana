import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_section_entry.dart';

class MaktabaSectionRow extends StatelessWidget {
  const MaktabaSectionRow({
    required this.entry,
    required this.isSelected,
    super.key,
  });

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
              textAlign: entry.isLatin ? TextAlign.start : null,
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
