import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/overlays/app_overlay_motion.dart';
import 'package:sana/core/widgets/states/app_state_header.dart';
import 'package:sana/core/widgets/states/app_state_reveal.dart';
import 'package:sana/core/widgets/states/app_state_steps.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';

class AppAnimatedState extends StatefulWidget {
  const AppAnimatedState({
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
  State<AppAnimatedState> createState() => _AppAnimatedStateState();
}

class _AppAnimatedStateState extends State<AppAnimatedState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final int _totalMs;
  late final Animation<double> _headerAnimation;
  late final Animation<double> _iconAnimation;
  late final List<Animation<double>> _stepAnimations;
  late final Animation<double> _buttonAnimation;
  late final Animation<double> _inlineAnimation;
  final List<CurvedAnimation> _ownedAnimations = [];
  bool _started = false;

  bool get _isScreen => widget.variant == AppStateVariant.screen;
  bool get _isInline => widget.variant == AppStateVariant.inline;

  Animation<double> _window(int startMs, int endMs, Curve curve) {
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(startMs / _totalMs, endMs / _totalMs, curve: curve),
    );
    _ownedAnimations.add(animation);
    return animation;
  }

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

    final animated = _isScreen;
    _headerAnimation = animated
        ? _window(
            0,
            AppDurations.ms300.inMilliseconds,
            AppOverlayMotion.enterCurve,
          )
        : kAlwaysCompleteAnimation;
    _iconAnimation = animated
        ? _window(0, AppDurations.ms300.inMilliseconds, AppCurves.easeOutBack)
        : kAlwaysCompleteAnimation;
    _stepAnimations = [
      for (var i = 0; i < count; i++)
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
    final buttonStart = count == 0
        ? AppDurations.ms300.inMilliseconds
        : AppDurations.ms100.inMilliseconds +
              (count - 1) * AppDurations.ms50.inMilliseconds +
              AppDurations.ms200.inMilliseconds;
    _buttonAnimation = animated
        ? _window(
            buttonStart,
            buttonStart + AppDurations.ms200.inMilliseconds,
            AppCurves.easeOut,
          )
        : kAlwaysCompleteAnimation;
    _inlineAnimation = _isInline
        ? _window(
            0,
            AppDurations.ms200.inMilliseconds,
            AppCurves.easeOut,
          )
        : kAlwaysCompleteAnimation;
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
    for (final animation in _ownedAnimations) {
      animation.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final body = switch (widget.variant) {
      AppStateVariant.screen => _StateScreen(
        icon: widget.icon,
        title: widget.title,
        message: widget.message,
        steps: widget.steps,
        buttonLabel: widget.buttonLabel,
        onPressed: widget.onPressed,
        fillHeight: widget.fillHeight,
        headerAnimation: _headerAnimation,
        iconAnimation: _iconAnimation,
        stepAnimations: _stepAnimations,
        buttonAnimation: _buttonAnimation,
      ),
      AppStateVariant.sheet => _StateCompact(
        icon: widget.icon,
        title: widget.title,
        message: widget.message,
        steps: widget.steps,
        buttonLabel: widget.buttonLabel,
        onPressed: widget.onPressed,
        secondaryButtonLabel: widget.secondaryButtonLabel,
        onSecondaryPressed: widget.onSecondaryPressed,
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSize.p24,
          AppSize.p8,
          AppSize.p24,
          AppSize.p24,
        ),
        iconBeside: false,
        buttonGap: AppSize.p24,
        expandButton: true,
      ),
      AppStateVariant.dialog => _StateCompact(
        icon: widget.icon,
        title: widget.title,
        message: widget.message,
        steps: widget.steps,
        buttonLabel: widget.buttonLabel,
        onPressed: widget.onPressed,
        secondaryButtonLabel: widget.secondaryButtonLabel,
        onSecondaryPressed: widget.onSecondaryPressed,
        padding: EdgeInsets.all(AppSize.p20),
        iconBeside: true,
        buttonGap: AppSize.p20,
        expandButton: true,
      ),
      AppStateVariant.inline => _StateCompact(
        icon: widget.icon,
        title: widget.title,
        message: widget.message,
        steps: widget.steps,
        buttonLabel: widget.buttonLabel,
        onPressed: widget.onPressed,
        secondaryButtonLabel: widget.secondaryButtonLabel,
        onSecondaryPressed: widget.onSecondaryPressed,
        padding: EdgeInsets.all(AppSize.p16),
        iconBeside: true,
        buttonGap: AppSize.p16,
        expandButton: false,
      ),
    };

    // Inline fades as one block
    if (_isInline) {
      return AppStateReveal(animation: _inlineAnimation, child: body);
    }
    return body;
  }
}

class _StateScreen extends StatelessWidget {
  const _StateScreen({
    required this.icon,
    required this.title,
    required this.message,
    required this.steps,
    required this.buttonLabel,
    required this.onPressed,
    required this.fillHeight,
    required this.headerAnimation,
    required this.iconAnimation,
    required this.stepAnimations,
    required this.buttonAnimation,
  });

