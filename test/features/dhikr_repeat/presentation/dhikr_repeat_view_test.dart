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
import 'package:sana/core/widgets/states/app_permission_card.dart';
import 'package:sana/core/widgets/states/app_state_view.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';
import 'package:sana/features/dhikr_repeat/domain/repositories/dhikr_repeat_repository.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_cubit.dart';
import 'package:sana/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_state.dart';
import 'package:sana/features/dhikr_repeat/presentation/views/dhikr_repeat_view.dart';

import '../../../helpers/scroll_assertions.dart';

class _StubRepository implements DhikrRepeatRepository {
  final List<int> intervals = <int>[];
  int previewCount = 0;

  @override
  Future<Result<DhikrRepeatSettingsEntity>> load() async =>
      const Success(DhikrRepeatSettingsEntity());

  @override
  Future<Result<DateTime?>> save(
    DhikrRepeatSettingsEntity settings, {
    bool resync = false,
  }) async =>
      Success(settings.isEnabled ? DateTime(2026, 3, 10, 15, 45) : null);

  @override
  Future<Result<DateTime?>> resync() async =>
      Success(DateTime(2026, 3, 10, 15, 45));

  @override
  Future<Result<bool>> confirm(
    DhikrRepeatSettingsEntity settings,
    String body,
  ) async => const Success(true);

  @override
  Future<Result<void>> preview(String soundKey) async {
    previewCount++;
    return const Success(null);
  }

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

  @override
  Future<void> load() async => emit(testState);

  @override
  Future<void> setEnabled(bool isEnabled) async => enabledCalls++;

  @override
  Future<void> setInterval(int minutes) async => intervals.add(minutes);

  @override
  Future<void> setSound(DhikrRepeatSound sound) async {}

  @override
  Future<void> setWindow(DhikrRepeatWindow window) async => windowCalls++;

  @override
  Future<void> togglePreview(DhikrRepeatSound sound) async => previewCalls++;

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
  int usedSlots = 6,
  bool canEnable = true,
  DateTime? nextFireAt,
  bool needsNotificationPermission = false,
  bool needsExactAlarm = false,
  bool needsBatteryOptimization = false,
  bool notificationDenied = false,
  DhikrRepeatSound? previewSound,
}) => DhikrRepeatReady(
  settings: DhikrRepeatSettingsEntity(
    isEnabled: isEnabled,
    sound: sound,
    intervalMinutes: intervalMinutes,
    window: window,
  ),
  usedSlots: usedSlots,
  totalSlots: 25,
  canEnable: canEnable,
  nextFireAt: nextFireAt,
  needsNotificationPermission: needsNotificationPermission,
  needsExactAlarm: needsExactAlarm,
  needsBatteryOptimization: needsBatteryOptimization,
  notificationDenied: notificationDenied,
  previewSound: previewSound,
);

