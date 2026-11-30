import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_icon_label_button.dart';
import 'package:sana/core/widgets/headers/app_section_header.dart';
import 'package:sana/core/widgets/toolbars/app_action_toolbar.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';

class QuranHomeView extends StatelessWidget {
  const QuranHomeView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSize.contentMaxWidth,
          ),
          child: Padding(
            padding: AppSize.shp,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppSectionHeader(
                  title: AppStrings.quranQuickActions,
                ),
                AppGap.h(AppSize.p8),
                AppActionToolbar(
                  direction: Axis.horizontal,
                  spreadHorizontally: true,
                  items: _quickActionItems(context),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  void _openReader(BuildContext context, QuranLibraryShortcut shortcut) {
    context.push(AppRoutes.quranReaderView, extra: shortcut);
  }

  List<Widget> _quickActionItems(BuildContext context) => [
    _quickActionItem(
      width: AppSize.w52,
      icon: AppIcons.play,
      label: AppStrings.quranContinueShort,
      onPressed: () => context.push(AppRoutes.quranReaderView),
    ),
    _quickActionItem(
      width: AppSize.w52,
      icon: AppIcons.list,
      label: AppStrings.quranIndex,
      onPressed: () => _openReader(context, QuranLibraryShortcut.quranIndex),
    ),
    _quickActionItem(
      width: AppSize.w52,
      icon: AppIcons.search,
      label: AppStrings.quranSearch,
      onPressed: () => _openReader(context, QuranLibraryShortcut.quranSearch),
    ),
    _quickActionItem(
      width: AppSize.w52,
      icon: AppIcons.bookmark,
      label: AppStrings.quranBookmarks,
      onPressed: () =>
          _openReader(context, QuranLibraryShortcut.quranBookmarks),
    ),
  ];

  Widget _quickActionItem({
    required double width,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) => SizedBox(
    width: width,
    child: AppIconLabelButton(
      icon: icon,
      label: label,
      minWidth: 0,
      isFilled: false,
      onPressed: onPressed,
    ),
  );
}
