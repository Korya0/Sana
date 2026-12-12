import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';

/// Shared touch ripple + dot indicator for Azkar help animations.
class AzkarHelpTouchIndicator extends StatelessWidget {
  const AzkarHelpTouchIndicator({
    required this.pressProgress,
    super.key,
  });

  final double pressProgress;

  @override
  Widget build(BuildContext context) {
    final primary = context.color.primary;
    final outerSize = AppSize.w24 + (AppSize.p8 * pressProgress);
    final innerSize = AppSize.p12 - (AppSize.p2 * pressProgress);

    return SizedBox(
      width: AppSize.w40,
      height: AppSize.h40,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: outerSize,
              height: outerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withValues(
                  alpha:
                      AppConstants.opacitySubtle +
                      (AppConstants.opacitySubtle * pressProgress),
                ),
                border: Border.all(
                  color: primary.withValues(alpha: AppConstants.opacityMuted),
                  width: AppSize.borderWidth,
                ),
              ),
            ),
            Container(
              width: innerSize,
              height: innerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary,
                border: Border.all(
                  color: context.color.secondaryScaffoldBackgroundColor,
                  width: AppSize.borderWidth,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pixel-accurate mini preview of the Azkar options bottom sheet with the
/// haptic feedback and volume-button counting toggles.
class AzkarHelpOptionsSheetPreview extends StatelessWidget {
  const AzkarHelpOptionsSheetPreview({
    required this.hapticEnabled,
    required this.volumeEnabled,
    super.key,
    this.highlightedRow,
    this.touchOpacity = 0,
    this.touchPress = 0,
  });

  final bool hapticEnabled;
  final bool volumeEnabled;
  final int? highlightedRow;
  final double touchOpacity;
  final double touchPress;

  @override
  Widget build(BuildContext context) {
    final color = context.color;

    return Container(
      width: AppSize.w260 - AppSize.w40,
      decoration: BoxDecoration(
        color: color.secondaryScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppSize.r16),
        border: Border.all(
          color: color.dividerColor,
          width: AppSize.borderWidth,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSize.p12,
              vertical: AppSize.p8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.azkarOptions,
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font12W700Primary(context),
                  ),
                ),
                Icon(
                  AppIcons.close,
                  size: AppSize.icon16,
                  color: color.iconNeutral,
                ),
              ],
            ),
          ),
          const AppDivider(),
          Padding(
            padding: EdgeInsets.all(AppSize.p8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _OptionsTogglePreviewRow(
                  icon: AppIcons.vibration,
                  label: AppStrings.hapticFeedback,
                  enabled: hapticEnabled,
                  showTouch: highlightedRow == 0 && touchOpacity > 0,
                  touchOpacity: touchOpacity,
                  touchPress: touchPress,
                ),
                AppGap.h(AppSize.p4),
                _OptionsTogglePreviewRow(
                  icon: AppIcons.volume,
                  label: AppStrings.volumeButtonCount,
                  enabled: volumeEnabled,
                  showTouch: highlightedRow == 1 && touchOpacity > 0,
                  touchOpacity: touchOpacity,
                  touchPress: touchPress,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionsTogglePreviewRow extends StatelessWidget {
  const _OptionsTogglePreviewRow({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.showTouch,
    required this.touchOpacity,
    required this.touchPress,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final bool showTouch;
  final double touchOpacity;
  final double touchPress;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    return Stack(
      clipBehavior: Clip.none,
      alignment: AlignmentDirectional.centerEnd,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSize.p6,
            vertical: AppSize.p4,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSize.r8),
            color: enabled
                ? color.primary.withValues(alpha: AppConstants.opacityGhost)
                : AppColorsCommon.transparent,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: AppSize.icon16,
                color: enabled ? color.primary : color.iconNeutral,
              ),
              AppGap.w(AppSize.p6),
              Expanded(
                child: Text(
                  label,
                  maxLines: AppConstants.maxOneLine,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font11W700Primary(context),
                ),
              ),
              AppGap.w(AppSize.p4),
              Transform.scale(
                scale: AppConstants.scaleSwitch * AppConstants.scaleSwitch,
                child: Switch(
                  value: enabled,
                  activeThumbColor: color.primary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: null,
                ),
              ),
            ],
          ),
        ),
        if (showTouch)
          PositionedDirectional(
            end: AppSize.p8,
            child: Opacity(
              opacity: touchOpacity,
              child: AzkarHelpTouchIndicator(pressProgress: touchPress),
            ),
          ),
      ],
    );
  }
}

