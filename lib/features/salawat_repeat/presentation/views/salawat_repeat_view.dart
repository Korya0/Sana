import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_action_toolbar.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/app_section_header.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/overlays/app_time_picker.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_cubit.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_state.dart';
import 'package:sana/features/salawat_repeat/presentation/utils/salawat_repeat_time.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_counter_stepper.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_permission_bottom_sheet.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_sound_section.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_window_section.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SalawatRepeatView extends StatelessWidget {
  const SalawatRepeatView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SalawatRepeatCubit>(
    create: (_) {
      final cubit = sl<SalawatRepeatCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: const _SalawatRepeatPage(),
  );
}

class _SalawatRepeatPage extends StatelessWidget {
  const _SalawatRepeatPage();

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<SalawatRepeatCubit, SalawatRepeatState>(
    listenWhen: (previous, current) {
      if (current is! SalawatRepeatReady) return false;
      final previousReady = previous is SalawatRepeatReady ? previous : null;
      final isSaved =
          current.showSavedNotice && !(previousReady?.showSavedNotice ?? false);
      final isFailed =
          current.errorMessage != null &&
          current.errorMessage != previousReady?.errorMessage;
      return isSaved || isFailed;
    },
    listener: (context, state) {
      if (state is! SalawatRepeatReady) return;
      final cubit = context.read<SalawatRepeatCubit>();
      final error = state.errorMessage;
      if (error != null) {
        AppToast.show(context, error, type: AppToastType.error);
        cubit.clearError();
        return;
      }
      AppToast.show(
        context,
        AppStrings.salawatRepeatSaved,
        type: AppToastType.success,
      );
      cubit.clearSavedNotice();
    },
    child: Scaffold(
      body: CustomScrollView(
        slivers: [
          const CommonSliverAppBar(
            title: AppStrings.salawatRepeatTitle,
            actions: [_SalawatRepeatSaveAction()],
          ),
          SliverLayoutBuilder(
            builder: (context, sliverConstraints) =>
                BlocBuilder<SalawatRepeatCubit, SalawatRepeatState>(
                  builder: (context, state) => _SalawatRepeatSliver(
                    state: state,
                    fillHeight: sliverConstraints.remainingPaintExtent,
                  ),
                ),
          ),
        ],
      ),
    ),
  );
}

class _SalawatRepeatSliver extends StatelessWidget {
  const _SalawatRepeatSliver({required this.state, required this.fillHeight});

  final SalawatRepeatState state;
  final double fillHeight;

  @override
  Widget build(BuildContext context) => switch (state) {
    SalawatRepeatInitial() || SalawatRepeatLoading() =>
      const SliverToBoxAdapter(child: _SalawatRepeatSkeleton()),
    SalawatRepeatFailure(:final message) => SliverFillRemaining(
      hasScrollBody: false,
      child: AppStateView.error(
        message: message,
        onRetry: () => unawaited(context.read<SalawatRepeatCubit>().load()),
        fillHeight: fillHeight,
      ),
    ),
    SalawatRepeatReady(
      :final settings,
      :final previewSound,
      :final hasPermissionGap,
    ) =>
      SliverToBoxAdapter(
        child: _SalawatRepeatBody(
          settings: settings,
          playing: previewSound,
          hasPermissionGap: hasPermissionGap,
        ),
      ),
  };
}

class _SalawatRepeatSkeleton extends StatelessWidget {
  const _SalawatRepeatSkeleton();

  @override
  Widget build(BuildContext context) => Skeletonizer(
    // Static skeleton under reduce motion
    effect: context.shouldReduceMotion
        ? SolidColorEffect(color: context.color.dividerColor)
        : null,
    child: const _SalawatRepeatBody(
      settings: SalawatRepeatSettingsEntity(),
      playing: null,
      hasPermissionGap: false,
    ),
  );
}

class _SalawatRepeatBody extends StatelessWidget {
  const _SalawatRepeatBody({
    required this.settings,
    required this.playing,
    required this.hasPermissionGap,
  });

  final SalawatRepeatSettingsEntity settings;
  final SalawatRepeatSound? playing;
  final bool hasPermissionGap;

  void _selectCustom(BuildContext context) {
    if (settings.window == SalawatRepeatWindow.custom) return;
    final cubit = context.read<SalawatRepeatCubit>();
    unawaited(cubit.setWindow(SalawatRepeatWindow.custom));
    unawaited(
      cubit.setCustomStart(SalawatRepeatConstants.customDefaultStartMinute),
    );
    unawaited(
      cubit.setCustomEnd(SalawatRepeatConstants.customDefaultEndMinute),
    );
  }

  Future<void> _pick(
    BuildContext context, {
    required int current,
    required ValueChanged<int> onChanged,
  }) async {
    final picked = await AppTimePicker.show(
      context,
      initialTime: SalawatRepeatTime.toTimeOfDay(current),
    );
    if (picked == null) return;
    onChanged(SalawatRepeatTime.fromTimeOfDay(picked));
  }

