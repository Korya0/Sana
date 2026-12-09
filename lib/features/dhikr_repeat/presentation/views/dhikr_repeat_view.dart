import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/layout/app_screen_bottom_inset.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/utils/dhikr_repeat_schedule.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_cubit.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';
import 'package:sana/features/dhikr_repeat/presentation/theme/dhikr_repeat_theme.dart';
import 'package:sana/features/dhikr_repeat/presentation/utils/dhikr_repeat_time.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_interval_card.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_limit_card.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_permission_card.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_section_header.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_slots_card.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_sound_section.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_status_card.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_window_section.dart';

class DhikrRepeatView extends StatelessWidget {
  const DhikrRepeatView({super.key});

  @override
  Widget build(BuildContext context) => Theme(
    data: DhikrRepeatTheme.of(context),
    child: BlocProvider<DhikrRepeatCubit>(
      create: (_) {
        final cubit = sl<DhikrRepeatCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: const _DhikrRepeatContent(),
    ),
  );
}

class _DhikrRepeatContent extends StatelessWidget {
  const _DhikrRepeatContent();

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
            AppStrings.dhikrRepeatSavedInterval,
            type: AppToastType.success,
          );
          cubit.clearSavedNotice();
        },
        child: Scaffold(
          body: CustomScrollView(
            slivers: [
              const CommonSliverAppBar(title: AppStrings.dhikrRepeatTitle),
              BlocBuilder<DhikrRepeatCubit, DhikrRepeatState>(
                builder: _buildBody,
              ),
            ],
          ),
          bottomNavigationBar: const AppScreenBottomInset(),
        ),
      );

  // Body for the current state
  Widget _buildBody(BuildContext context, DhikrRepeatState state) =>
      switch (state) {
        DhikrRepeatInitial() ||
        DhikrRepeatLoading() => const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
        DhikrRepeatFailure(:final message) => SliverFillRemaining(
          hasScrollBody: false,
          child: AppStateView.error(
            message: message,
            onRetry: () => unawaited(context.read<DhikrRepeatCubit>().load()),
          ),
        ),
        DhikrRepeatReady() => SliverToBoxAdapter(
          child: _DhikrRepeatBody(state: state),
        ),
      };
}

class _DhikrRepeatBody extends StatelessWidget {
  const _DhikrRepeatBody({required this.state});

