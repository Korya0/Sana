import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/cards/app_inset_card.dart';
import 'package:sana/core/widgets/overlays/app_overlay_motion.dart';
import 'package:toastification/toastification.dart';
import 'package:sana/core/constants/app_durations.dart';

enum AppToastType { info, success, error }

class AppToast {
  const AppToast._();

  static DateTime? _lastToastTime;
  static String? _lastMessage;
  static ToastificationItem? _activeToast;

  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
  }) {
    final now = DateTime.now();

    // Debounce identical toasts
    if (_lastToastTime != null &&
        _lastMessage == message &&
        now.difference(_lastToastTime!) < AppDurations.s2) {
      return;
    }
    _lastToastTime = now;
    _lastMessage = message;

    // Remove the previous toast instantly — no exit-animation window
    final previous = _activeToast;
    _activeToast = null;
    if (previous != null) {
      toastification.dismiss(previous, showRemoveAnimation: false);
    }

    _activeToast = toastification.showCustom(
      context: context,
      alignment: Alignment.topCenter,
      autoCloseDuration: AppDurations.s2,
      animationDuration: AppOverlayMotion.toastAnimationDuration(context),
      animationBuilder: AppOverlayMotion.toastTransition,
      // Resolve the bar color inside the overlay builder so an open toast
      // follows a live theme switch.
      builder: (context, _) => _ToastCard(
        message: message,
        barColor: _resolveBarColor(context, type),
      ),
    );
  }

  static Color _resolveBarColor(BuildContext context, AppToastType type) =>
      switch (type) {
        AppToastType.success => AppColorsCommon.successColor,
        AppToastType.error => context.color.errorText,
        AppToastType.info => context.color.primary,
      };
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({
    required this.message,
    required this.barColor,
  });

  final String message;
  final Color barColor;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSize.p16,
        vertical: AppSize.p12,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
          child: AppInsetCard(
            width: double.infinity,
            padding: EdgeInsets.zero,
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: AppSize.p24,
                    end: AppSize.p16,
                    top: AppSize.p12,
                    bottom: AppSize.p12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          message,
                          maxLines: AppConstants.maxTwoLines,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.font14W700Primary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: AppConstants.progressStart,
                  bottom: AppConstants.progressStart,
                  start: AppConstants.progressStart,
                  width: AppSize.w8,
                  child: ColoredBox(color: barColor),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
