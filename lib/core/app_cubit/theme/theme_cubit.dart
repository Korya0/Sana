import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/app_cubit/theme/theme_state.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';

final class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._storage) : super(const ThemeInitial());

  final AppKeyValueStore _storage;

  ThemeMode get currentMode => state.mode;

  /// Loads saved theme.
  void loadSavedTheme() {
    String? saved;
    try {
      saved = _storage.read<String>(AppStorageKeys.themeMode);
    } on Object {
      return;
    }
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
    } on Object catch (_) {
      return;
    }

    if (isClosed) return;
    emit(ThemeChanged(mode));
  }
}
