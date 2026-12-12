import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';
import 'package:sana/features/quran/presentation/widgets/quran_help/quran_help_dialog.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

import '../../../../helpers/locale_app_harness.dart';

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(320, 640),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    localeApp(
      theme: AppTheme.light,
      builder: (context, widget) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: widget ?? const SizedBox.shrink(),
        );
      },
      home: const Scaffold(body: QuranReadingSection()),
    ),
  );
  await tester.pump();
}

GoRouter _router(List<Object?> readerExtras) => GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const Scaffold(body: QuranReadingSection()),
    ),
    GoRoute(
      path: AppRoutes.quranView,
      name: AppRoutes.quranView,
      builder: (context, state) {
        readerExtras.add(state.extra);
        return const Scaffold(body: Text('reader'));
      },
    ),
  ],
);

Future<void> _pumpRouted(
  WidgetTester tester,
  List<Object?> readerExtras, {
  Size size = const Size(400, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    localeAppRouter(
      theme: AppTheme.light,
      routerConfig: _router(readerExtras),
      builder: (context, widget) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: widget ?? const SizedBox.shrink(),
        );
      },
    ),
  );
  await tester.pump();
}

Future<void> _tapAndOpenReader(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 150));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  group('QuranReadingSection', () {
    testWidgets('renders the four reading section labels', (tester) async {
      await _pump(tester);

      for (final label in [
        AppStrings.quranReadingTitle,
        AppStrings.quranStartReading,
        AppStrings.quranIndex,
        AppStrings.quranBookmarks,
        AppStrings.helpGuide,
      ]) {
        expect(find.text(label), findsWidgets, reason: 'missing $label');
      }
    });

    testWidgets('every reading action keeps the unscaled 48px tap floor', (
      tester,
    ) async {
      await _pump(tester);

      final pressables = find.byType(AppPressable);
      expect(pressables, findsNWidgets(4));
      for (var index = 0; index < 4; index++) {
        final size = tester.getSize(pressables.at(index));
        expect(size.width, greaterThanOrEqualTo(AppConstants.minTapTarget));
        expect(size.height, greaterThanOrEqualTo(AppConstants.minTapTarget));
      }
    });

    testWidgets('start reading opens the reader without a shortcut', (
      tester,
    ) async {
      final extras = <Object?>[];
      await _pumpRouted(tester, extras);

      await _tapAndOpenReader(tester, find.byType(AppPressable).first);

      expect(find.text('reader'), findsOneWidget);
      expect(extras, [null]);
    });

    for (final (label, shortcut) in [
      (AppStrings.quranIndex, QuranLibraryShortcut.tab),
      (AppStrings.quranBookmarks, QuranLibraryShortcut.quranBookmarks),
    ]) {
      testWidgets('$label opens the reader at its library tab', (tester) async {
        final extras = <Object?>[];
        await _pumpRouted(tester, extras);
        final action = find
            .ancestor(
              of: find.text(label).first,
              matching: find.byType(AppPressable),
            )
            .first;

        await _tapAndOpenReader(tester, action);

        expect(find.text('reader'), findsOneWidget);
        expect(extras, [shortcut]);
      });
    }

    testWidgets('info action opens the Quran help dialog', (tester) async {
      await _pump(tester, size: const Size(400, 900));
      final action = find
          .ancestor(
            of: find.text(AppStrings.helpGuide).first,
            matching: find.byType(AppPressable),
          )
          .first;

      await tester.tap(action);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();

      expect(find.byType(QuranHelpDialog), findsOneWidget);
    });
  });
}
