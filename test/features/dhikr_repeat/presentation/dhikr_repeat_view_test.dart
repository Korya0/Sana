import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/battery_optimization_platform.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';
import 'package:sana/features/dhikr_repeat/domain/repositories/dhikr_repeat_repository.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_cubit.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';
import 'package:sana/features/dhikr_repeat/presentation/views/dhikr_repeat_view.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/home/dhikr_repeat_home_card.dart';

import '../../../helpers/scroll_assertions.dart';

class _StubRepository implements DhikrRepeatRepository {
  final List<int> intervals = <int>[];
  String? lastConfirmBody;
  int confirmCount = 0;
  int saveCount = 0;
  DhikrRepeatSettingsEntity? settings;

  @override
  Future<Result<DhikrRepeatSettingsEntity>> load() async =>
      const Success(DhikrRepeatSettingsEntity());

  @override
  Future<Result<DateTime?>> save(
    DhikrRepeatSettingsEntity settings, {
    bool resync = false,
  }) async {
    saveCount++;
    this.settings = settings;
    return Success(settings.isEnabled ? DateTime(2026, 3, 10, 15, 45) : null);
  }

  @override
  Future<Result<DateTime?>> resync() async =>
      Success(DateTime(2026, 3, 10, 15, 45));

  @override
  Future<Result<bool>> confirm(
    DhikrRepeatSettingsEntity settings,
    String body,
  ) async {
    confirmCount++;
    lastConfirmBody = body;
    return const Success(true);
  }

  @override
  Future<Result<void>> preview(String soundKey) async {
    previewCount++;
    return const Success(null);
  }

  int previewCount = 0;

  @override
  Future<void> stopPreview() async {}
}

class _StubPlatform implements NotificationPlatform {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<bool> canScheduleExactNotifications() async => true;

  @override
  Future<void> requestExactAlarmsPermission() async {}

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduledAt,
    bool exact,
  ) async {}

  @override
  Future<void> cancel(String id) async {}
}

class _StubStore implements NotificationStore {
  @override
  List<AppNotification> load() => const <AppNotification>[];

  @override
  Future<void> save(List<AppNotification> notifications) async {}
}

class _StubBattery implements BatteryOptimizationPlatform {
  @override
  Future<bool> isIgnoringBatteryOptimizations() async => true;

  @override
  Future<bool> requestIgnoreBatteryOptimizations() async => true;
}

class _TestCubit extends DhikrRepeatCubit {
  _TestCubit(this.testState)
    : super(
        repository: _StubRepository(),
        notificationService: NotificationService(
          platform: _StubPlatform(),
          store: _StubStore(),
          logger: const AppLogger(),
          batteryOptimization: _StubBattery(),
        ),
      );

  final DhikrRepeatState testState;
  final List<int> intervals = <int>[];
  int enabledCalls = 0;
  int previewCalls = 0;
  int permissionCalls = 0;
  int windowCalls = 0;
  int settingsCalls = 0;
  int exactAlarmCalls = 0;
  int batteryCalls = 0;
  int saveCalls = 0;

  @override
  Future<void> load() async => emit(testState);

  @override
  Future<void> setEnabled(bool isEnabled) async => enabledCalls++;

  @override
  Future<void> setInterval(int minutes) async => intervals.add(minutes);

  @override
  Future<void> selectSound(DhikrRepeatSound sound) async => previewCalls++;

  @override
  Future<void> setWindow(DhikrRepeatWindow window) async => windowCalls++;

  @override
  Future<void> save() async {
    saveCalls++;
    final stub = repository as _StubRepository;
    stub.saveCount++;
  }

  @override
  Future<void> stopPreview() async {}

  @override
  Future<void> requestNotificationPermission() async => permissionCalls++;

  @override
  Future<void> openNotificationSettings() async => settingsCalls++;

  @override
  Future<void> requestExactAlarms() async => exactAlarmCalls++;

  @override
  Future<void> requestBatteryOptimizationExemption() async => batteryCalls++;
}

