import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/notifications/app_notification.dart';

AppNotification reminder(String id) => AppNotification(
  id: id,
  owner: 'azkar',
  title: 'title',
  body: 'body',
  hour: 8,
  minute: 0,
  weekdays: const {1, 2, 3, 4, 5, 6, 7},
);

void main() {
  group('AppNotification', () {
    test('platformId is stable for the same id', () {
      final first = reminder('azkar-morning');
      final second = reminder('azkar-morning');

      expect(first.platformId, second.platformId);
    });

    test('platformId differs for different ids', () {
      expect(
        reminder('azkar-morning').platformId,
        isNot(reminder('azkar-evening').platformId),
      );
    });

    test('platformId stays stable across releases for a stored id', () {
      // A scheduled reminder is stored and cancelled by this numeric id, so a
      // changed hash would orphan its alarm and notification.
      expect(reminder('azkar-morning').platformId, 1582359077);
    });
  });
}
