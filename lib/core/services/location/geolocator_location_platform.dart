import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/services/location/location_constants.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/services/location/location_service.dart';

typedef LocationPermissionCheck = Future<LocationPermission> Function();
typedef CurrentPositionFetch =
    Future<Position> Function({LocationSettings? locationSettings});
typedef PositionStreamFetch =
    Stream<Position> Function({LocationSettings? locationSettings});
typedef LocationServiceEnabledCheck = Future<bool> Function();
typedef OpenSettingsAction = Future<bool> Function();

class GeolocatorLocationPlatform implements LocationPlatform {
  const GeolocatorLocationPlatform({
    LocationPermissionCheck? checkPermission,
    LocationPermissionCheck? requestPermission,
    CurrentPositionFetch? getCurrentPosition,
    PositionStreamFetch? getPositionStream,
    LocationServiceEnabledCheck? isLocationServiceEnabled,
    OpenSettingsAction? openAppSettings,
    OpenSettingsAction? openLocationSettings,
  }) : _checkPermission = checkPermission,
       _requestPermission = requestPermission,
       _getCurrentPosition = getCurrentPosition,
       _getPositionStream = getPositionStream,
       _isLocationServiceEnabled = isLocationServiceEnabled,
       _openAppSettings = openAppSettings,
       _openLocationSettings = openLocationSettings;

  final LocationPermissionCheck? _checkPermission;
  final LocationPermissionCheck? _requestPermission;
  final CurrentPositionFetch? _getCurrentPosition;
  final PositionStreamFetch? _getPositionStream;
  final LocationServiceEnabledCheck? _isLocationServiceEnabled;
  final OpenSettingsAction? _openAppSettings;
  final OpenSettingsAction? _openLocationSettings;

  // Permission status
  @override
  Future<LocationPermissionStatus> hasPermission() async => _mapStatus(
    await (_checkPermission ?? Geolocator.checkPermission)(),
  );

  // Requests permission
  @override
  Future<LocationPermissionStatus> requestPermission() async => _mapStatus(
    await (_requestPermission ?? Geolocator.requestPermission)(),
  );

  // Current position
  @override
  Future<LocationFix> getCurrentPosition() async {
    final isEnabled =
        await (_isLocationServiceEnabled ??
            Geolocator.isLocationServiceEnabled)();
    if (!isEnabled) {
      throw const LocationFailure(
        message: AppStrings.locationUnavailableTitle,
      );
    }

    final position =
        await (_getCurrentPosition ?? Geolocator.getCurrentPosition)(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: AppDurations.s12,
          ),
        );
    return _toFix(position);
  }

  // Position stream
  @override
  Stream<LocationFix> watchPosition() =>
      (_getPositionStream ?? Geolocator.getPositionStream)(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: LocationConstants.distanceFilter10m,
        ),
      ).map(_toFix);

  // App settings
  @override
  Future<bool> openAppSettings() => (_openAppSettings ?? ph.openAppSettings)();

  // Location settings
  @override
  Future<bool> openLocationSettings() =>
      (_openLocationSettings ?? Geolocator.openLocationSettings)();

  // Mapping
  LocationPermissionStatus _mapStatus(LocationPermission status) =>
      switch (status) {
        LocationPermission.always ||
        LocationPermission.whileInUse => LocationPermissionStatus.granted,
        LocationPermission.deniedForever =>
          LocationPermissionStatus.permanentlyDenied,
        LocationPermission.denied ||
        LocationPermission.unableToDetermine => LocationPermissionStatus.denied,
      };

  LocationFix _toFix(Position position) => LocationFix(
    latitude: position.latitude,
    longitude: position.longitude,
    heading: position.hasHeading ? position.heading : null,
    takenAt: position.timestamp,
  );
}
