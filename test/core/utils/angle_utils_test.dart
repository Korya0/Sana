import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/utils/angle_utils.dart';

void main() {
  group('AngleUtils.normalize', () {
    test('keeps angles inside [0, 360)', () {
      expect(AngleUtils.normalize(0), closeTo(0, 1e-9));
      expect(AngleUtils.normalize(90), closeTo(90, 1e-9));
      expect(AngleUtils.normalize(359), closeTo(359, 1e-9));
    });

    test('wraps angles at and beyond a full turn', () {
      expect(AngleUtils.normalize(360), closeTo(0, 1e-9));
      expect(AngleUtils.normalize(450), closeTo(90, 1e-9));
      expect(AngleUtils.normalize(765), closeTo(45, 1e-9));
    });

    test('wraps negative angles into [0, 360)', () {
      expect(AngleUtils.normalize(-90), closeTo(270, 1e-9));
      expect(AngleUtils.normalize(-360), closeTo(0, 1e-9));
      expect(AngleUtils.normalize(-450), closeTo(270, 1e-9));
    });
  });

  group('AngleUtils.shortestTurn', () {
    test('returns the signed turn in [-180, 180)', () {
      expect(AngleUtils.shortestTurn(0), closeTo(0, 1e-9));
      expect(AngleUtils.shortestTurn(90), closeTo(90, 1e-9));
      expect(AngleUtils.shortestTurn(-90), closeTo(-90, 1e-9));
    });

    test('flips turns past a half turn', () {
      expect(AngleUtils.shortestTurn(180), closeTo(-180, 1e-9));
      expect(AngleUtils.shortestTurn(270), closeTo(-90, 1e-9));
      expect(AngleUtils.shortestTurn(350), closeTo(-10, 1e-9));
      expect(AngleUtils.shortestTurn(-270), closeTo(90, 1e-9));
    });
  });
}
