import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/core/widgets/views/home_view.dart';
import 'package:sana/features/quran/presentation/quran_library_shortcut.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeView()),
      GoRoute(
        path: AppRoutes.quranReaderView,
        name: AppRoutes.quranReaderView,
        builder: (context, state) {
          final shortcut = state.extra;
          return Text(
            shortcut is QuranLibraryShortcut
                ? 'reader:${shortcut.name}'
                : 'reader',
          );
        },
      ),
    ],
  );

  group('Quran full flow', () {
    testWidgets('home to reader, back home, then a shortcut', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          builder: (context, widget) {
            AppSize.init(context);
            return Directionality(
              textDirection: TextDirection.rtl,
              child: widget ?? const SizedBox.shrink(),
            );
          },
        ),
      );
      await tester.pump();

      expect(find.text(AppStrings.quranReadingTitle), findsOneWidget);
      expect(find.byType(AppPressable), findsNWidgets(4));

      // Start reading
      await tester.tap(find.byType(AppPressable).first);
      await tester.pumpAndSettle();
      expect(find.text('reader'), findsOneWidget);

      // Back home
      router.go('/');
      await tester.pumpAndSettle();
      expect(find.byType(HomeView), findsOneWidget);

      // Index shortcut
      await tester.tap(find.byType(AppPressable).at(1));
      await tester.pumpAndSettle();
      expect(find.text('reader:quranIndex'), findsOneWidget);
    });
  });
}
