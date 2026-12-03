import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_icon/app_icon_platform.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/services/local_storage/app_local_storage.dart';
import 'package:sana/core/widgets/app_icon_binding.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'the launcher icon follows the mode when the app leaves the screen',
    (
      tester,
    ) async {
      final service = _FakeAppIconService();
      final cubit = ThemeCubit(_FakeStorage());
      addTearDown(cubit.close);

      await tester.pumpWidget(
        BlocProvider<ThemeCubit>.value(
          value: cubit,
          child: AppIconBinding(
            service: service,
            deviceBrightness: () => Brightness.light,
            child: const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
          ),
        ),
      );

      await cubit.changeTheme(ThemeMode.dark);
      await tester.pump();
      _leaveScreen(tester);
      await tester.pump();
      expect(service.applied.last, AppIconVariant.dark);

      await cubit.changeTheme(ThemeMode.light);
      await tester.pump();
      _leaveScreen(tester);
      await tester.pump();
      expect(service.applied.last, AppIconVariant.light);

      await cubit.changeTheme(ThemeMode.system);
      await tester.pump();
      _leaveScreen(tester);
      await tester.pump();
      expect(service.applied.last, AppIconVariant.light);

      expect(service.applied, [
        AppIconVariant.dark,
        AppIconVariant.light,
        AppIconVariant.light,
      ]);
    },
  );
}

void _leaveScreen(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
}

class _FakeAppIconService implements AppIconService {
  final List<AppIconVariant> applied = [];

  @override
  bool get isSupported => true;

  @override
  Future<Result<void>> apply(AppIconVariant variant) async {
    applied.add(variant);
    return const Success<void>(null);
  }
}

class _FakeStorage implements AppLocalStorage {
  final Map<String, Object?> _values = {};

  @override
  Future<void> write<T>(String key, T value) async {
    _values[key] = value;
  }

  @override
  T? read<T>(String key) => _values[key] as T?;

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }

  @override
  bool contains(String key) => _values.containsKey(key);

  @override
  Future<void> clear() async {
    _values.clear();
  }
}
