import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_state.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_settings_actions.dart';
import 'package:sana/features/maktaba/presentation/widgets/maktaba_settings_content_slivers.dart';

class MaktabaSettingsView extends StatelessWidget {
  const MaktabaSettingsView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<MaktabaSettingsCubit>(
    create: (_) {
      final cubit = sl<MaktabaSettingsCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: const _MaktabaSettingsContent(),
  );
}

class _MaktabaSettingsContent extends StatelessWidget {
  const _MaktabaSettingsContent();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        // Header
        CommonSliverAppBar(
          title: AppStrings.maktabaSettings,
          showBack: true,
          onBackPressed: () => context.pop(),
        ),

        // Body
        SliverLayoutBuilder(
          builder: (context, sliverConstraints) {
            // The state views centre inside the space left by the app bar.
            final fillHeight = sliverConstraints.remainingPaintExtent;
            return BlocBuilder<MaktabaSettingsCubit, MaktabaSettingsState>(
              builder: (context, state) => switch (state) {
                // The stored values are still arriving: show the form with the
                // defaults instead of a loading screen.
                MaktabaSettingsInitial() => MaktabaSettingsContentSlivers(
                  settings: const MaktabaSettingsEntity(),
                  cacheMegabytes: 0,
                  isBusy: false,
                  enabled: false,
                  onClear: null,
                  onFontSizeChanged: (value) =>
                      unawaited(saveMaktabaFontSize(context, value)),
                ),
                MaktabaSettingsLoaded(
                  :final settings,
                  :final cacheMegabytes,
                  :final isBusy,
                ) =>
                  MaktabaSettingsContentSlivers(
                    settings: settings,
                    cacheMegabytes: cacheMegabytes,
                    isBusy: isBusy,
                    enabled: true,
                    onClear: cacheMegabytes <= 0 || isBusy
                        ? null
                        : () => unawaited(clearMaktabaCache(context)),
                    onFontSizeChanged: (value) =>
                        unawaited(saveMaktabaFontSize(context, value)),
                  ),
                MaktabaSettingsError(:final message) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppErrorView(
                    message: message,
                    onRetry: () =>
                        unawaited(context.read<MaktabaSettingsCubit>().load()),
                    fillHeight: fillHeight,
                  ),
                ),
              },
            );
          },
        ),
      ],
    ),
  );
}