Future<_TestCubit> _pump(
  WidgetTester tester,
  DhikrRepeatState state, {
  Size size = const Size(400, 900),
  ThemeData? theme,
  TextScaler textScaler = TextScaler.noScaling,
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
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  testWidgets('shows the title and the used slots', (tester) async {
    await _pump(tester, _ready());

    expect(find.text(AppStrings.dhikrRepeatTitle), findsWidgets);
    expect(find.text(AppStrings.dhikrRepeatSlotsTitle), findsOneWidget);
    expect(
      find.text(AppStrings.dhikrRepeatSlotsUsed(6, 25)),
      findsOneWidget,
    );
  });

  testWidgets('off state asks to turn the reminder on', (tester) async {
    await _pump(tester, _ready());

    expect(find.text(AppStrings.dhikrRepeatDisabledHint), findsOneWidget);
    expect(find.text(AppStrings.dhikrRepeatWindowAllDay), findsOneWidget);
    expect(find.text(AppStrings.dhikrRepeatIntervalValue(30)), findsOneWidget);
  });

  testWidgets('on state shows the next fire', (tester) async {
    await _pump(
      tester,
      _ready(isEnabled: true, nextFireAt: DateTime(2026, 3, 10, 15, 45)),
    );

    expect(
      find.textContaining(AppStrings.dhikrRepeatNextLabel),
      findsOneWidget,
    );
  });

  testWidgets('the switch reports a toggle', (tester) async {
    final cubit = await _pump(tester, _ready());

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(cubit.enabledCalls, 1);
  });

  testWidgets('a full budget shows the limit card and locks the switch', (
    tester,
  ) async {
    await _pump(tester, _ready(canEnable: false, usedSlots: 25));

    expect(find.text(AppStrings.notificationLimitReached), findsOneWidget);
    expect(find.text(AppStrings.dhikrRepeatLimitBody), findsOneWidget);
    expect(
      tester.widget<Switch>(find.byType(Switch)).onChanged,
      isNull,
    );
  });

  testWidgets('the notification card asks for the permission', (tester) async {
    final cubit = await _pump(
      tester,
      _ready(needsNotificationPermission: true),
    );

    expect(find.byType(AppPermissionCard), findsOneWidget);
    expect(
      find.text(AppStrings.dhikrRepeatPermissionNotificationAsk),
      findsOneWidget,
    );

    await tester.tap(find.text(AppStrings.dhikrRepeatOpen));
    await tester.pumpAndSettle();

    expect(cubit.permissionCalls, 1);
  });

  testWidgets('a denied notification card opens the settings', (tester) async {
    final cubit = await _pump(
      tester,
      _ready(needsNotificationPermission: true).copyWith(
        notificationDenied: true,
      ),
    );

    expect(
      find.text(AppStrings.dhikrRepeatPermissionNotificationDenied),
      findsOneWidget,
    );

    await tester.tap(find.text(AppStrings.dhikrRepeatOpen));
    await tester.pumpAndSettle();

    expect(cubit.settingsCalls, 1);
  });

  testWidgets('only the first missing permission is shown', (tester) async {
    await _pump(
      tester,
      _ready(needsNotificationPermission: true, needsExactAlarm: true),
    );

    expect(find.byType(AppPermissionCard), findsOneWidget);
    expect(
      find.text(AppStrings.dhikrRepeatPermissionNotificationAsk),
      findsOneWidget,
    );
    expect(find.text(AppStrings.exactAlarmTitle), findsNothing);
  });

  testWidgets(
    'the exact alarm card only comes once notifications are granted',
    (
      tester,
    ) async {
      // Both missing: the notification card holds the screen alone
      await _pump(
        tester,
        _ready(needsNotificationPermission: true, needsExactAlarm: true),
      );

      expect(
        find.text(AppStrings.dhikrRepeatPermissionNotificationAsk),
        findsOneWidget,
      );
      expect(find.text(AppStrings.exactAlarmTitle), findsNothing);

      // Notification granted: the exact alarm card takes its place
      await _pump(tester, _ready(needsExactAlarm: true));

      expect(find.text(AppStrings.notificationPermissionTitle), findsNothing);
      expect(find.text(AppStrings.exactAlarmTitle), findsOneWidget);
    },
  );

  testWidgets('the exact alarm card asks for the permission', (tester) async {
    final cubit = await _pump(tester, _ready(needsExactAlarm: true));

    expect(find.text(AppStrings.exactAlarmTitle), findsOneWidget);
    expect(
      find.text(AppStrings.dhikrRepeatPermissionExactBody),
      findsOneWidget,
    );

    await tester.tap(find.text(AppStrings.dhikrRepeatOpen));
    await tester.pumpAndSettle();

    expect(cubit.exactAlarmCalls, 1);
  });

  testWidgets('the battery card asks for the exemption', (tester) async {
    final cubit = await _pump(
      tester,
      _ready(needsBatteryOptimization: true),
    );

    expect(find.text(AppStrings.batteryOptimizationTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.dhikrRepeatOpen));
    await tester.pumpAndSettle();

    expect(cubit.batteryCalls, 1);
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

    await tester.tap(find.text(AppStrings.dhikrRepeatWindowCustom));
    await tester.pumpAndSettle();

    expect(cubit.windowCalls, 1);
  });

  testWidgets('the custom window shows the two time rows', (tester) async {
    await _pump(tester, _ready(window: DhikrRepeatWindow.custom));

    expect(find.text(AppStrings.dhikrRepeatStartTime), findsOneWidget);
    expect(find.text(AppStrings.dhikrRepeatEndTime), findsOneWidget);
  });

  testWidgets('the preview swaps the play icon for pause', (tester) async {
    await _pump(
      tester,
      _ready(previewSound: DhikrRepeatSound.salawatNabi2),
    );

    expect(find.byIcon(AppIcons.stop), findsOneWidget);
    expect(find.byIcon(AppIcons.play), findsNWidgets(2));
  });

  testWidgets('every sound row offers a play button', (tester) async {
    await _pump(tester, _ready());

    expect(find.byIcon(AppIcons.play), findsNWidgets(3));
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

    // The state view fills the sliver's remaining extent, not a whole screen,
    // so the button is on the first screen instead of below the fold
    expectNoExtraScroll(tester);
    expect(
      tester.getRect(find.text(AppStrings.tryAgain)).bottom,
      lessThanOrEqualTo(900),
    );
  });

  // The page fits from the four phone sizes the design was checked on, and
  // from the 400x900 and 800x1200 configurations the standards name. The 600
  // wide window is 1024 tall because every size token scales by 1.3 there
  for (final size in <Size>[
    const Size(360, 800),
    const Size(390, 844),
    const Size(400, 900),
    const Size(412, 915),
    const Size(430, 932),
    const Size(600, 1024),
    const Size(800, 1200),
  ]) {
    testWidgets('the page fits one screen at ${size.width.toInt()}', (
      tester,
    ) async {
      await _pump(tester, _ready(), size: size);
      expectNoExtraScroll(tester);
    });

    testWidgets('the page fits in dark at ${size.width.toInt()}', (
      tester,
    ) async {
      await _pump(tester, _ready(), size: size, theme: AppTheme.dark);
      expectNoExtraScroll(tester);
    });
  }

  testWidgets('the page scrolls at the 320x640 floor', (tester) async {
    await _pump(tester, _ready(), size: const Size(320, 640));

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.extentAfter, greaterThan(0));
  });

  testWidgets('the custom window state scrolls to its last row', (
    tester,
  ) async {
    await _pump(tester, _ready(window: DhikrRepeatWindow.custom));

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.extentAfter, greaterThan(0));

    await tester.scrollUntilVisible(
      find.text(AppStrings.dhikrRepeatEndTime),
      AppSize.h48,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text(AppStrings.dhikrRepeatEndTime), findsOneWidget);
  });

  testWidgets('the permission state scrolls to the window section', (
    tester,
  ) async {
    await _pump(tester, _ready(needsNotificationPermission: true));

    await tester.scrollUntilVisible(
      find.text(AppStrings.dhikrRepeatWindowSection),
      AppSize.h48,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text(AppStrings.dhikrRepeatWindowSection), findsOneWidget);
  });

  testWidgets('the limit state scrolls to the window section', (tester) async {
    await _pump(tester, _ready(canEnable: false, usedSlots: 25));

    await tester.scrollUntilVisible(
      find.text(AppStrings.dhikrRepeatWindowSection),
      AppSize.h48,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text(AppStrings.dhikrRepeatWindowSection), findsOneWidget);
  });

  testWidgets('the sound rows expose the selection and a preview action', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _ready(sound: DhikrRepeatSound.salawatNabi2));

    expect(
      find.bySemanticsLabel(AppStrings.dhikrRepeatPreview),
      findsNWidgets(3),
    );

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
    final tenToTen = tester.getSemantics(
      find.bySemanticsLabel(AppStrings.dhikrRepeatWindowTenToTen),
    );
    expect(allDay.flagsCollection.isSelected, Tristate.isTrue);
    expect(tenToTen.flagsCollection.isSelected, Tristate.isFalse);
    handle.dispose();
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _ready(isEnabled: true));

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
