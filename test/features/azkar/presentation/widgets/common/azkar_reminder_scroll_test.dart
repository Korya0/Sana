import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/battery_optimization_platform.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_reminder_form_bottom_sheet.dart';

import '../../../../../helpers/locale_app_harness.dart';

class _FakeRepository implements AzkarReminderRepository {
  @override
  Future<Result<List<AzkarReminderEntity>>> load() async => const Success([]);

  @override
  Future<Result<void>> save(AzkarReminderEntity reminder) async =>
      const Success(null);

  @override
  Future<Result<void>> delete(String notificationId) async =>
      const Success(null);

  @override
  Future<Result<void>> deleteByCategory(String categoryId) async =>
      const Success(null);
}

class _FakePlatform implements NotificationPlatform {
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

class _FakeStore implements NotificationStore {
  @override
  List<AppNotification> load() => const [];

  @override
  Future<void> save(List<AppNotification> notifications) async {}
}

class _FakeBatteryOptimizationPlatform implements BatteryOptimizationPlatform {
  @override
  Future<bool> isIgnoringBatteryOptimizations() async => true;

  @override
  Future<bool> requestIgnoreBatteryOptimizations() async => true;
}

Widget _pump(Widget child, TextScaler textScaler) => localeApp(
  theme: AppTheme.light,
  home: Builder(
    builder: (context) {
      AppSize.init(context);
      return Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child,
        ),
      );
    },
  ),
);

Future<void> _expectNoScroll(WidgetTester tester) async {
  await tester.pumpAndSettle();
  for (final position
      in find
          .byType(Scrollable)
          .evaluate()
          .map(
            (element) => (element.widget as Scrollable).controller?.position,
          )) {
    if (position != null) {
      expect(
        position.extentAfter,
        0.0,
        reason: 'reminder sheet must not scroll when its content fits',
      );
    }
  }
}

void main() {
  group('AzkarReminderScroll', () {
    for (final size in <Size>[
      const Size(320, 640),
      const Size(400, 900),
    ]) {
      for (final scale in <TextScaler>[
        TextScaler.noScaling,
        const TextScaler.linear(1.5),
      ]) {
        testWidgets(
          'reminder form at $size with $scale has no needless scroll',
          (
            tester,
          ) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final cubit = AzkarRemindersCubit(
              repository: _FakeRepository(),
              notificationService: NotificationService(
                platform: _FakePlatform(),
                store: _FakeStore(),
                logger: const AppLogger(),
                batteryOptimization: _FakeBatteryOptimizationPlatform(),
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
                scale,
              ),
            );
            await _expectNoScroll(tester);
          },
        );
      }
    }
  });
}
