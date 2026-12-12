import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/salawat_repeat_sound_tile.dart';

import '../../../helpers/locale_app_harness.dart';

Future<void> _pumpTile(
  WidgetTester tester, {
  required SalawatRepeatSound sound,
  bool isSelected = false,
  bool isPlaying = false,
  VoidCallback? onPressed,
  VoidCallback? onPreviewEnded,
  ThemeData? theme,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    localeApp(
      theme: theme ?? AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 100,
            child: SalawatRepeatSoundTile(
              sound: sound,
              isSelected: isSelected,
              isPlaying: isPlaying,
              onPressed: onPressed ?? () {},
              onPreviewEnded: onPreviewEnded ?? () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('SalawatRepeatSoundTile', () {
    testWidgets('names the sound and shows no length', (tester) async {
      await _pumpTile(tester, sound: SalawatRepeatSound.salawatNabi2);

      expect(
        find.text(AppStrings.salawatRepeatSoundLabel(2)),
        findsOneWidget,
      );
      expect(find.textContaining(' ث'), findsNothing);
    });

    testWidgets('one tap reports the press', (tester) async {
      var presses = 0;
      await _pumpTile(
        tester,
        sound: SalawatRepeatSound.salawatNabi1,
        onPressed: () => presses++,
      );

      await tester.tap(find.byType(SalawatRepeatSoundTile));
      await tester.pump(const Duration(milliseconds: 400));

      expect(presses, 1);
    });

    testWidgets('the chosen tile carries the brand label and icon', (
      tester,
    ) async {
      Color labelColor(WidgetTester tester) => tester
          .widget<Text>(find.text(AppStrings.salawatRepeatSoundLabel(1)))
          .style!
          .color!;
      Color? iconColor(WidgetTester tester) =>
          tester.widget<Icon>(find.byIcon(AppIcons.volume)).color;

      await _pumpTile(tester, sound: SalawatRepeatSound.salawatNabi1);
      final restingLabel = labelColor(tester);
      final restingIcon = iconColor(tester);

      await _pumpTile(
        tester,
        sound: SalawatRepeatSound.salawatNabi1,
        isSelected: true,
      );

      expect(labelColor(tester), isNot(restingLabel));
      expect(iconColor(tester), isNot(restingIcon));
    });

    testWidgets('a resting tile shows a speaker, a playing one a ring', (
      tester,
    ) async {
      await _pumpTile(tester, sound: SalawatRepeatSound.salawatNabi1);

      expect(find.byIcon(AppIcons.volume), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await _pumpTile(
        tester,
        sound: SalawatRepeatSound.salawatNabi1,
        isSelected: true,
        isPlaying: true,
      );

      expect(find.byIcon(AppIcons.volume), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('the ring runs for the sound and reports the end', (
      tester,
    ) async {
      var ended = 0;
      await _pumpTile(
        tester,
        sound: SalawatRepeatSound.salawatNabi3,
        isSelected: true,
        isPlaying: true,
        onPreviewEnded: () => ended++,
      );

      // Halfway the ring has advanced but the sound is still running
      await tester.pump(const Duration(milliseconds: 1400));
      final ring = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(ring.value, greaterThan(0.2));
      expect(ring.value, lessThan(1));
      expect(ended, 0);

      await tester.pump(const Duration(seconds: 2));
      expect(ended, 1);
    });

    testWidgets('a long label wraps instead of overflowing', (tester) async {
      await _pumpTile(
        tester,
        sound: SalawatRepeatSound.salawatNabi1,
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('the tile exposes its selection and its action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpTile(
        tester,
        sound: SalawatRepeatSound.salawatNabi2,
        isSelected: true,
      );

      final node = tester.getSemantics(
        find.bySemanticsLabel(AppStrings.salawatRepeatSoundLabel(2)),
      );
      expect(node.flagsCollection.isSelected, Tristate.isTrue);
      expect(node.value, AppStrings.salawatRepeatPreview);
      handle.dispose();
    });
  });
}
