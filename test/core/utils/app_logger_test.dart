import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/utils/app_logger.dart';

void main() {
  group('AppLogger', () {
    test('forwards errors to the reporter with the error and stack trace', () {
      final reporter = _RecordingErrorReporter();
      final logger = AppLogger(reporter: reporter);
      final stackTrace = StackTrace.current;

      logger.error(
        'Something failed',
        error: StateError('boom'),
        stackTrace: stackTrace,
      );

      expect(reporter.sent, hasLength(1));
      final entry = reporter.sent.single;
      expect(entry.level, AppLogLevel.error);
      expect(entry.level.label, 'ERROR');
      expect(entry.message, 'Something failed');
      expect(entry.error, isA<StateError>());
      expect(entry.stackTrace, same(stackTrace));
    });

    test('forwards warnings to the reporter', () {
      final reporter = _RecordingErrorReporter();
      final logger = AppLogger(reporter: reporter);

      logger.warning('Something looks off');

      expect(reporter.sent, hasLength(1));
      expect(reporter.sent.single.level, AppLogLevel.warning);
      expect(reporter.sent.single.level.label, 'WARNING');
      expect(reporter.sent.single.message, 'Something looks off');
    });

    test('does not forward a handled error when report is false', () {
      final reporter = _RecordingErrorReporter();
      final logger = AppLogger(reporter: reporter);

      logger.error(
        'Handled failure',
        error: StateError('boom'),
        report: false,
      );

      expect(reporter.sent, isEmpty);
    });

    test('does not forward a handled warning when report is false', () {
      final reporter = _RecordingErrorReporter();
      final logger = AppLogger(reporter: reporter);

      logger.warning('Handled warning', report: false);

      expect(reporter.sent, isEmpty);
    });

    test('never forwards debug, info, or success to the reporter', () {
      final reporter = _RecordingErrorReporter();
      final logger = AppLogger(reporter: reporter);

      logger
        ..debug('debug')
        ..info('info')
        ..success('success');

      expect(reporter.sent, isEmpty);
    });

    test('the default no-op reporter accepts every call', () {
      const logger = AppLogger();

      expect(
        () => logger
          ..debug('debug')
          ..info('info')
          ..success('success')
          ..warning('warning')
          ..error('error', error: StateError('boom')),
        returnsNormally,
      );
    });
  });
}

class _RecordingErrorReporter implements ErrorReporter {
  final List<
    ({AppLogLevel level, String message, Object? error, StackTrace? stackTrace})
  >
  sent = [];

  @override
  void send(
    AppLogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    sent.add(
      (level: level, message: message, error: error, stackTrace: stackTrace),
    );
  }
}
