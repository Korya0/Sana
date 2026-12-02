class MaktabaSettingsEntity {
  const MaktabaSettingsEntity({
    this.useJsDelivr = false,
    this.hideShia = false,
  });

  final bool useJsDelivr;
  final bool hideShia;

  // Copies settings
  MaktabaSettingsEntity copyWith({bool? useJsDelivr, bool? hideShia}) =>
      MaktabaSettingsEntity(
        useJsDelivr: useJsDelivr ?? this.useJsDelivr,
        hideShia: hideShia ?? this.hideShia,
      );
}
