import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/app_cubit/theme/theme_state.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';

import '../../../helpers/fake_app_key_value_store.dart';

void main() {
  group('ThemeCubit', () {
    test('loadSavedTheme emits the stored mode', () async {
      final storage = FakeAppKeyValueStore()
        ..values[AppStorageKeys.themeMode] = AppConstants.themeDark;
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      cubit.loadSavedTheme();

      expect(cubit.state, isA<ThemeChanged>());
      expect((cubit.state as ThemeChanged).mode, ThemeMode.dark);
    });

    test('loadSavedTheme falls back to system for an unknown value', () {
      final storage = FakeAppKeyValueStore()
        ..values[AppStorageKeys.themeMode] = 'unknown';
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      cubit.loadSavedTheme();

      expect(cubit.state, isA<ThemeChanged>());
      expect((cubit.state as ThemeChanged).mode, ThemeMode.system);
    });

    test('loadSavedTheme stays initial when reading fails', () {
      final storage = FakeAppKeyValueStore()
        ..readError = StateError('disk full');
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      cubit.loadSavedTheme();

      expect(cubit.state, isA<ThemeInitial>());
    });

    test('changeTheme saves the mode and emits it', () async {
      final storage = FakeAppKeyValueStore();
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      await cubit.changeTheme(ThemeMode.dark);

      expect(storage.values[AppStorageKeys.themeMode], AppConstants.themeDark);
      expect((cubit.state as ThemeChanged).mode, ThemeMode.dark);
    });

    test('changeTheme persists system mode and emits it', () async {
      final storage = FakeAppKeyValueStore();
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      await cubit.changeTheme(ThemeMode.system);

      expect(
        storage.values[AppStorageKeys.themeMode],
        AppConstants.themeSystem,
      );
      expect((cubit.state as ThemeChanged).mode, ThemeMode.system);
      expect(cubit.currentMode, ThemeMode.system);
    });

    test('changeTheme keeps the previous state on a storage failure', () async {
      final storage = FakeAppKeyValueStore()
        ..writeError = StateError('disk full');
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      await cubit.changeTheme(ThemeMode.light);

      expect(cubit.state, isA<ThemeInitial>());
    });

    test('changeTheme does not emit after the cubit is closed', () async {
      final storage = FakeAppKeyValueStore();
      final cubit = ThemeCubit(storage);
      await cubit.close();

      await cubit.changeTheme(ThemeMode.dark);

      expect(cubit.state, isA<ThemeInitial>());
    });
  });
}
