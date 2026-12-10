/// When the reminder may fire during the day.
enum SalawatRepeatWindow {
  allDay('all_day'),
  tenToTen('ten_to_ten'),
  custom('custom');

  // Creates window
  const SalawatRepeatWindow(this.key);

  final String key;

  static final Map<String, SalawatRepeatWindow> _byKey = {
    for (final window in values) window.key: window,
  };

  // Resolves key
  static SalawatRepeatWindow? fromKey(String key) => _byKey[key];
}
