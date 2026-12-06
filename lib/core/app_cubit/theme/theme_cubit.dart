import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/app_cubit/theme/theme_state.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/services/local_storage/hive_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/utils/app_logger.dart';

final class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(
    this._storage, {
    AppLogger logger = const AppLogger(),
  }) : _logger = logger,
       super(const ThemeInitial());

  final HiveKeyValueStore _storage;
  final AppLogger _logger;

  ThemeMode get currentMode => switch (state) {
    ThemeInitial() => ThemeMode.system,
    ThemeChanged(:final mode) => mode,
  };

  /// Loads saved theme.
  void loadSavedTheme() {
    final saved = _storage.read<String>(AppStorageKeys.themeMode);
    final mode = switch (saved) {
      AppConstants.themeLight => ThemeMode.light,
      AppConstants.themeDark => ThemeMode.dark,
      AppConstants.themeSystem => ThemeMode.system,
      _ => ThemeMode.system,
    };
    emit(ThemeChanged(mode));
  }

  /// Saves and emits mode.
  Future<void> changeTheme(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => AppConstants.themeLight,
      ThemeMode.dark => AppConstants.themeDark,
      ThemeMode.system => AppConstants.themeSystem,
    };

    try {
      await _storage.write(AppStorageKeys.themeMode, value);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'ThemeCubit: changeTheme failed',
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }

    if (isClosed) return;
    emit(ThemeChanged(mode));
  }

  /// Toggles light and dark.
  Future<void> toggleTheme() async {
    final next = switch (currentMode) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.system => ThemeMode.light,
    };
    await changeTheme(next);
  }
}
