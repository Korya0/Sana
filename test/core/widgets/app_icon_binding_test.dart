import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_icon/app_icon_platform.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/services/local_storage/hive_key_value_store.dart';
import 'package:sana/core/widgets/app_icon_binding.dart';

void main() {
  testWidgets('applies the light variant when the app leaves the screen', (
    tester,
  ) async {
    final service = _FakeAppIconService();
    final cubit = ThemeCubit(_FakeStorage());
    addTearDown(cubit.close);
    await cubit.changeTheme(ThemeMode.light);

    await _pump(tester, cubit: cubit, service: service);

    _leaveScreen(tester);
    await tester.pump();

    expect(service.applied, [AppIconVariant.light]);
  });

  testWidgets('applies the dark variant of the dark mode', (tester) async {
    final service = _FakeAppIconService();
    final cubit = ThemeCubit(_FakeStorage());
    addTearDown(cubit.close);
    await cubit.changeTheme(ThemeMode.dark);

    await _pump(tester, cubit: cubit, service: service);

    _leaveScreen(tester);
    await tester.pump();

    expect(service.applied, [AppIconVariant.dark]);
  });

  testWidgets('system mode follows the device brightness', (tester) async {
    final service = _FakeAppIconService();
    final cubit = ThemeCubit(_FakeStorage());
    addTearDown(cubit.close);
    await cubit.changeTheme(ThemeMode.system);

    await _pump(
      tester,
      cubit: cubit,
      service: service,
      deviceBrightness: Brightness.dark,
    );

    _leaveScreen(tester);
    await tester.pump();

    expect(service.applied, [AppIconVariant.dark]);
  });

  testWidgets('does not switch while the app stays on screen', (tester) async {
    final service = _FakeAppIconService();
    final cubit = ThemeCubit(_FakeStorage());
    addTearDown(cubit.close);

    await _pump(tester, cubit: cubit, service: service);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();

    expect(service.applied, isEmpty);
  });

  testWidgets('does not switch when the platform cannot switch icons', (
    tester,
  ) async {
    final service = _FakeAppIconService(isSupported: false);
    final cubit = ThemeCubit(_FakeStorage());
    addTearDown(cubit.close);

    await _pump(tester, cubit: cubit, service: service);

    _leaveScreen(tester);
    await tester.pump();

    expect(service.applied, isEmpty);
  });

  testWidgets('switches on a pause caused by a system surface', (tester) async {
    final service = _FakeAppIconService();
    final cubit = ThemeCubit(_FakeStorage());
    addTearDown(cubit.close);

    await _pump(tester, cubit: cubit, service: service);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();

    expect(service.applied, hasLength(1));
  });

  testWidgets('switches when the engine detaches', (tester) async {
    final service = _FakeAppIconService();
    final cubit = ThemeCubit(_FakeStorage());
    addTearDown(cubit.close);
    await cubit.changeTheme(ThemeMode.dark);

    await _pump(tester, cubit: cubit, service: service);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
    await tester.pump();

    expect(service.applied, [AppIconVariant.dark]);
  });
}

void _leaveScreen(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
}

Future<void> _pump(
  WidgetTester tester, {
  required ThemeCubit cubit,
  required AppIconService service,
  Brightness deviceBrightness = Brightness.light,
}) => tester.pumpWidget(
  BlocProvider<ThemeCubit>.value(
    value: cubit,
    child: AppIconBinding(
      service: service,
      deviceBrightness: () => deviceBrightness,
      child: const SizedBox.shrink(),
    ),
  ),
);

class _FakeAppIconService implements AppIconService {
  _FakeAppIconService({this.isSupported = true});

  @override
  final bool isSupported;

  final List<AppIconVariant> applied = [];

  @override
  Future<Result<void>> apply(AppIconVariant variant) async {
    applied.add(variant);
    return const Success<void>(null);
  }
}

class _FakeStorage implements HiveKeyValueStore {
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
