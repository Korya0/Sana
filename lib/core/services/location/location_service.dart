import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';

enum LocationPermissionStatus { granted, denied, permanentlyDenied }

abstract interface class LocationService {
  // Permission status
  Future<Result<LocationPermissionStatus>> checkPermission();

  // Requests permission
  Future<Result<LocationPermissionStatus>> requestPermission();

  // Current location
  Future<Result<LocationFix>> getCurrentLocation();

  // Location stream
  Stream<LocationFix> watchLocation();

  // App settings
  Future<Result<void>> openAppSettings();

  // Location settings
  Future<Result<void>> openLocationSettings();
}
