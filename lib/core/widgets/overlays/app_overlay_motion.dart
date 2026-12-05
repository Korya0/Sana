import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/utils/context_extension.dart';

class AppOverlayMotion {
  const AppOverlayMotion._();

  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Duration _dialogExitDuration = Duration(milliseconds: 150);
  static const double _popupStartScale = 0.96;
  static const double _toastSlideDistance = 0.08;

  static AnimationStyle dialogAnimationStyle(BuildContext context) {
    final duration = _motionDuration(
      context,
      AppConstants.animationFast200ms,
    );
    return AnimationStyle(
      duration: duration,
      reverseDuration: _motionDuration(context, _dialogExitDuration),
      curve: enterCurve,
      reverseCurve: exitCurve,
    );
  }

  static AnimationStyle bottomSheetAnimationStyle(BuildContext context) =>
      AnimationStyle(
        duration: _motionDuration(
          context,
          AppConstants.animationNormal300ms,
        ),
        reverseDuration: _motionDuration(
          context,
          AppConstants.animationFast200ms,
        ),
        curve: enterCurve,
        reverseCurve: exitCurve,
      );

  static Duration toastAnimationDuration(BuildContext context) =>
      _motionDuration(context, AppConstants.animationFast200ms);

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
        ? -_toastSlideDistance
        : _toastSlideDistance;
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
    final reduceMotion = context.reduceMotion;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: reduceMotion ? 1 : 0,
        end: 1,
      ),
      duration: _motionDuration(
        context,
        AppConstants.animationFast200ms,
      ),
      curve: enterCurve,
      builder: (context, progress, child) {
        final scale = _popupStartScale + ((1 - _popupStartScale) * progress);
        return Opacity(
          opacity: progress,
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: child,
    );
  }

  static Duration _motionDuration(BuildContext context, Duration duration) =>
      context.reduceMotion ? Duration.zero : duration;
}
