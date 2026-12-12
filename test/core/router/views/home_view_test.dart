import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/features/maktaba_di.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/router/views/home_view.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/quran/presentation/widgets/quran_reading_section.dart';

import '../../../helpers/fake_app_key_value_store.dart';
import '../../../helpers/locale_app_harness.dart';

// The library card on the home reads the catalog through the container, so the
// home needs the feature registered; an empty catalog keeps the card in its
// empty state and the test focused on the home layout.
class _EmptyCatalogDataSource implements MaktabaCatalogDataSource {
  @override
  Future<List<BookEntity>> loadCatalog() async => <BookEntity>[];
}

void _registerMaktaba() {
  final container = GetIt.instance;
  container.reset();
  container.registerSingleton<AppKeyValueStore>(FakeAppKeyValueStore());
  setupMaktabaDependencies(container);
  // The card only needs the catalog; an empty one keeps it in its empty state.
  container
    ..unregister<MaktabaCatalogDataSource>()
    ..registerSingleton<MaktabaCatalogDataSource>(_EmptyCatalogDataSource());
}

GoRouter _router() => GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) =>
          const HomeView(readingSection: QuranReadingSection()),
    ),
    GoRoute(
      path: AppRoutes.quranView,
      name: AppRoutes.quranView,
      builder: (context, state) => const Text('reader'),
    ),
    GoRoute(
      path: AppRoutes.salawatRepeatView,
      name: AppRoutes.salawatRepeatView,
      builder: (context, state) => const Text('salawat'),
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
    localeAppRouter(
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

// Real scroll positions, never a widget's optional controller: a scrollable
// without a controller would otherwise be skipped silently.
List<ScrollPosition> _scrollPositions(WidgetTester tester) {
  final states = tester.stateList<ScrollableState>(find.byType(Scrollable));
  expect(
    states,
    isNotEmpty,
    reason: 'the screen must own a scrollable to measure',
  );
  return [for (final state in states) state.position];
}

void _expectScrollable(WidgetTester tester, String reason) {
  expect(
    _scrollPositions(tester).any((position) => position.extentAfter > 0),
    isTrue,
    reason: reason,
  );
}

void main() {
  setUp(_registerMaktaba);
  tearDown(GetIt.instance.reset);

  group('HomeView', () {
    testWidgets('home renders the reading section', (tester) async {
      await _pumpHome(tester, size: const Size(400, 900), topInset: 0);

      expect(find.byType(QuranReadingSection), findsOneWidget);
      expect(find.text(AppStrings.quranReadingTitle), findsOneWidget);
    });

    for (final size in [
      const Size(320, 640),
      const Size(400, 900),
      const Size(800, 1200),
    ]) {
      for (final inset in [0.0, 47.0]) {
        testWidgets(
          'home keeps a working scroll at ${size.width.toInt()} with $inset top inset',
          (tester) async {
            await _pumpHome(tester, size: size, topInset: inset);
            // The library card now sits between the reading section and the
            // salawat card, so the home scrolls instead of fitting.
            _expectScrollable(
              tester,
              'home stays scrollable at ${size.width.toInt()}',
            );
            expect(tester.takeException(), isNull);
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
      _expectScrollable(tester, 'home stays scrollable at 1.5 text scale');
      expect(tester.takeException(), isNull);
    });

    testWidgets('home content scrolls when it genuinely overflows', (
      tester,
    ) async {
      await _pumpHome(
        tester,
        size: const Size(320, 480),
        topInset: 47,
        textScaler: const TextScaler.linear(2.0),
      );
      await tester.pump();

      _expectScrollable(
        tester,
        'legitimate home overflow at 320x480 with 2.0 text scale '
        'must remain scrollable',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the salawat repeat card opens its screen', (tester) async {
      await _pumpHome(tester, size: const Size(400, 900), topInset: 0);

      final card = find.bySemanticsLabel(AppStrings.salawatRepeatTitle);
      expect(card, findsOneWidget);

      await tester.tap(card);
      await tester.pumpAndSettle();

      expect(find.text('salawat'), findsOneWidget);
    });

    testWidgets('tapping start reading pushes the reader route', (
      tester,
    ) async {
      await _pumpHome(tester, size: const Size(400, 900), topInset: 0);

      await tester.tap(find.byType(AppPressable).first);
      await tester.pumpAndSettle();

      expect(find.text('reader'), findsOneWidget);
    });
  });
}
