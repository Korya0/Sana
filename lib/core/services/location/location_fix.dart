class LocationFix {
  const LocationFix({
    required this.latitude,
    required this.longitude,
    this.heading,
    required this.takenAt,
  });

  final double latitude;
  final double longitude;

  // Heading in degrees when the device reports one; null when unavailable.
  final double? heading;

  // When the reading was taken.
  final DateTime takenAt;
}
