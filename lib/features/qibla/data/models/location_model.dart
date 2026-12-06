import 'package:sana/core/constants/app_map_keys.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

class LocationModel extends QiblaLocation {
  const LocationModel({
    required super.latitude,
    required super.longitude,
    this.heading,
  });

  // Phone heading
  final double? heading;

  // Parses from map
  factory LocationModel.fromMap(Map<String, dynamic> json) {
    return LocationModel(
      latitude: json[AppMapKeys.latitude] as double,
      longitude: json[AppMapKeys.longitude] as double,
      heading: json[AppMapKeys.heading] as double?,
    );
  }

  // Converts to map
  @override
  Map<String, dynamic> toMap() {
    return {
      AppMapKeys.latitude: latitude,
      AppMapKeys.longitude: longitude,
      AppMapKeys.heading: heading,
    };
  }
}
