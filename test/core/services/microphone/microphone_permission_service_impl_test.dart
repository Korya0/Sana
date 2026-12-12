import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service_impl.dart';
import 'package:sana/core/services/microphone/microphone_platform.dart';

import '../../../helpers/recording_logger.dart';

class _FakePlatform implements MicrophonePlatform {
  ph.PermissionStatus statusResult = ph.PermissionStatus.granted;
  ph.PermissionStatus requestResult = ph.PermissionStatus.granted;

  Object? statusError;
  Object? requestError;
  Object? openAppSettingsError;

  bool openAppSettingsResult = true;

  int statusCalls = 0;
  int requestCalls = 0;
  int openAppSettingsCalls = 0;

  @override
  Future<ph.PermissionStatus> status() async {
    statusCalls++;
    if (statusError != null) throw statusError!;
    return statusResult;
  }

  @override
  Future<ph.PermissionStatus> request() async {
    requestCalls++;
    if (requestError != null) throw requestError!;
    return requestResult;
  }

  @override
  Future<bool> openAppSettings() async {
    openAppSettingsCalls++;
    if (openAppSettingsError != null) throw openAppSettingsError!;
    return openAppSettingsResult;
  }
}

void main() {
  group('MicrophonePermissionServiceImpl', () {
    late _FakePlatform platform;
    late RecordingLogger logger;
    late MicrophonePermissionServiceImpl service;

    setUp(() {
      platform = _FakePlatform();
      logger = RecordingLogger();
      service = MicrophonePermissionServiceImpl(
        logger: logger,
        platform: platform,
      );
    });

    group('checkPermission status mapping', () {
      const cases = {
        ph.PermissionStatus.granted: MicrophonePermissionStatus.granted,
        ph.PermissionStatus.denied: MicrophonePermissionStatus.denied,
        ph.PermissionStatus.permanentlyDenied:
            MicrophonePermissionStatus.permanentlyDenied,
        ph.PermissionStatus.restricted: MicrophonePermissionStatus.restricted,
      };

      for (final entry in cases.entries) {
        test('maps ${entry.key.name} to ${entry.value.name}', () async {
          platform.statusResult = entry.key;

          final result = await service.checkPermission();

          expect(result, isA<Success<MicrophonePermissionStatus>>());
          expect(
            (result as Success<MicrophonePermissionStatus>).data,
            entry.value,
          );
          expect(platform.statusCalls, 1);
          expect(logger.entries, isEmpty);
        });
      }
    });

    test(
      'checkPermission returns PermissionFailure and logs once when the platform throws',
      () async {
        final error = Exception('plugin missing');
        platform.statusError = error;

        final result = await service.checkPermission();

        expect(result, isA<FailureResult<MicrophonePermissionStatus>>());
        final failure =
            (result as FailureResult<MicrophonePermissionStatus>).failure;
        expect(failure, isA<PermissionFailure>());
        expect(failure.message, AppStrings.microphonePermissionError);
        expect(logger.entries, hasLength(1));
        expect(
          logger.entries.single.message,
          'MicrophonePermissionService: checkPermission failed',
        );
        expect(logger.entries.single.error, same(error));
        expect(logger.entries.single.stackTrace, isNotNull);
      },
    );

    test(
      'checkPermission passes an existing Failure through without logging',
      () async {
        const failure = PermissionFailure(message: 'from below');
        platform.statusError = failure;

        final result = await service.checkPermission();

        expect(result, isA<FailureResult<MicrophonePermissionStatus>>());
        expect(
          (result as FailureResult<MicrophonePermissionStatus>).failure,
          same(failure),
        );
        expect(logger.entries, isEmpty);
      },
    );

    test('requestPermission returns the platform status', () async {
      platform.requestResult = ph.PermissionStatus.restricted;

      final result = await service.requestPermission();

      expect(result, isA<Success<MicrophonePermissionStatus>>());
      expect(
        (result as Success<MicrophonePermissionStatus>).data,
        MicrophonePermissionStatus.restricted,
      );
      expect(platform.requestCalls, 1);
    });

    test(
      'requestPermission returns PermissionFailure and logs once when the platform throws',
      () async {
        final error = Exception('request failed');
        platform.requestError = error;

        final result = await service.requestPermission();

        expect(result, isA<FailureResult<MicrophonePermissionStatus>>());
        final failure =
            (result as FailureResult<MicrophonePermissionStatus>).failure;
        expect(failure, isA<PermissionFailure>());
        expect(failure.message, AppStrings.microphonePermissionError);
        expect(logger.entries, hasLength(1));
        expect(
          logger.entries.single.message,
          'MicrophonePermissionService: requestPermission failed',
        );
        expect(logger.entries.single.error, same(error));
        expect(logger.entries.single.stackTrace, isNotNull);
      },
    );

    test(
      'openAppSettings returns success after opening the settings',
      () async {
        final result = await service.openAppSettings();

        expect(result, isA<Success<void>>());
        expect(platform.openAppSettingsCalls, 1);
        expect(logger.entries, isEmpty);
      },
    );

    test(
      'openAppSettings returns GeneralFailure when the settings cannot be opened',
      () async {
        platform.openAppSettingsResult = false;

        final result = await service.openAppSettings();

        expect(result, isA<FailureResult<void>>());
        final failure = (result as FailureResult<void>).failure;
        expect(failure, isA<GeneralFailure>());
        expect(failure.message, AppStrings.microphoneSettingsError);
        expect(platform.openAppSettingsCalls, 1);
        expect(logger.entries, isEmpty);
      },
    );

    test(
      'openAppSettings returns GeneralFailure and logs once when the platform throws',
      () async {
        final error = Exception('settings failed');
        platform.openAppSettingsError = error;

        final result = await service.openAppSettings();

        expect(result, isA<FailureResult<void>>());
        final failure = (result as FailureResult<void>).failure;
        expect(failure, isA<GeneralFailure>());
        expect(failure.message, AppStrings.microphoneSettingsError);
        expect(platform.openAppSettingsCalls, 1);
        expect(logger.entries, hasLength(1));
        expect(
          logger.entries.single.message,
          'MicrophonePermissionService: openAppSettings failed',
        );
        expect(logger.entries.single.error, same(error));
        expect(logger.entries.single.stackTrace, isNotNull);
      },
    );
  });
}
