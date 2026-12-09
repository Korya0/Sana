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
import 'package:sana/core/widgets/states/app_permission_card.dart';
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
  Future<void> save() async => saveCalls++;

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
    // The loading spinner animates forever, so the tree cannot settle
    await tester.pump();
    await tester.pump();
  }
  return cubit;
}

void main() {
  testWidgets('shows the title and the three settings sections', (
    tester,
  ) async {
    await _pump(tester, _ready());

    expect(find.text(AppStrings.dhikrRepeatTitle), findsOneWidget);
    expect(find.text(AppStrings.dhikrRepeatSoundSection), findsOneWidget);
    expect(find.text(AppStrings.dhikrRepeatIntervalTitle), findsOneWidget);
    expect(find.text(AppStrings.dhikrRepeatEnableTitle), findsOneWidget);
    expect(find.text(AppStrings.dhikrRepeatWindowSection), findsOneWidget);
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

  testWidgets('the screen never shows how many slots are used', (
    tester,
  ) async {
    await _pump(tester, _ready());

    // The budget is not the user's business: no meter, no ceiling notice
    expect(find.text(AppStrings.notificationLimitReached), findsNothing);
    expect(find.textContaining('من 25'), findsNothing);
    expect(find.textContaining('الأماكن'), findsNothing);
    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNotNull);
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

  testWidgets('a sound tile carries its name and no length', (tester) async {
    await _pump(tester, _ready());

    // Three tiles, one name each, and not one duration anywhere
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

    // The playing tile swaps its speaker for the ring; the other two rest
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(AppIcons.volume), findsNWidgets(2));
  });

  testWidgets('the save action waits for a valid change', (tester) async {
    // The screen already matches the repository: nothing to save
    await _pump(tester, _ready());
    expect(_saveAction(tester).onPressed, isNull);

    // A valid change lights it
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

  testWidgets('turning the reminder on offers the permissions first', (
    tester,
  ) async {
    final cubit = await _pump(
      tester,
      _ready(needsNotificationPermission: true),
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    // The sheet carries the app's own permission guidance, in the sheet
    expect(
      find.text(AppStrings.dhikrRepeatPermissionSheetTitle),
      findsOneWidget,
    );
    expect(find.text(AppStrings.notificationPermissionTitle), findsOneWidget);
    expect(find.byType(AppStateView), findsOneWidget);

    await tester.tap(find.text(AppStrings.dhikrRepeatPermissionSheetContinue));
    await tester.pumpAndSettle();

    expect(cubit.enabledCalls, 1);
  });

  testWidgets('the permission sheet asks for the permission it names', (
    tester,
  ) async {
    final cubit = await _pump(
      tester,
      _ready(needsNotificationPermission: true),
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.notificationAllow));
    await tester.pumpAndSettle();

    expect(cubit.permissionCalls, 1);
  });

  testWidgets('closing the permission sheet still turns the reminder on', (
    tester,
  ) async {
    final cubit = await _pump(tester, _ready(needsBatteryOptimization: true));

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.batteryOptimizationTitle), findsWidgets);

    // Saying no is allowed: the sheet goes and the reminder comes on
    await tester.drag(
      find.text(AppStrings.dhikrRepeatPermissionSheetTitle),
      const Offset(0, 500),
    );
    await tester.pumpAndSettle();

    expect(cubit.enabledCalls, 1);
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

    // The period rows are 60 tall now, so the smallest phone scrolls
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.extentAfter, greaterThan(0));
  });

  testWidgets('the custom window scrolls to its last time row', (
    tester,
  ) async {
    await _pump(tester, _ready(window: DhikrRepeatWindow.custom));

    // The two time rows open under the custom choice and the page scrolls
    // to them rather than squeezing them off the screen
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

  testWidgets('a missing permission scrolls to the window section', (
    tester,
  ) async {
    await _pump(tester, _ready(needsBatteryOptimization: true));

    await tester.scrollUntilVisible(
      find.text(AppStrings.dhikrRepeatWindowSection),
      AppSize.h48,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text(AppStrings.dhikrRepeatWindowSection), findsOneWidget);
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
    final tenToTen = tester.getSemantics(
      find.bySemanticsLabel(AppStrings.dhikrRepeatWindowTenToTen),
    );
    expect(allDay.flagsCollection.isSelected, Tristate.isTrue);
    expect(tenToTen.flagsCollection.isSelected, Tristate.isFalse);
    handle.dispose();
  });

  // Every state must scroll only when its content is taller than the screen.
  // Both directions are checked: a screen that fits keeps a zero extent and
  // does not move under a drag, and a screen that does not fit reveals its
  // last element once it is scrolled to the end.
  final scrollStates = <String, (DhikrRepeatState, Finder)>{
    'the default state': (
      _ready(),
      find.text(AppStrings.dhikrRepeatWindowCustom),
    ),
    'the enabled state': (
      _ready(isEnabled: true, nextFireAt: DateTime(2026, 3, 10, 15, 45)),
      find.text(AppStrings.dhikrRepeatWindowCustom),
    ),
    'the custom window': (
      _ready(window: DhikrRepeatWindow.custom),
      find.text(AppStrings.dhikrRepeatEndTime),
    ),
    'the notification card': (
      _ready(needsNotificationPermission: true),
      find.text(AppStrings.dhikrRepeatWindowCustom),
    ),
    'the denied notification card': (
      _ready(needsNotificationPermission: true, notificationDenied: true),
      find.text(AppStrings.dhikrRepeatWindowCustom),
    ),
    'the exact alarm card': (
      _ready(needsExactAlarm: true),
      find.text(AppStrings.dhikrRepeatWindowCustom),
    ),
    'the battery card': (
      _ready(needsBatteryOptimization: true),
      find.text(AppStrings.dhikrRepeatWindowCustom),
    ),
    'the preview': (
      _ready(previewSound: DhikrRepeatSound.salawatNabi2),
      find.text(AppStrings.dhikrRepeatWindowCustom),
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
            // Everything fits: no extent to scroll and a drag moves nothing
            expectNoExtraScroll(tester, reason: 'must not scroll $where');
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -200),
              warnIfMissed: false,
            );
            // Pump rather than settle: the loading spinner never settles
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              position.pixels,
              0,
              reason: 'a screen that fits must not move under a drag $where',
            );
          } else {
            scrolls++;
            // Content taller than the screen: the last element stays below the
            // fold until the page is scrolled to its end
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

          // Nothing may be clipped on a screen that cannot scroll
          expect(
            tester.getRect(entry.value.$2).bottom,
            lessThanOrEqualTo(size.height + 0.5),
            reason: 'nothing may be hidden on a screen that fits $where',
          );
        }
      }

      // The matrix has to cover both sides of the rule, or it proves nothing
      if (entry.value.$1 is DhikrRepeatReady) {
        // Every ready state scrolls on at least one of the three sizes; the
        // short ones still fit the 400x900 phone, the tall ones do not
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

        // The card is one short block: it never scrolls, never overflows, and
        // its two lines stay on one line each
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
