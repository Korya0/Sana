import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/cards/home_category_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/core/widgets/views/home_view.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

GoRouter _router() => GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeView()),
    GoRoute(
      path: AppRoutes.quranReaderView,
      name: AppRoutes.quranReaderView,
      builder: (context, state) => const Text('reader'),
    ),
    GoRoute(
      path: AppRoutes.zakatView,
      name: AppRoutes.zakatView,
      builder: (context, state) => const Text('zakat'),
    ),
  ],
);

Future<void> _pumpHome(
  WidgetTester tester, {
  required Size size,
  required double topInset,
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(
    left: 0,
    top: topInset,
    right: 0,
    bottom: 34,
  );
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: _router(),
      builder: (context, widget) {
        AppSize.init(context);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: widget ?? const SizedBox.shrink(),
          ),
        );
      },
    ),
  );
  await tester.pump();
}

void _expectRouteNoScroll(WidgetTester tester) {
  final routeScrollables = find.descendant(
    of: find.byType(CustomScrollView),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    ),
  );
  expect(routeScrollables, findsOneWidget);
  final position = (routeScrollables.evaluate().single.widget as Scrollable)
      .controller
      ?.position;
  expect(position, isNotNull);
  expect(position!.extentAfter, 0.0, reason: 'home content fits');
}

void main() {
  testWidgets('home renders the reading section', (tester) async {
    await _pumpHome(tester, size: const Size(400, 900), topInset: 0);

    expect(find.byType(QuranReadingSection), findsOneWidget);
    expect(find.text(AppStrings.quranReadingTitle), findsOneWidget);
  });

  testWidgets('home renders islamic tools section with zakat card', (
    tester,
  ) async {
    await _pumpHome(tester, size: const Size(400, 900), topInset: 0);

    expect(find.text(AppStrings.islamicToolsSection), findsOneWidget);
    expect(find.byType(HomeCategoryCard), findsOneWidget);
    expect(find.text(AppStrings.zakatTitle), findsOneWidget);
    expect(find.text(AppStrings.zakatHomeSubtitle), findsOneWidget);

    final readingOffset = tester
        .getTopLeft(find.byType(QuranReadingSection))
        .dy;
    final toolsOffset = tester
        .getTopLeft(find.text(AppStrings.islamicToolsSection))
        .dy;
    expect(toolsOffset, greaterThan(readingOffset));
  });

  for (final size in [const Size(320, 640), const Size(400, 900)]) {
    for (final inset in [0.0, 47.0]) {
      testWidgets(
        'home does not scroll at ${size.width.toInt()} with $inset top inset',
        (tester) async {
          await _pumpHome(tester, size: size, topInset: inset);
          _expectRouteNoScroll(tester);
        },
      );
    }
  }

  testWidgets('home survives text scaler 1.5', (tester) async {
    await _pumpHome(
      tester,
      size: const Size(400, 900),
      topInset: 47,
      textScaler: const TextScaler.linear(1.5),
    );
    _expectRouteNoScroll(tester);
  });

  testWidgets('the scroll assertion catches a genuinely tall screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: SizedBox(height: AppSize.h200 * 20)),
            ],
          ),
        ),
      ),
    );
    final scrollable = find.byType(Scrollable);
    final position = (scrollable.evaluate().single.widget as Scrollable)
        .controller
        ?.position;
    expect(position!.extentAfter, greaterThan(0));
  });

  testWidgets('tapping start reading pushes the reader route', (tester) async {
    await _pumpHome(tester, size: const Size(400, 900), topInset: 0);

    await tester.tap(find.byType(AppPressable).first);
    await tester.pumpAndSettle();

    expect(find.text('reader'), findsOneWidget);
  });

  testWidgets('tapping zakat card pushes the zakat route', (tester) async {
    await _pumpHome(tester, size: const Size(400, 900), topInset: 0);

    await tester.tap(find.text(AppStrings.zakatTitle));
    await tester.pumpAndSettle();

    expect(find.text('zakat'), findsOneWidget);
  });
}
