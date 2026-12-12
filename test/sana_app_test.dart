import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/router/app_route_observer.dart';
import 'package:sana/core/router/views/home_view.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/widgets/navigation/main_view.dart';
import 'package:sana/sana_app.dart';

import 'helpers/fake_app_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAppKeyValueStore store;
  late ThemeCubit themeCubit;

  group('SanaApp', () {
    setUp(() {
      store = FakeAppKeyValueStore();
      themeCubit = ThemeCubit(store)..loadSavedTheme();
      sl
        ..registerSingleton<ThemeCubit>(themeCubit)
        ..registerSingleton<AppRouteObserver>(AppRouteObserver());
    });

    tearDown(() async {
      await sl.reset();
      await themeCubit.close();
    });

    testWidgets('builds the routed app with the injected icon service', (
      tester,
    ) async {
      final iconService = _FakeAppIconService();

      await tester.pumpWidget(SanaApp(iconService: iconService));
      await tester.pump();

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(MainView), findsOneWidget);
      expect(find.byType(HomeView), findsOneWidget);

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.system);
    });

    testWidgets('follows the theme cubit mode', (tester) async {
      await tester.pumpWidget(SanaApp(iconService: _FakeAppIconService()));
      await tester.pump();

      await themeCubit.changeTheme(ThemeMode.dark);
      await tester.pump();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
    });
  });
}

class _FakeAppIconService implements AppIconService {
  @override
  bool get isSupported => false;

  @override
  Future<Result<void>> apply(AppIconVariant variant) async =>
      const Result.success(null);
}
