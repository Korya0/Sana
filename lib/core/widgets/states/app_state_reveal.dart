import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';

class AppStateReveal extends StatelessWidget {
  const AppStateReveal({
    required this.animation,
    required this.child,
    super.key,
    this.slide = 0,
  });

  final Animation<double> animation;
  final Widget child;
  final double slide;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animation,
    child: AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final value = animation.value.clamp(
          AppConstants.progressStart,
          AppConstants.progressComplete,
        );
        return Transform.translate(
          offset: Offset(AppConstants.progressStart, (1 - value) * slide),
          child: child,
        );
      },
    ),
  );
}
