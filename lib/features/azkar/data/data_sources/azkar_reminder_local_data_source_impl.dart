import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/features/azkar/data/constants/azkar_reminder_constants.dart';
import 'package:sana/features/azkar/data/data_sources/azkar_reminder_local_data_source.dart';
import 'package:sana/features/azkar/data/data_sources/versioned_list_store.dart';
import 'package:sana/features/azkar/data/models/azkar_reminder_model.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';

class AzkarReminderLocalDataSourceImpl
    extends VersionedListStore<AzkarReminderModel>
    implements AzkarReminderLocalDataSource {
  AzkarReminderLocalDataSourceImpl(super.storage, super.logger)
    : super(
        storageKey: AppStorageKeys.azkarReminders,
        unreadableKey: AppStorageKeys.azkarRemindersUnreadable,
        versionKey: VersionedListStore.storageVersionKey,
        itemsKey: VersionedListStore.storageItemsKey,
        schemaVersion: AzkarReminderConstants.schemaVersion,
        logScope: 'AzkarReminderLocalDataSource',
        itemLabel: 'reminder',
      );

  // Load
  @override
  Future<List<AzkarReminderEntity>> load() => loadItems();

  // Save one reminder
  @override
  Future<void> saveReminder(AzkarReminderEntity reminder) =>
      saveItem(AzkarReminderModel.fromEntity(reminder));

  // Delete one reminder
  @override
  Future<void> deleteReminder(String notificationId) =>
      deleteItem(notificationId);

  // Maps model
  @override
  AzkarReminderModel fromJson(Map<String, dynamic> json) =>
      AzkarReminderModel.fromJson(json);

  // Encodes model
  @override
  Map<String, dynamic> toJson(AzkarReminderModel item) => item.toJson();

  // Returns id
  @override
  String idOf(AzkarReminderModel item) => item.notificationId;
}
