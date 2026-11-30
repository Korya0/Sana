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
}
