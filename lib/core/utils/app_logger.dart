import 'package:flutter/foundation.dart';

abstract interface class AppLoggerSink {
  void send(
    String level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  });
}

final class NoopAppLoggerSink implements AppLoggerSink {
  const NoopAppLoggerSink();

  @override
  void send(
    String level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {}
}

class AppLogger {
  const AppLogger({AppLoggerSink sink = const NoopAppLoggerSink()})
    : _sink = sink;

  final AppLoggerSink _sink;

  void debug(String message) {
    _log('DEBUG', message);
  }

  void info(String message) {
    _log('INFO', message);
  }

  void success(String message) {
    _log('SUCCESS', message);
  }

  void app(String message) {
    _log('APP', message);
  }

  void nav(String message) {
    _log('NAV', message);
  }

  void cubit(String message) {
    _log('CUBIT', message);
  }

  void button(String message) {
    _log('BTN', message);
  }

  void warning(String message, {Object? error, StackTrace? stackTrace}) {
    _log(
      'WARNING',
      message,
      error: error,
      stackTrace: stackTrace,
      report: true,
    );
  }

  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _log(
      'ERROR',
      message,
      error: error,
      stackTrace: stackTrace,
      report: true,
    );
  }

  void _log(
    String level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = false,
  }) {
    if (kDebugMode) {
      debugPrint('[$level] $message');

      if (error != null) debugPrint('Error: $error');
      if (stackTrace != null) debugPrint('StackTrace: $stackTrace');
    }

    if (!report) return;
    _sink.send(level, message, error: error, stackTrace: stackTrace);
  }
}
