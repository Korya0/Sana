import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/app_cubit/theme/theme_state.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/services/local_storage/hive_key_value_store.dart';
import 'package:sana/core/utils/app_logger.dart';

void main() {
  group('ThemeCubit', () {
    test('loadSavedTheme emits the stored mode', () async {
      final storage = _FakeStorage()
        ..values[AppStorageKeys.themeMode] = AppConstants.themeDark;
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      cubit.loadSavedTheme();

      expect(cubit.state, isA<ThemeChanged>());
      expect((cubit.state as ThemeChanged).mode, ThemeMode.dark);
    });

    test('changeTheme saves the mode and emits it', () async {
      final storage = _FakeStorage();
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      await cubit.changeTheme(ThemeMode.dark);

      expect(storage.values[AppStorageKeys.themeMode], AppConstants.themeDark);
      expect((cubit.state as ThemeChanged).mode, ThemeMode.dark);
    });

    test(
      'changeTheme logs a storage failure and keeps the previous state',
      () async {
        final storage = _FakeStorage()..writeError = StateError('disk full');
        final logger = _RecordingLogger();
        final cubit = ThemeCubit(storage, logger: logger);
        addTearDown(cubit.close);

        await cubit.changeTheme(ThemeMode.light);

        expect(cubit.state, isA<ThemeInitial>());
        expect(logger.errors, ['ThemeCubit: changeTheme failed']);
      },
    );

    test('changeTheme does not emit after the cubit is closed', () async {
      final storage = _FakeStorage();
      final cubit = ThemeCubit(storage);
      await cubit.close();

      await cubit.changeTheme(ThemeMode.dark);

      expect(cubit.state, isA<ThemeInitial>());
    });

    test('toggleTheme switches from system to light', () async {
      final storage = _FakeStorage();
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      await cubit.toggleTheme();

      expect((cubit.state as ThemeChanged).mode, ThemeMode.light);
    });
  });
}

class _FakeStorage implements HiveKeyValueStore {
  final Map<String, Object?> values = {};
  Object? writeError;

  @override
  Future<void> write<T>(String key, T value) async {
    if (writeError != null) throw writeError!;
    values[key] = value;
  }

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }

  @override
  bool contains(String key) => values.containsKey(key);

  @override
  Future<void> clear() async {
    values.clear();
  }
}

class _RecordingLogger extends AppLogger {
  final List<String> errors = [];

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    errors.add(message);
  }
}
