import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/services/clipboard/clipboard_copy.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/domain/extensions/zikr_list_extensions.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/azkar_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/azkar_state.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/zikr_progress.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_state.dart';
import 'package:sana/features/azkar/presentation/cubits/common/counter_increment_result.dart';
import 'package:sana/features/azkar/presentation/utils/haptic_feedback.dart';
import 'package:sana/features/azkar/presentation/utils/zikr_copy_text.dart';
import 'package:sana/features/azkar/presentation/widgets/common/reading_item_card.dart';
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
    final text = buildZikrCopyText(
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
    return Column(
      children: [
        Expanded(
          child: ReadingItemCard(
            text: zikr.text,
            virtue: zikr.description,
            fontSize: fontSize,
            showBadge: zikr.canBeDeleted,
            onCopyTap: onCopyTap,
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
