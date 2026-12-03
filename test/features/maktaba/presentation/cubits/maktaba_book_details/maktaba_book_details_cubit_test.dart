import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/delete_maktaba_book_download_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/download_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/is_maktaba_book_downloaded_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_state.dart';

import '../../../helpers/fake_maktaba_repository.dart';

void main() {
  late FakeMaktabaRepository repository;
  late MaktabaBookDetailsCubit cubit;

  setUp(() {
    repository = FakeMaktabaRepository();
    cubit = MaktabaBookDetailsCubit(
      FindMaktabaBookUseCase(repository),
      IsMaktabaBookDownloadedUseCase(repository),
      DownloadMaktabaBookUseCase(repository),
      DeleteMaktabaBookDownloadUseCase(repository),
      GetMaktabaReadingPositionUseCase(repository),
      GetMaktabaBookContentUseCase(repository),
    );
  });

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test('starts loaded synchronously from local snapshots', () async {
    repository
      ..snapshotBook = testMaktabaBook(id: 'b', title: 'باب')
      ..downloadedIds.add('b')
      ..positions['b'] = const MaktabaReadingPositionEntity(
        section: 'باب',
        offset: 120,
      );

    // The state is complete before the first await resolves.
    final loading = cubit.load('b');

    final state = cubit.state;
    expect(state, isA<MaktabaBookDetailsLoaded>());
    final loaded = state as MaktabaBookDetailsLoaded;
    expect(loaded.book.title, 'باب');
    expect(loaded.isDownloaded, isTrue);
    expect(loaded.hasReadingPosition, isTrue);

    await loading;
  });

  test('falls back to the async lookup when the index is cold', () async {
    repository.book = testMaktabaBook(id: 'b', title: 'باب');

    await cubit.load('b');

    expect(cubit.state, isA<MaktabaBookDetailsLoaded>());
    expect((cubit.state as MaktabaBookDetailsLoaded).book.id, 'b');
  });
}
