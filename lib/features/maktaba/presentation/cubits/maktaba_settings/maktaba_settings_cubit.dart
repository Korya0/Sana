import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/clear_maktaba_cache_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_cache_size_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_saver.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_state.dart';

class MaktabaSettingsCubit extends Cubit<MaktabaSettingsState>
    with MaktabaSettingsSaverMixin {
  // Creates cubit
  MaktabaSettingsCubit(
    this._getSettingsUseCase,
    this._updateSettingsUseCase,
    this._getCacheSizeUseCase,
    this._clearCacheUseCase,
  ) : super(const MaktabaSettingsInitial());

  final GetMaktabaSettingsUseCase _getSettingsUseCase;
  final UpdateMaktabaSettingsUseCase _updateSettingsUseCase;
  final GetMaktabaCacheSizeUseCase _getCacheSizeUseCase;
  final ClearMaktabaCacheUseCase _clearCacheUseCase;

  @override
  UpdateMaktabaSettingsUseCase get updateSettingsUseCase =>
      _updateSettingsUseCase;

  @override
  ClearMaktabaCacheUseCase get clearCacheUseCase => _clearCacheUseCase;

  // Loads the settings and the downloaded-text size. The form keeps showing
  // the current values while loading, so there is no loading state to emit.
  Future<void> load() async {
    final result = await _getSettingsUseCase();
    if (isClosed) return;

    switch (result) {
      case Success(data: final settings):
        final sizeResult = await _getCacheSizeUseCase();
        if (isClosed) return;
        final size = switch (sizeResult) {
          Success(data: final value) => value,
          FailureResult() => 0.0,
        };
        emitLoaded(settings: settings, cacheMegabytes: size);
      case FailureResult(:final failure):
        // A failed refresh keeps the values already on screen.
        if (state is MaktabaSettingsLoaded) return;
        emit(MaktabaSettingsError(failure.message));
    }
  }

  // Emits the loaded form with the busy flag.
  @override
  void emitLoaded({
    required MaktabaSettingsEntity settings,
    required double cacheMegabytes,
    bool isBusy = false,
  }) {
    emit(
      MaktabaSettingsLoaded(
        settings: settings,
        cacheMegabytes: cacheMegabytes,
        isBusy: isBusy,
      ),
    );
  }

  // Sets the reader font size
  Future<bool> setReaderFontSize(double value) =>
      saveSettings((current) => current.copyWith(readerFontSize: value));
}
