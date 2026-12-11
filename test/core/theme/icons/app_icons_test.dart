import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/theme/icons/app_icons.dart';

void main() {
  group('AppIcons', () {
    // Every named icon in the set, so the contracts below cover the
    // whole surface instead of a sample.
    const all = <IconData>[
      AppIcons.home,
      AppIcons.azkar,
      AppIcons.settings,
      AppIcons.close,
      AppIcons.add,
      AppIcons.addCircle,
      AppIcons.minus,
      AppIcons.minusCircle,
      AppIcons.info,
      AppIcons.more,
      AppIcons.back,
      AppIcons.arrowForward,
      AppIcons.checkCircle,
      AppIcons.check,
      AppIcons.sparkle,
      AppIcons.tuning,
      AppIcons.list,
      AppIcons.bookmark,
      AppIcons.tafsir,
      AppIcons.play,
      AppIcons.microphone,
      AppIcons.reminder,
      AppIcons.clock,
      AppIcons.edit,
      AppIcons.personAdd,
      AppIcons.delete,
      AppIcons.refresh,
      AppIcons.copy,
      AppIcons.fingerprint,
      AppIcons.vibration,
      AppIcons.volume,
      AppIcons.lock,
      AppIcons.error,
      AppIcons.empty,
      AppIcons.compass,
      AppIcons.location,
      AppIcons.locationOff,
      AppIcons.gpsNotFixed,
      AppIcons.kaaba,
      AppIcons.afterPrayer,
      AppIcons.morning,
      AppIcons.evening,
      AppIcons.sleep,
      AppIcons.wakingUp,
      AppIcons.ablution,
      AppIcons.adhan,
      AppIcons.mosque,
      AppIcons.restroom,
      AppIcons.foodDrink,
      AppIcons.clothes,
      AppIcons.fasting,
      AppIcons.distress,
      AppIcons.repentance,
      AppIcons.tasbih,
      AppIcons.marriage,
      AppIcons.children,
      AppIcons.sickness,
      AppIcons.death,
      AppIcons.funeral,
      AppIcons.travel,
      AppIcons.openingSupplication,
    ];

    test('no two names resolve to the same glyph in the same family', () {
      final pairs = <(String?, int)>{};
      for (final icon in all) {
        expect(
          pairs.add((icon.fontFamily, icon.codePoint)),
          isTrue,
          reason: 'duplicate glyph ${icon.codePoint} in ${icon.fontFamily}',
        );
      }
    });

    test('only the four Material exceptions use the Material family', () {
      final material = all
          .where((icon) => icon.fontFamily == Icons.check_rounded.fontFamily)
          .toList();

      expect(
        material,
        containsAll(<IconData>[
          AppIcons.check,
          AppIcons.fingerprint,
          AppIcons.restroom,
          AppIcons.children,
        ]),
      );
      expect(material, hasLength(4));
    });
  });
}
