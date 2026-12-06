import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/utils/app_logger.dart';

void main() {
  group('AppLogger', () {
    test('forwards errors to the sink with the error and stack trace', () {
      final sink = _RecordingSink();
      final logger = AppLogger(sink: sink);
      final stackTrace = StackTrace.current;

      logger.error(
        'Something failed',
        error: StateError('boom'),
        stackTrace: stackTrace,
      );

      expect(sink.sent, hasLength(1));
      final entry = sink.sent.single;
      expect(entry.level, 'ERROR');
      expect(entry.message, 'Something failed');
      expect(entry.error, isA<StateError>());
      expect(entry.stackTrace, same(stackTrace));
    });

    test('forwards warnings to the sink', () {
      final sink = _RecordingSink();
      final logger = AppLogger(sink: sink);

      logger.warning('Something looks off');

      expect(sink.sent, hasLength(1));
      expect(sink.sent.single.level, 'WARNING');
      expect(sink.sent.single.message, 'Something looks off');
    });

    test('never forwards debug, info, or success to the sink', () {
      final sink = _RecordingSink();
      final logger = AppLogger(sink: sink);

      logger
        ..debug('debug')
        ..info('info')
        ..success('success');

      expect(sink.sent, isEmpty);
    });

    test('the default no-op sink accepts every call', () {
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

class _RecordingSink implements AppLoggerSink {
  final List<
    ({String level, String message, Object? error, StackTrace? stackTrace})
  >
  sent = [];

  @override
  void send(
    String level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    sent.add(
      (level: level, message: message, error: error, stackTrace: stackTrace),
    );
  }
}
