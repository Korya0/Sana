import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';

import '../../helpers/maktaba_test_doubles.dart';

void main() {
  group('MaktabaBookDetailsCubit', () {
    late FakeMaktabaRepository repository;
    late MaktabaBookDetailsCubit cubit;

    setUp(() {
      repository = FakeMaktabaRepository();
      registerMaktabaTestDependencies(repository);
      final sl = GetIt.instance;
      cubit = MaktabaBookDetailsCubit(
        sl<FindMaktabaBookUseCase>(),
        sl<GetMaktabaBookContentUseCase>(),
        sl<GetMaktabaHadithSectionsUseCase>(),
        sl<GetMaktabaReadingPositionUseCase>(),
      );
    });

    tearDown(() async {
      await cubit.close();
      GetIt.instance.reset();
    });

    test('builds the two-level tree of an OpenITI book', () async {
      await cubit.load('book-1');

      final state = cubit.state as MaktabaBookDetailsLoaded;
      expect(state.book.id, 'book-1');
      expect(state.hasContents, isTrue);
      expect(state.groups.first.title, 'كتاب التوحيد');
      expect(state.groups.first.chapters.single.title, 'باب فضل التوحيد');
    });

    test('marks the chapter the reader stopped in', () async {
      repository.positions['ara-bukhari'] = const MaktabaReadingPositionEntity(
        sectionNumber: 2,
        progress: 0.3,
      );

      await cubit.load('ara-bukhari');

      final state = cubit.state as MaktabaBookDetailsLoaded;
      expect(state.activeKey, 'n2');
      expect(state.groups.single.hasActive, isTrue);
    });

    test('a failed content fetch shows the error and retries', () async {
      repository.failContent = true;

      await cubit.load('book-1');

      expect(cubit.state, isA<MaktabaBookDetailsError>());

      repository.failContent = false;
      await cubit.retry();

      expect(cubit.state, isA<MaktabaBookDetailsLoaded>());
    });
  });
}
