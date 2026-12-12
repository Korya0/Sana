import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/services/location/geolocator_location_platform.dart';
import 'package:sana/core/services/location/location_constants.dart';
import 'package:sana/core/services/location/location_service.dart';

Position _position({bool hasHeading = true, double heading = 45}) => Position(
  latitude: 21.4225,
  longitude: 39.8262,
  timestamp: DateTime.utc(2026, 12, 7, 10, 30),
  accuracy: 5,
  altitude: 10,
  altitudeAccuracy: 1,
  heading: heading,
  headingAccuracy: 2,
  speed: 0,
  speedAccuracy: 0,
  hasHeading: hasHeading,
);

void main() {
  group('GeolocatorLocationPlatform', () {
    test(
      'getCurrentPosition maps a Position with heading to a LocationFix',
      () async {
        LocationSettings? capturedSettings;
        final platform = GeolocatorLocationPlatform(
          isLocationServiceEnabled: () async => true,
          getCurrentPosition: ({locationSettings}) async {
            capturedSettings = locationSettings;
            return _position();
          },
        );

        final fix = await platform.getCurrentPosition();

        expect(fix.latitude, 21.4225);
        expect(fix.longitude, 39.8262);
        expect(fix.heading, 45);
        expect(fix.takenAt, DateTime.utc(2026, 12, 7, 10, 30));
        expect(capturedSettings?.accuracy, LocationAccuracy.high);
        expect(capturedSettings?.timeLimit, AppDurations.s12);
      },
    );

    test(
      'getCurrentPosition maps a Position without heading to a null heading',
      () async {
        final platform = GeolocatorLocationPlatform(
          isLocationServiceEnabled: () async => true,
          getCurrentPosition: ({locationSettings}) async =>
              _position(hasHeading: false, heading: 0),
        );

        final fix = await platform.getCurrentPosition();

        expect(fix.latitude, 21.4225);
        expect(fix.longitude, 39.8262);
        expect(fix.heading, isNull);
        expect(fix.takenAt, DateTime.utc(2026, 12, 7, 10, 30));
      },
    );

    test(
      'getCurrentPosition throws LocationFailure when location is disabled',
      () async {
        var fetched = false;
        final platform = GeolocatorLocationPlatform(
          isLocationServiceEnabled: () async => false,
          getCurrentPosition: ({locationSettings}) async {
            fetched = true;
            return _position();
          },
        );

        await expectLater(
          platform.getCurrentPosition(),
          throwsA(
            isA<LocationFailure>().having(
              (failure) => failure.message,
              'message',
              AppStrings.locationUnavailableTitle,
            ),
          ),
        );
        expect(fetched, isFalse);
      },
    );

    test(
      'watchPosition maps a Position without heading to a null heading',
      () async {
        LocationSettings? capturedSettings;
        final platform = GeolocatorLocationPlatform(
          getPositionStream: ({locationSettings}) {
            capturedSettings = locationSettings;
            return Stream.value(_position(hasHeading: false, heading: 0));
          },
        );

        final fix = await platform.watchPosition().first;

        expect(fix.latitude, 21.4225);
        expect(fix.longitude, 39.8262);
        expect(fix.heading, isNull);
        expect(capturedSettings?.accuracy, LocationAccuracy.high);
        expect(
          capturedSettings?.distanceFilter,
          LocationConstants.distanceFilter10m,
        );
      },
    );

    test(
      'watchPosition maps a Position with heading passed through',
      () async {
        final platform = GeolocatorLocationPlatform(
          getPositionStream: ({locationSettings}) =>
              Stream.value(_position(heading: 123)),
        );

        final fix = await platform.watchPosition().first;

        expect(fix.heading, 123);
      },
    );

    const permissionCases = <LocationPermission, LocationPermissionStatus>{
      LocationPermission.always: LocationPermissionStatus.granted,
      LocationPermission.whileInUse: LocationPermissionStatus.granted,
      LocationPermission.denied: LocationPermissionStatus.denied,
      LocationPermission.unableToDetermine: LocationPermissionStatus.denied,
      LocationPermission.deniedForever:
          LocationPermissionStatus.permanentlyDenied,
    };

    for (final entry in permissionCases.entries) {
      test('hasPermission maps ${entry.key} to ${entry.value}', () async {
        final platform = GeolocatorLocationPlatform(
          checkPermission: () async => entry.key,
        );

        expect(await platform.hasPermission(), entry.value);
      });
    }

    test('requestPermission maps deniedForever to permanentlyDenied', () async {
      final platform = GeolocatorLocationPlatform(
        requestPermission: () async => LocationPermission.deniedForever,
      );

      expect(
        await platform.requestPermission(),
        LocationPermissionStatus.permanentlyDenied,
      );
    });

    test('requestPermission maps whileInUse to granted', () async {
      final platform = GeolocatorLocationPlatform(
        requestPermission: () async => LocationPermission.whileInUse,
      );

      expect(
        await platform.requestPermission(),
        LocationPermissionStatus.granted,
      );
    });
  });
}
