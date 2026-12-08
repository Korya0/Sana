import 'package:sana/features/qibla/data/constants/qibla_constants.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

class LocationModel extends QiblaLocation {
  const LocationModel({
    required super.latitude,
    required super.longitude,
    this.heading,
  });

  // Phone heading
  final double? heading;

  // Parses from map (JSON numbers may arrive as int or double)
  factory LocationModel.fromMap(Map<String, dynamic> json) {
    return LocationModel(
      latitude: (json[qiblaLatitudeKey] as num).toDouble(),
      longitude: (json[qiblaLongitudeKey] as num).toDouble(),
      heading: (json[qiblaHeadingKey] as num?)?.toDouble(),
    );
  }

  // Converts to map
  @override
  Map<String, dynamic> toMap() {
    return {
      qiblaLatitudeKey: latitude,
      qiblaLongitudeKey: longitude,
      qiblaHeadingKey: heading,
    };
  }
}
