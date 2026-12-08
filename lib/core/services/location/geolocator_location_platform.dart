import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_platform.dart';

class GeolocatorLocationPlatform implements LocationPlatform {
  const GeolocatorLocationPlatform();

  // Permission status
  @override
  Future<bool> hasPermission() async => (await ph.Permission.location.status).isGranted;

  // Requests permission
  @override
  Future<bool> requestPermission() async =>
      (await ph.Permission.location.request()).isGranted;

  // Current position
  @override
  Future<LocationFix> getCurrentPosition() async {
    final isEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isEnabled) {
      throw const LocationFailure(
        message: AppStrings.locationUnavailableTitle,
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: AppDurations.s12,
      ),
    );
    return _toResult(position);
  }

  // Position stream
  @override
  Stream<LocationFix> watchPosition() => Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: AppConstants.locationDistanceFilter10m,
        ),
      ).map(_toResult);

  // App settings
  @override
  Future<bool> openAppSettings() => ph.openAppSettings();

  // Location settings
  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  // Mapping
  LocationFix _toResult(Position position) => LocationFix(
        latitude: position.latitude,
        longitude: position.longitude,
        heading: position.hasHeading ? position.heading : null,
        takenAt: position.timestamp,
      );
}
