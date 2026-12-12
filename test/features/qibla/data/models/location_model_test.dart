import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/qibla/data/constants/qibla_constants.dart';
import 'package:sana/features/qibla/data/models/location_model.dart';

void main() {
  group('LocationModel', () {
    test('LocationModel roundtrips through map', () {
      const model = LocationModel(
        latitude: 30.0444,
        longitude: 31.2357,
        heading: 45.0,
      );

      final map = model.toMap();
      final restored = LocationModel.fromMap(map);

      expect(map[qiblaLatitudeKey], 30.0444);
      expect(map[qiblaLongitudeKey], 31.2357);
      expect(map[qiblaHeadingKey], 45.0);
      expect(restored, model);
      expect(restored.heading, 45.0);
    });

    test('LocationModel.fromMap accepts integer JSON numbers', () {
      final restored = LocationModel.fromMap({
        qiblaLatitudeKey: 30,
        qiblaLongitudeKey: 31,
        qiblaHeadingKey: 90,
      });

      expect(restored.latitude, 30.0);
      expect(restored.longitude, 31.0);
      expect(restored.heading, 90.0);
    });

    test('LocationModel preserves null heading in map', () {
      const model = LocationModel(latitude: 0, longitude: 0);

      final restored = LocationModel.fromMap(model.toMap());

      expect(restored.heading, isNull);
      expect(restored.latitude, 0);
    });
  });
}
