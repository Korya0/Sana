import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/overlays/app_overlay_motion.dart';
import 'package:sana/core/widgets/states/app_state_header.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/core/widgets/states/app_state_reveal.dart';
import 'package:sana/core/widgets/states/app_state_steps.dart';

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
  State<AppAnimatedState> createState() => AppAnimatedStateState();
}

class AppAnimatedStateState extends State<AppAnimatedState>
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
      return AppStateReveal(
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
                AppStateReveal(
                  animation: header,
                  slide: AppSize.p8,
                  child: AppStateHeader(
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
                  AppStateSteps(steps: widget.steps, animations: stepAnims),
                ],
                const Spacer(),
                if (widget.buttonLabel != null) ...[
                  AppGap.h(AppSize.p24),
                  AppStateReveal(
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
        AppStateHeader(
          icon: widget.icon,
          iconSize: iconBeside ? AppSize.icon32 : AppSize.icon48,
          title: widget.title,
          message: widget.message,
          iconBeside: iconBeside,
          titleStyle: AppTextStyles.font16W700Primary(context),
        ),
        if (widget.steps.isNotEmpty) ...[
          AppGap.h(AppSize.p16),
          AppStateSteps(steps: widget.steps),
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