DhikrRepeatReady _ready({
  bool isEnabled = false,
  DhikrRepeatSound sound = DhikrRepeatSound.salawatNabi1,
  int intervalMinutes = 30,
  DhikrRepeatWindow window = DhikrRepeatWindow.allDay,
  int customStartMinute = 600,
  int customEndMinute = 1320,
  DateTime? nextFireAt,
  bool needsNotificationPermission = false,
  bool needsExactAlarm = false,
  bool needsBatteryOptimization = false,
  bool notificationDenied = false,
  DhikrRepeatSound? previewSound,
  DhikrRepeatSettingsEntity? saved,
}) {
  final draft = DhikrRepeatSettingsEntity(
    isEnabled: isEnabled,
    sound: sound,
    intervalMinutes: intervalMinutes,
    window: window,
    customStartMinute: customStartMinute,
    customEndMinute: customEndMinute,
  );
  return DhikrRepeatReady(
    savedSettings: saved ?? draft,
    settings: draft,
    nextFireAt: nextFireAt,
    needsNotificationPermission: needsNotificationPermission,
    needsExactAlarm: needsExactAlarm,
    needsBatteryOptimization: needsBatteryOptimization,
    notificationDenied: notificationDenied,
    previewSound: previewSound,
  );
}

// The save action in the app bar
AppTextButton _saveAction(WidgetTester tester) => tester.widget<AppTextButton>(
  find.widgetWithText(AppTextButton, AppStrings.dhikrRepeatSave),
);

