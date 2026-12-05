import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';
import 'package:sana/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart';
import 'package:sana/features/azkar/presentation/widgets/common/azkar_reminder_form_sheet.dart';

class _FakeRepository implements AzkarReminderRepository {
  final List<AzkarReminderEntity> items = <AzkarReminderEntity>[];

  @override
  Result<List<AzkarReminderEntity>> load() => Success(List.unmodifiable(items));

  @override
  Future<Result<void>> save(AzkarReminderEntity reminder) async {
    items
      ..removeWhere((item) => item.notificationId == reminder.notificationId)
      ..add(reminder);
    return const Success(null);
  }

  @override
  Future<Result<void>> delete(String notificationId) async {
    items.removeWhere((item) => item.notificationId == notificationId);
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteByCategory(String categoryId) async {
    items.removeWhere((item) => item.categoryId == categoryId);
    return const Success(null);
  }
}

class _FakePlatform implements NotificationPlatform {
  final List<String> cancelled = <String>[];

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
  Future<void> cancel(String id) async => cancelled.add(id);
}

class _FakeStore implements NotificationStore {
  final List<AppNotification> items = <AppNotification>[];

  @override
  List<AppNotification> load() => List.unmodifiable(items);

  @override
  Future<void> save(List<AppNotification> notifications) async {
    items
      ..clear()
      ..addAll(notifications);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('add then delete an azkar reminder on device', (tester) async {
    final repository = _FakeRepository();
    final platform = _FakePlatform();
    final cubit = AzkarRemindersCubit(
      repository: repository,
      notificationService: NotificationService(
        platform: platform,
        store: _FakeStore(),
        logger: const AppLogger(),
      ),
    )..load();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) {
            AppSize.init(context);
            return Directionality(
              textDirection: TextDirection.rtl,
              child: BlocProvider<AzkarRemindersCubit>.value(
                value: cubit,
                child: const AzkarReminderFormSheet(
                  categoryId: 'morning',
                  categoryName: 'Morning',
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.azkarReminderSelectTime));
    await tester.pumpAndSettle();

    final okLabel = MaterialLocalizations.of(
      tester.element(find.byType(TimePickerDialog)),
    ).okButtonLabel;
    await tester.tap(find.text(okLabel));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(repository.items, hasLength(1));
    expect(repository.items.single.weekdays, hasLength(7));

    await cubit.delete('azkar-morning');
    await tester.pumpAndSettle();

    expect(repository.items, isEmpty);
    expect(platform.cancelled, ['azkar-morning']);
  });
}
