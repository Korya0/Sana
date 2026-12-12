import 'package:flutter/foundation.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/azkar/domain/entities/azkar_tasbeeh_settings_entity.dart';

@immutable
sealed class AzkarTasbeehSettingsState {
  // Creates state
  const AzkarTasbeehSettingsState();

  // Returns settings with defaults
  AzkarTasbeehSettingsEntity get settingsOrDefault;
}

final class AzkarTasbeehSettingsInitial extends AzkarTasbeehSettingsState {
  // Creates state
  const AzkarTasbeehSettingsInitial();

  @override
  AzkarTasbeehSettingsEntity get settingsOrDefault => _defaults;
}

final class AzkarTasbeehSettingsLoaded extends AzkarTasbeehSettingsState {
  // Creates state
  const AzkarTasbeehSettingsLoaded(this.settings);

  final AzkarTasbeehSettingsEntity settings;

  @override
  AzkarTasbeehSettingsEntity get settingsOrDefault => settings;
}

final class AzkarTasbeehSettingsError extends AzkarTasbeehSettingsState {
  // Creates state
  const AzkarTasbeehSettingsError(this.failure, {this.settings});

  final Failure failure;
  final AzkarTasbeehSettingsEntity? settings;

  @override
  AzkarTasbeehSettingsEntity get settingsOrDefault => settings ?? _defaults;
}

final AzkarTasbeehSettingsEntity _defaults = AzkarTasbeehSettingsEntity(
  fontSize: AzkarTasbeehSettingsEntity.defaultFontSize,
);
