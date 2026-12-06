import 'package:sana/core/services/location/location_fix.dart';

abstract interface class LocationPlatform {
  // Permission status
  Future<bool> hasPermission();

  // Requests permission
  Future<bool> requestPermission();

  // Current position
  Future<LocationFix> getCurrentPosition();

  // Position stream
  Stream<LocationFix> watchPosition();

  // App settings
  Future<void> openAppSettings();

  // Location settings
  Future<void> openLocationSettings();
}
