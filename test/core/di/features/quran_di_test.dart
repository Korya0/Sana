import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/di/features/quran_di.dart';
import 'package:sana/features/quran/domain/use_cases/initialize_quran_use_case.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';

void main() {
  late GetIt container;

  group('QuranDi', () {
    setUp(() {
      container = GetIt.asNewInstance();
    });

    tearDown(() async {
      await container.reset();
    });

    test('registers the use case', () {
      setupQuranDependencies(container);

      expect(container.isRegistered<InitializeQuranUseCase>(), isTrue);
    });

    test('registers the cubit as a factory', () {
      setupQuranDependencies(container);

      expect(container.isRegistered<QuranCubit>(), isTrue);
    });
  });
}
