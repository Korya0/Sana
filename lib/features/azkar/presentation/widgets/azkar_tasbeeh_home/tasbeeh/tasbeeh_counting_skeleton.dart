import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_primary_button.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_card_surface.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_dot_ring.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_header.dart';
import 'package:skeletonizer/skeletonizer.dart';

class TasbeehCountingSkeleton extends StatelessWidget {
  const TasbeehCountingSkeleton({required this.zikr, super.key});

  final String zikr;

  @override
  Widget build(BuildContext context) {
    final size = AppSize.h88;
    return IgnorePointer(
      child: Skeletonizer(
        // Static skeleton under reduce motion
        effect: context.shouldReduceMotion
            ? SolidColorEffect(color: context.color.dividerColor)
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Skeleton.keep(
              child: TasbeehHeader(
                label: AppStrings.tasbeehChange,
                icon: AppIcons.edit,
                onTap: _noop,
              ),
            ),
            AppGap.h(AppSize.p12),
            TasbeehCardSurface(
              child: Row(
                children: [
                  Skeleton.keep(
                    child: SizedBox(
                      width: size,
                      height: size,
                      child: CustomPaint(
                        painter: TasbeehDotRingPainter(
                          filled: 0,
                          filledColor: context.color.primary,
                          trackColor: context.color.trackColor,
                        ),
                      ),
                    ),
                  ),
                  AppGap.w(AppSize.p16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          zikr,
                          maxLines: AppConstants.maxTwoLines,
                          style: AppTextStyles.font16W700Primary(context),
                        ),
                        AppGap.h(AppSize.p12),
                        const AppPrimaryButton(
                          label: AppStrings.continueCounting,
                          isExpanded: true,
                          isCompact: true,
                          onPressed: _noop,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _noop() {}
