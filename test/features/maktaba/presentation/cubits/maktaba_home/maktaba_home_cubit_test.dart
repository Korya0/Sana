import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_categories_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_state.dart';

import '../../../helpers/fake_maktaba_repository.dart';

void main() {
  late FakeMaktabaRepository repository;
  late MaktabaHomeCubit cubit;

  setUp(() {
    repository = FakeMaktabaRepository();
    cubit = MaktabaHomeCubit(
      GetMaktabaCategoriesUseCase(repository),
      GetMaktabaRecentBooksUseCase(repository),
      GetMaktabaSettingsUseCase(repository),
      UpdateMaktabaSettingsUseCase(repository),
    );
  });

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test('starts in the initial state', () {
    expect(cubit.state, isA<MaktabaHomeInitial>());
  });

  test('load emits loading then the total count', () async {
    repository.categories = const <MaktabaCategoryEntity>[
      MaktabaCategoryEntity(category: 'fiqh', count: 100),
      MaktabaCategoryEntity(category: 'history', count: 50),
    ];

    final states = expectLater(
      cubit.stream,
      emitsInOrder(<Matcher>[
        isA<MaktabaHomeLoading>(),
        isA<MaktabaHomeLoaded>(),
      ]),
    );

    await cubit.load();
    await states;

    final loaded = cubit.state as MaktabaHomeLoaded;
    expect(loaded.totalBooks, 150);
    expect(loaded.categories, hasLength(2));
  });

  test('load emits the error message on failure', () async {
    repository.failure = const CacheFailure(message: 'boom');

    await cubit.load();

    expect(cubit.state, isA<MaktabaHomeError>());
    expect((cubit.state as MaktabaHomeError).message, 'boom');
  });

  test('load surfaces the recent books in the loaded state', () async {
    repository.recentBooks = <BookEntity>[
      testMaktabaBook(id: 'b1', title: 'كتاب'),
    ];

    await cubit.load();

    final loaded = cubit.state as MaktabaHomeLoaded;
    expect(loaded.recentBooks, hasLength(1));
    expect(loaded.recentBooks.first.id, 'b1');
  });

  test(
    'a recent-books failure keeps the home loaded with an empty row',
    () async {
      repository.recentFails = true;

      await cubit.load();

      final loaded = cubit.state as MaktabaHomeLoaded;
      expect(loaded.recentBooks, isEmpty);
      expect(loaded.categories, isEmpty);
    },
  );

  test('load hides the total card when it was removed before', () async {
    repository.settings = const MaktabaSettingsEntity(hideHomeTotal: true);

    await cubit.load();

    final loaded = cubit.state as MaktabaHomeLoaded;
    expect(loaded.showTotalCard, isFalse);
  });

  test('hideTotalCard removes the card and saves the choice', () async {
    await cubit.load();
    expect((cubit.state as MaktabaHomeLoaded).showTotalCard, isTrue);

    final hidden = await cubit.hideTotalCard();

    expect(hidden, isTrue);
    expect((cubit.state as MaktabaHomeLoaded).showTotalCard, isFalse);
    expect(repository.settings.hideHomeTotal, isTrue);
  });

  test('hideTotalCard keeps the card when the save fails', () async {
    repository.settingsWriteFails = true;
    await cubit.load();

    final hidden = await cubit.hideTotalCard();

    expect(hidden, isFalse);
    expect((cubit.state as MaktabaHomeLoaded).showTotalCard, isTrue);
    expect(repository.settings.hideHomeTotal, isFalse);
  });

  test('hideTotalCard does nothing once the card is gone', () async {
    repository.settings = const MaktabaSettingsEntity(hideHomeTotal: true);
    await cubit.load();

    final hidden = await cubit.hideTotalCard();

    expect(hidden, isTrue);
  });

  test('reloading a loaded home does not flash a loading state', () async {
    await cubit.load();

    final emissions = <MaktabaHomeState>[];
    final subscription = cubit.stream.listen(emissions.add);
    await cubit.load();
    // Broadcast streams deliver asynchronously; let pending events arrive.
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    expect(emissions.whereType<MaktabaHomeLoading>(), isEmpty);
    expect(emissions, hasLength(1));
    expect(emissions.single, isA<MaktabaHomeLoaded>());
  });

  test('load after close does not emit', () async {
    await cubit.close();
    await cubit.load();
    expect(cubit.state, isA<MaktabaHomeInitial>());
  });
}
