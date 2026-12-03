import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/core/widgets/views/app_error_view.dart';
import 'package:sana/features/zakat/domain/entities/metal_prices_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_entries_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_result_entity.dart';
import 'package:sana/features/zakat/domain/entities/zakat_saved_data_entity.dart';
import 'package:sana/features/zakat/domain/enums/metal_price_source.dart';
import 'package:sana/features/zakat/domain/repositories/metal_price_repository.dart';
import 'package:sana/features/zakat/domain/repositories/zakat_repository.dart';
import 'package:sana/features/zakat/domain/use_cases/calculate_zakat_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/fetch_metal_prices_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/load_zakat_data_use_case.dart';
import 'package:sana/features/zakat/domain/use_cases/save_zakat_data_use_case.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_cubit.dart';
import 'package:sana/features/zakat/presentation/cubits/zakat/zakat_state.dart';
import 'package:sana/features/zakat/presentation/views/zakat_view.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_skeleton_view.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_view_content.dart';

void main() {
  group('ZakatView', () {
    testWidgets('loading renders skeleton', (tester) async {
      await _pumpView(tester, const ZakatLoading(), settle: false);

      expect(find.byType(ZakatSkeletonView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('failure renders retry and calls retry', (tester) async {
      final cubit = await _pumpView(
        tester,
        const ZakatFailure('load failed'),
      );

      expect(find.byType(AppErrorView), findsOneWidget);
      expect(find.text(AppStrings.tryAgain), findsOneWidget);

      final retryButton = find.ancestor(
        of: find.text(AppStrings.tryAgain),
        matching: find.byType(AppPressable),
      );
      expect(retryButton, findsOneWidget);

      await tester.tap(retryButton);
      await tester.pump(const Duration(milliseconds: 300));

      expect(cubit.retryCalls, 1);
    });

    testWidgets('ready renders content', (tester) async {
      await _pumpView(tester, _readyState());

      expect(find.byType(ZakatViewContent), findsOneWidget);
      expect(find.text(AppStrings.zakatTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('clear confirm calls clearEntries', (tester) async {
      final cubit = await _pumpView(tester, _readyState(cash: 1000));

      await tester.scrollUntilVisible(
        find.text(AppStrings.zakatClearTitle),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(AppStrings.zakatClearTitle));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.zakatClearMessage), findsOneWidget);

      await tester.tap(find.text(AppStrings.zakatClearConfirm));
      await tester.pumpAndSettle();

      expect(cubit.clearEntriesCalls, 1);
    });
  });
}

Future<_FakeZakatCubit> _pumpView(
  WidgetTester tester,
  ZakatState state, {
  bool settle = true,
}) async {
  final cubit = _createFakeCubit()..setTestState(state);

  if (sl.isRegistered<ZakatCubit>()) {
    sl.unregister<ZakatCubit>();
  }
  sl.registerFactory<ZakatCubit>(() => cubit);
  addTearDown(() async {
    if (sl.isRegistered<ZakatCubit>()) {
      sl.unregister<ZakatCubit>();
    }
    if (!cubit.isClosed) {
      await cubit.close();
    }
  });

  final router = GoRouter(
    initialLocation: '/zakat',
    routes: [
      GoRoute(
        path: '/zakat',
        builder: (context, state) => const ZakatView(),
      ),
    ],
  );
  addTearDown(router.dispose);

  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 900);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);

  await tester.pumpWidget(
    MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) {
        AppSize.init(context);
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.noScaling),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        );
      },
    ),
  );

  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }

  return cubit;
}

ZakatReady _readyState({double cash = 0}) {
  return ZakatReady(
    entries: ZakatEntriesEntity(cash: cash),
    prices: MetalPricesEntity(
      gold24PerGram: 5000,
      gold21PerGram: 4375,
      gold18PerGram: 3750,
      silverPerGram: 60,
      updatedAt: DateTime(2026),
      source: MetalPriceSource.live,
    ),
    result: const ZakatResultEntity(),
  );
}

_FakeZakatCubit _createFakeCubit() {
  final zakatRepo = _FakeZakatRepository();
  final priceRepo = _FakeMetalPriceRepository();
  return _FakeZakatCubit(
    loadZakatData: LoadZakatDataUseCase(zakatRepo),
    saveZakatData: SaveZakatDataUseCase(zakatRepo),
    fetchMetalPrices: FetchMetalPricesUseCase(priceRepo),
    calculateZakat: const CalculateZakatUseCase(),
    logger: const AppLogger(),
  );
}

class _FakeZakatCubit extends ZakatCubit {
  _FakeZakatCubit({
    required super.loadZakatData,
    required super.saveZakatData,
    required super.fetchMetalPrices,
    required super.calculateZakat,
    required super.logger,
  });

  int retryCalls = 0;
  int clearEntriesCalls = 0;

  void setTestState(ZakatState state) => emit(state);

  @override
  Future<void> initialize() async {}

  @override
  Future<void> retry() async {
    retryCalls++;
  }

  @override
  Future<void> clearEntries() async {
    clearEntriesCalls++;
  }
}

class _FakeZakatRepository implements ZakatRepository {
  @override
  Future<Result<ZakatSavedDataEntity>> load() async =>
      const Success(ZakatSavedDataEntity(entries: ZakatEntriesEntity()));

  @override
  Future<Result<void>> save(ZakatSavedDataEntity data) async =>
      const Success(null);
}

class _FakeMetalPriceRepository implements MetalPriceRepository {
  @override
  Future<Result<MetalPricesEntity>> fetchPrices() async => Success(
    MetalPricesEntity(
      gold24PerGram: 0,
      gold21PerGram: 0,
      gold18PerGram: 0,
      silverPerGram: 0,
      updatedAt: DateTime(2026),
      source: MetalPriceSource.manual,
    ),
  );
}
