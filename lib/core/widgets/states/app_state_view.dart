import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/overlays/app_overlay_motion.dart';
import 'package:sana/core/widgets/animations/app_fade_through_switcher.dart';
import 'package:sana/core/constants/app_durations.dart';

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

  // Builds state
  @override
  Widget build(BuildContext context) {
    final content = _AnimatedState(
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

class _AnimatedState extends StatefulWidget {
  const _AnimatedState({
    required this.icon,
    required this.title,
    required this.message,
    required this.steps,
    required this.buttonLabel,
    required this.onPressed,
    required this.secondaryButtonLabel,
    required this.onSecondaryPressed,
    required this.variant,
    required this.fillHeight,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? message;
  final List<String> steps;
  final String? buttonLabel;
  final VoidCallback? onPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;
  final AppStateVariant variant;
  final double? fillHeight;

  @override
  State<_AnimatedState> createState() => _AnimatedStateState();
}

class _AnimatedStateState extends State<_AnimatedState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final int _totalMs;
  bool _started = false;

  bool get _isScreen => widget.variant == AppStateVariant.screen;
  bool get _isInline => widget.variant == AppStateVariant.inline;

  @override
  void initState() {
    super.initState();
    final count = widget.steps.length;
    final stepsEnd = count == 0
        ? AppDurations.ms300.inMilliseconds
        : AppDurations.ms100.inMilliseconds +
              (count - 1) * AppDurations.ms50.inMilliseconds +
              AppDurations.ms200.inMilliseconds;
    _totalMs = _isInline
        ? AppDurations.ms200.inMilliseconds
        : widget.buttonLabel == null
        ? stepsEnd
        : stepsEnd + AppDurations.ms200.inMilliseconds;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _totalMs),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    // Only screen and inline move, and never with reduce motion
    if (context.shouldReduceMotion || !(_isScreen || _isInline)) {
      _controller.value = AppConstants.progressComplete;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Animation over a time window of the controller
  Animation<double> _window(int startMs, int endMs, Curve curve) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(startMs / _totalMs, endMs / _totalMs, curve: curve),
      );

  // Builds state
  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    final animated = _isScreen;

    final header = animated
        ? _window(
            0,
            AppDurations.ms300.inMilliseconds,
            AppOverlayMotion.enterCurve,
          )
        : kAlwaysCompleteAnimation;
    final icon = animated
        ? _window(0, AppDurations.ms300.inMilliseconds, Curves.easeOutBack)
        : kAlwaysCompleteAnimation;
    final stepAnims = [
      for (var i = 0; i < steps.length; i++)
        animated
            ? _window(
                AppDurations.ms100.inMilliseconds +
                    i * AppDurations.ms50.inMilliseconds,
                AppDurations.ms100.inMilliseconds +
                    i * AppDurations.ms50.inMilliseconds +
                    AppDurations.ms200.inMilliseconds,
                AppOverlayMotion.enterCurve,
              )
            : kAlwaysCompleteAnimation,
    ];
    final buttonStart = steps.isEmpty
        ? AppDurations.ms300.inMilliseconds
        : AppDurations.ms100.inMilliseconds +
              (steps.length - 1) * AppDurations.ms50.inMilliseconds +
              AppDurations.ms200.inMilliseconds;
    final button = animated
        ? _window(
            buttonStart,
            buttonStart + AppDurations.ms200.inMilliseconds,
            Curves.easeOut,
          )
        : kAlwaysCompleteAnimation;

    final body = switch (widget.variant) {
      AppStateVariant.screen => _screen(
        context,
        header,
        icon,
        stepAnims,
        button,
      ),
      AppStateVariant.sheet => _compact(
        context,
        padding: EdgeInsets.fromLTRB(
          AppSize.p24,
          AppSize.p8,
          AppSize.p24,
          AppSize.p24,
        ),
        iconBeside: false,
        buttonGap: AppSize.p24,
        expandButton: true,
      ),
      AppStateVariant.dialog => _compact(
        context,
        padding: EdgeInsets.all(AppSize.p20),
        iconBeside: true,
        buttonGap: AppSize.p20,
        expandButton: true,
      ),
      AppStateVariant.inline => _compact(
        context,
        padding: EdgeInsets.all(AppSize.p16),
        iconBeside: true,
        buttonGap: AppSize.p16,
        expandButton: false,
      ),
    };

    // Inline fades as one block
    if (_isInline) {
      return _Reveal(
        animation: _window(
          0,
          AppDurations.ms200.inMilliseconds,
          Curves.easeOut,
        ),
        child: body,
      );
    }
    return body;
  }

  // Full screen, button pinned to the bottom
  Widget _screen(
    BuildContext context,
    Animation<double> header,
    Animation<double> icon,
    List<Animation<double>> stepAnims,
    Animation<double> button,
  ) {
    final minHeight = widget.fillHeight ?? MediaQuery.sizeOf(context).height;
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: IntrinsicHeight(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSize.p24,
              AppSize.p48,
              AppSize.p24,
              AppSize.p24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Reveal(
                  animation: header,
                  slide: AppSize.p8,
                  child: _StateHeader(
                    icon: widget.icon,
                    iconSize: AppSize.icon48,
                    title: widget.title,
                    message: widget.message,
                    iconBeside: false,
                    titleStyle: AppTextStyles.font20W700Primary(context),
                    iconAnimation: icon,
                  ),
                ),
                if (widget.steps.isNotEmpty) ...[
                  AppGap.h(AppSize.p24),
                  _StateSteps(steps: widget.steps, animations: stepAnims),
                ],
                const Spacer(),
                if (widget.buttonLabel != null) ...[
                  AppGap.h(AppSize.p24),
                  _Reveal(
                    animation: button,
                    child: AppButton(
                      label: widget.buttonLabel!,
                      onPressed: widget.onPressed,
                      isExpanded: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Sheet, dialog and inline: content height only, no scroll
  Widget _compact(
    BuildContext context, {
    required EdgeInsets padding,
    required bool iconBeside,
    required double buttonGap,
    required bool expandButton,
  }) => Padding(
    padding: padding,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StateHeader(
          icon: widget.icon,
          iconSize: iconBeside ? AppSize.icon32 : AppSize.icon48,
          title: widget.title,
          message: widget.message,
          iconBeside: iconBeside,
          titleStyle: AppTextStyles.font16W700Primary(context),
        ),
        if (widget.steps.isNotEmpty) ...[
          AppGap.h(AppSize.p16),
          _StateSteps(steps: widget.steps),
        ],
        if (widget.buttonLabel != null) ...[
          AppGap.h(buttonGap),
          if (expandButton)
            AppButton(
              label: widget.buttonLabel!,
              onPressed: widget.onPressed,
              isExpanded: true,
            )
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Flexible keeps a long label inside a narrow card
                  Flexible(
                    child: AppButton(
                      label: widget.buttonLabel!,
                      onPressed: widget.onPressed,
                    ),
                  ),
                  if (widget.secondaryButtonLabel != null) ...[
                    AppGap.w(AppSize.p12),
                    Flexible(
                      child: AppTextButton(
                        label: widget.secondaryButtonLabel!,
                        onPressed: widget.onSecondaryPressed,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ],
    ),
  );
}

class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.animation,
    required this.child,
    this.slide = AppConstants.progressStart,
  });

  final Animation<double> animation;
  final Widget child;
  final double slide;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final value = animation.value.clamp(
        AppConstants.progressStart,
        AppConstants.progressComplete,
      );
      return Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(AppConstants.progressStart, (1 - value) * slide),
          child: child,
        ),
      );
    },
  );
}

class _StateHeader extends StatelessWidget {
  const _StateHeader({
    required this.icon,
    required this.iconSize,
    required this.title,
    required this.message,
    required this.iconBeside,
    required this.titleStyle,
    this.iconAnimation = kAlwaysCompleteAnimation,
  });

  final IconData icon;
  final double iconSize;
  final String title;
  final String? message;
  final bool iconBeside;
  final TextStyle titleStyle;
  final Animation<double> iconAnimation;

  // Builds header
  @override
  Widget build(BuildContext context) {
    // Icon pops in from a smaller size
    final iconWidget = AnimatedBuilder(
      animation: iconAnimation,
      builder: (context, child) => Transform.scale(
        scale:
            AppConstants.stateIconStartScale +
            (AppConstants.scaleNormal - AppConstants.stateIconStartScale) *
                iconAnimation.value,
        alignment: AlignmentDirectional.centerStart,
        child: child,
      ),
      child: Icon(icon, size: iconSize, color: context.color.iconBrand),
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title
        Text(
          title,
          maxLines: AppConstants.maxTwoLines,
          overflow: TextOverflow.ellipsis,
          style: titleStyle,
        ),
        if (message != null) ...[
          AppGap.h(AppSize.p8),

          // Message
          Text(
            message!,
            maxLines: AppConstants.maxTwoLines,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ],
      ],
    );

    if (iconBeside) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          iconWidget,
          AppGap.w(AppSize.p12),
          Expanded(child: texts),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [iconWidget, AppGap.h(AppSize.p16), texts],
    );
  }
}

class _StateSteps extends StatelessWidget {
  const _StateSteps({required this.steps, this.animations});

  final List<String> steps;
  final List<Animation<double>>? animations;

  // Builds numbered steps
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < steps.length; i++)
        _Reveal(
          animation: animations?[i] ?? kAlwaysCompleteAnimation,
          slide: AppSize.p6,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: i == steps.length - 1
                  ? AppConstants.progressStart
                  : AppSize.p12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Number badge
                Container(
                  width: AppSize.w24,
                  height: AppSize.w24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.color.iconBrand,
                      width: AppSize.borderWidth * AppConstants.boxBorderSides,
                    ),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: AppTextStyles.font12W700Brand(context),
                  ),
                ),
                AppGap.w(AppSize.p12),

                // Step text
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: AppSize.p2),
                    child: Text(
                      steps[i],
                      style: AppTextStyles.font14W500Secondary(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class AppStateStrip extends StatelessWidget {
  const AppStateStrip({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: onRetry,
    semanticLabel: message,
    child: AppInsetCard(
      width: double.infinity,
      height: AppSize.h44,
      padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
      child: Row(
        children: [
          Icon(
            AppIcons.refresh,
            size: AppSize.icon20,
            color: context.color.iconBrand,
          ),
          AppGap.w(AppSize.p8),
          Expanded(
            child: Text(
              message,
              maxLines: AppConstants.maxOneLine,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font12W700Primary(context),
            ),
          ),
          AppGap.w(AppSize.p8),
          Icon(
            AppIcons.error,
            size: AppSize.icon20,
            color: context.color.iconBrand,
          ),
        ],
      ),
    ),
  );
}
