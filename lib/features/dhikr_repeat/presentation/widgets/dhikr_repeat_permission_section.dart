import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/states/app_permission_card.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';

/// The one permission the reminder is still missing, as a single compact line.
class DhikrRepeatPermissionSection extends StatelessWidget {
  const DhikrRepeatPermissionSection({
    required this.state,
    required this.onNotificationAllow,
    required this.onOpenNotificationSettings,
    required this.onExactAlarm,
    required this.onBatteryOptimization,
    super.key,
  });

  final DhikrRepeatReady state;
  final VoidCallback onNotificationAllow;
  final VoidCallback onOpenNotificationSettings;
  final VoidCallback onExactAlarm;
  final VoidCallback onBatteryOptimization;

  @override
  Widget build(BuildContext context) {
    // One permission at a time, in the order that matters
    if (state.needsNotificationPermission) {
      return state.notificationDenied
          ? AppPermissionCard(
              icon: AppIcons.reminder,
              title: AppStrings.dhikrRepeatPermissionNotificationDenied,
              message: AppStrings.dhikrRepeatPermissionNotificationBody,
              actionLabel: AppStrings.dhikrRepeatOpen,
              onPressed: onOpenNotificationSettings,
            )
          : AppPermissionCard(
              icon: AppIcons.reminder,
              title: AppStrings.dhikrRepeatPermissionNotificationAsk,
              message: AppStrings.dhikrRepeatPermissionNotificationBody,
              actionLabel: AppStrings.dhikrRepeatOpen,
              onPressed: onNotificationAllow,
            );
    }
    if (state.needsExactAlarm) {
      return AppPermissionCard(
        icon: AppIcons.clock,
        title: AppStrings.exactAlarmTitle,
        message: AppStrings.dhikrRepeatPermissionExactBody,
        actionLabel: AppStrings.dhikrRepeatOpen,
        onPressed: onExactAlarm,
      );
    }
    if (state.needsBatteryOptimization) {
      return AppPermissionCard(
        icon: AppIcons.vibration,
        title: AppStrings.batteryOptimizationTitle,
        message: AppStrings.dhikrRepeatPermissionBatteryBody,
        actionLabel: AppStrings.dhikrRepeatOpen,
        onPressed: onBatteryOptimization,
      );
    }
    return const SizedBox.shrink();
  }
}
