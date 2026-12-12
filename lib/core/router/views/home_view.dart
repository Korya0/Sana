import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/layout/app_content_width.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_home_card.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/home/salawat_repeat_home_card.dart';

// Temporarily in core/router until a shell feature hosts it: it depends
// directly on SalawatRepeatHomeCard.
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
              child: AppContentWidth(child: readingSection),
            ),
          ),
        ),

        // Maktaba library card: the books being read and its two shortcuts
        SliverPadding(
          padding: AppSize.shp.copyWith(top: AppSize.p12),
          sliver: const SliverToBoxAdapter(
            child: AppContentWidth(child: MaktabaHomeCard()),
          ),
        ),

        // Salawat repeat entry
        SliverPadding(
          padding: AppSize.shp.copyWith(top: AppSize.p12),
          sliver: SliverToBoxAdapter(
            child: AppContentWidth(
              child: SalawatRepeatHomeCard(
                onPressed: () =>
                    context.pushNamed<void>(AppRoutes.salawatRepeatView),
              ),
            ),
          ),
        ),

        // Bottom clearance inside the scroll extent (sbp + gesture inset).
        SliverPadding(
          padding: EdgeInsets.only(
            bottom: AppSize.sbp + context.bottomPadding,
          ),
          sliver: const SliverToBoxAdapter(child: SizedBox.shrink()),
        ),
      ],
    ),
  );
}
