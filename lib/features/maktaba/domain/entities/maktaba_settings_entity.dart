class MaktabaSettingsEntity {
  const MaktabaSettingsEntity({
    this.useJsDelivr = false,
    this.hideShia = false,
    this.readerFontSize = defaultReaderFontSize,
  });

  /// Mirrors fetches through jsDelivr instead of raw.githubusercontent.
  final bool useJsDelivr;

  /// Hides the books OpenITI tags as Shia. Internal filter, no UI switch.
  final bool hideShia;

  /// Reader text size in logical pixels; see [clampReaderFontSize].
  final double readerFontSize;

  // Reader font bounds
  static const double minReaderFontSize = 14;
  static const double maxReaderFontSize = 26;
  static const double defaultReaderFontSize = 18;

  // Keeps a stored or dragged size inside the slider bounds
  static double clampReaderFontSize(double value) =>
      value.clamp(minReaderFontSize, maxReaderFontSize).toDouble();

  // Copies settings
  MaktabaSettingsEntity copyWith({
    bool? useJsDelivr,
    bool? hideShia,
    double? readerFontSize,
  }) => MaktabaSettingsEntity(
    useJsDelivr: useJsDelivr ?? this.useJsDelivr,
    hideShia: hideShia ?? this.hideShia,
    readerFontSize: readerFontSize == null
        ? this.readerFontSize
        : clampReaderFontSize(readerFontSize),
  );
}
