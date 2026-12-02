import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_surahs_view.dart';

import 'maktaba_view_harness.dart';

const _tafsirKey = Key('tafsir-surah-destination');

void main() {
  testWidgets('lists the surahs of the chosen tafsir', (tester) async {
    await pumpMaktabaView(
      tester,
      const MaktabaTafsirSurahsView(slug: 'ar-tafsir-muyassar'),
    );

    expect(
      find.text(maktabaTafsirTitle('ar-tafsir-muyassar')),
      findsOneWidget,
    );
    expect(find.text(AppStrings.maktabaChooseSurah), findsOneWidget);
    expect(
      find.text(AppStrings.maktabaSurahTitle(maktabaSurahNames.first)),
      findsOneWidget,
    );
  });

  testWidgets('tapping a surah opens its tafsir', (tester) async {
    await pumpMaktabaRouter(tester, _router());

    await tester.tap(
      find.text(AppStrings.maktabaSurahTitle(maktabaSurahNames.first)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(_tafsirKey), findsOneWidget);
    expect(find.text('surah:1'), findsOneWidget);
  });
}

GoRouter _router() => GoRouter(
  initialLocation: AppRoutes.maktabaTafsirSurahsPath('ar-tafsir-muyassar'),
  routes: [
    GoRoute(
      path: AppRoutes.maktabaTafsirSurahsView,
      builder: (context, state) => MaktabaTafsirSurahsView(
        slug: state.pathParameters[AppRoutes.tafsirSlugParam] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.maktabaTafsirView,
      builder: (context, state) => Scaffold(
        body: Text(
          'surah:${state.pathParameters[AppRoutes.surahNumberParam]}',
          key: _tafsirKey,
        ),
      ),
    ),
  ],
);
