import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/utils/context_extension.dart';

import '../../helpers/locale_app_harness.dart';

void main() {
  group('ContextExtension.popOnce', () {
    testWidgets('does nothing at the root route', (tester) async {
      late BuildContext rootContext;

      await tester.pumpWidget(
        localeApp(
          home: Builder(
            builder: (context) {
              rootContext = context;
              return const Text('root');
            },
          ),
        ),
      );

      rootContext.popOnce();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('root'), findsOneWidget);
    });

    testWidgets('pops only the top route once when called twice', (
      tester,
    ) async {
      await tester.pumpWidget(
        localeApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => TextButton(
                      onPressed: () {
                        context.popOnce();
                        context.popOnce();
                      },
                      child: const Text('second'),
                    ),
                  ),
                );
              },
              child: const Text('home'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('home'));
      await tester.pumpAndSettle();
      expect(find.text('second'), findsOneWidget);

      await tester.tap(find.text('second'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('second'), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });
  });
}
