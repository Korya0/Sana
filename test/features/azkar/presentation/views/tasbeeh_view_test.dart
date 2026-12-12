import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/volume_buttons/volume_buttons_service.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/inputs/app_text_area_field.dart';
import 'package:sana/features/azkar/domain/entities/azkar_tasbeeh_settings_entity.dart';
import 'package:sana/features/azkar/domain/entities/tasbeeh_item_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_tasbeeh_settings_repository.dart';
import 'package:sana/features/azkar/domain/repositories/tasbeeh_repository.dart';
import 'package:sana/features/azkar/domain/use_cases/delete_tasbeeh_item_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/get_tasbeeh_items_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/save_tasbeeh_item_use_case.dart';
import 'package:sana/features/azkar/domain/use_cases/update_azkar_tasbeeh_settings_use_case.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart';
import 'package:sana/features/azkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/azkar/presentation/views/tasbeeh_view.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_card.dart';
import 'package:sana/features/azkar/presentation/widgets/common/counter_ring.dart';
import 'package:sana/features/azkar/presentation/widgets/common/tasbeeh_options_bottom_sheet.dart';
import 'package:sana/features/azkar/presentation/widgets/tasbeeh/tasbeeh_item_card.dart';

import '../../../../helpers/fake_volume_buttons_service.dart';
import '../../../../helpers/locale_app_harness.dart';
import '../../../../helpers/scroll_assertions.dart';