  final DhikrRepeatReady state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DhikrRepeatCubit>();
    final settings = state.settings;
    final permissionCard = _permissionCard(context, cubit);
    final isLocked = !state.canEnable;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSize.p16,
        right: AppSize.p16,
        bottom: AppSize.p8,
      ),
      child: _FadeIn(
        child: Column(
          children: [
            DhikrRepeatSlotsCard(
              used: state.usedSlots,
              total: state.totalSlots,
            ),
            AppGap.h(AppSize.p8),

            // The budget is full: nothing can be turned on until a slot frees
            if (!state.canEnable) ...[
              DhikrRepeatLimitCard(
                onManage: () => context.goNamed(AppRoutes.adhkarView),
              ),
              AppGap.h(AppSize.p8),
            ],

            DhikrRepeatStatusCard(
              isEnabled: settings.isEnabled,
              canToggle: state.canEnable,
              statusText: _statusText(context, settings, state),
              onToggle: (value) => unawaited(cubit.setEnabled(value)),
            ),

            if (permissionCard != null) ...[
              AppGap.h(AppSize.p8),
              permissionCard,
            ],

            AppGap.h(AppSize.p8),

            // Everything below needs the reminder to be switchable
            IgnorePointer(
              ignoring: isLocked,
              child: AnimatedOpacity(
                opacity: isLocked
                    ? AppConstants.opacityDisabled
                    : AppConstants.opacityFull,
                duration: context.shouldReduceMotion
                    ? Duration.zero
                    : AppDurations.ms200,
                child: Column(
                  children: [
                    DhikrRepeatSoundSection(
                      selected: settings.sound,
                      playing: state.previewSound,
                      onSelected: (sound) => unawaited(cubit.setSound(sound)),
                      onPreviewToggle: (sound) =>
                          unawaited(cubit.togglePreview(sound)),
                      onPreviewEnded: () => unawaited(cubit.stopPreview()),
                    ),
                    AppGap.h(AppSize.p6),
                    const DhikrRepeatSectionHeader(
                      title: AppStrings.dhikrRepeatIntervalSection,
                    ),
                    AppGap.h(AppSize.p6),
                    DhikrRepeatIntervalCard(
                      minutes: settings.intervalMinutes,
                      canDecrease:
                          settings.intervalMinutes >
                          DhikrRepeatConstants.intervalMinMinutes,
                      canIncrease:
                          settings.intervalMinutes <
                          DhikrRepeatConstants.intervalMaxMinutes,
                      onDecrease: () => unawaited(
                        cubit.setInterval(
                          settings.intervalMinutes -
                              DhikrRepeatConstants.intervalStepMinutes,
                        ),
                      ),
                      onIncrease: () => unawaited(
                        cubit.setInterval(
                          settings.intervalMinutes +
                              DhikrRepeatConstants.intervalStepMinutes,
                        ),
                      ),
                    ),
                    AppGap.h(AppSize.p8),
                    DhikrRepeatWindowSection(
                      settings: settings,
                      onWindowChanged: (window) =>
                          unawaited(cubit.setWindow(window)),
                      onCustomStartChanged: (minute) => unawaited(
                        cubit.setCustomStart(
                          DhikrRepeatTime.toTimeOfDay(minute),
                        ),
                      ),
                      onCustomEndChanged: (minute) => unawaited(
                        cubit.setCustomEnd(
                          DhikrRepeatTime.toTimeOfDay(minute),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // One missing permission at a time, in the order that matters
  Widget? _permissionCard(BuildContext context, DhikrRepeatCubit cubit) {
    if (state.needsNotificationPermission) {
      return DhikrRepeatPermissionCard(
        icon: AppIcons.reminder,
        title: state.notificationDenied
            ? AppStrings.notificationDeniedTitle
            : AppStrings.dhikrRepeatNotificationPermissionTitle,
        body: AppStrings.dhikrRepeatNotificationPermissionBody,
        onOpen: () => unawaited(
          state.notificationDenied
              ? cubit.openNotificationSettings()
              : cubit.requestNotificationPermission(),
        ),
      );
    }
    if (state.needsExactAlarm) {
      return DhikrRepeatPermissionCard(
        icon: AppIcons.clock,
        title: AppStrings.exactAlarmTitle,
        body: AppStrings.dhikrRepeatExactAlarmBody,
        onOpen: () => unawaited(cubit.requestExactAlarms()),
      );
    }
    if (state.needsBatteryOptimization) {
      return DhikrRepeatPermissionCard(
        icon: AppIcons.battery,
        title: AppStrings.batteryOptimizationTitle,
        body: AppStrings.dhikrRepeatBatteryBody,
        onOpen: () => unawaited(cubit.requestBatteryOptimizationExemption()),
      );
    }
    return null;
  }

  // Status line: off, next fire, or paused until the window opens
  String _statusText(
    BuildContext context,
    DhikrRepeatSettingsEntity settings,
    DhikrRepeatReady state,
  ) {
    if (!settings.isEnabled) return AppStrings.dhikrRepeatDisabledHint;

    final now = DateTime.now();
    final nextFire =
        state.nextFireAt ?? DhikrRepeatSchedule.nextFire(settings, now);
    if (nextFire == null) return AppStrings.dhikrRepeatDisabledHint;

    final label = DhikrRepeatTime.labelForMoment(context, nextFire);
    if (DhikrRepeatSchedule.isInsideWindow(now, settings)) {
      return '${AppStrings.dhikrRepeatNextLabel} $label';
    }
    return AppStrings.dhikrRepeatPausedUntil(label);
  }
}

// Fade and lift the page in once
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.shouldReduceMotion;
    if (reduceMotion) return child;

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
