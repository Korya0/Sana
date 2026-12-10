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
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_cubit.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';
import 'package:sana/features/dhikr_repeat/presentation/utils/dhikr_repeat_time.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_counter_stepper.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_permission_sheet.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_sound_section.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_window_section.dart';

class DhikrRepeatView extends StatelessWidget {
  const DhikrRepeatView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<DhikrRepeatCubit>(
    create: (_) {
      final cubit = sl<DhikrRepeatCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: const _DhikrRepeatPage(),
  );
}

class _DhikrRepeatPage extends StatelessWidget {
  const _DhikrRepeatPage();

  @override
  Widget build(BuildContext context) =>
      BlocListener<DhikrRepeatCubit, DhikrRepeatState>(
        listenWhen: (previous, current) {
          if (current is! DhikrRepeatReady) return false;
          final previousReady = previous is DhikrRepeatReady ? previous : null;
          final isSaved =
              current.showSavedNotice &&
              !(previousReady?.showSavedNotice ?? false);
          final isFailed =
              current.errorMessage != null &&
              current.errorMessage != previousReady?.errorMessage;
          return isSaved || isFailed;
        },
        listener: (context, state) {
          if (state is! DhikrRepeatReady) return;
          final cubit = context.read<DhikrRepeatCubit>();
          final error = state.errorMessage;
          if (error != null) {
            AppToast.show(context, error, type: AppToastType.error);
            cubit.clearError();
            return;
          }
          AppToast.show(
            context,
            AppStrings.dhikrRepeatSaved,
            type: AppToastType.success,
          );
          cubit.clearSavedNotice();
        },
        child: Scaffold(
          body: CustomScrollView(
            slivers: [
              const CommonSliverAppBar(
                title: AppStrings.dhikrRepeatTitle,
                actions: [_DhikrRepeatSaveAction()],
              ),
              SliverLayoutBuilder(
                builder: (context, sliverConstraints) =>
                    BlocBuilder<DhikrRepeatCubit, DhikrRepeatState>(
                      builder: (context, state) => _DhikrRepeatSliver(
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

class _DhikrRepeatSliver extends StatelessWidget {
  const _DhikrRepeatSliver({required this.state, required this.fillHeight});

  final DhikrRepeatState state;
  final double fillHeight;

  @override
  Widget build(BuildContext context) => switch (state) {
    DhikrRepeatInitial() || DhikrRepeatLoading() => const SliverFillRemaining(
      hasScrollBody: false,
      child: Center(child: CircularProgressIndicator()),
    ),
    DhikrRepeatFailure(:final message) => SliverFillRemaining(
      hasScrollBody: false,
      child: AppStateView.error(
        message: message,
        onRetry: () => unawaited(context.read<DhikrRepeatCubit>().load()),
        fillHeight: fillHeight,
      ),
    ),
    DhikrRepeatReady(
      :final settings,
      :final previewSound,
      :final hasPermissionGap,
    ) =>
      SliverToBoxAdapter(
        child: _DhikrRepeatBody(
          settings: settings,
          playing: previewSound,
          hasPermissionGap: hasPermissionGap,
        ),
      ),
  };
}

class _DhikrRepeatBody extends StatelessWidget {
  const _DhikrRepeatBody({
    required this.settings,
    required this.playing,
    required this.hasPermissionGap,
  });

  final DhikrRepeatSettingsEntity settings;
  final DhikrRepeatSound? playing;
  final bool hasPermissionGap;

  void _selectCustom(BuildContext context) {
    if (settings.window == DhikrRepeatWindow.custom) return;
    final cubit = context.read<DhikrRepeatCubit>();
    unawaited(cubit.setWindow(DhikrRepeatWindow.custom));
    unawaited(
      cubit.setCustomStart(DhikrRepeatConstants.customDefaultStartMinute),
    );
    unawaited(
      cubit.setCustomEnd(DhikrRepeatConstants.customDefaultEndMinute),
    );
  }

  Future<void> _pick(
    BuildContext context, {
    required int current,
    required ValueChanged<int> onChanged,
  }) async {
    final picked = await AppTimePicker.show(
      context,
      initialTime: DhikrRepeatTime.toTimeOfDay(current),
    );
    if (picked == null) return;
    onChanged(picked.hour * Duration.minutesPerHour + picked.minute);
  }

  // Grant permission before enabling
  Future<void> _onToggle(BuildContext context, bool isEnabled) async {
    final cubit = context.read<DhikrRepeatCubit>();
    if (isEnabled && hasPermissionGap) {
      final granted = await DhikrRepeatPermissionSheet.show(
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
    final cubit = context.read<DhikrRepeatCubit>();

    return Padding(
      padding: AppSize.shp.copyWith(top: AppSize.p8),
      child: _FadeIn(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Reminder section
            const AppSectionHeader(
              title: AppStrings.dhikrRepeatReminderSection,
            ),
            AppGap.h(AppSize.p8),
            AppInsetCard(
              width: double.infinity,
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Reminder switch row
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: AppSize.p12,
                      end: AppSize.p12,
                      top: AppSize.p12,
                      bottom: AppSize.p8,
                    ),
                    child: _SwitchRow(
                      isEnabled: settings.isEnabled,
                      onToggled: (value) =>
                          unawaited(_onToggle(context, value)),
                    ),
                  ),
                  const AppActionToolbarDivider(direction: Axis.vertical),

                  // Repetition row
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: AppSize.p12,
                      end: AppSize.p12,
                      top: AppSize.p8,
                      bottom: AppSize.p12,
                    ),
                    child: _IntervalRow(
                      minutes: settings.intervalMinutes,
                      onDecrease:
                          settings.intervalMinutes >
                              DhikrRepeatConstants.intervalMinMinutes
                          ? () => unawaited(
                              cubit.setInterval(
                                settings.intervalMinutes -
                                    DhikrRepeatConstants.intervalStepMinutes,
                              ),
                            )
                          : null,
                      onIncrease:
                          settings.intervalMinutes <
                              DhikrRepeatConstants.intervalMaxMinutes
                          ? () => unawaited(
                              cubit.setInterval(
                                settings.intervalMinutes +
                                    DhikrRepeatConstants.intervalStepMinutes,
                              ),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            AppGap.h(AppSize.p12),

            // Sound section
            DhikrRepeatSoundSection(
              selected: settings.sound,
              playing: playing,
              onSelected: (sound) => unawaited(cubit.selectSound(sound)),
              onPreviewEnded: () => unawaited(cubit.stopPreview()),
            ),

            AppGap.h(AppSize.p24),

            // Activation period section
            DhikrRepeatWindowSection(
              settings: settings,
              onAllDayPressed: () =>
                  unawaited(cubit.setWindow(DhikrRepeatWindow.allDay)),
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
          AppStrings.dhikrRepeatEnableTitle,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font13W700Primary(context),
        ),
      ),
      Semantics(
        label: AppStrings.dhikrRepeatToggleLabel,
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
    required this.onDecrease,
    required this.onIncrease,
  });

  final int minutes;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        fit: FlexFit.loose,
        child: Text(
          AppStrings.dhikrRepeatIntervalTitle,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font13W700Primary(context),
        ),
      ),
      SizedBox(
        width: AppSize.h150,
        child: DhikrRepeatCounterStepper(
          value: minutes,
          label: AppStrings.dhikrRepeatMinuteUnit,
          onIncrement: onIncrease,
          onDecrement: onDecrease,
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

class _DhikrRepeatSaveAction extends StatelessWidget {
  const _DhikrRepeatSaveAction();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<DhikrRepeatCubit, DhikrRepeatState>(
        buildWhen: (previous, current) =>
            current is DhikrRepeatReady &&
            (previous is! DhikrRepeatReady ||
                previous.canSave != current.canSave),
        builder: (context, state) {
          final canSave = state is DhikrRepeatReady && state.canSave;
          return AppTextButton(
            label: AppStrings.dhikrRepeatSave,
            textStyle: canSave
                ? AppTextStyles.font14W700Brand(context)
                : AppTextStyles.font14W700Secondary(context),
            onPressed: canSave
                ? () => unawaited(context.read<DhikrRepeatCubit>().save())
                : null,
          );
        },
      );
}
