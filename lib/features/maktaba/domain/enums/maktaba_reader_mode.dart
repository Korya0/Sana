// How the reader lays out its paper pages.
enum MaktabaReaderMode {
  // One page at a time, flipped horizontally.
  paged,

  // Paper pages stacked in a vertical scroll.
  continuous;

  // Stored as the enum name; an unknown or missing value keeps the default.
  static MaktabaReaderMode fromStorage(String? value) {
    for (final mode in values) {
      if (mode.name == value) return mode;
    }
    return paged;
  }

  MaktabaReaderMode get toggled =>
      this == paged ? continuous : paged;
}
