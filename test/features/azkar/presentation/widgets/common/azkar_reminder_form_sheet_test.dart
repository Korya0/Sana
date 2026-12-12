import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/battery_optimization_platform.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_reminder_form_bottom_sheet.dart';

import '../../../../../helpers/locale_app_harness.dart';

class _FakeRepository implements AzkarReminderRepository {
  final List<AzkarReminderEntity> items = <AzkarReminderEntity>[];

  @override
  Future<Result<List<AzkarReminderEntity>>> load() async =>
      Success(List.unmodifiable(items));

  @override
  Future<Result<void>> save(AzkarReminderEntity reminder) async {
    items
      ..removeWhere((item) => item.notificationId == reminder.notificationId)
      ..add(reminder);
    return const Success(null);
  }

  @override
  Future<Result<void>> delete(String notificationId) async =>
      const Success(null);

  @override
  Future<Result<void>> deleteByCategory(String categoryId) async {
    items.removeWhere((item) => item.categoryId == categoryId);
    return const Success(null);
  }
}

class _FakePlatform implements NotificationPlatform {
  bool permissionGranted = true;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasNotificationPermission() async => permissionGranted;

  @override
  Future<bool> requestNotificationPermission() async => permissionGranted;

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

class _FakeBatteryOptimization implements BatteryOptimizationPlatform {
  bool ignoring = true;
  int requests = 0;

  @override
  Future<bool> isIgnoringBatteryOptimizations() async => ignoring;

  @override
  Future<bool> requestIgnoreBatteryOptimizations() async {
    requests++;
    ignoring = true;
    return true;
  }
}

class _FakeStore implements NotificationStore {
  @override
  List<AppNotification> load() => const [];

  @override
  Future<void> save(List<AppNotification> notifications) async {}
}

Widget _pump(Widget child) => localeApp(
  theme: AppTheme.light,
  home: Builder(
    builder: (context) {
      AppSize.init(context);
      return Directionality(textDirection: TextDirection.rtl, child: child);
    },
  ),
);

void main() {
  group('AzkarReminderFormSheet', () {
    testWidgets('form shows time, weekdays and saves a reminder', (
      tester,
    ) async {
      final repository = _FakeRepository();
      final cubit = AzkarRemindersCubit(
        repository: repository,
        notificationService: NotificationService(
          platform: _FakePlatform(),
          store: _FakeStore(),
          logger: const AppLogger(),
          batteryOptimization: _FakeBatteryOptimization(),
        ),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _pump(
          BlocProvider<AzkarRemindersCubit>.value(
            value: cubit,
            child: const AzkarReminderFormBottomSheet(
              categoryId: 'morning',
              categoryName: 'Morning',
            ),
          ),
        ),
      );

      expect(find.text(AppStrings.azkarReminderTime), findsOneWidget);
      expect(find.text(AppStrings.azkarReminderSelectTime), findsOneWidget);
      expect(find.text(AppStrings.dayMonday), findsOneWidget);
      expect(find.text(AppStrings.daySunday), findsOneWidget);

      await tester.tap(find.text(AppStrings.azkarReminderSelectTime));
      await tester.pumpAndSettle();
      final okLabel = MaterialLocalizations.of(
        tester.element(find.byType(TimePickerDialog)),
      ).okButtonLabel;
      await tester.tap(find.text(okLabel));
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.dayMonday));
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();

      expect(repository.items, hasLength(1));
    });

    testWidgets('permission rationale is shown before the form', (
      tester,
    ) async {
      final platform = _FakePlatform()..permissionGranted = false;
      final cubit = AzkarRemindersCubit(
        repository: _FakeRepository(),
        notificationService: NotificationService(
          platform: platform,
          store: _FakeStore(),
          logger: const AppLogger(),
          batteryOptimization: _FakeBatteryOptimization(),
        ),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _pump(
          BlocProvider<AzkarRemindersCubit>.value(
            value: cubit,
            child: const AzkarReminderFormBottomSheet(
              categoryId: 'morning',
              categoryName: 'Morning',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.notificationPermissionTitle), findsOneWidget);

      platform.permissionGranted = true;
      await tester.tap(find.byType(AppButton).first);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.azkarReminderTime), findsOneWidget);
    });

    testWidgets(
      'an existing reminder is deletable while permission is denied',
      (
        tester,
      ) async {
        final repository = _FakeRepository()
          ..items.add(
            const AzkarReminderEntity(
              categoryId: 'morning',
              categoryName: 'Morning',
              notificationId: 'azkar_morning',
              hour: 8,
              minute: 0,
              weekdays: {1},
            ),
          );
        final platform = _FakePlatform()..permissionGranted = false;
        final cubit = AzkarRemindersCubit(
          repository: repository,
          notificationService: NotificationService(
            platform: platform,
            store: _FakeStore(),
            logger: const AppLogger(),
            batteryOptimization: _FakeBatteryOptimization(),
          ),
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          _pump(
            BlocProvider<AzkarRemindersCubit>.value(
              value: cubit,
              child: const AzkarReminderFormBottomSheet(
                categoryId: 'morning',
                categoryName: 'Morning',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(AppStrings.notificationPermissionTitle),
          findsOneWidget,
        );
        expect(find.text(AppStrings.delete), findsOneWidget);

        await tester.tap(find.text(AppStrings.delete));
        await tester.pumpAndSettle();

        expect(repository.items, isEmpty);
      },
    );

    testWidgets('battery optimization guidance clears after the request', (
      tester,
    ) async {
      final battery = _FakeBatteryOptimization()..ignoring = false;
      final cubit = AzkarRemindersCubit(
        repository: _FakeRepository(),
        notificationService: NotificationService(
          platform: _FakePlatform(),
          store: _FakeStore(),
          logger: const AppLogger(),
          batteryOptimization: battery,
        ),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _pump(
          BlocProvider<AzkarRemindersCubit>.value(
            value: cubit,
            child: const AzkarReminderFormBottomSheet(
              categoryId: 'morning',
              categoryName: 'Morning',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.batteryOptimizationTitle), findsOneWidget);
      expect(find.text(AppStrings.azkarReminderTime), findsOneWidget);

      await tester.tap(find.text(AppStrings.batteryOptimizationAction));
      await tester.pumpAndSettle();

      expect(battery.requests, 1);
      expect(find.text(AppStrings.batteryOptimizationTitle), findsNothing);
    });
  });
}
