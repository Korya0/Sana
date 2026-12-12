import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/states/app_state_reveal.dart';

import '../../../helpers/locale_app_harness.dart';

Widget _wrap(Widget child, {bool disableAnimations = false}) => localeApp(
  theme: AppTheme.light,
  builder: (context, widget) {
    AppSize.init(context);
    return MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: disableAnimations),
      child: Directionality(textDirection: TextDirection.rtl, child: widget!),
    );
  },
  home: Scaffold(body: child),
);

// Mirrors the production consumer: forward once, or jump to the end
// when the user prefers reduced motion.
class _RevealHarness extends StatefulWidget {
  const _RevealHarness();

  @override
  State<_RevealHarness> createState() => _RevealHarnessState();
}

class _RevealHarnessState extends State<_RevealHarness>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.ms200,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.shouldReduceMotion) {
      _controller.value = AppConstants.opacityFull;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AppStateReveal(animation: _controller, child: const Text('revealed'));
}

// The reveal's own FadeTransition is the nearest FadeTransition ancestor;
// framework ancestors above it also carry (completed) FadeTransitions.
double _opacity(WidgetTester tester) => tester
    .widgetList<FadeTransition>(
      find.ancestor(
        of: find.text('revealed'),
        matching: find.byType(FadeTransition),
      ),
    )
    .first
    .opacity
    .value;

void main() {
  group('AppStateReveal', () {
    testWidgets('opacity goes from 0 to 1 over the animation', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const _RevealHarness()));
      await tester.pump();

      expect(find.text('revealed'), findsOneWidget);
      expect(_opacity(tester), AppConstants.opacityTransparent);

      await tester.pump(AppDurations.ms200);
      expect(_opacity(tester), AppConstants.opacityFull);
    });

    testWidgets('fully revealed at first pump when animations are disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const _RevealHarness(), disableAnimations: true),
      );
      await tester.pump();

      expect(_opacity(tester), AppConstants.opacityFull);
    });
  });
}
