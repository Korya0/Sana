import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_icon/app_icon_platform.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/services/app_icon/app_icon_service_impl.dart';

import '../../../helpers/recording_logger.dart';

void main() {
  group('AppIconServiceImpl', () {
    test('applies the requested variant through the platform', () async {
      final platform = _FakePlatform();
      final service = AppIconServiceImpl(
        platform: platform,
        logger: RecordingLogger(),
      );

      final result = await service.apply(AppIconVariant.dark);

      expect(result, isA<Success<void>>());
      expect(platform.applied, [AppIconVariant.dark]);
    });

    test('reports a platform failure once and keeps the app running', () async {
      final platform = _FakePlatform(
        failure: PlatformException(code: 'failed'),
      );
      final logger = RecordingLogger();
      final service = AppIconServiceImpl(platform: platform, logger: logger);

      final result = await service.apply(AppIconVariant.light);

      expect(result, isA<FailureResult<void>>());
      expect((result as FailureResult<void>).failure, isA<GeneralFailure>());
      expect(platform.applied, isEmpty);
      expect(logger.messages, ['AppIconService: switch variant failed']);
    });

    test('maps an unexpected platform error to an unknown failure', () async {
      final platform = _FakePlatform(failure: StateError('bad payload'));
      final logger = RecordingLogger();
      final service = AppIconServiceImpl(platform: platform, logger: logger);

      final result = await service.apply(AppIconVariant.dark);

      expect(result, isA<FailureResult<void>>());
      expect((result as FailureResult<void>).failure, isA<UnknownFailure>());
      expect(logger.messages, hasLength(1));
    });

    test('does nothing when the platform cannot switch icons', () async {
      final platform = _FakePlatform(isSupported: false);
      final service = AppIconServiceImpl(
        platform: platform,
        logger: RecordingLogger(),
      );

      final result = await service.apply(AppIconVariant.light);

      expect(result, isA<Success<void>>());
      expect(platform.applied, isEmpty);
    });

    test('treats a missing native bridge as no work to do', () async {
      final platform = _FakePlatform(failure: MissingPluginException());
      final logger = RecordingLogger();
      final service = AppIconServiceImpl(platform: platform, logger: logger);

      final result = await service.apply(AppIconVariant.light);

      expect(result, isA<Success<void>>());
      expect(logger.messages, isEmpty);
      expect(logger.warnings, ['AppIconService: native bridge unavailable']);
    });

    test(
      'applies a variant requested while switching once the switch finishes',
      () async {
        final platform = _FakePlatform(completer: Completer<void>());
        final service = AppIconServiceImpl(
          platform: platform,
          logger: RecordingLogger(),
        );

        final first = service.apply(AppIconVariant.dark);
        final second = await service.apply(AppIconVariant.light);

        expect(second, isA<Success<void>>());
        expect(platform.applied, [AppIconVariant.dark]);

        platform.completer!.complete();
        await first;

        expect(platform.applied, [AppIconVariant.dark, AppIconVariant.light]);
      },
    );

    test('keeps only the last variant requested while switching', () async {
      final platform = _FakePlatform(completer: Completer<void>());
      final service = AppIconServiceImpl(
        platform: platform,
        logger: RecordingLogger(),
      );

      final first = service.apply(AppIconVariant.dark);
      await service.apply(AppIconVariant.light);
      await service.apply(AppIconVariant.dark);

      platform.completer!.complete();
      await first;

      expect(platform.applied, [AppIconVariant.dark]);
    });

    test('does not reapply the running variant requested again', () async {
      final platform = _FakePlatform(completer: Completer<void>());
      final service = AppIconServiceImpl(
        platform: platform,
        logger: RecordingLogger(),
      );

      final first = service.apply(AppIconVariant.light);
      await service.apply(AppIconVariant.light);

      platform.completer!.complete();
      await first;

      expect(platform.applied, [AppIconVariant.light]);
    });

    test('runs again after a switch finished', () async {
      final platform = _FakePlatform();
      final service = AppIconServiceImpl(
        platform: platform,
        logger: RecordingLogger(),
      );

      await service.apply(AppIconVariant.dark);
      await service.apply(AppIconVariant.light);

      expect(platform.applied, [AppIconVariant.dark, AppIconVariant.light]);
    });
  });
}

class _FakePlatform implements AppIconPlatform {
  _FakePlatform({this.isSupported = true, this.failure, this.completer});

  @override
  final bool isSupported;

  final Object? failure;
  final Completer<void>? completer;
  final List<AppIconVariant> applied = [];

  @override
  Future<void> setVariant(AppIconVariant variant) async {
    if (failure != null) throw failure!;
    applied.add(variant);
    await completer?.future;
  }
}
