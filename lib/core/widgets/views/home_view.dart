import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/views/app_screen_bottom_inset.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        // Reading section
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: AppSize.shp.copyWith(top: AppSize.stp),
            sliver: SliverToBoxAdapter(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSize.contentMaxWidth,
                ),
                child: const QuranReadingSection(),
              ),
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: const AppScreenBottomInset(),
  );
}
