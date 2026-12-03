import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/clear_maktaba_cache_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_cache_size_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settings/maktaba_settings_state.dart';

class MaktabaSettingsCubit extends Cubit<MaktabaSettingsState> {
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
        emit(
          MaktabaSettingsLoaded(settings: settings, cacheMegabytes: size),
        );
      case FailureResult(:final failure):
        // A failed refresh keeps the values already on screen.
        if (state is MaktabaSettingsLoaded) return;
        emit(MaktabaSettingsError(failure.message));
    }
  }

  // Sets the reader font size
  Future<bool> setReaderFontSize(double value) async =>
      _save((current) => current.copyWith(readerFontSize: value));

  // Persists a changed setting, reverting it if the write fails
  Future<bool> _save(
    MaktabaSettingsEntity Function(MaktabaSettingsEntity current) change,
  ) async {
    final current = state;
    if (current is! MaktabaSettingsLoaded || current.isBusy) return false;

    final previous = current.settings;
    final next = change(previous);
    emit(
      MaktabaSettingsLoaded(
        settings: next,
        cacheMegabytes: current.cacheMegabytes,
        isBusy: true,
      ),
    );

    final result = await _updateSettingsUseCase(next);
    if (isClosed) return false;
    switch (result) {
      case Success():
        emit(
          MaktabaSettingsLoaded(
            settings: next,
            cacheMegabytes: current.cacheMegabytes,
          ),
        );
        return true;
      case FailureResult():
        emit(
          MaktabaSettingsLoaded(
            settings: previous,
            cacheMegabytes: current.cacheMegabytes,
          ),
        );
        return false;
    }
  }

  // Deletes every downloaded text
  Future<bool> clearCache() async {
    final current = state;
    if (current is! MaktabaSettingsLoaded || current.isBusy) return false;

    emit(
      MaktabaSettingsLoaded(
        settings: current.settings,
        cacheMegabytes: current.cacheMegabytes,
        isBusy: true,
      ),
    );
    final result = await _clearCacheUseCase();
    if (isClosed) return false;
    emit(
      MaktabaSettingsLoaded(
        settings: current.settings,
        cacheMegabytes: result is Success<void> ? 0 : current.cacheMegabytes,
      ),
    );
    return result is Success<void>;
  }
}
