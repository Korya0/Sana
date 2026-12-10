import 'package:sana/core/error/result.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';

/// The reminder settings store and native chain.
abstract interface class SalawatRepeatRepository {
  /// Reads the saved settings.
  Future<Result<SalawatRepeatSettingsEntity>> load();

  /// Saves the settings, syncs the native chain and returns the next firing.
  ///
  /// With [resync] the native side keeps a pending alarm that is still in the
  /// future instead of arming a new one.
  Future<Result<DateTime?>> save(
    SalawatRepeatSettingsEntity settings, {
    bool resync = false,
  });

  /// Re-arms the chain from the saved settings, used when the app opens.
  Future<Result<DateTime?>> resync();

  /// Shows the save confirmation right away, with the chosen sound.
  Future<Result<bool>> confirm(
    SalawatRepeatSettingsEntity settings,
    String body,
  );

  /// Plays one bundled sound inside the screen.
  Future<Result<void>> preview(SalawatRepeatSound sound);

  /// Stops the preview.
  Future<void> stopPreview();
}
