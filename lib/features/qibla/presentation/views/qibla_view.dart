import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/animations/app_fade_through_switcher.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/loading_skeleton.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_compass_content.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_help_dialog.dart';

class QiblaView extends StatelessWidget {
  const QiblaView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<QiblaCubit>(
    create: (_) {
      final cubit = sl<QiblaCubit>();
      unawaited(cubit.initialize());
      return cubit;
    },
    child: const _QiblaViewContent(),
  );
}

class _QiblaViewContent extends StatefulWidget {
  const _QiblaViewContent();

  @override
  State<_QiblaViewContent> createState() => _QiblaViewContentState();
}

class _QiblaViewContentState extends State<_QiblaViewContent> {
  bool _helpAutoShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<QiblaCubit>().state;
      if (state is QiblaCompass) {
        _maybeShowFirstTimeHelp();
      }
    });
  }

  void _maybeShowFirstTimeHelp() {
    if (_helpAutoShown) return;
    if (!sl.isRegistered<AppKeyValueStore>()) return;

    final store = sl<AppKeyValueStore>();
    if (store.read<bool>(AppStorageKeys.qiblaHelpSeen) ?? false) {
      _helpAutoShown = true;
      return;
    }

    _helpAutoShown = true;
    unawaited(store.write(AppStorageKeys.qiblaHelpSeen, true));
    unawaited(QiblaHelpDialog.show(context));
  }

  @override
  Widget build(BuildContext context) => BlocListener<QiblaCubit, QiblaState>(
    listenWhen: (previous, current) =>
        previous is! QiblaCompass && current is QiblaCompass,
    listener: (_, _) => _maybeShowFirstTimeHelp(),
    child: Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          CommonSliverAppBar(
            title: AppStrings.qiblaHeader,
            // Long states (e.g. the denied steps at 1.5x text) scroll, so the
            // app bar stays pinned instead of floating away.
            isPinned: true,
            showBack: true,
            onBackPressed: () => context.pop(),
            actions: [
              AppIconButton(
                icon: AppIcons.info,
                tooltip: AppStrings.helpGuide,
                onPressed: () => unawaited(QiblaHelpDialog.show(context)),
              ),
            ],
          ),
          // Body
          SliverLayoutBuilder(
            builder: (context, sliverConstraints) {
              // The app bar consumes the top of the viewport. Pass the remaining
              // sliver extent to the state views so they centre inside it instead
              // of forcing a full-screen height that inflates the outer scroll.
              // Subtract the bottom clearance (sbp + gesture inset) so
              // fitting states never scroll under the gesture bar.
              final fillHeight =
                  sliverConstraints.remainingPaintExtent -
                  (AppSize.sbp + context.bottomPadding);
              return SliverFillRemaining(
                hasScrollBody: false,
                child: BlocBuilder<QiblaCubit, QiblaState>(
                  builder: (context, state) => AppFadeThroughSwitcher(
                    child: KeyedSubtree(
                      key: ValueKey(switch (state) {
                        QiblaInitial() || QiblaLoading() => QiblaLoading,
                        _ => state.runtimeType,
                      }),
                      child: switch (state) {
                        QiblaInitial() ||
                        QiblaLoading() => const QiblaLoadingSkeleton(),
                        QiblaPermission() => AppStateView(
                          icon: AppIcons.location,
                          title: AppStrings.qiblaPermissionTitle,
                          steps: const [
                            AppStrings.qiblaPermissionStep1,
                            AppStrings.qiblaPermissionStep2,
                          ],
                          buttonLabel: AppStrings.qiblaAllow,
                          onPressed: context
                              .read<QiblaCubit>()
                              .requestPermission,
                          fillHeight: fillHeight,
                        ),
                        QiblaCompass() => QiblaCompassContent(state: state),
                        QiblaDenied() => AppStateView(
                          icon: AppIcons.locationOff,
                          title: AppStrings.locationPermissionDeniedTitle,
                          steps: const [
                            AppStrings.permissionDeniedOpenSettings,
                            AppStrings.permissionDeniedPermissions,
                            AppStrings.qiblaDeniedStep3,
                            AppStrings.permissionDeniedAllow,
                          ],
                          buttonLabel: AppStrings.openSettings,
                          onPressed: context.read<QiblaCubit>().openAppSettings,
                          fillHeight: fillHeight,
                        ),
                        QiblaFailed() => AppStateView(
                          icon: AppIcons.gpsNotFixed,
                          title: AppStrings.locationUnavailableTitle,
                          steps: const [
                            AppStrings.qiblaFailedStep1,
                            AppStrings.qiblaFailedStep2,
                          ],
                          buttonLabel: AppStrings.qiblaOpenLocationSettings,
                          onPressed: context
                              .read<QiblaCubit>()
                              .openLocationSettings,
                          fillHeight: fillHeight,
                        ),
                        QiblaUnsupported() => AppStateView(
                          icon: AppIcons.compass,
                          title: AppStrings.qiblaUnsupportedTitle,
                          steps: const [AppStrings.qiblaUnsupportedMessage],
                          buttonLabel: AppStrings.back,
                          onPressed: () => context.pop(),
                          fillHeight: fillHeight,
                        ),
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}
