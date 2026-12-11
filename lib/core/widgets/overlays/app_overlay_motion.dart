import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/context_extension.dart';

class AppOverlayMotion {
  const AppOverlayMotion._();

  static const Curve enterCurve = AppCurves.easeOutCubic;
  static const Curve exitCurve = AppCurves.easeInCubic;

  static AnimationStyle dialogAnimationStyle(BuildContext context) {
    final duration = _motionDuration(
      context,
      AppDurations.ms200,
    );
    return AnimationStyle(
      duration: duration,
      reverseDuration: _motionDuration(context, AppDurations.ms150),
      curve: enterCurve,
      reverseCurve: exitCurve,
    );
  }

  static AnimationStyle bottomSheetAnimationStyle(BuildContext context) =>
      AnimationStyle(
        duration: _motionDuration(
          context,
          AppDurations.ms300,
        ),
        reverseDuration: _motionDuration(
          context,
          AppDurations.ms200,
        ),
        curve: enterCurve,
        reverseCurve: exitCurve,
      );

  static Duration toastAnimationDuration(BuildContext context) =>
      _motionDuration(context, AppDurations.ms200);

  static Widget toastTransition(
    BuildContext context,
    Animation<double> animation,
    Alignment alignment,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: enterCurve,
      reverseCurve: exitCurve,
    );
    final verticalDistance = alignment.y < 0
        ? -AppConstants.toastSlideDistance
        : AppConstants.toastSlideDistance;
    final slide = Tween<Offset>(
      begin: Offset(0, verticalDistance),
      end: Offset.zero,
    ).animate(curved);

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(position: slide, child: child),
    );
  }

  static Widget popupTransition(BuildContext context, Widget child) {
    final shouldReduceMotion = context.shouldReduceMotion;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: shouldReduceMotion
            ? AppConstants.progressComplete
            : AppConstants.progressStart,
        end: AppConstants.progressComplete,
      ),
      duration: _motionDuration(
        context,
        AppDurations.ms200,
      ),
      curve: enterCurve,
      builder: (context, progress, child) {
        final scale =
            AppConstants.popupStartScale +
            ((1 - AppConstants.popupStartScale) * progress);
        return FadeTransition(
          opacity: AlwaysStoppedAnimation<double>(progress),
          child: ScaleTransition(
            scale: AlwaysStoppedAnimation<double>(scale),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  static Duration _motionDuration(BuildContext context, Duration duration) =>
      context.shouldReduceMotion ? Duration.zero : duration;
}
