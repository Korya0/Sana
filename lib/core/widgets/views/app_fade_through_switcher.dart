import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/constants/app_durations.dart';

/// Sequential fade-through between states: the outgoing child fades out over
/// the first half of [duration] and the incoming child fades in over the second
/// half. Both curves sit in `Interval(0.5, 1)` because [AnimatedSwitcher] runs
/// the outgoing animation backwards, which lines the two halves up end to end.
///
/// The child must carry a distinct key per state, or the switcher will not
/// animate.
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
