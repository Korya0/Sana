import 'package:sana/core/error/result.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';

/// The reminder settings store and native chain.
abstract interface class DhikrRepeatRepository {
  /// Reads the saved settings.
  Future<Result<DhikrRepeatSettingsEntity>> load();

  /// Saves the settings, syncs the native chain and returns the next firing.
  ///
  /// With [resync] the native side keeps a pending alarm that is still in the
  /// future instead of arming a new one.
  Future<Result<DateTime?>> save(
    DhikrRepeatSettingsEntity settings, {
    bool resync = false,
  });

  /// Re-arms the chain from the saved settings, used when the app opens.
  Future<Result<DateTime?>> resync();

  /// Shows the save confirmation right away, with the chosen sound.
  Future<Result<bool>> confirm(
    DhikrRepeatSettingsEntity settings,
    String body,
  );

  /// Plays one bundled sound inside the screen.
  Future<Result<void>> preview(DhikrRepeatSound sound);

  /// Stops the preview.
  Future<void> stopPreview();
}
