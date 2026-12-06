import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_state.dart';
import 'package:sana/features/quran/presentation/views/quran_view.dart';
import 'package:sana/features/quran/presentation/widgets/quran_error_content.dart';

class _FakeQuranCubit extends QuranCubit {
  _FakeQuranCubit(this.stateToEmit)
    : super(initializeQuran: InitializeQuranUseCase(init: () async {}));

  final QuranState stateToEmit;

  @override
  Future<void> initialize() async => emit(stateToEmit);
}

Future<void> _pumpReader(
  WidgetTester tester,
  QuranState state, {
  Size size = const Size(400, 900),
  double topInset = 0,
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  if (sl.isRegistered<QuranCubit>()) sl.unregister<QuranCubit>();
  sl.registerFactory<QuranCubit>(() => _FakeQuranCubit(state));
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
    MaterialApp(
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
}

void _expectRouteNoScroll(WidgetTester tester) {
  final scrollables = find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable && widget.axisDirection == AxisDirection.down,
  );
  for (final element in scrollables.evaluate()) {
    final position = (element.widget as Scrollable).controller?.position;
    if (position == null) continue;
    expect(position.extentAfter, 0.0, reason: 'reader state must fit');
  }
}

void main() {
  testWidgets('loading state shows no app skeleton', (tester) async {
    await _pumpReader(tester, const QuranLoading());
    expect(find.byType(QuranErrorContent), findsNothing);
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
          expect(find.byType(QuranErrorContent), findsOneWidget);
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

}
