import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_service.dart';

abstract interface class LocationPlatform {
  // Permission status
  Future<LocationPermissionStatus> hasPermission();

  // Requests permission
  Future<LocationPermissionStatus> requestPermission();

  // Current position
  Future<LocationFix> getCurrentPosition();

  // Position stream
  Stream<LocationFix> watchPosition();

  // App settings
  Future<bool> openAppSettings();

  // Location settings
  Future<bool> openLocationSettings();
}
