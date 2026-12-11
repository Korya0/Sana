import 'package:sana/features/qibla/domain/constants/qibla_tolerances.dart';

class CompassSensorData {
  const CompassSensorData({
    required this.heading,
    required this.tilt,
    this.isLowAccuracy = false,
  });

  // Phone heading
  final double heading;

  // Phone tilt
  final double tilt;

  // Low accuracy
  final bool isLowAccuracy;

  // Not flat
  bool get isNotFlat => tilt > QiblaTolerances.tiltDegrees;
}
