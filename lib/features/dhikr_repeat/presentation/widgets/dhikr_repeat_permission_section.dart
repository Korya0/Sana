import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';

/// The one permission the reminder is still missing, as the app's own state
/// view inside the screen card.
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
    final Widget? view;
    if (state.needsNotificationPermission) {
      view = state.notificationDenied
          ? AppStateView.notificationDenied(
              onOpenSettings: onOpenNotificationSettings,
              variant: AppStateVariant.inline,
            )
          : AppStateView.notificationPermission(
              onAllow: onNotificationAllow,
              variant: AppStateVariant.inline,
            );
    } else if (state.needsExactAlarm) {
      view = AppStateView.exactAlarm(
        onOpenSettings: onExactAlarm,
        variant: AppStateVariant.inline,
      );
    } else if (state.needsBatteryOptimization) {
      view = AppStateView.batteryOptimization(
        onOpenSettings: onBatteryOptimization,
        variant: AppStateVariant.inline,
      );
    } else {
      view = null;
    }
    if (view == null) return const SizedBox.shrink();

    return AppInsetCard(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSize.p4),
        child: view,
      ),
    );
  }
}
