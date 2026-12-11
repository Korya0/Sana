import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_durations.dart';

void main() {
  group('AppDurations', () {
    // The token values are design decisions: changing one should be a
    // deliberate edit here as well as in the token file.
    const expected = <(Duration, int)>[
      (AppDurations.ms16, 16),
      (AppDurations.ms40, 40),
      (AppDurations.ms50, 50),
      (AppDurations.ms70, 70),
      (AppDurations.ms100, 100),
      (AppDurations.ms120, 120),
      (AppDurations.ms150, 150),
      (AppDurations.ms180, 180),
      (AppDurations.ms200, 200),
      (AppDurations.ms220, 220),
      (AppDurations.ms260, 260),
      (AppDurations.ms280, 280),
      (AppDurations.ms300, 300),
      (AppDurations.ms400, 400),
      (AppDurations.ms420, 420),
      (AppDurations.ms500, 500),
      (AppDurations.ms600, 600),
      (AppDurations.ms800, 800),
      (AppDurations.ms1400, 1400),
      (AppDurations.ms1600, 1600),
      (AppDurations.s2, 2000),
      (AppDurations.s3, 3000),
      (AppDurations.s4, 4000),
      (AppDurations.s12, 12000),
    ];

    test('millisecond tokens carry their nominal values', () {
      for (final (duration, ms) in expected) {
        expect(duration.inMilliseconds, ms);
      }
    });
  });
}
