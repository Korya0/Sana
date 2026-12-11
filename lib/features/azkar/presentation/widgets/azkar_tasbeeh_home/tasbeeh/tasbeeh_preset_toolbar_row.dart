import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_action_toolbar_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';

class TasbeehPresetToolbarRow extends StatelessWidget {
  const TasbeehPresetToolbarRow({
    required this.presets,
    required this.onPresetSelected,
    super.key,
    this.entry,
  });

  final List<String> presets;
  final ValueChanged<String> onPresetSelected;
  final Animation<double>? entry;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSize.r12);
    return Container(
      height: AppSize.h56,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: context.color.dividerColor,
          width: AppSize.borderWidth,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Row(
          children: [
            for (var i = 0; i < presets.length; i++) ...[
              if (i > 0)
                const AppActionToolbarDivider(direction: Axis.horizontal),
              Expanded(
                child: _PresetChip(
                  label: presets[i],
                  entry: entry,
                  index: i,
                  onTap: () => onPresetSelected(presets[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.index,
    required this.onTap,
    this.entry,
  });

  final String label;
  final int index;
  final VoidCallback onTap;
  final Animation<double>? entry;

  @override
  Widget build(BuildContext context) {
    final chip = AppPressable(
      onPressed: onTap,
      child: SizedBox.expand(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSize.p4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W700Primary(context),
              ),
              AppGap.h(AppSize.p2),
              Text(
                '$tasbeehDotCount',
                style: AppTextStyles.font11W700Primary(context),
              ),
            ],
          ),
        ),
      ),
    );

    if (entry == null) return chip;

    final start =
        (index * AppDurations.ms40.inMilliseconds) /
        AppDurations.ms260.inMilliseconds;
    final interval = Interval(
      start,
      math.min(start + tasbeehChipIntervalSpan, 1.0),
    );
    final animation = CurvedAnimation(parent: entry!, curve: interval);
    // Staggered fade is fine for the chips; the hint above slides only so
    // its secondary text never dips below the 4.5:1 contrast floor.
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Opacity(
        opacity: AppCurves.easeOut.transform(animation.value),
        child: Transform.translate(
          offset: Offset(
            0,
            (1 - animation.value) * tasbeehChipRise,
          ),
          child: child,
        ),
      ),
      child: chip,
    );
  }
}