  // Grant permission before enabling
  Future<void> _onToggle(BuildContext context, bool isEnabled) async {
    final cubit = context.read<SalawatRepeatCubit>();
    if (isEnabled && hasPermissionGap) {
      final granted = await SalawatRepeatPermissionBottomSheet.show(
        context,
        cubit: cubit,
      );
      if (!context.mounted) return;
      if (granted != true) return;
    }
    await cubit.setEnabled(isEnabled);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SalawatRepeatCubit>();

    return Padding(
      padding: AppSize.shp.copyWith(top: AppSize.p8),
      child: _FadeIn(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Reminder section
            const AppSectionHeader(
              title: AppStrings.salawatRepeatReminderSection,
            ),
            AppGap.h(AppSize.p8),
            _ReminderCard(
              settings: settings,
              onToggled: (value) => unawaited(_onToggle(context, value)),
              onIntervalChanged: (minutes) =>
                  unawaited(cubit.setInterval(minutes)),
            ),
            AppGap.h(AppSize.p12),

            // Sound section
            SalawatRepeatSoundSection(
              selected: settings.sound,
              playing: playing,
              onSelected: (sound) => unawaited(cubit.selectSound(sound)),
              onPreviewEnded: () => unawaited(cubit.stopPreview()),
            ),

            AppGap.h(AppSize.p24),

            // Activation period section
            SalawatRepeatWindowSection(
              settings: settings,
              onAllDayPressed: () =>
                  unawaited(cubit.setWindow(SalawatRepeatWindow.allDay)),
              onCustomPressed: () => _selectCustom(context),
              onStartPressed: () => unawaited(
                _pick(
                  context,
                  current: settings.customStartMinute,
                  onChanged: (minute) =>
                      unawaited(cubit.setCustomStart(minute)),
                ),
              ),
              onEndPressed: () => unawaited(
                _pick(
                  context,
                  current: settings.customEndMinute,
                  onChanged: (minute) => unawaited(cubit.setCustomEnd(minute)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.settings,
    required this.onToggled,
    required this.onIntervalChanged,
  });

  final SalawatRepeatSettingsEntity settings;
  final ValueChanged<bool> onToggled;
  final ValueChanged<int> onIntervalChanged;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    width: double.infinity,
    padding: EdgeInsets.zero,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSize.p12,
            end: AppSize.p12,
            top: AppSize.p12,
            bottom: AppSize.p8,
          ),
          child: _SwitchRow(
            isEnabled: settings.isEnabled,
            onToggled: onToggled,
          ),
        ),
        const AppActionToolbarDivider(direction: Axis.vertical),
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSize.p12,
            end: AppSize.p12,
            top: AppSize.p8,
            bottom: AppSize.p12,
          ),
          child: _IntervalRow(
            minutes: settings.intervalMinutes,
            onIntervalChanged: onIntervalChanged,
          ),
        ),
      ],
    ),
  );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.isEnabled, required this.onToggled});

  final bool isEnabled;
  final ValueChanged<bool> onToggled;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        fit: FlexFit.loose,
        child: Text(
          AppStrings.salawatRepeatEnableTitle,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font13W700Primary(context),
        ),
      ),
      Semantics(
        label: AppStrings.salawatRepeatToggleLabel,
        child: Switch(
          value: isEnabled,
          thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppColorsCommon.white
                : context.color.iconSecondary,
          ),
          onChanged: onToggled,
        ),
      ),
    ],
  );
}

class _IntervalRow extends StatelessWidget {
  const _IntervalRow({
    required this.minutes,
    required this.onIntervalChanged,
  });

  final int minutes;
  final ValueChanged<int> onIntervalChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        fit: FlexFit.loose,
        child: Text(
          AppStrings.salawatRepeatIntervalTitle,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font13W700Primary(context),
        ),
      ),
      SizedBox(
        width: AppSize.h150,
        child: SalawatRepeatCounterStepper(
          value: minutes,
          label: AppStrings.salawatRepeatMinuteUnit,
          onIncrement: minutes < SalawatRepeatConstants.intervalMaxMinutes
              ? () => onIntervalChanged(
                  minutes + SalawatRepeatConstants.intervalStepMinutes,
                )
              : null,
          onDecrement: minutes > SalawatRepeatConstants.intervalMinMinutes
              ? () => onIntervalChanged(
                  minutes - SalawatRepeatConstants.intervalStepMinutes,
                )
              : null,
        ),
      ),
    ],
  );
}

class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.shouldReduceMotion) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.ms200,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, AppSize.p8 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _SalawatRepeatSaveAction extends StatelessWidget {
  const _SalawatRepeatSaveAction();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SalawatRepeatCubit, SalawatRepeatState>(
        buildWhen: (previous, current) =>
            current is SalawatRepeatReady &&
            (previous is! SalawatRepeatReady ||
                previous.canSave != current.canSave),
        builder: (context, state) {
          final canSave = state is SalawatRepeatReady && state.canSave;
          return AppTextButton(
            label: AppStrings.salawatRepeatSave,
            textStyle: canSave
                ? AppTextStyles.font14W700Brand(context)
                : AppTextStyles.font14W700Secondary(context),
            onPressed: canSave
                ? () => unawaited(context.read<SalawatRepeatCubit>().save())
                : null,
          );
        },
      );
}
