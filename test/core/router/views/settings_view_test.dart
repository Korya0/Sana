import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/router/views/settings_view.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_pressable.dart';

import '../../../helpers/fake_app_key_value_store.dart';
import '../../../helpers/locale_app_harness.dart';
import '../../../helpers/scroll_assertions.dart';

const _destinationKey = Key('qibla-destination');

void main() {
  group('SettingsView', () {
    testWidgets('the qibla shortcut is one pressable that pushes qibla', (
      tester,
    ) async {
      final cubit = ThemeCubit(FakeAppKeyValueStore());
      addTearDown(cubit.close);

      await _pump(tester, cubit: cubit);

      expect(find.byType(AppPressable), findsOneWidget);
      expect(find.bySemanticsLabel(AppStrings.qiblaHeader), findsOneWidget);
      expect(
        find.widgetWithText(ListTile, AppStrings.qiblaHeader),
        findsNothing,
      );

      final handle = tester.ensureSemantics();
      final node = tester.getSemantics(
        find.bySemanticsLabel(AppStrings.qiblaHeader),
      );
      expect(node.flagsCollection.isButton, isTrue);
      handle.dispose();

      await tester.tap(find.bySemanticsLabel(AppStrings.qiblaHeader));
      await tester.pumpAndSettle();

      expect(find.byKey(_destinationKey), findsOneWidget);
    });

    testWidgets('the theme dropdown changes the mode and saves it', (
      tester,
    ) async {
      final storage = FakeAppKeyValueStore();
      final cubit = ThemeCubit(storage);
      addTearDown(cubit.close);

      await _pump(tester, cubit: cubit);

      expect(cubit.currentMode, ThemeMode.system);

      await tester.tap(find.byType(DropdownButton<ThemeMode>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.themeDark).last);
      await tester.pumpAndSettle();

      expect(cubit.currentMode, ThemeMode.dark);
      expect(
        storage.read<String>(AppStorageKeys.themeMode),
        AppConstants.themeDark,
      );
    });

    testWidgets('fits at 400x900 without extra scroll', (tester) async {
      final cubit = ThemeCubit(FakeAppKeyValueStore());
      addTearDown(cubit.close);

      await _pump(tester, cubit: cubit, size: const Size(400, 900));

      expectNoExtraScroll(
        tester,
        reason: 'settings content fits at 400x900 and must not scroll',
      );
    });

    testWidgets('fits at 320x640 without extra scroll', (tester) async {
      final cubit = ThemeCubit(FakeAppKeyValueStore());
      addTearDown(cubit.close);

      await _pump(tester, cubit: cubit, size: const Size(320, 640));

      expectNoExtraScroll(
        tester,
        reason: 'settings content fits at 320x640 and must not scroll',
      );
    });

    testWidgets('scrolls when the viewport is too short for the content', (
      tester,
    ) async {
      final cubit = ThemeCubit(FakeAppKeyValueStore());
      addTearDown(cubit.close);

      await _pump(
        tester,
        cubit: cubit,
        size: const Size(320, 160),
        textScaler: const TextScaler.linear(2),
      );

      expect(find.byType(Scrollable), findsOneWidget);
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(
        scrollable.position.extentAfter,
        greaterThan(0),
        reason: 'a short viewport must leave settings content to scroll',
      );
    });

    testWidgets('meets the accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      final cubit = ThemeCubit(FakeAppKeyValueStore());
      addTearDown(cubit.close);

      await _pump(tester, cubit: cubit);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required ThemeCubit cubit,
  Size size = const Size(800, 600),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: AppRoutes.settingsView,
    routes: [
      GoRoute(
        path: AppRoutes.settingsView,
        builder: (context, state) => BlocProvider<ThemeCubit>.value(
          value: cubit,
          child: const SettingsView(),
        ),
      ),
      GoRoute(
        path: AppRoutes.qiblaView,
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('destination', key: _destinationKey)),
        ),
      ),
    ],
  );

  await tester.pumpWidget(
    localeAppRouter(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      builder: (context, child) {
        AppSize.init(context);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: textScaler),
          child: child!,
        );
      },
    ),
  );
}
