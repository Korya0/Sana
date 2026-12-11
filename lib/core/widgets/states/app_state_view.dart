import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/animations/app_fade_through_switcher.dart';
import 'package:sana/core/widgets/states/app_state_animated.dart';

enum AppStateVariant { screen, sheet, dialog, inline }

class AppStateView extends StatelessWidget {
  const AppStateView({
    required this.icon,
    required this.title,
    super.key,
    this.message,
    this.steps = const [],
    this.buttonLabel,
    this.onPressed,
    this.secondaryButtonLabel,
    this.onSecondaryPressed,
    this.variant = AppStateVariant.screen,
    this.fillHeight,
  }) : assert(
         (buttonLabel == null) == (onPressed == null),
         'buttonLabel and onPressed go together',
       ),
       assert(
         (secondaryButtonLabel == null) == (onSecondaryPressed == null),
         'secondaryButtonLabel and onSecondaryPressed go together',
       ),
       assert(
         secondaryButtonLabel == null || variant == AppStateVariant.inline,
         'secondaryButtonLabel/onSecondaryPressed require variant == inline',
       );

  // Empty state
  const AppStateView.empty({
    super.key,
    this.title = AppStrings.emptyTitle,
    this.message,
    this.variant = AppStateVariant.screen,
    this.fillHeight,
  }) : icon = AppIcons.empty,
       steps = const [],
       buttonLabel = null,
       onPressed = null,
       secondaryButtonLabel = null,
       onSecondaryPressed = null;

  // Error state
  const AppStateView.error({
    required String this.message,
    super.key,
    VoidCallback? onRetry,
    this.variant = AppStateVariant.screen,
    this.fillHeight,
  }) : icon = AppIcons.error,
       title = AppStrings.errorWidgetTitle,
       steps = const [],
       buttonLabel = onRetry == null ? null : AppStrings.tryAgain,
       onPressed = onRetry,
       secondaryButtonLabel = null,
       onSecondaryPressed = null;

  // Notification permission rationale
  factory AppStateView.notificationPermission({
    required VoidCallback onAllow,
    Key? key,
    AppStateVariant variant = AppStateVariant.sheet,
    double? fillHeight,
  }) => AppStateView(
    key: key,
    icon: AppIcons.info,
    title: AppStrings.notificationPermissionTitle,
    steps: const [AppStrings.notificationPermissionStep],
    buttonLabel: AppStrings.notificationAllow,
    onPressed: onAllow,
    variant: variant,
    fillHeight: fillHeight,
  );

  // Notification permission denied
  factory AppStateView.notificationDenied({
    required VoidCallback onOpenSettings,
    Key? key,
    AppStateVariant variant = AppStateVariant.sheet,
    double? fillHeight,
  }) => AppStateView(
    key: key,
    icon: AppIcons.error,
    title: AppStrings.notificationDeniedTitle,
    steps: const [
      AppStrings.permissionDeniedOpenSettings,
      AppStrings.permissionDeniedPermissions,
      AppStrings.notificationDeniedSearch,
      AppStrings.permissionDeniedAllow,
    ],
    buttonLabel: AppStrings.openSettings,
    onPressed: onOpenSettings,
    variant: variant,
    fillHeight: fillHeight,
  );

  // Microphone permission rationale
  factory AppStateView.microphonePermission({
    required VoidCallback onAllow,
    Key? key,
    AppStateVariant variant = AppStateVariant.sheet,
    double? fillHeight,
  }) => AppStateView(
    key: key,
    icon: AppIcons.info,
    title: AppStrings.microphonePermissionTitle,
    steps: const [AppStrings.microphonePermissionStep],
    buttonLabel: AppStrings.microphoneAllow,
    onPressed: onAllow,
    variant: variant,
    fillHeight: fillHeight,
  );

  // Microphone permission denied
  factory AppStateView.microphoneDenied({
    required VoidCallback onOpenSettings,
    Key? key,
    AppStateVariant variant = AppStateVariant.sheet,
    double? fillHeight,
  }) => AppStateView(
    key: key,
    icon: AppIcons.error,
    title: AppStrings.microphoneDeniedTitle,
    steps: const [
      AppStrings.permissionDeniedOpenSettings,
      AppStrings.permissionDeniedPermissions,
      AppStrings.microphoneDeniedSearch,
      AppStrings.permissionDeniedAllow,
    ],
    buttonLabel: AppStrings.openSettings,
    onPressed: onOpenSettings,
    variant: variant,
    fillHeight: fillHeight,
  );

  // Battery optimization guidance
  factory AppStateView.batteryOptimization({
    required VoidCallback onOpenSettings,
    Key? key,
    AppStateVariant variant = AppStateVariant.sheet,
    double? fillHeight,
  }) => AppStateView(
    key: key,
    icon: AppIcons.tuning,
    title: AppStrings.batteryOptimizationTitle,
    steps: const [AppStrings.batteryOptimizationStep],
    buttonLabel: AppStrings.batteryOptimizationAction,
    onPressed: onOpenSettings,
    variant: variant,
    fillHeight: fillHeight,
  );

  // Exact alarm permission
  factory AppStateView.exactAlarm({
    required VoidCallback onOpenSettings,
    Key? key,
    AppStateVariant variant = AppStateVariant.sheet,
    double? fillHeight,
  }) => AppStateView(
    key: key,
    icon: AppIcons.info,
    title: AppStrings.exactAlarmTitle,
    steps: const [AppStrings.exactAlarmMessage],
    buttonLabel: AppStrings.exactAlarmAction,
    onPressed: onOpenSettings,
    variant: variant,
    fillHeight: fillHeight,
  );

  final IconData icon;
  final String title;
  final String? message;
  final List<String> steps;
  final String? buttonLabel;
  final VoidCallback? onPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;
  final AppStateVariant variant;

  /// Height floor for [AppStateVariant.screen]. Sliver callers pass the
  /// remaining sliver extent so fitting content never scrolls.
  final double? fillHeight;

  @override
  Widget build(BuildContext context) {
    final content = AppAnimatedState(
      key: ValueKey(
        '$icon|$title|$message|${steps.length}|'
        '$buttonLabel|$secondaryButtonLabel',
      ),
      icon: icon,
      title: title,
      message: message,
      steps: steps,
      buttonLabel: buttonLabel,
      onPressed: onPressed,
      secondaryButtonLabel: secondaryButtonLabel,
      onSecondaryPressed: onSecondaryPressed,
      variant: variant,
      fillHeight: fillHeight,
    );

    // Sheet and dialog move with their own route, no switcher
    if (variant == AppStateVariant.sheet || variant == AppStateVariant.dialog) {
      return content;
    }

    // Sequential fade-through when the state changes
    return AppFadeThroughSwitcher(child: content);
  }
}
