import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/constants/app_durations.dart';

class AppFadeThroughSwitcher extends StatelessWidget {
  const AppFadeThroughSwitcher({
    required this.child,
    super.key,
    this.duration = AppDurations.ms200,
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: context.shouldReduceMotion ? Duration.zero : duration,
    switchInCurve: const Interval(
      AppConstants.fadeThroughHalfInterval,
      AppConstants.progressComplete,
      curve: Curves.easeOut,
    ),
    switchOutCurve: const Interval(
      AppConstants.fadeThroughHalfInterval,
      AppConstants.progressComplete,
      curve: Curves.easeIn,
    ),
    layoutBuilder: (current, previous) => Stack(
      fit: StackFit.passthrough,
      children: [...previous, ?current],
    ),
    child: child,
  );
}
