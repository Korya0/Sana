import 'package:flutter/foundation.dart';

enum AppLogLevel {
  debug('DEBUG'),
  info('INFO'),
  success('SUCCESS'),
  app('APP'),
  nav('NAV'),
  cubit('CUBIT'),
  button('BTN'),
  warning('WARNING'),
  error('ERROR');

  const AppLogLevel(this.label);

  final String label;
}

abstract interface class ErrorReporter {
  void send(
    AppLogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  });
}

final class NoopErrorReporter implements ErrorReporter {
  const NoopErrorReporter();

  @override
  void send(
    AppLogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {}
}

class AppLogger {
  const AppLogger({ErrorReporter reporter = const NoopErrorReporter()})
    : _reporter = reporter;

  final ErrorReporter _reporter;

  void debug(String message) {
    _log(AppLogLevel.debug, message);
  }

  void info(String message) {
    _log(AppLogLevel.info, message);
  }

  void success(String message) {
    _log(AppLogLevel.success, message);
  }

  void app(String message) {
    _log(AppLogLevel.app, message);
  }

  void nav(String message) {
    _log(AppLogLevel.nav, message);
  }

  void cubit(String message) {
    _log(AppLogLevel.cubit, message);
  }

  void button(String message) {
    _log(AppLogLevel.button, message);
  }

  void warning(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = true,
  }) {
    _log(
      AppLogLevel.warning,
      message,
      error: error,
      stackTrace: stackTrace,
      report: report,
    );
  }

  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = true,
  }) {
    _log(
      AppLogLevel.error,
      message,
      error: error,
      stackTrace: stackTrace,
      report: report,
    );
  }

  void _log(
    AppLogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = false,
  }) {
    if (kDebugMode) {
      debugPrint('[${level.label}] $message');

      if (error != null) debugPrint('Error: $error');
      if (stackTrace != null) debugPrint('StackTrace: $stackTrace');
    }

    if (!report) return;
    _reporter.send(level, message, error: error, stackTrace: stackTrace);
  }
}
