import 'package:flutter/material.dart';
import 'package:quran_library/quran_library.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/quran/presentation/widgets/quran_help/quran_help_preview_widgets.dart';

class QuranLongPressIllustration extends StatefulWidget {
  const QuranLongPressIllustration({super.key});

  @override
  State<QuranLongPressIllustration> createState() =>
      _QuranLongPressIllustrationState();
}

class _QuranLongPressIllustrationState extends State<QuranLongPressIllustration>
    with SingleTickerProviderStateMixin {
  static const _defaultBookmarkColors = [0xAAFFD354, 0xAAF36077, 0xAA00CD00];

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.s3);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.shouldReduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final reduceMotion = context.shouldReduceMotion;
    final menuStyle = AyahMenuStyle.defaults(
      isDark: context.isDark,
      context: context,
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = reduceMotion ? AppConstants.opacityMuted : _controller.value;
        final isPressed = t >= 0.15 && t <= 0.85;
        final overlayOpacity = reduceMotion
            ? AppConstants.opacityFull
            : _overlayOpacity(t);
        final touchScale = isPressed && t < 0.35
            ? AppConstants.qiblaCheckmarkStartScale
            : AppConstants.scaleNormal;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pixel-accurate AyahMenuDialog replica
              Opacity(
                opacity: overlayOpacity,
                child: _RealAyahMenuPreview(menuStyle: menuStyle),
              ),
              AppGap.h(AppSize.p16),

              // Two short ayahs side by side in authentic mushaf styling
              Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        buildQuranHelpAyahSpan(
                          context,
                          text: AppStrings.quranHelpSampleAyahOne,
                          arabicNumber: '١',
                          backgroundColor: isPressed
                              ? color.primary.withValues(
                                  alpha: AppConstants.opacitySubtle,
                                )
                              : null,
                        ),
                        const TextSpan(text: '  '),
                        buildQuranHelpAyahSpan(
                          context,
                          text: AppStrings.quranHelpSampleAyahTwo,
                          arabicNumber: '٢',
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (!reduceMotion && t >= 0.1 && t <= 0.45)
                    Padding(
                      padding: EdgeInsetsDirectional.only(start: AppSize.p48),
                      child: QuranHelpTouchIndicator(scale: touchScale),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  double _overlayOpacity(double t) {
    if (t < 0.3) return AppConstants.opacityTransparent;
    if (t < 0.42) return (t - 0.3) / 0.12;
    if (t <= 0.8) return AppConstants.opacityFull;
    if (t <= 0.92) return 1 - ((t - 0.8) / 0.12);
    return AppConstants.opacityTransparent;
  }
}

class _RealAyahMenuPreview extends StatelessWidget {
  const _RealAyahMenuPreview({required this.menuStyle});

  final AyahMenuStyle menuStyle;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final dividerColor =
        menuStyle.dividerColor ??
        color.primary.withValues(alpha: AppConstants.opacitySubtle);
    final bookmarkColors =
        menuStyle.bookmarkColorCodes ??
        QuranLongPressIllustrationStateDefaults.bookmarkColors;
    final iconColor = color.primary;
    final bookmarkIcon = menuStyle.bookmarkIconData ?? AppIcons.bookmark;

    return Container(
      decoration: BoxDecoration(
        color:
            menuStyle.backgroundColor ?? color.secondaryScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(
          menuStyle.outerBorderRadius ?? AppSize.r8,
        ),
        boxShadow: menuStyle.boxShadow,
      ),
      child: Container(
        margin: menuStyle.margin ?? EdgeInsets.all(AppSize.p4),
        padding:
            menuStyle.padding ??
            EdgeInsets.symmetric(
              horizontal: AppSize.p6,
              vertical: AppSize.p2,
            ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            menuStyle.borderRadius ?? AppSize.r6,
          ),
          border: Border.all(
            width: menuStyle.borderWidth ?? AppSize.p2,
            color:
                menuStyle.borderColor ??
                color.primary.withValues(alpha: AppConstants.opacitySubtle),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MenuActionItem(
                icon: menuStyle.playIconData ?? AppIcons.play,
                iconColor: iconColor,
                label: AppStrings.quranAudio,
              ),
              _MenuDivider(color: dividerColor),
              _MenuActionItem(
                icon: menuStyle.tafsirIconData ?? AppIcons.tafsir,
                iconColor: iconColor,
                label: AppStrings.quranTafsir,
              ),
              _MenuDivider(color: dividerColor),
              _MenuActionItem(
                icon: menuStyle.copyIconData ?? AppIcons.copy,
                iconColor: iconColor,
                label: AppStrings.copy,
              ),
              _MenuDivider(color: dividerColor),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final code in bookmarkColors)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppSize.p4),
                          child: Icon(
                            bookmarkIcon,
                            color: Color(code),
                            size: AppSize.icon16,
                          ),
                        ),
                    ],
                  ),
                  AppGap.h(AppSize.p2),
                  Text(
                    AppStrings.quranBookmarks,
                    style: AppTextStyles.withOverrides(
                      AppTextStyles.font11W700Primary(context),
                      fontSize: AppSize.f10,
                    ).copyWith(height: AppConstants.lineHeightCompact),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuranLongPressIllustrationStateDefaults {
  const QuranLongPressIllustrationStateDefaults._();

  static const bookmarkColors =
      _QuranLongPressIllustrationState._defaultBookmarkColors;
}

class _MenuActionItem extends StatelessWidget {
  const _MenuActionItem({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: AppSize.p4),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSize.icon16, color: iconColor),
        AppGap.h(AppSize.p2),
        Text(
          label,
          style: AppTextStyles.withOverrides(
            AppTextStyles.font11W700Primary(context),
            fontSize: AppSize.f10,
          ).copyWith(height: AppConstants.lineHeightCompact),
        ),
      ],
    ),
  );
}

class _MenuDivider extends StatelessWidget {
  const _MenuDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: AppSize.dividerThickness,
    height: AppSize.h30,
    margin: EdgeInsets.symmetric(horizontal: AppSize.p2),
    color: color,
  );
}
