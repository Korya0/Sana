import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_primary_button.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';

enum AppPermissionTone { brand, error, neutral }

class AppPermissionState extends StatelessWidget {
  const AppPermissionState({
    required this.icon,
    required this.title,
    required this.points,
    required this.buttonLabel,
    required this.onPressed,
    super.key,
    this.tone = AppPermissionTone.brand,
    this.iconColor,
    this.fillHeight,
    this.isEmbedded = false,
  });

  // Notification permission rationale
  factory AppPermissionState.notificationPermission({
    required VoidCallback onAllow,
    bool isEmbedded = true,
  }) =>
      AppPermissionState(
        icon: AppIcons.info,
        title: AppStrings.notificationPermissionTitle,
        points: const [AppStrings.notificationPermissionStep],
        buttonLabel: AppStrings.notificationAllow,
        onPressed: onAllow,
        isEmbedded: isEmbedded,
      );

  // Notification permission denied
  factory AppPermissionState.notificationDenied({
    required VoidCallback onOpenSettings,
    bool isEmbedded = true,
  }) =>
      AppPermissionState(
        icon: AppIcons.error,
        tone: AppPermissionTone.error,
        title: AppStrings.notificationDeniedTitle,
        points: const [
          AppStrings.notificationDeniedStep1,
          AppStrings.notificationDeniedStep2,
          AppStrings.notificationDeniedStep3,
          AppStrings.notificationDeniedStep4,
        ],
        buttonLabel: AppStrings.notificationOpenSettings,
        onPressed: onOpenSettings,
        isEmbedded: isEmbedded,
      );

  factory AppPermissionState.microphonePermission({
    required VoidCallback onAllow,
    bool isEmbedded = true,
  }) => AppPermissionState(
    icon: AppIcons.info,
    title: AppStrings.microphonePermissionTitle,
    points: const [AppStrings.microphonePermissionStep],
    buttonLabel: AppStrings.microphoneAllow,
    onPressed: onAllow,
    isEmbedded: isEmbedded,
  );

  factory AppPermissionState.microphoneDenied({
    required VoidCallback onOpenSettings,
    bool isEmbedded = true,
  }) => AppPermissionState(
    icon: AppIcons.error,
    tone: AppPermissionTone.error,
    title: AppStrings.microphoneDeniedTitle,
    points: const [
      AppStrings.microphoneDeniedStep1,
      AppStrings.microphoneDeniedStep2,
      AppStrings.microphoneDeniedStep3,
      AppStrings.microphoneDeniedStep4,
    ],
    buttonLabel: AppStrings.microphoneOpenSettings,
    onPressed: onOpenSettings,
    isEmbedded: isEmbedded,
  );

  // Battery optimization guidance
  factory AppPermissionState.batteryOptimization({
    required VoidCallback onOpenSettings,
    bool isEmbedded = true,
  }) =>
      AppPermissionState(
        icon: AppIcons.tuning,
        title: AppStrings.batteryOptimizationTitle,
        points: const [AppStrings.batteryOptimizationStep],
        buttonLabel: AppStrings.batteryOptimizationAction,
        onPressed: onOpenSettings,
        isEmbedded: isEmbedded,
      );

  // Exact alarm permission
  factory AppPermissionState.exactAlarm({
    required VoidCallback onOpenSettings,
    bool isEmbedded = true,
  }) =>
      AppPermissionState(
        icon: AppIcons.info,
        title: AppStrings.exactAlarmTitle,
        points: const [AppStrings.exactAlarmMessage],
        buttonLabel: AppStrings.exactAlarmAction,
        onPressed: onOpenSettings,
        isEmbedded: isEmbedded,
      );

  final IconData icon;
  final AppPermissionTone tone;
  final Color? iconColor;
  final String title;
  final List<String> points;
  final String buttonLabel;
  final VoidCallback onPressed;
  final double? fillHeight;
  final bool isEmbedded;

  @override
  Widget build(BuildContext context) => AppStateView(
        isEmbedded: isEmbedded,
        fillHeight: fillHeight,
        icon: icon,
        iconColor: iconColor ?? switch (tone) {
          AppPermissionTone.brand => context.color.iconBrand,
          AppPermissionTone.error => context.color.errorText,
          AppPermissionTone.neutral => context.color.iconSecondary,
        },
        title: title,
        action: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Steps
            _PermissionSteps(points: points),
            AppGap.h(AppSize.p32),
            AppPrimaryButton(label: buttonLabel, onPressed: onPressed),
          ],
        ),
      );
}

class _PermissionSteps extends StatelessWidget {
  const _PermissionSteps({required this.points});

  final List<String> points;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final point in points)
            Padding(
              padding: EdgeInsets.only(bottom: AppSize.p8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: AppSize.p8,
                    height: AppSize.p8,
                    margin: EdgeInsets.only(top: AppSize.p4),
                    decoration: BoxDecoration(
                      color: context.color.textSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  AppGap.w(AppSize.p8),
                  Flexible(
                    child: Text(
                      point,
                      textAlign: TextAlign.start,
                      style: AppTextStyles.font14W500Secondary(context),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
}
