import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_recent_book_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_continue_reading/maktaba_continue_reading_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_continue_reading/maktaba_continue_reading_state.dart';

import '../../helpers/maktaba_test_doubles.dart';

void main() {
  group('MaktabaContinueReadingCubit', () {
    late FakeMaktabaRepository repository;
    late MaktabaContinueReadingCubit cubit;

    setUp(() {
      repository = FakeMaktabaRepository();
      registerMaktabaTestDependencies(repository);
      final sl = GetIt.instance;
      cubit = MaktabaContinueReadingCubit(
        sl<GetMaktabaRecentBooksUseCase>(),
        sl<GetMaktabaBooksUseCase>(),
        sl<GetMaktabaReadingPositionUseCase>(),
        sl<RemoveMaktabaRecentBookUseCase>(),
      );
    });

    tearDown(() async {
      await cubit.close();
      GetIt.instance.reset();
    });

    test('offers suggestions while nothing was started', () async {
      await cubit.load();

      final state = cubit.state as MaktabaContinueReadingLoaded;
      expect(state.started, isEmpty);
      expect(state.suggestions, isNotEmpty);
      expect(state.isEmpty, isFalse);
    });

    test('lists the started books with their reading progress', () async {
      repository
        ..recent = <BookEntity>[hadithBook()]
        ..positions['ara-bukhari'] = const MaktabaReadingPositionEntity(
          offset: 12,
          progress: 0.4,
        );

      await cubit.load();

      final state = cubit.state as MaktabaContinueReadingLoaded;
      expect(state.started.single.book.id, 'ara-bukhari');
      expect(state.started.single.progress, 0.4);
      expect(state.suggestions, isEmpty);
    });

    test('removing a book forgets it and reloads the card', () async {
      repository.recent = <BookEntity>[hadithBook(), openitiBook()];
      await cubit.load();

      final removed = await cubit.remove('ara-bukhari');

      expect(removed, isTrue);
      expect(repository.removeRecentCalls, 1);
      final state = cubit.state as MaktabaContinueReadingLoaded;
      expect(state.started.single.book.id, 'book-1');
    });
  });
}
