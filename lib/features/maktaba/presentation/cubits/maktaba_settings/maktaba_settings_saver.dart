import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/clear_maktaba_cache_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_state.dart';

mixin MaktabaSettingsSaverMixin on Cubit<MaktabaSettingsState> {
  UpdateMaktabaSettingsUseCase get updateSettingsUseCase;
  ClearMaktabaCacheUseCase get clearCacheUseCase;

  // Implemented by the cubit: emits the loaded form with the busy flag.
  void emitLoaded({
    required MaktabaSettingsEntity settings,
    required double cacheMegabytes,
    bool isBusy = false,
  });

  // Persists a changed setting, reverting it if the write fails
  Future<bool> saveSettings(
    MaktabaSettingsEntity Function(MaktabaSettingsEntity current) change,
  ) async {
    final current = state;
    if (current is! MaktabaSettingsLoaded || current.isBusy) return false;

    final previous = current.settings;
    final next = change(previous);
    emitLoaded(
      settings: next,
      cacheMegabytes: current.cacheMegabytes,
      isBusy: true,
    );

    final result = await updateSettingsUseCase(next);
    if (isClosed) return false;
    switch (result) {
      case Success():
        emitLoaded(settings: next, cacheMegabytes: current.cacheMegabytes);
        return true;
      case FailureResult():
        emitLoaded(
          settings: previous,
          cacheMegabytes: current.cacheMegabytes,
        );
        return false;
    }
  }

  // Deletes every downloaded text
  Future<bool> clearCache() async {
    final current = state;
    if (current is! MaktabaSettingsLoaded || current.isBusy) return false;

    emitLoaded(
      settings: current.settings,
      cacheMegabytes: current.cacheMegabytes,
      isBusy: true,
    );
    final result = await clearCacheUseCase();
    if (isClosed) return false;
    emitLoaded(
      settings: current.settings,
      cacheMegabytes: result is Success<void> ? 0 : current.cacheMegabytes,
    );
    return result is Success<void>;
  }
}
