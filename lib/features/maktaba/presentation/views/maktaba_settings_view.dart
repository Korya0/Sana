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
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/core/widgets/overlays/app_toast.dart';
import 'package:sana/core/widgets/overlays/custom_confirmation_dialog.dart';
import 'package:sana/core/widgets/slivers/common_sliver_app_bar.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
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

  // Persists the reader font size and reports failure
  Future<void> _saveFontSize(BuildContext context, double value) async {
    final success = await context
        .read<MaktabaSettingsCubit>()
        .setReaderFontSize(value);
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

                      // Reader font size
                      SliverPadding(
                        padding: EdgeInsets.only(
                          left: AppSize.p16,
                          right: AppSize.p16,
                          top: AppSize.p24,
                        ),
                        sliver: const SliverToBoxAdapter(
                          child: AppSectionHeader(
                            title: AppStrings.fontSize,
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
                              vertical: AppSize.p8,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  AppStrings.maktabaFontSizeSubtitle,
                                  style: AppTextStyles.font12W500Secondary(
                                    context,
                                  ),
                                ),
                                _FontSizeSection(
                                  fontSize: settings.readerFontSize,
                                  isEnabled: !isBusy,
                                  onChangeEnd: (value) => unawaited(
                                    _saveFontSize(context, value),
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

// Slider over the reader font bounds: the preview follows the thumb live and
// the value is saved once, when the drag ends.
class _FontSizeSection extends StatefulWidget {
  const _FontSizeSection({
    required this.fontSize,
    required this.isEnabled,
    required this.onChangeEnd,
  });

  final double fontSize;
  final bool isEnabled;
  final ValueChanged<double> onChangeEnd;

  @override
  State<_FontSizeSection> createState() => _FontSizeSectionState();
}

class _FontSizeSectionState extends State<_FontSizeSection> {
  double? _pendingFontSize;

  @override
  Widget build(BuildContext context) {
    final current = _pendingFontSize ?? widget.fontSize;
    const minSize = MaktabaSettingsEntity.minReaderFontSize;
    const maxSize = MaktabaSettingsEntity.maxReaderFontSize;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppGap.h(AppSize.p8),

        // Preview at the selected size
        Container(
          width: double.infinity,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: AppSize.p8,
            vertical: AppSize.p8,
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: context.color.dividerColor,
              width: AppSize.borderWidth,
            ),
            borderRadius: BorderRadius.circular(AppSize.r12),
          ),
          child: Text(
            AppStrings.maktabaFontSizePreview,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.font16W500Primary(
              context,
            ).copyWith(fontSize: current),
          ),
        ),
        AppGap.h(AppSize.p8),

        // Slider
        Slider(
          value: current.clamp(minSize, maxSize),
          min: minSize,
          max: maxSize,
          divisions: AppConstants.fontSizeSliderDivisions,
          activeColor: context.color.iconNeutral,
          inactiveColor: context.color.surfaceDisabled,
          onChangeEnd: widget.isEnabled
              ? (value) {
                  setState(() => _pendingFontSize = null);
                  widget.onChangeEnd(value);
                }
              : null,
          onChanged: widget.isEnabled
              ? (value) => setState(() => _pendingFontSize = value)
              : null,
        ),

        // Range labels
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.fontSmall,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  AppStrings.fontLarge,
                  maxLines: AppConstants.maxOneLine,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font12W500Secondary(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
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
        AppTextButton(label: AppStrings.maktabaClear, onPressed: onClear),
      ],
    ),
  );
}
