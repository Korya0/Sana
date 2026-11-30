import 'package:flutter/material.dart';
import 'package:sana/core/widgets/views/app_permission_state.dart';

// Legacy wrapper — delegates to AppPermissionState.
// Use AppPermissionState directly for new callers.
class NotificationStateView extends StatelessWidget {
  const NotificationStateView._({
    required this.child,
  });

  final Widget child;

  // Permission rationale
  factory NotificationStateView.permission({
    required VoidCallback onAllow,
  }) =>
      NotificationStateView._(
        child: AppPermissionState.notificationPermission(onAllow: onAllow),
      );

  // Permission denied
  factory NotificationStateView.denied({
    required VoidCallback onOpenSettings,
  }) =>
      NotificationStateView._(
        child: AppPermissionState.notificationDenied(
          onOpenSettings: onOpenSettings,
        ),
      );

  // Battery optimization guidance
  factory NotificationStateView.battery({
    required VoidCallback onOpenSettings,
  }) =>
      NotificationStateView._(
        child: AppPermissionState.batteryOptimization(
          onOpenSettings: onOpenSettings,
        ),
      );

  // Exact alarm permission
  factory NotificationStateView.exact({
    required VoidCallback onOpenSettings,
  }) =>
      NotificationStateView._(
        child: AppPermissionState.exactAlarm(
          onOpenSettings: onOpenSettings,
        ),
      );

  @override
  Widget build(BuildContext context) => child;
}
