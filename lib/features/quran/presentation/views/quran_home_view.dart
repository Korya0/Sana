import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';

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
                  child: AppTextButton(
                    label: AppStrings.quranContinueReading,
                    onPressed: () => context.push(AppRoutes.quranReaderView),
                    expand: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
