import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/router/app_route_args.dart';

import '../../helpers/locale_app_harness.dart';

void main() {
  group('AppRouteArgsReader', () {
    late GoRouter router;
    late GoRouterState capturedState;
    late BuildContext capturedContext;

    setUp(() {
      router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Text('home'),
          ),
          GoRoute(
            path: '/target',
            builder: (context, state) {
              capturedState = state;
              capturedContext = context;
              return const Text('target');
            },
          ),
        ],
      );
    });

    tearDown(() => router.dispose());

    Future<void> pumpTarget(WidgetTester tester, Object? extra) async {
      await tester.pumpWidget(
        localeAppRouter(routerConfig: router),
      );
      await tester.pumpAndSettle();
      router.push<void>('/target', extra: extra);
      await tester.pumpAndSettle();
      expect(find.text('target'), findsOneWidget);
    }

    testWidgets('extraOf returns the extra when the type matches', (
      tester,
    ) async {
      await pumpTarget(tester, 'hello');

      expect(capturedState.extraOf<String>(), 'hello');
      expect(capturedContext.extraOf<String>(), 'hello');
      expect(capturedState.requireExtra<String>(), 'hello');
    });

    testWidgets('extraOf throws with the actual type on a mismatch', (
      tester,
    ) async {
      await pumpTarget(tester, 42);

      expect(
        () => capturedState.extraOf<String>(),
        throwsA(
          isA<AppRouteArgsException>()
              .having((error) => error.expected, 'expected', String)
              .having((error) => error.actual, 'actual', int)
              .having((error) => error.uri.path, 'uri', '/target'),
        ),
      );
    });

    testWidgets('requireExtra throws when the extra is missing', (
      tester,
    ) async {
      await pumpTarget(tester, null);

      expect(capturedState.extraOf<String>(), isNull);
      expect(
        () => capturedState.requireExtra<String>(),
        throwsA(
          isA<AppRouteArgsException>()
              .having((error) => error.expected, 'expected', String)
              .having((error) => error.actual, 'actual', isNull),
        ),
      );
    });

    testWidgets('the exception message names the uri, expected and actual', (
      tester,
    ) async {
      await pumpTarget(tester, 42);

      AppRouteArgsException? error;
      try {
        capturedState.extraOf<String>();
      } on AppRouteArgsException catch (caught) {
        error = caught;
      }

      expect(error, isNotNull);
      expect(
        error!.toString(),
        'AppRouteArgsException: /target expects String as extra but '
        'received int.',
      );
    });
  });
}
