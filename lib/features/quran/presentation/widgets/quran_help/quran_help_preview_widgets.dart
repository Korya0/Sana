import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:quran_library/quran_library.dart';
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';

InlineSpan buildQuranHelpAyahSpan(
  BuildContext context, {
  required String text,
  required String arabicNumber,
  double? fontSize,
  double wordOpacity = AppConstants.opacityFull,
  Color? backgroundColor,
}) {
  final color = context.color;
  final resolvedFontSize = fontSize ?? AppSize.f14;
  final ayahTextStyle = AppTextStyles.withOverrides(
    AppTextStyles.fontQuran24W400Primary(context),
    fontSize: resolvedFontSize,
    color: color.textPrimary.withValues(alpha: wordOpacity),
  ).copyWith(backgroundColor: backgroundColor);
  final numberStyle = TextStyle(
    fontFamily: 'ayahNumber',
    package: 'quran_library',
    fontSize: resolvedFontSize + AppSize.p4,
    height: AppConstants.lineHeightDialog,
    color: color.primary,
    backgroundColor: backgroundColor,
  );

  return TextSpan(
    children: [
      TextSpan(text: text, style: ayahTextStyle),
      TextSpan(text: '\u202F$arabicNumber\u202F', style: numberStyle),
    ],
  );
}

class QuranHelpTouchIndicator extends StatelessWidget {
  const QuranHelpTouchIndicator({required this.scale, super.key});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    return Transform.scale(
      scale: scale,
      child: Container(
        width: AppSize.w24,
        height: AppSize.w24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.primary.withValues(alpha: AppConstants.opacityFaint),
          border: Border.all(
            color: color.primary,
            width: AppSize.borderWidth,
          ),
        ),
      ),
    );
  }
}

class QuranHelpTopBarPreview extends StatelessWidget {
  const QuranHelpTopBarPreview({
    this.isTasmeeActive = false,
    this.isAutoScrollActive = false,
    this.showTasmeeTap = false,
    this.showAutoScrollTap = false,
    this.tapScale = AppConstants.scaleNormal,
    super.key,
  });

  final bool isTasmeeActive;
  final bool isAutoScrollActive;
  final bool showTasmeeTap;
  final bool showAutoScrollTap;
  final double tapScale;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final topBarDefaults = QuranTopBarStyle.defaults(
      isDark: context.isDark,
      context: context,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSize.p6,
        vertical: AppSize.p4,
      ),
      decoration: BoxDecoration(
        color:
            topBarDefaults.backgroundColor ??
            color.secondaryScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppSize.r12),
        border: Border.all(
          color: color.dividerColor,
          width: AppSize.borderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color:
                topBarDefaults.shadowColor ??
                color.textPrimary.withValues(alpha: AppConstants.opacityGhost),
            blurRadius: AppSize.p4,
            offset: Offset(0, AppSize.p2),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TopBarItem(
              iconWidget: SvgPicture.asset(
                AppAssets.quranBackArrow,
                height: AppSize.icon10,
                colorFilter: ColorFilter.mode(
                  color.iconPrimary,
                  BlendMode.srcIn,
                ),
              ),
              label: AppStrings.back,
              isActive: true,
            ),
            const _TopBarDivider(),
            _TopBarItem(
              iconWidget: QuranLibraryIcon(
                type: QuranLibraryIconType.menu,
                size: AppSize.icon10,
                color: color.iconPrimary,
              ),
              label: AppStrings.quranIndex,
              isActive: true,
            ),
            const _TopBarDivider(),
            _TopBarItem(
              iconWidget: QuranLibraryIcon(
                type: QuranLibraryIconType.fonts,
                size: AppSize.icon10,
                color: color.iconPrimary,
              ),
              label: AppStrings.quranFonts,
              isActive: true,
            ),
            AppGap.w(AppSize.p12),
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                _TopBarItem(
                  iconWidget: Icon(
                    AppIcons.microphone,
                    size: AppSize.icon10,
                    color: isTasmeeActive
                        ? color.iconPrimary
                        : color.iconDisabled,
                  ),
                  label: isTasmeeActive
                      ? AppStrings.quranTasmeeEnabled
                      : AppStrings.quranTasmeeDisabled,
                  isActive: isTasmeeActive,
                ),
                if (showTasmeeTap) QuranHelpTouchIndicator(scale: tapScale),
              ],
            ),
            const _TopBarDivider(),
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                _TopBarItem(
                  iconWidget: QuranLibraryIcon(
                    type: QuranLibraryIconType.autoScroll,
                    size: AppSize.icon10,
                    color: isAutoScrollActive
                        ? color.iconPrimary
                        : color.iconDisabled,
                  ),
                  label: isAutoScrollActive
                      ? AppStrings.quranAutoScrollEnabled
                      : AppStrings.quranAutoScrollDisabled,
                  isActive: isAutoScrollActive,
                ),
                if (showAutoScrollTap) QuranHelpTouchIndicator(scale: tapScale),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBarItem extends StatelessWidget {
  const _TopBarItem({
    required this.iconWidget,
    required this.label,
    required this.isActive,
  });

  final Widget iconWidget;
  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSize.p4,
        vertical: AppSize.p2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: AppSize.icon10,
            child: Center(child: iconWidget),
          ),
          AppGap.h(AppSize.p2),
          Text(
            label,
            style: AppTextStyles.withOverrides(
              AppTextStyles.font11W700Primary(context),
              fontSize: AppSize.f10,
              color: isActive ? color.textPrimary : color.textDisabled,
            ).copyWith(height: AppConstants.lineHeightCompact),
          ),
        ],
      ),
    );
  }
}

class _TopBarDivider extends StatelessWidget {
  const _TopBarDivider();

  @override
  Widget build(BuildContext context) => Container(
    width: AppSize.dividerThickness,
    height: AppSize.h18,
    margin: EdgeInsets.symmetric(horizontal: AppSize.p2),
    color: context.color.dividerColor,
  );
}
