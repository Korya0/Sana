import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/animations/app_fade_through_switcher.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/domain/use_cases/calculate_qibla_direction_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/check_compass_sensor_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/check_location_permission_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/get_compass_stream_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/get_location_stream_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/open_app_settings_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/open_location_settings_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/request_location_permission_use_case.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/views/qibla_view.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/compass_dial_painter.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/qibla_compass.dart';
import 'package:sana/features/qibla/presentation/widgets/loading_skeleton.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_compass_content.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_help_dialog.dart';

import '../../../../helpers/scroll_assertions.dart';
import '../widgets/widget_test_harness.dart';

void main() {
  group('QiblaView', () {
    testWidgets('shows the app bar title', (tester) async {
      await _pumpState(tester, const QiblaPermission());

      expect(find.text(AppStrings.qiblaHeader), findsOneWidget);
    });

    testWidgets('permission state meets accessibility guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpState(tester, const QiblaPermission());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    for (final state in <QiblaState>[
      const QiblaInitial(),
      const QiblaLoading(),
    ]) {
      testWidgets('renders skeleton for ${state.runtimeType}', (tester) async {
        await _pumpState(tester, state);

        expect(find.byType(QiblaLoadingSkeleton), findsOneWidget);
        expect(find.byType(AppFadeThroughSwitcher), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('permission button calls requestPermission', (tester) async {
      final cubit = await _pumpState(tester, const QiblaPermission());

      expect(find.text(AppStrings.qiblaPermissionTitle), findsOneWidget);
      expect(find.text(AppStrings.qiblaAllow), findsOneWidget);
      final button = find.ancestor(
        of: find.text(AppStrings.qiblaAllow),
        matching: find.byType(AppPressable),
      );
      expect(button, findsOneWidget);
      // The label may wrap onto two lines at small widths.
      final handle = tester.ensureSemantics();
      final semantics = tester.getSemantics(button);
      expect(semantics.label, contains(RegExp(r'السماح\s+بالموقع')));
      handle.dispose();

      await tester.tap(button);
      await tester.pump(const Duration(milliseconds: 200));

      expect(cubit.requestPermissionCalls, 1);
    });

    testWidgets('compass state shows card and painter values', (tester) async {
      await _pumpState(tester, _facingState());

      expect(find.byType(QiblaCompassContent), findsOneWidget);
      expect(find.byType(QiblaCompassDial), findsOneWidget);
      expect(find.text(AppStrings.qiblaFacing), findsOneWidget);
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.byWidgetPredicate(
                      (widget) =>
                          widget is CustomPaint &&
                          widget.painter is CompassDialPainter,
                    ),
                  )
                  .painter!
              as CompassDialPainter;
      expect(painter.qiblaDirection, 0.0);
      expect(painter.isFacing, isTrue);
    });

    testWidgets('denied button calls openAppSettings', (tester) async {
      final cubit = await _pumpState(
        tester,
        const QiblaDenied(AppStrings.locationPermissionDeniedTitle),
      );

      expect(
        find.text(AppStrings.locationPermissionDeniedTitle),
        findsOneWidget,
      );
      final button = find.ancestor(
        of: find.text(AppStrings.openSettings),
        matching: find.byType(AppPressable),
      );
      expect(button, findsOneWidget);

      await tester.tap(button);
      await tester.pump(const Duration(milliseconds: 200));

      expect(cubit.openAppSettingsCalls, 1);
    });

    testWidgets('failed button calls openLocationSettings', (tester) async {
      final cubit = await _pumpState(
        tester,
        const QiblaFailed(AppStrings.locationUnavailableTitle),
      );

      expect(find.text(AppStrings.locationUnavailableTitle), findsOneWidget);
      final button = find.ancestor(
        of: find.text(AppStrings.qiblaOpenLocationSettings),
        matching: find.byType(AppPressable),
      );
      expect(button, findsOneWidget);

      await tester.tap(button);
      await tester.pump(const Duration(milliseconds: 200));

      expect(cubit.openLocationSettingsCalls, 1);
    });

    testWidgets('unsupported button pops without cubit calls', (tester) async {
      final cubit = await _pumpState(
        tester,
        const QiblaUnsupported(AppStrings.qiblaUnsupportedMessage),
        withBackStack: true,
      );

      expect(find.text(AppStrings.qiblaUnsupportedTitle), findsOneWidget);
      final button = find.ancestor(
        of: find.text(AppStrings.back),
        matching: find.byType(AppPressable),
      );
      expect(button, findsOneWidget);

      await tester.tap(button);
      await tester.pump(const Duration(milliseconds: 200));

      expect(cubit.requestPermissionCalls, 0);
      expect(cubit.openAppSettingsCalls, 0);
      expect(cubit.openLocationSettingsCalls, 0);
      expect(find.byType(QiblaView), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final size in <Size>[
      const Size(320, 640),
      const Size(400, 900),
      const Size(600, 1000),
    ]) {
      testWidgets('permission state fits $size', (tester) async {
        await _pumpState(tester, const QiblaPermission(), size: size);

        expect(find.byType(AppPressable), findsWidgets);
        expect(tester.takeException(), isNull);
        expectNoExtraScroll(
          tester,
          reason: 'Qibla permission must not scroll when content fits at $size',
        );
      });
    }

    testWidgets('states fit scaled text', (tester) async {
      await _pumpState(
        tester,
        const QiblaPermission(),
        size: const Size(320, 640),
        textScaler: const TextScaler.linear(1.5),
      );

      expect(find.byType(AppPressable), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    for (final entry in <String, QiblaState>{
      'permission': const QiblaPermission(),
      'denied': const QiblaDenied(AppStrings.locationPermissionDeniedTitle),
      'failed': const QiblaFailed(AppStrings.locationUnavailableTitle),
      'unsupported': const QiblaUnsupported(AppStrings.qiblaUnsupportedMessage),
      'compass': _facingState(),
      'loading': const QiblaLoading(),
    }.entries) {
      for (final size in <Size>[
        const Size(320, 640),
        const Size(400, 900),
        const Size(800, 1200),
      ]) {
        testWidgets('${entry.key} state does not scroll at $size', (
          tester,
        ) async {
          await _pumpState(tester, entry.value, size: size);

          expectNoExtraScroll(
            tester,
            reason: 'Qibla ${entry.key} must not scroll when content fits',
          );
        });

        testWidgets(
          '${entry.key} state does not scroll at $size with top inset',
          (tester) async {
            tester.view.padding = const FakeViewPadding(
              left: 0,
              top: 47,
              right: 0,
              bottom: 34,
            );
            await _pumpState(tester, entry.value, size: size);

            expectNoExtraScroll(
              tester,
              reason: 'app-bar height must not become scroll extent',
            );
          },
        );
      }
    }

    // These states still fit at 1.5x text. Denied/failed are covered below
    // because they genuinely scroll there by design.
    for (final entry in <String, QiblaState>{
      'permission': const QiblaPermission(),
      'unsupported': const QiblaUnsupported(AppStrings.qiblaUnsupportedMessage),
      'compass': _facingState(),
      'loading': const QiblaLoading(),
    }.entries) {
      for (final size in <Size>[
        const Size(320, 640),
        const Size(400, 900),
      ]) {
        testWidgets(
          '${entry.key} state does not scroll at $size with top inset and 1.5 text',
          (tester) async {
            tester.view.padding = const FakeViewPadding(
              left: 0,
              top: 47,
              right: 0,
              bottom: 34,
            );
            await _pumpState(
              tester,
              entry.value,
              size: size,
              textScaler: const TextScaler.linear(1.5),
            );

            expectNoExtraScroll(
              tester,
              reason: 'fitting Qibla ${entry.key} must not scroll at 1.5x',
            );
          },
        );
      }
    }

    // Denied and failed carry long permission steps: at 1.5x text they
    // intentionally scroll instead of shrinking the reading text.
    for (final entry in <String, QiblaState>{
      'denied': const QiblaDenied(AppStrings.locationPermissionDeniedTitle),
      'failed': const QiblaFailed(AppStrings.locationUnavailableTitle),
    }.entries) {
      for (final (size, inset) in <(Size, bool)>[
        (const Size(320, 640), false),
        (const Size(320, 640), true),
        (const Size(400, 900), true),
      ]) {
        final insetLabel = inset ? ' with top inset' : '';
        // The screen-state gutter is now shp/stp/sbp, so the failed state at
        // 320x640 (no inset) and both states at 400x900 (with inset) fit.
        final fits =
            size == const Size(400, 900) ||
            (entry.key == 'failed' && size == const Size(320, 640) && !inset);
        testWidgets(
          '${entry.key} state ${fits ? 'does not scroll' : 'scrolls'} at $size$insetLabel and 1.5 text',
          (tester) async {
            if (inset) {
              tester.view.padding = const FakeViewPadding(
                left: 0,
                top: 47,
                right: 0,
                bottom: 34,
              );
            }
            await _pumpState(
              tester,
              entry.value,
              size: size,
              textScaler: const TextScaler.linear(1.5),
            );

            if (fits) {
              expectNoExtraScroll(
                tester,
                reason: 'fitting Qibla ${entry.key} must not scroll at 1.5x',
              );
            } else {
              _expectScrollable(
                tester,
                'Qibla ${entry.key} keeps its full reading text at 1.5x; the '
                'overflow must scroll instead of being clipped',
              );
            }
          },
        );
      }
    }

    testWidgets('app bar stays pinned while a long state scrolls', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(
        left: 0,
        top: 47,
        right: 0,
        bottom: 34,
      );
      await _pumpState(
        tester,
        const QiblaDenied(AppStrings.locationPermissionDeniedTitle),
        size: const Size(320, 640),
        textScaler: const TextScaler.linear(1.5),
      );

      final title = find.text(AppStrings.qiblaHeader);
      final titleBefore = tester.getTopLeft(title);

      // Drag on the app bar so the gesture reaches the outer scroll view even
      // though the state body owns its own reading viewport.
      await tester.drag(title, const Offset(0, -200));
      await tester.pumpAndSettle();

      final outer = tester
          .stateList<ScrollableState>(find.byType(Scrollable))
          .first;
      expect(outer.position.pixels, greaterThan(0));
      expect(title, findsOneWidget);
      expect(tester.getTopLeft(title).dy, moreOrLessEquals(titleBefore.dy));
    });

    testWidgets('state content still scrolls for genuinely tall content', (
      tester,
    ) async {
      await pumpQiblaWidget(
        tester,
        CustomScrollView(
          slivers: [
            const SliverAppBar(title: Text('Qibla')),
            SliverFillRemaining(
              hasScrollBody: false,
              child: AppStateView(
                icon: Icons.location_on,
                title: 'Long instructions',
                steps: List<String>.generate(40, (i) => 'Instruction $i'),
                buttonLabel: 'Allow',
                onPressed: () {},
                variant: AppStateVariant.sheet,
              ),
            ),
          ],
        ),
      );

      _expectScrollable(
        tester,
        'legitimate long content must remain scrollable',
      );
    });

    testWidgets('info button opens QiblaHelpDialog', (tester) async {
      await _pumpState(tester, _facingState());

      await tester.tap(find.byIcon(AppIcons.info));
      await tester.pumpAndSettle();

      expect(find.byType(QiblaHelpDialog), findsOneWidget);
      expect(find.text(AppStrings.qiblaHelpTitle), findsOneWidget);
    });

    testWidgets('auto-shows help dialog once on first compass entry', (
      tester,
    ) async {
      final store = _MemoryKeyValueStore();
      sl.registerSingleton<AppKeyValueStore>(store);
      addTearDown(() {
        if (sl.isRegistered<AppKeyValueStore>()) {
          sl.unregister<AppKeyValueStore>();
        }
      });

      await _pumpState(tester, _facingState());
      expect(find.byType(QiblaHelpDialog), findsOneWidget);
      expect(store.read<bool>(AppStorageKeys.qiblaHelpSeen), isTrue);

      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();
      expect(find.byType(QiblaHelpDialog), findsNothing);
    });

    testWidgets('does not auto-show help dialog when already seen', (
      tester,
    ) async {
      final store = _MemoryKeyValueStore(
        initial: {AppStorageKeys.qiblaHelpSeen: true},
      );
      sl.registerSingleton<AppKeyValueStore>(store);
      addTearDown(() {
        if (sl.isRegistered<AppKeyValueStore>()) {
          sl.unregister<AppKeyValueStore>();
        }
      });

      await _pumpState(tester, _facingState());
      expect(find.byType(QiblaHelpDialog), findsNothing);
    });
  });
}

// Real scroll positions, never the widget's optional controller: a scrollable
// without a controller would otherwise be skipped silently.
List<ScrollPosition> _scrollPositions(WidgetTester tester) {
  final states = tester.stateList<ScrollableState>(find.byType(Scrollable));
  expect(
    states,
    isNotEmpty,
    reason: 'the route must own at least one scrollable to measure',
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

QiblaCompass _facingState() => const QiblaCompass(
  entity: QiblaEntity(
    direction: 0.0,
    distanceKm: 1000.0,
    location: QiblaLocation(latitude: 21.0, longitude: 39.0),
    phoneHeading: 0.0,
    tilt: 0.0,
    isLowAccuracy: false,
  ),
);

Future<_FakeQiblaCubit> _pumpState(
  WidgetTester tester,
  QiblaState state, {
  Size size = const Size(400, 900),
  TextScaler textScaler = TextScaler.noScaling,
  bool withBackStack = false,
}) async {
  final cubit = _fakeCubit()..setTestState(state);
  sl.registerFactory<QiblaCubit>(() => cubit);
  addTearDown(() async {
    if (sl.isRegistered<QiblaCubit>()) sl.unregister<QiblaCubit>();
    if (!cubit.isClosed) await cubit.close();
  });

  final router = withBackStack
      ? GoRouter(
          initialLocation: '/home',
          routes: <RouteBase>[
            ShellRoute(
              builder: (context, state, child) => child,
              routes: <RouteBase>[
                GoRoute(
                  path: '/home',
                  builder: (context, state) => const SizedBox.shrink(),
                ),
                GoRoute(
                  path: '/qibla',
                  builder: (context, state) => const QiblaView(),
                ),
              ],
            ),
          ],
        )
      : GoRouter(
          initialLocation: '/qibla',
          routes: <RouteBase>[
            GoRoute(
              path: '/qibla',
              builder: (context, state) => const QiblaView(),
            ),
          ],
        );

  final isLoading = state is QiblaInitial || state is QiblaLoading;
  await pumpQiblaWidget(
    tester,
    const QiblaView(),
    size: size,
    textScaler: textScaler,
    router: router,
    settle: !isLoading,
  );
  if (isLoading) await tester.pump();
  if (withBackStack) {
    router.push('/qibla');
    await tester.pumpAndSettle();
  }
  return cubit;
}

_FakeQiblaCubit _fakeCubit() {
  final repository = _IdleRepository();
  return _FakeQiblaCubit(
    checkCompassSensor: CheckCompassSensorUseCase(repository),
    checkLocationPermission: CheckLocationPermissionUseCase(repository),
    requestLocationPermission: RequestLocationPermissionUseCase(repository),
    calculateQiblaDirection: CalculateQiblaDirectionUseCase(repository),
    getCompassStream: GetCompassStreamUseCase(repository),
    getLocationStream: GetLocationStreamUseCase(repository),
    openAppSettings: OpenAppSettingsUseCase(repository),
    openLocationSettings: OpenLocationSettingsUseCase(repository),
  );
}

class _FakeQiblaCubit extends QiblaCubit {
  _FakeQiblaCubit({
    required super.checkCompassSensor,
    required super.checkLocationPermission,
    required super.requestLocationPermission,
    required super.calculateQiblaDirection,
    required super.getCompassStream,
    required super.getLocationStream,
    required super.openAppSettings,
    required super.openLocationSettings,
  });

  int requestPermissionCalls = 0;
  int openAppSettingsCalls = 0;
  int openLocationSettingsCalls = 0;

  void setTestState(QiblaState state) => emit(state);

  @override
  Future<void> initialize() async {}

  @override
  Future<void> requestPermission() async {
    requestPermissionCalls++;
  }

  @override
  Future<void> openAppSettings() async {
    openAppSettingsCalls++;
  }

  @override
  Future<void> openLocationSettings() async {
    openLocationSettingsCalls++;
  }
}

class _IdleRepository implements QiblaRepository {
  @override
  Future<Result<bool>> hasCompassSensor() async => const Success(true);

  @override
  Future<Result<LocationPermissionStatus>> checkLocationPermission() async =>
      const Success(LocationPermissionStatus.denied);

  @override
  Future<Result<LocationPermissionStatus>> requestLocationPermission() async =>
      const Success(LocationPermissionStatus.denied);

  @override
  Future<Result<QiblaEntity>> calculateQiblaDirection() async => const Success(
    QiblaEntity(
      direction: 0.0,
      distanceKm: 0.0,
      location: QiblaLocation(latitude: 0.0, longitude: 0.0),
    ),
  );

  @override
  Stream<Result<CompassSensorData>> getCompassStream() => const Stream.empty();

  @override
  Stream<Result<QiblaLocation>> getLocationStream() => const Stream.empty();

  @override
  Future<Result<void>> openAppSettings() async => const Success(null);

  @override
  Future<Result<void>> openLocationSettings() async => const Success(null);
}

class _MemoryKeyValueStore implements AppKeyValueStore {
  _MemoryKeyValueStore({Map<String, Object?>? initial})
    : _data = Map<String, Object?>.of(initial ?? const {});

  final Map<String, Object?> _data;

  @override
  T? read<T>(String key) => _data[key] as T?;

  @override
  Future<void> write<T>(String key, T value) async {
    _data[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _data.remove(key);
  }
}
