import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_library/quran_library.dart'
    show QuranLibraryIcon, QuranLibraryIconType;
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_icon_label_button.dart';
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/core/widgets/toolbars/app_action_toolbar.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';

class QuranReadingSection extends StatelessWidget {
  const QuranReadingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final iconColor = context.color.iconPrimary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(title: AppStrings.quranReadingTitle),
        AppGap.h(AppSize.p8),
        AppActionToolbar(
          direction: Axis.horizontal,
          shouldSpreadHorizontally: true,
          items: [
            _QuickActionItem(
              width: AppSize.w88,
              icon: AppIcons.play,
              label: AppStrings.quranStartReading,
              iconColor: iconColor,
              onPressed: () => context.push(AppRoutes.quranReaderView),
            ),
            _QuickActionItem(
              width: AppSize.w52,
              iconWidget: QuranLibraryIcon(
                type: QuranLibraryIconType.menu,
                size: AppSize.icon20,
                color: iconColor,
              ),
              label: AppStrings.quranIndex,
              iconColor: iconColor,
              onPressed: () => _openReader(
                context,
                QuranLibraryShortcut.tab,
              ),
            ),
            _QuickActionItem(
              width: AppSize.w52,
              icon: AppIcons.search,
              label: AppStrings.quranSearch,
              iconColor: iconColor,
              onPressed: () => _openReader(
                context,
                QuranLibraryShortcut.quranSearch,
              ),
            ),
            _QuickActionItem(
              width: AppSize.w52,
              icon: AppIcons.bookmark,
              label: AppStrings.quranBookmarks,
              iconColor: iconColor,
              onPressed: () => _openReader(
                context,
                QuranLibraryShortcut.quranBookmarks,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _openReader(BuildContext context, QuranLibraryShortcut shortcut) {
    context.push(AppRoutes.quranReaderView, extra: shortcut);
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.width,
    required this.label,
    required this.iconColor,
    required this.onPressed,
    this.icon,
    this.iconWidget,
  }) : assert((icon == null) != (iconWidget == null));

  final double width;
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final Color iconColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final resolvedWidth = math.max(
      width,
      math.max(AppSize.h48, AppConstants.minTapTarget),
    );
    return ConstrainedBox(
      constraints: BoxConstraints.tightFor(width: resolvedWidth),
      child: AppIconLabelButton(
        icon: icon,
        iconWidget: iconWidget,
        label: label,
        iconColor: iconColor,
        minWidth: resolvedWidth,
        isFilled: false,
        onPressed: onPressed,
      ),
    );
  }
}