void main() {
  late FakeVolumeButtonsService volumeButtons;
  late _FakeTasbeehRepository repository;

  group('TasbeehView', () {
    setUp(() {
      volumeButtons = FakeVolumeButtonsService();
      sl.registerSingleton<VolumeButtonsService>(volumeButtons);
      repository = _FakeTasbeehRepository();
      sl.registerFactory<TasbeehCubit>(() => _tasbeehCubit(repository));
      sl.registerFactory<AzkarTasbeehSettingsCubit>(_azkarTasbeehSettingsCubit);
    });

    tearDown(() async => sl.reset());

    testWidgets('renders and counts from the populated tasbeeh screen', (
      tester,
    ) async {
      await _pumpView(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(AppStrings.tasbeehTitle), findsOneWidget);
      expect(find.text(AppStrings.tasbeehListTitle), findsOneWidget);
      expectNoExtraScroll(
        tester,
        reason: 'tasbeeh reader state must not scroll',
      );

      // Open the list and choose a different tasbeeh.
      await tester.tap(find.text(AppStrings.tasbeehListTitle));
      await tester.pumpAndSettle();

      expect(find.byType(TasbeehOptionsBottomSheet), findsOneWidget);
      final sheet = find.byType(TasbeehOptionsBottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.text('سبحان الله')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.text('الحمد لله')),
        findsOneWidget,
      );
      expect(find.text(AppStrings.fontSize), findsNothing);
      expect(find.text(AppStrings.hapticFeedback), findsNothing);

      await tester.tap(
        find.descendant(of: sheet, matching: find.text('الحمد لله')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TasbeehItemCard), findsOneWidget);
      expect(_selectedItem(tester).id, 'hamd');
      expect(_selectedItem(tester).currentCount, 0);
      expect(find.byKey(const ValueKey('counter_33')), findsOneWidget);

      final counter = find.byType(CounterRing);
      expect(counter, findsOneWidget);
      expect(find.byIcon(AppIcons.minusCircle), findsOneWidget);
      expect(find.byKey(const ValueKey('count_reset_button')), findsOneWidget);

      // Tapping the circular counter counts one repetition.
      await tester.tap(counter);
      await tester.pumpAndSettle();
      expect(_selectedCount(tester), 1);
      expect(find.byKey(const ValueKey('counter_32')), findsOneWidget);

      expect(volumeButtons.handler, isNotNull);
      volumeButtons.emit(VolumeButtonDirection.up);
      await tester.pumpAndSettle();
      expect(_selectedCount(tester), 2);

      volumeButtons.emit(VolumeButtonDirection.down);
      await tester.pumpAndSettle();
      expect(_selectedCount(tester), 1);

      // Decrement directly from the counter controls.
      await tester.tap(find.byIcon(AppIcons.minusCircle));
      await tester.pumpAndSettle();
      expect(_selectedCount(tester), 0);

      // Count up again and reset fully from the counter controls.
      for (var index = 0; index < 3; index++) {
        await tester.tap(counter);
        await tester.pumpAndSettle();
      }
      expect(_selectedCount(tester), 3);

      await tester.tap(find.byKey(const ValueKey('count_reset_button')));
      await tester.pumpAndSettle();
      expect(_selectedCount(tester), 0);

      for (var index = 0; index < 33; index++) {
        await tester.tap(counter);
        await tester.pumpAndSettle();
      }

      expect(_selectedCount(tester), 33);
      expect(find.byKey(const ValueKey('counter_done')), findsOneWidget);

      // A tap after completion starts a fresh target cycle.
      await tester.tap(counter);
      await tester.pumpAndSettle();
      expect(_selectedCount(tester), 1);
      expect(find.byKey(const ValueKey('counter_32')), findsOneWidget);

      await tester.tap(find.byTooltip(AppStrings.readingSettingsTitle));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.fontSize), findsOneWidget);
      expect(find.text(AppStrings.hapticFeedback), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an empty list shows the home tasbeeh card and adds a preset', (
      tester,
    ) async {
      repository.items = [];
      await _pumpView(tester);

      expect(find.byType(TasbeehCard), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TasbeehCard),
          matching: find.text(AppStrings.tasbeehTitle),
        ),
        findsOneWidget,
      );
      expect(find.text(AppStrings.tasbeehHint), findsOneWidget);
      expect(find.text(AppStrings.addTasbeeh), findsOneWidget);
      expectNoExtraScroll(
        tester,
        reason: 'tasbeeh initial state must not scroll',
      );

      await tester.tap(find.text(AppStrings.tasbeehPresetSubhanAllah));
      await tester.pumpAndSettle();

      expect(find.byType(TasbeehCard), findsNothing);
      expect(find.byType(TasbeehItemCard), findsOneWidget);
      expect(_selectedItem(tester).text, AppStrings.tasbeehPresetSubhanAllah);
    });

    testWidgets('the empty state custom action opens the add sheet', (
      tester,
    ) async {
      repository.items = [];
      await _pumpView(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(TasbeehCard),
          matching: find.text(AppStrings.addTasbeeh),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.addTasbeeh), findsNWidgets(2));
      expect(find.text(AppStrings.tasbeehName), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(AppTextAreaField),
          matching: find.byType(TextField),
        ),
        'سبحان الله وبحمده',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();

      expect(find.byType(TasbeehItemCard), findsOneWidget);
      expect(_selectedItem(tester).text, 'سبحان الله وبحمده');
    });

    testWidgets('the loaded body add action opens the add sheet', (
      tester,
    ) async {
      await _pumpView(tester);

      await tester.tap(find.text(AppStrings.addTasbeeh));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.tasbeehName), findsOneWidget);
    });

    testWidgets('reading settings show font size controls inline', (
      tester,
    ) async {
      await _pumpView(tester);

      await tester.tap(find.byTooltip(AppStrings.readingSettingsTitle));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.fontSize), findsOneWidget);
      expect(find.text(AppStrings.hapticFeedback), findsOneWidget);
      expect(find.text(AppStrings.volumeButtonCount), findsOneWidget);
      expect(find.byTooltip(AppStrings.back), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the error state retries and loads the tasbeehs', (
      tester,
    ) async {
      repository.loadFailure = true;
      await _pumpView(tester);

      expect(find.text('load failed'), findsOneWidget);
      expectNoExtraScroll(
        tester,
        reason: 'tasbeeh error state must not scroll',
      );

      repository.loadFailure = false;
      await tester.tap(find.text(AppStrings.tryAgain));
      await tester.pumpAndSettle();

      expect(find.byType(TasbeehItemCard), findsOneWidget);
    });

    testWidgets('the loaded screen fits a narrow viewport without scrolling', (
      tester,
    ) async {
      await _pumpView(tester, size: const Size(320, 640));

      expect(find.byType(TasbeehItemCard), findsOneWidget);
      expectNoExtraScroll(
        tester,
        reason: 'narrow tasbeeh screen must not scroll',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('meets the accessibility guidelines', (tester) async {
      final semantics = tester.ensureSemantics();

      await _pumpView(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      semantics.dispose();
    });

    testWidgets(
      'does not scroll at 1.5 text scale in every supported viewport',
      (tester) async {
        for (final viewport in _viewports) {
          await _pumpView(
            tester,
            size: viewport.size,
            topInset: viewport.topInset,
            textScale: 1.5,
          );
          expectNoExtraScroll(
            tester,
            reason:
                'tasbeeh screen must not scroll at ${viewport.size} '
                'with top inset ${viewport.topInset}',
          );
          await tester.pumpWidget(const SizedBox.shrink());
        }
      },
    );

    testWidgets('a long tasbeeh scrolls only inside its reading area', (
      tester,
    ) async {
      repository.items = [
        TasbeehItemEntity(
          id: 'long',
          text: List.filled(60, 'سبحان الله وبحمده').join(' '),
          currentCount: 0,
          targetCount: 33,
          lastUsedAt: DateTime(2026),
        ),
      ];
      await _pumpView(tester, size: const Size(320, 640), textScale: 1.5);

      final scrollables = tester.stateList<ScrollableState>(
        find.byType(Scrollable),
      );
      expect(scrollables.first.position.extentAfter, 0);
      expect(
        scrollables
            .skip(1)
            .any((scrollable) => scrollable.position.maxScrollExtent > 0),
        isTrue,
        reason: 'the long reading text must scroll inside its card',
      );
    });

    testWidgets('a tall tasbeeh keeps its reading area scrollable', (
      tester,
    ) async {
      repository.items = [
        TasbeehItemEntity(
          id: 'long',
          text: List.filled(60, 'سبحان الله وبحمده').join(' '),
          currentCount: 0,
          targetCount: 33,
          lastUsedAt: DateTime(2026),
        ),
      ];
      await _pumpView(tester, size: const Size(320, 640), textScale: 1.5);

      _expectScrollable(
        tester,
        'legitimate long tasbeeh text must remain scrollable inside its card',
      );

      final scrollables = tester.stateList<ScrollableState>(
        find.byType(Scrollable),
      );
      expect(
        scrollables.first.position.extentAfter,
        0,
        reason: 'the tasbeeh screen itself must stay fixed',
      );
    });
  });
}

Future<void> _pumpView(
  WidgetTester tester, {
  Size size = const Size(800, 1200),
  double topInset = 0,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(top: topInset);
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/tasbeeh',
    routes: [
      GoRoute(
        path: '/tasbeeh',
        builder: (context, state) => const TasbeehView(),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    localeAppRouter(
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        );
      },
    ),
  );
  await tester.pumpAndSettle();
}

TasbeehItemEntity _selectedItem(WidgetTester tester) =>
    tester.widget<TasbeehItemCard>(find.byType(TasbeehItemCard)).item;

int _selectedCount(WidgetTester tester) => _selectedItem(tester).currentCount;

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

const _viewports = <({Size size, double topInset})>[
  (size: Size(320, 640), topInset: 0),
  (size: Size(320, 640), topInset: 47),
  (size: Size(400, 900), topInset: 0),
  (size: Size(400, 900), topInset: 47),
];

TasbeehCubit _tasbeehCubit(_FakeTasbeehRepository repository) => TasbeehCubit(
  GetTasbeehItemsUseCase(repository),
  SaveTasbeehItemUseCase(repository),
  DeleteTasbeehItemUseCase(repository),
);

AzkarTasbeehSettingsCubit _azkarTasbeehSettingsCubit() {
  final repository = _FakeAzkarTasbeehSettingsRepository();
  return AzkarTasbeehSettingsCubit(
    GetAzkarTasbeehSettingsUseCase(repository),
    UpdateAzkarTasbeehSettingsUseCase(repository),
  );
}

class _FakeTasbeehRepository implements TasbeehRepository {
  List<TasbeehItemEntity> items = [
    TasbeehItemEntity(
      id: 'subhan',
      text: 'سبحان الله',
      currentCount: 0,
      targetCount: 33,
      lastUsedAt: DateTime(2026),
    ),
    TasbeehItemEntity(
      id: 'hamd',
      text: 'الحمد لله',
      currentCount: 0,
      targetCount: 33,
      lastUsedAt: DateTime(2026),
    ),
  ];

  bool loadFailure = false;

  @override
  Future<Result<void>> deleteTasbeehItem(String id) async {
    items.removeWhere((item) => item.id == id);
    return const Result.success(null);
  }

  @override
  Future<Result<List<TasbeehItemEntity>>> getTasbeehItems() async => loadFailure
      ? const Result.failure(CacheFailure(message: 'load failed'))
      : Result.success(List.unmodifiable(items));

  @override
  Future<Result<void>> saveTasbeehItem(TasbeehItemEntity item) async {
    final index = items.indexWhere((candidate) => candidate.id == item.id);
    if (index < 0) {
      items.add(item);
    } else {
      items[index] = item;
    }
    return const Result.success(null);
  }
}

class _FakeAzkarTasbeehSettingsRepository
    implements AzkarTasbeehSettingsRepository {
  @override
  Future<Result<AzkarTasbeehSettingsEntity>> getAzkarTasbeehSettings() async =>
      Result.success(
        AzkarTasbeehSettingsEntity(
          fontSize: 20,
          volumeButtonCountEnabled: true,
        ),
      );

  @override
  Future<Result<void>> updateAzkarTasbeehSettings(
    AzkarTasbeehSettingsEntity settings,
  ) async => const Result.success(null);
}
