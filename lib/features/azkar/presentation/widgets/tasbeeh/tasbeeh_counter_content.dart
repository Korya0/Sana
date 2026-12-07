import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/azkar/domain/entities/tasbeeh_item_entity.dart';
import 'package:sana/features/azkar/presentation/cubits/common/counter_increment_result.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_state.dart';
import 'package:sana/features/azkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/azkar/presentation/widgets/common/tasbeeh_counter_widgets.dart';
import 'package:sana/features/azkar/presentation/utils/haptic_feedback.dart';
import 'package:sana/features/azkar/presentation/widgets/common/reading_text_content.dart';
import 'package:sana/core/constants/app_durations.dart';

class TasbeehCounterContent extends StatelessWidget {
  const TasbeehCounterContent({required this.item, super.key});

  // Past this scale the four-digit value would overflow the h200 counter ring.
  static const double _compactNumberScaleThreshold =
      AppConstants.compactNumberScaleThreshold;

  final TasbeehItemEntity item;

  Future<void> _handlePress(BuildContext context) async {
    final result = await context.read<TasbeehCubit>().increment(item.id);
    if (result is CounterIgnored || !context.mounted) return;

    playIncrementHapticFeedback(context, result);
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<AzkarTasbeehSettingsCubit, AzkarTasbeehSettingsState>(
    builder: (context, settingsState) {
      final fontSize = settingsState.settingsOrDefault.fontSize;
      final isCompleted = item.isCompleted;
      final canIncrement =
          item.targetCount != null ||
          item.currentCount < AppConstants.tasbeehMaxCount;
      final remaining = item.remaining;

      final counterSize = AppSize.h200;
      final textCounterGap = AppSize.p16;

      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            fit: FlexFit.loose,
            child: SingleChildScrollView(
              child: ReadingTextContent(
                text: item.text,
                fontSize: fontSize,
              ),
            ),
          ),
          AppGap.h(textCounterGap),
          Center(
            child: AnimatedOpacity(
              duration: AppDurations.ms400,
              opacity: isCompleted
                  ? AppConstants.opacityMuted
                  : AppConstants.opacityFull,
              child: AnimatedScale(
                duration: AppDurations.ms400,
                scale: isCompleted
                    ? AppConstants.scaleCompleted
                    : AppConstants.scaleNormal,
                child: AppPressable(
                  onPressed: !canIncrement
                      ? null
                      : () => unawaited(_handlePress(context)),
                  onLongPress: !canIncrement
                      ? null
                      : () => unawaited(_handlePress(context)),
                  tapCooldown: AppDurations.ms120,
                  semanticButton: canIncrement,
                  semanticLabel: AppStrings.remainingCounterLabel,
                  semanticValue: isCompleted
                      ? AppStrings.completed
                      : '$remaining',
                  excludeChildSemantics: true,
                  disabledOpacity: AppConstants.opacityFull,
                  fadeOpacity: AppConstants.opacityFull,
                  child: TasbeehCounter(
                    currentCount: item.currentCount,
                    targetCount: item.targetCount,
                    dimension: counterSize,
                    strokeWidth: AppSize.progressStrokeWidthLarge,
                    numberStyle:
                        MediaQuery.textScalerOf(context).scale(1) >
                            _compactNumberScaleThreshold
                        ? AppTextStyles.font20W700Brand(context)
                        : AppTextStyles.font48W700Brand(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
