import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/services/clipboard/clipboard_copy.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/dividers/app_divider.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/domain/extensions/zikr_list_extensions.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/azkar_state.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/zikr_progress.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_state.dart';
import 'package:sana/features/azkar/presentation/cubits/common/counter_increment_result.dart';
import 'package:sana/features/azkar/presentation/utils/haptic_feedback.dart';
import 'package:sana/features/azkar/presentation/widgets/common/zikr_badge.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_action_chip.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_actions_row.dart';

class ZikrItemCard extends StatelessWidget {
  const ZikrItemCard({
    required this.zikr,
    required this.categoryTitle,
    super.key,
  });

  final ZikrEntity zikr;
  final String categoryTitle;

  void _handlePress(BuildContext context) {
    final result = context.read<AzkarCubit>().incrementZikr(zikr.id);
    if (result is CounterIgnored) return;

    playIncrementHapticFeedback(context, result);
  }

  void _handleDecrement(BuildContext context) {
    final changed = context.read<AzkarCubit>().decrementZikr(zikr.id);
    if (changed) playDecrementHapticFeedback(context);
  }

  void _handleReset(BuildContext context) {
    context.read<AzkarCubit>().resetCounter(zikr.id);
  }

  Future<void> _copyZikrText(
    BuildContext context,
    ZikrEntity currentZikr,
  ) async {
    final text = AppStrings.zikrCopyText(
      categoryTitle: categoryTitle,
      zikrText: currentZikr.text,
      description: currentZikr.description,
    );
    await copyText(context, text, errorMessage: AppStrings.zikrCopyError);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<AzkarCubit, AzkarState>(
    buildWhen: (previous, current) {
      if (previous is AzkarLoaded && current is AzkarLoaded) {
        return (previous.counters[zikr.id] ?? 0) !=
                (current.counters[zikr.id] ?? 0) ||
            previous.azkar != current.azkar;
      }
      return previous.runtimeType != current.runtimeType;
    },
    builder: (context, state) {
      if (state is! AzkarLoaded) return const SizedBox.shrink();

      final currentZikr = state.azkar.byId(zikr.id) ?? zikr;
      final progress = state.getProgressFor(zikr.id);

      return BlocBuilder<AzkarTasbeehSettingsCubit, AzkarTasbeehSettingsState>(
        builder: (context, settingsState) => ZikrItemCardContent(
          zikr: currentZikr,
          progress: progress,
          fontSize: settingsState.settingsOrDefault.fontSize,
          onTap: progress.isCompleted ? null : () => _handlePress(context),
          onLongPress: progress.isCompleted
              ? null
              : () => _handlePress(context),
          onDecrement: () => _handleDecrement(context),
          onReset: () => _handleReset(context),
          onCopyTap: () => unawaited(_copyZikrText(context, currentZikr)),
        ),
      );
    },
  );
}

class ZikrItemCardContent extends StatelessWidget {
  const ZikrItemCardContent({
    required this.zikr,
    required this.progress,
    required this.fontSize,
    super.key,
    this.onTap,
    this.onLongPress,
    this.onDecrement,
    this.onReset,
    this.onCopyTap,
  });

  final ZikrEntity zikr;
  final ZikrProgress progress;
  final double fontSize;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onDecrement;
  final VoidCallback? onReset;
  final VoidCallback? onCopyTap;

  @override
  Widget build(BuildContext context) {
    final virtue = zikr.description?.trim();
    final maxTextWidth =
        (MediaQuery.sizeOf(context).width -
                AppSize.shp.horizontal -
                AppSize.p16 * AppConstants.boxBorderSides -
                AppSize.p8 * AppConstants.boxBorderSides)
            .clamp(0.0, double.infinity)
            .toDouble();

    return Column(
      children: [
        // Zikr card
        Expanded(
          child: RepaintBoundary(
            child: AppSectionCard(
              padding: EdgeInsets.all(AppSize.p16),
              child: Stack(
                children: [
                  // Copy action
                  Positioned(
                    top: AppSize.p8,
                    right: AppSize.p8,
                    child: ZikrActionChip(
                      icon: AppIcons.copy,
                      label: AppStrings.copyZikrText,
                      onPressed: onCopyTap,
                    ),
                  ),
                  // Custom zikr badge
                  if (zikr.canBeDeleted)
                    PositionedDirectional(
                      top: AppSize.p8,
                      start: AppSize.p8,
                      child: const ZikrBadge(),
                    ),
                  // Text and virtue
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        top: AppSize.h64,
                        start: AppSize.p8,
                        end: AppSize.p8,
                        bottom: AppSize.p8,
                      ),
                      child: Center(
                        child: LayoutBuilder(
                          builder: (context, constraints) => SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: maxTextWidth,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        zikr.text,
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles.fontZW700Primary(
                                          context,
                                          fontSize,
                                        ),
                                      ),
                                      if (virtue != null &&
                                          virtue.isNotEmpty) ...[
                                        AppGap.h(AppSize.p24),
                                        const AppDivider(),
                                        AppGap.h(AppSize.p12),
                                        Text(
                                          AppStrings.zikrVirtue,
                                          textAlign: TextAlign.start,
                                          style: AppTextStyles.font14W700Brand(
                                            context,
                                          ),
                                        ),
                                        AppGap.h(AppSize.p4),
                                        Text(
                                          virtue,
                                          textAlign: TextAlign.start,
                                          style:
                                              AppTextStyles.font14W500Secondary(
                                                context,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AppGap.h(AppSize.p8),
        ZikrActionsRow(
          zikrText: zikr.text,
          progress: progress,
          onCountTap: onTap,
          onCountLongPress: onLongPress,
          onDecrement: onDecrement,
          onReset: onReset,
        ),
      ],
    );
  }
}
