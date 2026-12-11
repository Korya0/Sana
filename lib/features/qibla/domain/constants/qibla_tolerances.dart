abstract final class QiblaTolerances {
  QiblaTolerances._();

  // Heading must be within this many degrees of the qibla direction.
  static const int facingDegrees = 6;

  // The phone counts as flat below this tilt angle.
  static const double tiltDegrees = 25.0;
}
