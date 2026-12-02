import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/dividers/app_divider.dart';
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/overlays/custom_confirmation_dialog.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_state.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_loading_view.dart';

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

  // Confirms and clears the downloaded texts
  Future<void> _clearCache(BuildContext context) async {
    final confirmed = await CustomConfirmationDialog.show(
      context: context,
      title: AppStrings.maktabaClearCacheTitle,
      message: AppStrings.maktabaClearCacheMessage,
      confirmText: AppStrings.maktabaClear,
      cancelText: AppStrings.cancel,
    );
    if (confirmed != true || !context.mounted) return;

    final success = await context.read<MaktabaSettingsCubit>().clearCache();
    if (!context.mounted) return;
    AppToast.show(
      context,
      success
          ? AppStrings.maktabaCacheCleared
          : AppStrings.maktabaClearCacheError,
      type: success ? AppToastType.success : AppToastType.error,
    );
  }

  // Persists a toggle and reports failure
  Future<void> _toggle(
    BuildContext context,
    Future<bool> Function(MaktabaSettingsCubit cubit) action,
  ) async {
    final success = await action(context.read<MaktabaSettingsCubit>());
    if (!context.mounted || success) return;
    AppToast.show(
      context,
      AppStrings.maktabaSettingsSaveError,
      type: AppToastType.error,
    );
  }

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
                MaktabaSettingsLoaded(
                  :final settings,
                  :final cacheMegabytes,
                  :final isBusy,
                ) =>
                  SliverMainAxisGroup(
                    slivers: [
                      // Downloaded texts
                      SliverPadding(
                        padding: EdgeInsets.only(
                          left: AppSize.p16,
                          right: AppSize.p16,
                          top: AppSize.p8,
                        ),
                        sliver: const SliverToBoxAdapter(
                          child: AppSectionHeader(
                            title: AppStrings.maktabaDownloadedTitle,
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.only(
                          left: AppSize.p16,
                          right: AppSize.p16,
                          top: AppSize.p12,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: _CacheCard(
                            megabytes: cacheMegabytes,
                            isBusy: isBusy,
                            onClear: cacheMegabytes <= 0 || isBusy
                                ? null
                                : () => unawaited(_clearCache(context)),
                          ),
                        ),
                      ),

                      // Toggles
                      SliverPadding(
                        padding: EdgeInsets.only(
                          left: AppSize.p16,
                          right: AppSize.p16,
                          top: AppSize.p24,
                        ),
                        sliver: const SliverToBoxAdapter(
                          child: AppSectionHeader(
                            title: AppStrings.maktabaSettings,
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.only(
                          left: AppSize.p16,
                          right: AppSize.p16,
                          top: AppSize.p12,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: AppSectionCard(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSize.p12,
                              vertical: AppSize.p4,
                            ),
                            child: Column(
                              children: [
                                _ToggleTile(
                                  icon: AppIcons.maktabaMirror,
                                  title: AppStrings.maktabaUseJsDelivr,
                                  subtitle:
                                      AppStrings.maktabaUseJsDelivrSubtitle,
                                  value: settings.useJsDelivr,
                                  isEnabled: !isBusy,
                                  onChanged: (value) => unawaited(
                                    _toggle(
                                      context,
                                      (cubit) => cubit.setUseJsDelivr(value),
                                    ),
                                  ),
                                ),
                                const AppDivider(),
                                _ToggleTile(
                                  icon: AppIcons.maktabaFilter,
                                  title: AppStrings.maktabaHideShia,
                                  subtitle: AppStrings.maktabaHideShiaSubtitle,
                                  value: settings.hideShia,
                                  isEnabled: !isBusy,
                                  onChanged: (value) => unawaited(
                                    _toggle(
                                      context,
                                      (cubit) => cubit.setHideShia(value),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Sources note
                      SliverPadding(
                        padding: EdgeInsets.only(
                          left: AppSize.p16,
                          right: AppSize.p16,
                          top: AppSize.p24,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: AppSectionCard(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  AppIcons.info,
                                  size: AppSize.icon20,
                                  color: context.color.iconSecondary,
                                ),
                                AppGap.w(AppSize.p8),
                                Expanded(
                                  child: Text(
                                    AppStrings.maktabaSourcesNote,
                                    style: AppTextStyles.font12W500Secondary(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
                    ],
                  ),
                MaktabaSettingsError(:final message) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppErrorView(
                    message: message,
                    onRetry: () => unawaited(
                      context.read<MaktabaSettingsCubit>().load(),
                    ),
                    fillHeight: fillHeight,
                  ),
                ),
                MaktabaSettingsLoading() => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: MaktabaLoadingView(
                    message: AppStrings.maktabaLoadingSettings,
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

class _CacheCard extends StatelessWidget {
  const _CacheCard({
    required this.megabytes,
    required this.isBusy,
    this.onClear,
  });

  final double megabytes;
  final bool isBusy;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => AppSectionCard(
    padding: EdgeInsets.all(AppSize.p12),
    child: Row(
      children: [
        // Download mark
        Container(
          width: AppSize.w40,
          height: AppSize.w40,
          decoration: BoxDecoration(
            color: context.color.surfaceBrand,
            borderRadius: BorderRadius.circular(AppSize.r12),
          ),
          child: Icon(
            AppIcons.maktabaCache,
            size: AppSize.icon20,
            color: context.color.iconBrand,
          ),
        ),
        AppGap.w(AppSize.p12),

        // Size
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.maktabaDownloadedTitle,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font14W700Primary(context),
              ),
              AppGap.h(AppSize.p2),
              Text(
                isBusy
                    ? AppStrings.maktabaCalculating
                    : AppStrings.maktabaCacheSize(
                        megabytes.toStringAsFixed(1),
                      ),
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ),
        ),
        AppGap.w(AppSize.p8),

        // Clear
        AppTextButton(
          label: AppStrings.maktabaClear,
          onPressed: onClear,
        ),
      ],
    ),
  );
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.isEnabled,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final bool isEnabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: AppSize.p8),
      child: Row(
        children: [
          // Icon
          Icon(icon, size: AppSize.icon20, color: context.color.iconNeutral),
          AppGap.w(AppSize.p8),

          // Title and subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: AppConstants.maxOneLine,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font13W700Primary(context),
                ),
                AppGap.h(AppSize.p2),
                Text(
                  subtitle,
                  maxLines: AppConstants.maxTwoLines,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font12W500Secondary(context),
                ),
              ],
            ),
          ),
          AppGap.w(AppSize.p8),

          // Toggle
          Transform.scale(
            scale: 0.85,
            child: Switch(
              value: value,
              activeThumbColor: context.color.primary,
              onChanged: isEnabled ? onChanged : null,
            ),
          ),
        ],
      ),
    ),
  );
}
