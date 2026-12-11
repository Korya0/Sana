import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/utils/app_bloc_observer.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/core/utils/high_frequency_bloc.dart';

void main() {
  group('AppBlocObserver', () {
    test('skips same-type updates for a high-frequency bloc', () {
      final logger = _RecordingLogger(_RecordingErrorReporter());
      final observer = AppBlocObserver(logger: logger);
      final bloc = _MarkedCubit();

      observer.onChange(bloc, const Change<int>(currentState: 1, nextState: 2));

      expect(logger.cubitMessages, isEmpty);
    });

    test('logs same-type updates for an unmarked bloc', () {
      final logger = _RecordingLogger(_RecordingErrorReporter());
      final observer = AppBlocObserver(logger: logger);
      final bloc = _UnmarkedCubit();

      observer.onChange(bloc, const Change<int>(currentState: 1, nextState: 2));

      expect(logger.cubitMessages, hasLength(1));
      expect(logger.cubitMessages.single, contains('(updated)'));
    });

    test('logs a state-type transition for a high-frequency bloc', () {
      final logger = _RecordingLogger(_RecordingErrorReporter());
      final observer = AppBlocObserver(logger: logger);
      final bloc = _MarkedCubit();

      observer.onChange(
        bloc,
        const Change<dynamic>(currentState: 1, nextState: 'next'),
      );

      expect(logger.cubitMessages, hasLength(1));
      expect(logger.cubitMessages.single, contains('int -> String'));
    });
  });
}

class _MarkedCubit extends Cubit<int> implements HighFrequencyBloc {
  _MarkedCubit() : super(0);
}

class _UnmarkedCubit extends Cubit<int> {
  _UnmarkedCubit() : super(0);
}

class _RecordingLogger extends AppLogger {
  _RecordingLogger(ErrorReporter reporter) : super(reporter: reporter);

  final List<String> cubitMessages = [];

  @override
  void cubit(String message) {
    cubitMessages.add(message);
  }
}

class _RecordingErrorReporter implements ErrorReporter {
  @override
  void send(
    AppLogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {}
}
