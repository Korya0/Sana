import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_card_surface.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_header.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_preset_toolbar_row.dart';
import 'package:skeletonizer/skeletonizer.dart';

class TasbeehInitialSkeleton extends StatelessWidget {
  const TasbeehInitialSkeleton({required this.presets, super.key});

  final List<String> presets;

  @override
  Widget build(BuildContext context) => IgnorePointer(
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
              label: AppStrings.addTasbeeh,
              icon: AppIcons.addCircle,
              onTap: _noop,
            ),
          ),
          AppGap.h(AppSize.p12),
          TasbeehCardSurface(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.tasbeehHint,
                  style: AppTextStyles.font12W500Secondary(context),
                ),
                AppGap.h(AppSize.p12),
                TasbeehPresetToolbarRow(
                  presets: presets,
                  onPresetSelected: _noopSelected,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void _noop() {}

void _noopSelected(String _) {}
