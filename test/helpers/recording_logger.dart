import 'package:sana/core/utils/app_logger.dart';

class RecordingLogEntry {
  const RecordingLogEntry(this.message, this.error, this.stackTrace);

  final String message;
  final Object? error;
  final StackTrace? stackTrace;
}

class RecordingLogger extends AppLogger {
  RecordingLogger([ErrorReporter? reporter])
    : super(reporter: reporter ?? const NoopErrorReporter());

  final List<String> messages = [];
  final List<Object?> errors = [];
  final List<StackTrace?> stackTraces = [];
  final List<String> warnings = [];
  final List<String> cubitMessages = [];
  final List<RecordingLogEntry> entries = [];

  int get errorCount => messages.length;
  int get warningCount => warnings.length;

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = true,
  }) {
    messages.add(message);
    errors.add(error);
    stackTraces.add(stackTrace);
    entries.add(RecordingLogEntry(message, error, stackTrace));
  }

  @override
  void warning(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool report = true,
  }) {
    warnings.add(message);
  }

  @override
  void cubit(String message) {
    cubitMessages.add(message);
  }
}
