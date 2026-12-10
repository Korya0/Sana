/// When the reminder may fire during the day.
enum DhikrRepeatWindow {
  allDay('all_day'),
  tenToTen('ten_to_ten'),
  custom('custom');

  // Creates window
  const DhikrRepeatWindow(this.key);

  final String key;

  static final Map<String, DhikrRepeatWindow> _byKey = {
    for (final window in values) window.key: window,
  };

  // Resolves key
  static DhikrRepeatWindow? fromKey(String key) => _byKey[key];
}