  final IconData icon;
  final String title;
  final String? message;
  final List<String> steps;
  final String? buttonLabel;
  final VoidCallback? onPressed;
  final double? fillHeight;
  final Animation<double> headerAnimation;
  final Animation<double> iconAnimation;
  final List<Animation<double>> stepAnimations;
  final Animation<double> buttonAnimation;

  @override
  Widget build(BuildContext context) {
    final fillHeight = this.fillHeight;
    if (fillHeight != null) {
      return _StateScreenBody(
        icon: icon,
        title: title,
        message: message,
        steps: steps,
        buttonLabel: buttonLabel,
        onPressed: onPressed,
        minHeight: fillHeight,
        headerAnimation: headerAnimation,
        iconAnimation: iconAnimation,
        stepAnimations: stepAnimations,
        buttonAnimation: buttonAnimation,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight;
        final minHeight = maxHeight.isFinite
            ? maxHeight
            : MediaQuery.sizeOf(context).height;
        return _StateScreenBody(
          icon: icon,
          title: title,
          message: message,
          steps: steps,
          buttonLabel: buttonLabel,
          onPressed: onPressed,
          minHeight: minHeight,
          headerAnimation: headerAnimation,
          iconAnimation: iconAnimation,
          stepAnimations: stepAnimations,
          buttonAnimation: buttonAnimation,
        );
      },
    );
  }
}

class _StateScreenBody extends StatelessWidget {
  const _StateScreenBody({
    required this.icon,
    required this.title,
    required this.message,
    required this.steps,
    required this.buttonLabel,
    required this.onPressed,
    required this.minHeight,
    required this.headerAnimation,
    required this.iconAnimation,
    required this.stepAnimations,
    required this.buttonAnimation,
  });

  final IconData icon;
  final String title;
  final String? message;
  final List<String> steps;
  final String? buttonLabel;
  final VoidCallback? onPressed;
  final double minHeight;
  final Animation<double> headerAnimation;
  final Animation<double> iconAnimation;
  final List<Animation<double>> stepAnimations;
  final Animation<double> buttonAnimation;

  @override
  Widget build(BuildContext context) {
    final buttonLabel = this.buttonLabel;
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: IntrinsicHeight(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSize.p16,
              AppSize.stp,
              AppSize.p16,
              AppSize.sbp,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppStateReveal(
                  animation: headerAnimation,
                  slide: AppSize.p8,
                  child: AppStateHeader(
                    icon: icon,
                    iconSize: AppSize.icon48,
                    title: title,
                    message: message,
                    iconBeside: false,
                    titleStyle: AppTextStyles.font20W700Primary(context),
                    iconAnimation: iconAnimation,
                  ),
                ),
                if (steps.isNotEmpty) ...[
                  AppGap.h(AppSize.p24),
                  AppStateSteps(steps: steps, animations: stepAnimations),
                ],
                const Spacer(),
                if (buttonLabel != null) ...[
                  AppGap.h(AppSize.p24),
                  AppStateReveal(
                    animation: buttonAnimation,
                    child: AppButton(
                      label: buttonLabel,
                      onPressed: onPressed,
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
}

class _StateCompact extends StatelessWidget {
  const _StateCompact({
    required this.icon,
    required this.title,
    required this.message,
    required this.steps,
    required this.buttonLabel,
    required this.onPressed,
    required this.secondaryButtonLabel,
    required this.onSecondaryPressed,
    required this.padding,
    required this.iconBeside,
    required this.buttonGap,
    required this.expandButton,
  });

  final IconData icon;
  final String title;
  final String? message;
  final List<String> steps;
  final String? buttonLabel;
  final VoidCallback? onPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;
  final EdgeInsetsGeometry padding;
  final bool iconBeside;
  final double buttonGap;
  final bool expandButton;

  @override
  Widget build(BuildContext context) {
    final buttonLabel = this.buttonLabel;
    final secondaryButtonLabel = this.secondaryButtonLabel;
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStateHeader(
            icon: icon,
            iconSize: iconBeside ? AppSize.icon32 : AppSize.icon48,
            title: title,
            message: message,
            iconBeside: iconBeside,
            titleStyle: AppTextStyles.font16W700Primary(context),
          ),
          if (steps.isNotEmpty) ...[
            AppGap.h(AppSize.p16),
            AppStateSteps(steps: steps),
          ],
          if (buttonLabel != null) ...[
            AppGap.h(buttonGap),
            if (expandButton)
              AppButton(
                label: buttonLabel,
                onPressed: onPressed,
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
                        label: buttonLabel,
                        onPressed: onPressed,
                      ),
                    ),
                    if (secondaryButtonLabel != null) ...[
                      AppGap.w(AppSize.p12),
                      Flexible(
                        child: AppTextButton(
                          label: secondaryButtonLabel,
                          onPressed: onSecondaryPressed,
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
}
