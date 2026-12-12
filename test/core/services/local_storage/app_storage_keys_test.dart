import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';

void main() {
  group('AppStorageKeys', () {
    test('pins every persisted key value', () {
      expect(AppStorageKeys.boxName, 'app_storage');
      expect(AppStorageKeys.themeMode, 'theme_mode');
      expect(AppStorageKeys.tasbeehReaderFontSize, 'reading_font_size');
      expect(
        AppStorageKeys.tasbeehReaderHapticFeedback,
        'reading_haptic_feedback',
      );
      expect(
        AppStorageKeys.tasbeehReaderVolumeButtonCount,
        'reading_volume_button_count',
      );
      expect(AppStorageKeys.customCategories, 'custom_azkar');
      expect(
        AppStorageKeys.customCategoriesUnreadable,
        'custom_azkar_unreadable',
      );
      expect(AppStorageKeys.tasbeehItems, 'tasbeeh_items');
      expect(AppStorageKeys.tasbeehItemsUnreadable, 'tasbeeh_items_unreadable');
      expect(AppStorageKeys.azkarReminders, 'azkar_reminders');
      expect(
        AppStorageKeys.azkarRemindersUnreadable,
        'azkar_reminders_unreadable',
      );
      expect(
        AppStorageKeys.activeNotifications,
        'active_notifications',
      );
      expect(
        AppStorageKeys.activeNotificationsUnreadable,
        'active_notifications_unreadable',
      );
      expect(
        AppStorageKeys.salawatRepeatSettings,
        'salawat_repeat_settings',
      );
      expect(AppStorageKeys.qiblaHelpSeen, 'qibla_help_seen');
    });
  });
}
