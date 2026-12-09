import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/layout/app_screen_bottom_inset.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/utils/dhikr_repeat_schedule.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_cubit.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';
import 'package:sana/features/dhikr_repeat/presentation/utils/dhikr_repeat_time.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_permission_section.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_permission_sheet.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_settings_section.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/dhikr_repeat_status_card.dart';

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

// The page shell: toasts, app bar and the current state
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
                        // The app bar takes the top of the viewport; the state
                        // view fills only what is left, so its button stays on
                        // the first screen instead of scrolling out of it
                        fillHeight: sliverConstraints.remainingPaintExtent,
                      ),
                    ),
              ),
            ],
          ),
          bottomNavigationBar: const AppScreenBottomInset(),
        ),
      );
}

// Loading, failure and the ready page as one sliver each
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
    DhikrRepeatReady state => SliverToBoxAdapter(
      child: _DhikrRepeatBody(state: state),
    ),
  };
}

class _DhikrRepeatBody extends StatelessWidget {
  const _DhikrRepeatBody({required this.state});

  final DhikrRepeatReady state;

  // Turning the reminder on offers the permissions it needs first; either
  // answer turns it on, so saying no never blocks the user
  Future<void> _onToggle(BuildContext context, bool isEnabled) async {
    final cubit = context.read<DhikrRepeatCubit>();
    if (!isEnabled) {
      await cubit.setEnabled(false);
      return;
    }
    if (state.hasPermissionGap) {
      await DhikrRepeatPermissionSheet.show(context, cubit: cubit);
      if (!context.mounted) return;
    }
    await cubit.setEnabled(true);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DhikrRepeatCubit>();
    final settings = state.settings;

    return Padding(
      padding: AppSize.shp.copyWith(top: AppSize.p8),
      child: _FadeIn(
        child: Column(
          children: [
            DhikrRepeatStatusCard(
              isEnabled: settings.isEnabled,
              statusText: _statusLabel(
                context,
                state.savedSettings,
                state.nextFireAt,
              ),
              onToggle: (value) => unawaited(_onToggle(context, value)),
            ),

            // One missing permission at a time, in the order that matters
            if (state.hasPermissionGap) ...[
              AppGap.h(AppSize.p8),
              DhikrRepeatPermissionSection(
                state: state,
                onNotificationAllow: () =>
                    unawaited(cubit.requestNotificationPermission()),
                onOpenNotificationSettings: () =>
                    unawaited(cubit.openNotificationSettings()),
                onExactAlarm: () => unawaited(cubit.requestExactAlarms()),
                onBatteryOptimization: () =>
                    unawaited(cubit.requestBatteryOptimizationExemption()),
              ),
            ],

            AppGap.h(AppSize.p8),
            _DhikrRepeatSettings(
              settings: settings,
              playing: state.previewSound,
            ),
          ],
        ),
      ),
    );
  }

  // Status line: off, next fire, or paused until the window opens. It reads
  // the saved settings, because those are the ones that run.
  String _statusLabel(
    BuildContext context,
    DhikrRepeatSettingsEntity saved,
    DateTime? nextFireAt,
  ) {
    if (!saved.isEnabled) return AppStrings.dhikrRepeatDisabledHint;

    final now = DateTime.now();
    final nextFire = nextFireAt ?? DhikrRepeatSchedule.nextFire(saved, now);
    if (nextFire == null) return AppStrings.dhikrRepeatDisabledHint;

    final label = DhikrRepeatTime.labelForMoment(context, nextFire);
    if (DhikrRepeatSchedule.isInsideWindow(now, saved)) {
      return AppStrings.dhikrRepeatNextAt(label);
    }
    return AppStrings.dhikrRepeatPausedUntil(label);
  }
}

// The three settings sections, always live
class _DhikrRepeatSettings extends StatelessWidget {
  const _DhikrRepeatSettings({required this.settings, required this.playing});

  final DhikrRepeatSettingsEntity settings;
  final DhikrRepeatSound? playing;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DhikrRepeatCubit>();

    return DhikrRepeatSettingsSection(
      settings: settings,
      playing: playing,
      onSoundSelected: (sound) => unawaited(cubit.selectSound(sound)),
      onPreviewEnded: () => unawaited(cubit.stopPreview()),
      onIntervalChanged: (minutes) => unawaited(cubit.setInterval(minutes)),
      onWindowChanged: (window) => unawaited(cubit.setWindow(window)),
      onCustomStartChanged: (minute) => unawaited(cubit.setCustomStart(minute)),
      onCustomEndChanged: (minute) => unawaited(cubit.setCustomEnd(minute)),
    );
  }
}

// Fade and lift the page in once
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

// The save action in the app bar: a word, dead until the screen is worth
// saving and lit once a valid change is waiting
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
