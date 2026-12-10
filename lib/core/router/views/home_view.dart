import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/widgets/layout/app_screen_bottom_inset.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/home/salawat_repeat_home_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({required this.readingSection, super.key});

  final Widget readingSection;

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
              // Center caps the reading section on tablet widths; the inner
              // SizedBox keeps it full-width on phones.
              child: Align(
                alignment: AlignmentDirectional.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSize.contentMaxWidth,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: readingSection,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Salawat repeat entry
        SliverPadding(
          padding: AppSize.shp.copyWith(top: AppSize.p12),
          sliver: SliverToBoxAdapter(
            child: Align(
              alignment: AlignmentDirectional.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSize.contentMaxWidth,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: SalawatRepeatHomeCard(
                    onPressed: () =>
                        context.pushNamed<void>(AppRoutes.salawatRepeatView),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: const AppScreenBottomInset(),
  );
}
