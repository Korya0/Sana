/// Resolves a stable FNV-1a platform id for a notification [id].
int resolveNotificationPlatformId(String id) {
  var hash = 0x811c9dc5;
  for (final codeUnit in id.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

/// A persisted reminder scheduled through the notification platform.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.owner,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
    required this.weekdays,
    this.payload,
  });

  final String id;
  final String owner;
  final String title;
  final String body;
  final int hour;
  final int minute;
  final Set<int> weekdays;
  final String? payload;

  // Stable numeric id for the platform notification channel
  int get platformId => resolveNotificationPlatformId(id);
}
