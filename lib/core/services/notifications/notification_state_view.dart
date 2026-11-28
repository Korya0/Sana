import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_primary_button.dart';
import 'package:sana/core/widgets/views/app_state_view.dart';

enum NotificationStateTone { brand, error }

class NotificationStateView extends StatelessWidget {
  const NotificationStateView._({
    required this.icon,
    required this.tone,
    required this.title,
    required this.points,
    required this.buttonLabel,
    required this.onPressed,
  });

  final IconData icon;
  final NotificationStateTone tone;
  final String title;
  final List<String> points;
  final String buttonLabel;
  final VoidCallback onPressed;

  // Permission rationale
  factory NotificationStateView.permission({
    required VoidCallback onAllow,
  }) =>
      NotificationStateView._(
        icon: AppIcons.info,
        tone: NotificationStateTone.brand,
        title: AppStrings.notificationPermissionTitle,
        points: const [AppStrings.notificationPermissionStep],
        buttonLabel: AppStrings.notificationAllow,
        onPressed: onAllow,
      );

  // Permission denied
  factory NotificationStateView.denied({
    required VoidCallback onOpenSettings,
  }) =>
      NotificationStateView._(
        icon: AppIcons.error,
        tone: NotificationStateTone.error,
        title: AppStrings.notificationDeniedTitle,
        points: const [
          AppStrings.notificationDeniedStep1,
          AppStrings.notificationDeniedStep2,
          AppStrings.notificationDeniedStep3,
          AppStrings.notificationDeniedStep4,
        ],
        buttonLabel: AppStrings.notificationOpenSettings,
        onPressed: onOpenSettings,
      );

  // Battery optimization guidance
  factory NotificationStateView.battery({
    required VoidCallback onOpenSettings,
  }) =>
      NotificationStateView._(
        icon: AppIcons.tuning,
        tone: NotificationStateTone.brand,
        title: AppStrings.batteryOptimizationTitle,
        points: const [AppStrings.batteryOptimizationStep],
        buttonLabel: AppStrings.batteryOptimizationAction,
        onPressed: onOpenSettings,
      );

  // Exact alarm permission
  factory NotificationStateView.exact({
    required VoidCallback onOpenSettings,
  }) =>
      NotificationStateView._(
        icon: AppIcons.info,
        tone: NotificationStateTone.brand,
        title: AppStrings.exactAlarmTitle,
        points: const [AppStrings.exactAlarmMessage],
        buttonLabel: AppStrings.exactAlarmAction,
        onPressed: onOpenSettings,
      );

  @override
  Widget build(BuildContext context) => AppStateView(
        icon: icon,
        iconColor:
            tone == NotificationStateTone.error
                ? context.color.errorText
                : context.color.iconBrand,
        title: title,
        action: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Steps(points: points),
            AppGap.h(AppSize.p32),
            AppPrimaryButton(label: buttonLabel, onPressed: onPressed),
          ],
        ),
      );
}

class _Steps extends StatelessWidget {
  const _Steps({required this.points});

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