/// Phone emulator frame used by the haptic and volume-button help pages.
class AzkarHelpPhoneEmulator extends StatelessWidget {
  const AzkarHelpPhoneEmulator({
    required this.screenChild,
    super.key,
    this.vibrationPhase = 0,
    this.isVibrating = false,
    this.showVolumeButtons = false,
    this.volumePressProgress = 0,
  });

  final Widget screenChild;
  final double vibrationPhase;
  final bool isVibrating;
  final bool showVolumeButtons;
  final double volumePressProgress;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final dx = isVibrating
        ? math.sin(vibrationPhase * math.pi * 12) * AppSize.p4
        : 0.0;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        if (isVibrating)
          CustomPaint(
            size: Size(AppSize.w72 + AppSize.w24, AppSize.h135),
            painter: _VibrationWavesPainter(
              color: color.primary.withValues(
                alpha:
                    AppConstants.opacityMuted +
                    (AppConstants.opacityMuted *
                        math.sin(vibrationPhase * math.pi * 4).abs()),
              ),
              strokeWidth: AppSize.borderWidth * 1.5,
            ),
          ),
        Transform.translate(
          offset: Offset(dx, 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showVolumeButtons)
                _SideVolumeButtons(
                  pressProgress: volumePressProgress,
                ),
              Container(
                width: AppSize.w72 + AppSize.w8,
                height: AppSize.h135,
                padding: EdgeInsets.all(AppSize.p4),
                decoration: BoxDecoration(
                  color: color.secondaryScaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(AppSize.r18),
                  border: Border.all(
                    color: isVibrating ? color.primary : color.iconNeutral,
                    width: AppSize.borderWidth * 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: AppSize.w24,
                      height: AppSize.p4,
                      margin: EdgeInsets.only(bottom: AppSize.p4),
                      decoration: BoxDecoration(
                        color: color.dividerColor,
                        borderRadius: BorderRadius.circular(
                          AppSize.circularRadius,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(AppSize.p6),
                        decoration: BoxDecoration(
                          color: color.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(AppSize.r12),
                          border: Border.all(
                            color: color.dividerColor,
                            width: AppSize.borderWidth,
                          ),
                        ),
                        child: screenChild,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SideVolumeButtons extends StatelessWidget {
  const _SideVolumeButtons({required this.pressProgress});

  final double pressProgress;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final isPressed = pressProgress > 0.05;
    final activeColor = isPressed ? color.primary : color.iconNeutral;
    final pressShift = pressProgress * AppSize.p2;

    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: AppSize.p24),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.translate(
                offset: Offset(pressShift, 0),
                child: Container(
                  width: AppSize.p4,
                  height: AppSize.h18,
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(AppSize.r4),
                    ),
                  ),
                ),
              ),
              AppGap.h(AppSize.p4),
              Container(
                width: AppSize.p4,
                height: AppSize.h18,
                decoration: BoxDecoration(
                  color: color.dividerColor,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(AppSize.r4),
                  ),
                ),
              ),
            ],
          ),
          if (isPressed)
            PositionedDirectional(
              start: -AppSize.p24,
              top: -AppSize.p8,
              child: Opacity(
                opacity: pressProgress.clamp(0.0, 1.0),
                child: AzkarHelpTouchIndicator(pressProgress: pressProgress),
              ),
            ),
        ],
      ),
    );
  }
}

class _VibrationWavesPainter extends CustomPainter {
  const _VibrationWavesPainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    final centerY = size.height / 2;
    for (var i = 0; i < 2; i++) {
      final spread = AppSize.p6 + (i * AppSize.p6);
      final arcHeight = AppSize.h18 + (i * AppSize.h12);

      final leftRect = Rect.fromCenter(
        center: Offset(spread + AppSize.p4, centerY),
        width: AppSize.p8,
        height: arcHeight,
      );
      canvas.drawArc(leftRect, math.pi * 0.7, math.pi * 0.6, false, paint);

      final rightRect = Rect.fromCenter(
        center: Offset(size.width - spread - AppSize.p4, centerY),
        width: AppSize.p8,
        height: arcHeight,
      );
      canvas.drawArc(rightRect, -math.pi * 0.3, math.pi * 0.6, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _VibrationWavesPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
