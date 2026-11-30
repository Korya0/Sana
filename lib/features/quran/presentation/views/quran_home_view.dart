import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';

class QuranHomeView extends StatelessWidget {
  const QuranHomeView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        SliverSafeArea(
          sliver: SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(AppSize.p16),
                child: AppSectionCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppTextButton(
                        label: AppStrings.quranContinueReading,
                        onPressed: () => context.push(
                          AppRoutes.quranReaderView,
                        ),
                        expand: true,
                      ),
                      AppGap.h(AppSize.p8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          AppIconButton(
                            icon: AppIcons.list,
                            tooltip: AppStrings.quranIndex,
                            onPressed: () => _openReader(
                              context,
                              QuranLibraryShortcut.quranIndex,
                            ),
                          ),
                          AppIconButton(
                            icon: AppIcons.search,
                            tooltip: AppStrings.quranSearch,
                            onPressed: () => _openReader(
                              context,
                              QuranLibraryShortcut.quranSearch,
                            ),
                          ),
                          AppIconButton(
                            icon: AppIcons.bookmark,
                            tooltip: AppStrings.quranBookmarks,
                            onPressed: () => _openReader(
                              context,
                              QuranLibraryShortcut.quranBookmarks,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  void _openReader(BuildContext context, QuranLibraryShortcut shortcut) {
    context.push(AppRoutes.quranReaderView, extra: shortcut);
  }
}
