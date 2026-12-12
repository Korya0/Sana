import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/notifications/app_notification.dart';
import 'package:sana/core/services/notifications/notification_budget.dart';

void main() {
  AppNotification reminder(String id, String owner) => AppNotification(
    id: id,
    owner: owner,
    title: 'title',
    body: 'body',
    hour: 8,
    minute: 0,
    weekdays: const {1, 2, 3, 4, 5, 6, 7},
  );

  group('NotificationBudget', () {
    test('keeps five slots free for the adhan', () {
      expect(NotificationBudget.totalLimit, 30);
      expect(NotificationBudget.adhanReserve, 5);
      expect(NotificationBudget.schedulableLimit, 25);

      final almostFull = List.generate(24, (i) => reminder('r$i', 'azkar'));
      expect(NotificationBudget.canAdd(existing: almostFull), isTrue);

      final full = List.generate(25, (i) => reminder('r$i', 'azkar'));
      expect(NotificationBudget.canAdd(existing: full), isFalse);
    });

    test('rejects a new reminder when the schedulable cap is reached', () {
      final existing = List.generate(25, (i) => reminder('r$i', 'azkar'));

      expect(NotificationBudget.canAdd(existing: existing), isFalse);
    });

    test('allows a new reminder when the cap has room', () {
      final existing = List.generate(4, (i) => reminder('a$i', 'azkar'));

      expect(NotificationBudget.canAdd(existing: existing), isTrue);
    });
  });
}
