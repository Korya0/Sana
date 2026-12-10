/// One bundled recitation played by the reminder.
enum DhikrRepeatSound {
  salawatNabi1('salawat_nabi_1', 4.6),
  salawatNabi2('salawat_nabi_2', 4.1),
  salawatNabi3('salawat_nabi_3', 2.8),
  salawatNabi4('salawat_nabi_4', 3.9);

  // Creates sound
  const DhikrRepeatSound(this.key, this.durationSeconds);

  final String key;
  final double durationSeconds;

  static final Map<String, DhikrRepeatSound> _byKey = {
    for (final sound in values) sound.key: sound,
  };

  // Resolves key
  static DhikrRepeatSound? fromKey(String key) => _byKey[key];

  // One-based position used in the row label
  int get number => index + 1;

  // The default sound: the fourth recitation
  static const DhikrRepeatSound defaultSound = salawatNabi4;
}
