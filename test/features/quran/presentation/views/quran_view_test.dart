import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_state.dart';
import 'package:sana/features/quran/presentation/views/quran_view.dart';

import '../../../../helpers/locale_app_harness.dart';

class _FakeQuranCubit extends QuranCubit {
  _FakeQuranCubit(this.stateToEmit)
    : super(initializeQuran: InitializeQuranUseCase(init: () async {}));

  final QuranState stateToEmit;
  int retryCalls = 0;

  @override
  Future<void> initialize() async => emit(stateToEmit);

  @override
  Future<void> retry() async {
    retryCalls++;
  }
}

Future<_FakeQuranCubit> _pumpReader(
  WidgetTester tester,
  QuranState state, {
  Size size = const Size(400, 900),
  double topInset = 0,
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  if (sl.isRegistered<QuranCubit>()) sl.unregister<QuranCubit>();
  final cubit = _FakeQuranCubit(state);
  sl.registerFactory<QuranCubit>(() => cubit);
  addTearDown(() {
    if (sl.isRegistered<QuranCubit>()) sl.unregister<QuranCubit>();
  });

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(
    left: 0,
    top: topInset,
    right: 0,
    bottom: 0,
  );
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    localeApp(
      theme: AppTheme.light,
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
      home: const QuranView(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return cubit;
}

void _expectRouteNoScroll(WidgetTester tester) {
  final states = tester.stateList<ScrollableState>(find.byType(Scrollable));
  expect(
    states,
    isNotEmpty,
    reason: 'the route must own at least one scrollable to measure',
  );
  for (final state in states) {
    expect(state.position.extentAfter, 0.0, reason: 'reader state must fit');
  }
}

void main() {
  group('QuranView', () {
    testWidgets('loading state shows no app-owned loading UI', (tester) async {
      await _pumpReader(tester, const QuranLoading());
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byType(AppStateView), findsNothing);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('loading state fits a small screen with a top inset', (
      tester,
    ) async {
      await _pumpReader(
        tester,
        const QuranLoading(),
        size: const Size(320, 640),
        topInset: 47,
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    for (final size in [const Size(320, 640), const Size(400, 900)]) {
      for (final inset in [0.0, 47.0]) {
        testWidgets(
          'error state fits at ${size.width.toInt()} with $inset top inset',
          (tester) async {
            await _pumpReader(
              tester,
              const QuranFailed(AppStrings.quranInitError),
              size: size,
              topInset: inset,
            );
            expect(find.byType(AppStateView), findsOneWidget);
            expect(
              find.byType(Scrollable),
              findsOneWidget,
              reason: 'the error sliver must not add a nested scroll view',
            );
            _expectRouteNoScroll(tester);
          },
        );
      }
    }

    testWidgets('error state fits scaled text', (tester) async {
      await _pumpReader(
        tester,
        const QuranFailed(AppStrings.quranInitError),
        textScaler: const TextScaler.linear(1.5),
      );
      _expectRouteNoScroll(tester);
    });

    testWidgets('error state stays scrollable when the viewport is too short', (
      tester,
    ) async {
      // A short viewport stands in for genuinely tall content: the route must
      // keep scrolling instead of clipping the state.
      await _pumpReader(
        tester,
        const QuranFailed(AppStrings.quranInitError),
        size: const Size(320, 160),
        textScaler: const TextScaler.linear(1.5),
      );

      final states = tester.stateList<ScrollableState>(find.byType(Scrollable));
      expect(states, isNotEmpty);
      expect(
        states.any((state) => state.position.extentAfter > 0),
        isTrue,
        reason: 'content taller than the viewport must remain scrollable',
      );
    });

    testWidgets('error retry button retries the cubit', (tester) async {
      final cubit = await _pumpReader(
        tester,
        const QuranFailed(AppStrings.quranInitError),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.tryAgain));
      await tester.pumpAndSettle();

      expect(cubit.retryCalls, 1);
    });

    testWidgets('error state meets tap-target and label guidelines', (
      tester,
    ) async {
      await _pumpReader(tester, const QuranFailed(AppStrings.quranInitError));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });
}
