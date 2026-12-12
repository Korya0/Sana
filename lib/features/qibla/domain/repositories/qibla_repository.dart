import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';

abstract interface class QiblaRepository {
  // Sensor availability
  Future<Result<bool>> hasCompassSensor();

  // Permission status
  Future<Result<LocationPermissionStatus>> checkLocationPermission();

  // Requests permission
  Future<Result<LocationPermissionStatus>> requestLocationPermission();

  // Qibla direction
  Future<Result<QiblaEntity>> calculateQiblaDirection();

  // Compass stream
  Stream<Result<CompassSensorData>> getCompassStream();

  // Location stream
  Stream<Result<QiblaLocation>> getLocationStream();

  // App settings
  Future<Result<void>> openAppSettings();

  // Location settings
  Future<Result<void>> openLocationSettings();
}