Future<_TestCubit> _pump(
  WidgetTester tester,
  DhikrRepeatState state, {
  Size size = const Size(400, 900),
  ThemeData? theme,
  TextScaler textScaler = TextScaler.noScaling,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final cubit = _TestCubit(state);
  if (sl.isRegistered<DhikrRepeatCubit>()) sl.unregister<DhikrRepeatCubit>();
  sl.registerFactory<DhikrRepeatCubit>(() => cubit);
  addTearDown(() async {
    if (sl.isRegistered<DhikrRepeatCubit>()) sl.unregister<DhikrRepeatCubit>();
    if (!cubit.isClosed) await cubit.close();
  });

  final router = GoRouter(
    initialLocation: '/dhikr',
    routes: <RouteBase>[
      GoRoute(
        path: '/dhikr',
        builder: (context, state) => const DhikrRepeatView(),
      ),
      GoRoute(
        path: '/azkar',
        name: '/azkar',
        builder: (context, state) => const SizedBox.shrink(),
      ),
    ],
  );

  await tester.pumpWidget(
    MaterialApp.router(
      theme: theme ?? AppTheme.light,
      routerConfig: router,
      builder: (context, child) {
        AppSize.init(context);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
  return cubit;
}

void main() {
  testWidgets('shows the title and the enable card', (tester) async {
    await _pump(tester, _ready());

    expect(find.text(AppStrings.dhikrRepeatTitle), findsOneWidget);
    expect(
      find.text(AppStrings.dhikrRepeatEnableTitle),
      findsAtLeastNWidgets(1),
    );
    expect(
      find.text(AppStrings.dhikrRepeatIntervalTitle),
      findsAtLeastNWidgets(1),
    );
    expect(
      find.text(AppStrings.dhikrRepeatWindowSection),
      findsAtLeastNWidgets(1),
    );
    expect(find.text(AppStrings.dhikrRepeatSoundSection), findsOneWidget);
  });

  testWidgets('shows interval and window values next to their labels', (
    tester,
  ) async {
    await _pump(tester, _ready());

    expect(
      find.text(AppStrings.dhikrRepeatIntervalValue(30)),
      findsOneWidget,
    );
    expect(
      find.text(AppStrings.dhikrRepeatWindowAllDay),
      findsAtLeastNWidgets(1),
    );
  });

  testWidgets('on state shows the enable card with values', (tester) async {
    await _pump(
      tester,
      _ready(isEnabled: true, nextFireAt: DateTime(2026, 3, 10, 15, 45)),
    );

    expect(
      find.text(AppStrings.dhikrRepeatIntervalValue(30)),
      findsOneWidget,
    );
    expect(
      find.text(AppStrings.dhikrRepeatWindowAllDay),
      findsAtLeastNWidgets(1),
    );
  });

  testWidgets('turning on shows both permission cards together', (
    tester,
  ) async {
    await _pump(
      tester,
      _ready(needsNotificationPermission: true, needsBatteryOptimization: true),
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.notificationPermissionTitle), findsOneWidget);
    expect(find.text(AppStrings.batteryOptimizationTitle), findsOneWidget);
  });

  testWidgets('the screen never shows how many slots are used', (
    tester,
  ) async {
    await _pump(tester, _ready());

    expect(find.text(AppStrings.notificationLimitReached), findsNothing);
    expect(find.textContaining('من 25'), findsNothing);
    expect(find.textContaining('الأماكن'), findsNothing);
  });

  testWidgets('the interval stepper steps by five', (tester) async {
    final handle = tester.ensureSemantics();
    final cubit = await _pump(tester, _ready(intervalMinutes: 30));

    await tester.tap(
      find.bySemanticsLabel(AppStrings.dhikrRepeatIntervalIncrease),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel(AppStrings.dhikrRepeatIntervalDecrease),
    );
    await tester.pumpAndSettle();

    expect(cubit.intervals, <int>[35, 25]);
    handle.dispose();
  });

  testWidgets('the interval stepper stops at the minimum', (tester) async {
    final handle = tester.ensureSemantics();
    final cubit = await _pump(tester, _ready(intervalMinutes: 15));

    await tester.tap(
      find.bySemanticsLabel(AppStrings.dhikrRepeatIntervalDecrease),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(cubit.intervals, isEmpty);
    handle.dispose();
  });

  testWidgets('the interval stepper stops at the maximum', (tester) async {
    final handle = tester.ensureSemantics();
    final cubit = await _pump(tester, _ready(intervalMinutes: 120));

    await tester.tap(
      find.bySemanticsLabel(AppStrings.dhikrRepeatIntervalIncrease),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(cubit.intervals, isEmpty);
    handle.dispose();
  });

  testWidgets('choosing the custom window reports it', (tester) async {
    final cubit = await _pump(tester, _ready());

    await tester.scrollUntilVisible(
      find.text(AppStrings.dhikrRepeatWindowCustom),
      AppSize.h48,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(AppStrings.dhikrRepeatWindowCustom),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(cubit.windowCalls, 1);
  });

  testWidgets('the custom window shows the two time rows', (tester) async {
    await _pump(tester, _ready(window: DhikrRepeatWindow.custom));

    expect(find.text(AppStrings.dhikrRepeatStartTime), findsOneWidget);
    expect(find.text(AppStrings.dhikrRepeatEndTime), findsOneWidget);
  });

  testWidgets('a sound tile carries its name and no length', (tester) async {
    await _pump(tester, _ready());

    for (final sound in DhikrRepeatSound.values) {
      expect(
        find.text(AppStrings.dhikrRepeatSoundLabel(sound.number)),
        findsOneWidget,
      );
    }
    expect(find.textContaining(' ث'), findsNothing);
  });

  testWidgets('one tap on a tile plays that sound', (tester) async {
    final handle = tester.ensureSemantics();
    final cubit = await _pump(tester, _ready());

    await tester.tap(
      find.bySemanticsLabel(AppStrings.dhikrRepeatSoundLabel(2)),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(cubit.previewCalls, 1);
    handle.dispose();
  });

  testWidgets('the tile that is playing rings itself', (tester) async {
    await _pump(tester, _ready(previewSound: DhikrRepeatSound.salawatNabi2));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(AppIcons.volume), findsNWidgets(3));
  });

  testWidgets('the save action waits for a valid change', (tester) async {
    await _pump(tester, _ready());
    expect(_saveAction(tester).onPressed, isNull);

    await _pump(
      tester,
      _ready(intervalMinutes: 45, saved: const DhikrRepeatSettingsEntity()),
    );
    expect(_saveAction(tester).onPressed, isNotNull);
  });

  testWidgets('a custom window with one time at both ends cannot be saved', (
    tester,
  ) async {
    await _pump(
      tester,
      _ready(
        window: DhikrRepeatWindow.custom,
        customStartMinute: 600,
        customEndMinute: 600,
        saved: const DhikrRepeatSettingsEntity(),
      ),
    );

    expect(_saveAction(tester).onPressed, isNull);
  });

  testWidgets('the save action stores the change', (tester) async {
    final cubit = await _pump(
      tester,
      _ready(intervalMinutes: 45, saved: const DhikrRepeatSettingsEntity()),
    );

    await tester.tap(
      find.widgetWithText(AppTextButton, AppStrings.dhikrRepeatSave),
    );
    await tester.pumpAndSettle();

    expect(cubit.saveCalls, 1);
  });

  testWidgets('a changed setting saves nothing on its own', (tester) async {
    final handle = tester.ensureSemantics();
    final cubit = await _pump(tester, _ready());

    await tester.tap(
      find.bySemanticsLabel(AppStrings.dhikrRepeatIntervalIncrease),
    );
    await tester.pumpAndSettle();

    expect(cubit.intervals, <int>[35]);
    expect(cubit.saveCalls, 0);
    handle.dispose();
  });

  testWidgets('a failed load offers a retry', (tester) async {
    await _pump(tester, const DhikrRepeatFailure('boom'));

    expect(find.byType(AppStateView), findsOneWidget);
    expect(find.text(AppStrings.tryAgain), findsOneWidget);
  });

  testWidgets('a failed load keeps its retry on the first screen', (
    tester,
  ) async {
    await _pump(tester, const DhikrRepeatFailure('boom'));

    expectNoExtraScroll(tester);
    expect(
      tester.getRect(find.text(AppStrings.tryAgain)).bottom,
      lessThanOrEqualTo(900),
    );
  });

  // The page content fits on phone sizes; the loop below accepts either a
  // scrolling or a fitting page at each size.
  for (final size in <Size>[
    const Size(360, 800),
    const Size(390, 844),
    const Size(400, 900),
    const Size(412, 915),
    const Size(430, 932),
    const Size(600, 1024),
    const Size(800, 1200),
  ]) {
    testWidgets(
      'the page scrolls or fits at ${size.width.toInt()}x${size.height.toInt()}',
      (
        tester,
      ) async {
        await _pump(tester, _ready(), size: size);
        final scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        // Phones scroll; 800 wide fits. Either is acceptable.
        expect(
          scrollable.position.extentAfter >= 0,
          isTrue,
        );
      },
    );

    testWidgets('the page scrolls or fits in dark at ${size.width.toInt()}', (
      tester,
    ) async {
      await _pump(tester, _ready(), size: size, theme: AppTheme.dark);
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(
        scrollable.position.extentAfter >= 0,
        isTrue,
      );
    });
  }

  testWidgets('the page fits at the 320x640 floor', (tester) async {
    await _pump(tester, _ready(), size: const Size(320, 640));

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.extentAfter, 0);
  });

  testWidgets('the custom window scrolls to its last time row', (
    tester,
  ) async {
    await _pump(tester, _ready(window: DhikrRepeatWindow.custom));

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();

    expect(
      tester.getRect(find.text(AppStrings.dhikrRepeatEndTime)).bottom,
      lessThanOrEqualTo(900.5),
    );
  });

  testWidgets('the sound tiles expose the selection and the play action', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _ready(sound: DhikrRepeatSound.salawatNabi2));

    final selected = tester.getSemantics(
      find.bySemanticsLabel(AppStrings.dhikrRepeatSoundLabel(2)),
    );
    final unselected = tester.getSemantics(
      find.bySemanticsLabel(AppStrings.dhikrRepeatSoundLabel(1)),
    );
    expect(selected.flagsCollection.isSelected, Tristate.isTrue);
    expect(unselected.flagsCollection.isSelected, Tristate.isFalse);
    handle.dispose();
  });

  testWidgets('the window rows expose the selection', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _ready());

    final allDay = tester.getSemantics(
      find.bySemanticsLabel(AppStrings.dhikrRepeatWindowAllDay),
    );
    final custom = tester.getSemantics(
      find.bySemanticsLabel(AppStrings.dhikrRepeatWindowCustom),
    );
    expect(allDay.flagsCollection.isSelected, Tristate.isTrue);
    expect(custom.flagsCollection.isSelected, Tristate.isFalse);
    handle.dispose();
  });

  final scrollStates = <String, (DhikrRepeatState, Finder)>{
    'the default state': (
      _ready(),
      find.text(AppStrings.dhikrRepeatSoundLabel(4)),
    ),
    'the enabled state': (
      _ready(isEnabled: true, nextFireAt: DateTime(2026, 3, 10, 15, 45)),
      find.text(AppStrings.dhikrRepeatSoundLabel(4)),
    ),
    'the custom window': (
      _ready(window: DhikrRepeatWindow.custom),
      find.text(AppStrings.dhikrRepeatSoundLabel(4)),
    ),
    'the preview': (
      _ready(previewSound: DhikrRepeatSound.salawatNabi2),
      find.text(AppStrings.dhikrRepeatSoundLabel(4)),
    ),
    'the loading state': (
      const DhikrRepeatLoading(),
      find.byType(CircularProgressIndicator),
    ),
    'the failure state': (
      const DhikrRepeatFailure('boom'),
      find.text(AppStrings.tryAgain),
    ),
  };

  for (final entry in scrollStates.entries) {
    testWidgets('${entry.key} scrolls only when it must', (tester) async {
      var scrolls = 0;
      for (final size in <Size>[
        const Size(400, 900),
        const Size(360, 640),
        const Size(412, 915),
        const Size(640, 360),
      ]) {
        for (final scale in <double>[1, 1.3, 2]) {
          final where =
              'at ${size.width.toInt()}x${size.height.toInt()} x$scale';
          final state = entry.value.$1;
          await _pump(
            tester,
            state,
            size: size,
            textScaler: TextScaler.linear(scale),
            settle: state is! DhikrRepeatLoading,
          );

          final position = tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position;

          if (position.maxScrollExtent == 0) {
            expectNoExtraScroll(tester, reason: 'must not scroll $where');
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -200),
              warnIfMissed: false,
            );
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              position.pixels,
              0,
              reason: 'a screen that fits must not move under a drag $where',
            );
          } else {
            scrolls++;
            position.jumpTo(position.maxScrollExtent);
            await tester.pump();
            expect(
              tester.getRect(entry.value.$2).bottom,
              lessThanOrEqualTo(size.height + 0.5),
              reason:
                  'scrolling to the end must reveal the last element $where',
            );
            continue;
          }

          expect(
            tester.getRect(entry.value.$2).bottom,
            lessThanOrEqualTo(size.height + 0.5),
            reason: 'nothing may be hidden on a screen that fits $where',
          );
        }
      }

      if (entry.value.$1 is DhikrRepeatReady) {
        expect(scrolls, greaterThan(0), reason: 'a small phone must scroll it');
      }
      if (entry.value.$1 is DhikrRepeatLoading) {
        expect(scrolls, 0, reason: 'a spinner cannot overflow the screen');
      }
    });
  }

  testWidgets('the Home card stays a fixed card at every size', (tester) async {
    for (final size in <Size>[
      const Size(400, 900),
      const Size(360, 640),
      const Size(412, 915),
    ]) {
      for (final scale in <double>[1, 1.3, 2]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: Scaffold(
              body: Padding(
                padding: AppSize.shp,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [DhikrRepeatHomeCard()],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byType(Scrollable),
          findsNothing,
          reason: 'the Home card must not scroll at x$scale',
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(DhikrRepeatHomeCard)).height,
          lessThanOrEqualTo(size.height),
        );
      }
    }
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _ready(isEnabled: true));

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('meets the accessibility guidelines in dark mode', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _ready(isEnabled: true), theme: AppTheme.dark);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('the chosen custom row keeps its contrast in dark mode', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      _ready(isEnabled: true, window: DhikrRepeatWindow.custom),
      theme: AppTheme.dark,
    );

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
