import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/clipboard/clipboard_copy.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/domain/entities/tasbeeh_item_entity.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_state.dart';
import 'package:sana/features/azkar/presentation/cubits/common/counter_increment_result.dart';
import 'package:sana/features/azkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/azkar/presentation/utils/azkar_destructive_action.dart';
import 'package:sana/features/azkar/presentation/utils/haptic_feedback.dart';
import 'package:sana/features/azkar/presentation/widgets/common/count_adjust_control.dart';
import 'package:sana/features/azkar/presentation/widgets/common/counter_ring.dart';
import 'package:sana/features/azkar/presentation/widgets/common/reading_item_card.dart';
import 'package:sana/features/azkar/presentation/widgets/common/tasbeeh_item_form_bottom_sheet.dart';

class TasbeehItemCard extends StatelessWidget {
  const TasbeehItemCard({required this.item, super.key});

  final TasbeehItemEntity item;

  Future<void> _handleCount(BuildContext context) async {
    final result = await context.read<TasbeehCubit>().increment(item.id);
    if (!context.mounted || result is CounterIgnored) return;
    playIncrementHapticFeedback(context, result);
  }

  Future<void> _handleDecrement(BuildContext context) async {
    final changed = await context.read<TasbeehCubit>().decrement(item.id);
    if (changed && context.mounted) playDecrementHapticFeedback(context);
  }

  Future<void> _handleReset(BuildContext context) async {
    final result = await context.read<TasbeehCubit>().resetCounter(item.id);
    if (!context.mounted) return;
    if (result case FailureResult(:final failure)) {
      AppToast.show(context, failure.message, type: AppToastType.error);
    }
  }

  Future<void> _copyText(BuildContext context) async {
    await copyText(
      context,
      item.text,
      errorMessage: AppStrings.tasbeehCopyError,
    );
  }

  Future<void> _handleEdit(BuildContext context) async {
    final result = await AppBottomSheet.show<({String text, int? targetCount})>(
      context: context,
      child: TasbeehItemFormBottomSheet(initialItem: item),
    );
    if (result == null || !context.mounted) return;
    final save = await context.read<TasbeehCubit>().updateItem(
      id: item.id,
      text: result.text,
      targetCount: () => result.targetCount,
    );
    if (!context.mounted) return;
    if (save case FailureResult(:final failure)) {
      AppToast.show(context, failure.message, type: AppToastType.error);
    }
  }

  Future<void> _handleDelete(BuildContext context) =>
      AzkarDestructiveAction.run(
        context,
        title: AppStrings.deleteTasbeeh,
        message: AppStrings.deleteTasbeehDialogMessage,
        confirmText: AppStrings.delete,
        action: () => context.read<TasbeehCubit>().deleteTasbeehItem(item.id),
      );

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AzkarTasbeehSettingsCubit, AzkarTasbeehSettingsState>(
        builder: (context, settingsState) {
          final fontSize = settingsState.settingsOrDefault.fontSize;
          final canCount =
              item.targetCount != null || item.currentCount < tasbeehMaxCount;
          final canReset = item.currentCount > 0;
          final isCompleted = item.isCompleted;

          return Column(
            children: [
              Expanded(
                child: ReadingItemCard(
                  text: item.text,
                  fontSize: fontSize,
                  onCopyTap: () => unawaited(_copyText(context)),
                  leadingActions: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIconButton(
                        icon: AppIcons.edit,
                        tooltip: AppStrings.editTasbeeh,
                        onPressed: () => unawaited(_handleEdit(context)),
                      ),
                      AppGap.w(AppSize.p4),
                      AppIconButton(
                        icon: AppIcons.delete,
                        tooltip: AppStrings.deleteTasbeeh,
                        onPressed: () => unawaited(_handleDelete(context)),
                      ),
                    ],
                  ),
                ),
              ),
              AppGap.h(AppSize.p8),
              Row(
                textDirection: TextDirection.ltr,
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.tapToCount,
                      maxLines: AppConstants.maxOneLine,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.font12W500Secondary(context),
                    ),
                  ),
                  AppGap.w(AppSize.p8),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppSize.circularRadius,
                      ),
                      border: Border.all(
                        color: context.color.dividerColor,
                        width: AppSize.borderWidth,
                      ),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSize.p8,
                      vertical: AppSize.p4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppPressable(
                          semanticLabel: AppStrings.remainingCounterLabel,
                          semanticValue: isCompleted
                              ? AppStrings.completed
                              : item.targetCount == null
                              ? '${item.currentCount}'
                              : '${item.remaining}',
                          onPressed: canCount
                              ? () => unawaited(_handleCount(context))
                              : null,
                          onLongPress: canCount
                              ? () => unawaited(_handleCount(context))
                              : null,
                          child: CounterRing(
                            currentCount: item.currentCount,
                            targetCount: item.targetCount,
                          ),
                        ),
                        AppGap.w(AppSize.p4),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: CountAdjustControl(
                            canAdjust: canReset,
                            onDecrement: () =>
                                unawaited(_handleDecrement(context)),
                            onReset: () => unawaited(_handleReset(context)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
}
