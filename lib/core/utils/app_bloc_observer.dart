import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/utils/app_logger.dart';

final class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  final AppLogger logger = const AppLogger();

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    logger.cubit('+ ${bloc.runtimeType}');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    final current = change.currentState.runtimeType;
    final next = change.nextState.runtimeType;
    // QiblaCubit emits on every compass sensor tick; only log state-type transitions.
    if (current == next && bloc.runtimeType.toString() == 'QiblaCubit') return;

    if (current == next) {
      logger.cubit('${bloc.runtimeType}: $next (updated)');
    } else {
      logger.cubit('${bloc.runtimeType}: $current -> $next');
    }
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    logger.cubit('- ${bloc.runtimeType}');
    super.onClose(bloc);
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);

    logger.error(
      '${bloc.runtimeType} error',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
