import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';

sealed class MaktabaSettingsState {
  // Creates state
  const MaktabaSettingsState();
}

/// The screen is open but the stored values have not arrived yet. The form is
/// shown with the defaults so opening the settings never flashes a loading UI.
class MaktabaSettingsInitial extends MaktabaSettingsState {
  const MaktabaSettingsInitial();
}

class MaktabaSettingsLoaded extends MaktabaSettingsState {
  // Creates state
  const MaktabaSettingsLoaded({
    required this.settings,
    required this.cacheMegabytes,
    this.isBusy = false,
  });

  final MaktabaSettingsEntity settings;
  final double cacheMegabytes;

  /// True while a toggle or a cache clear is in flight.
  final bool isBusy;
}

class MaktabaSettingsError extends MaktabaSettingsState {
  // Creates state
  const MaktabaSettingsError(this.message);

  final String message;
}
