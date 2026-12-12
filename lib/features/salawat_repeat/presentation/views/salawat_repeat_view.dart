import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_cubit.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_state.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_body.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_save_action.dart';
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
            isPinned: true,
            actions: [SalawatRepeatSaveAction()],
          ),
          SliverLayoutBuilder(
            builder: (context, sliverConstraints) =>
                BlocBuilder<SalawatRepeatCubit, SalawatRepeatState>(
                  buildWhen: (previous, current) {
                    if (current is! SalawatRepeatReady) return false;
                    final previousReady = previous is SalawatRepeatReady
                        ? previous
                        : null;
                    return previousReady?.settings != current.settings ||
                        previousReady?.previewSound != current.previewSound ||
                        previousReady?.hasPermissionGap !=
                            current.hasPermissionGap ||
                        previous.runtimeType != current.runtimeType;
                  },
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
        child: SalawatRepeatBody(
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
    child: const SalawatRepeatBody(
      settings: SalawatRepeatSettingsEntity(),
      playing: null,
      hasPermissionGap: false,
    ),
  );
}
