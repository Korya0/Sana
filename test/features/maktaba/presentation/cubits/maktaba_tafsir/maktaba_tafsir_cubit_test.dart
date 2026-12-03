import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_quran_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_tafsir_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';

import '../../../helpers/fake_maktaba_repository.dart';

void main() {
  late FakeMaktabaRepository repository;
  late MaktabaTafsirCubit cubit;

  setUp(() {
    repository = FakeMaktabaRepository();
    cubit = MaktabaTafsirCubit(
      GetMaktabaQuranSurahUseCase(repository),
      GetMaktabaTafsirSurahUseCase(repository),
      GetMaktabaReadingPositionUseCase(repository),
      SaveMaktabaReadingPositionUseCase(repository),
    );
  });

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test('starts in the initial state', () {
    expect(cubit.state, isA<MaktabaTafsirInitial>());
  });

  test('load merges the ayahs with their tafsir', () async {
    repository
      ..quran = <dynamic>[
        testMaktabaPassage(section: '1', reference: '1:1', text: 'بسم الله'),
        testMaktabaPassage(section: '1', reference: '1:2', text: 'الحمد لله'),
      ].cast()
      ..tafsir = <int, String>{1: 'تفسير الأولى', 2: 'تفسير الثانية'};

    final states = expectLater(
      cubit.stream,
      emitsInOrder(<Matcher>[isA<MaktabaTafsirLoaded>()]),
    );

    await cubit.load('ar-tafsir-muyassar', 1);
    await states;

    final loaded = cubit.state as MaktabaTafsirLoaded;
    expect(loaded.surahNumber, 1);
    expect(loaded.ayahs, hasLength(2));
    expect(loaded.ayahs[0].number, 1);
    expect(loaded.ayahs[0].text, 'بسم الله');
    expect(loaded.ayahs[0].tafsir, 'تفسير الأولى');
    expect(loaded.ayahs[1].number, 2);
    expect(loaded.ayahs[1].tafsir, 'تفسير الثانية');
    expect(repository.quranCalls, 1);
  });

  test('restores a cached surah synchronously', () {
    repository
      ..quranSnapshots[1] = [
        testMaktabaPassage(section: '1', reference: '1:1', text: 'بسم الله'),
      ]
      ..tafsirSnapshots['slug/1'] = <int, String>{1: 'تفسير'}
      ..positions['tafsir:slug'] = const MaktabaReadingPositionEntity(
        surah: 1,
        offset: 88,
      );

    // No await: the merged surah must be ready for the very first frame.
    final loading = cubit.load('slug', 1);

    final state = cubit.state;
    expect(state, isA<MaktabaTafsirLoaded>());
    final loaded = state as MaktabaTafsirLoaded;
    expect(loaded.ayahs.single.text, 'بسم الله');
    expect(loaded.ayahs.single.tafsir, 'تفسير');
    expect(loaded.restoreOffset, 88);
    expect(repository.quranCalls, 0);

    return loading;
  });

  test('load leaves a missing tafsir entry empty', () async {
    repository
      ..quran = <dynamic>[
        testMaktabaPassage(section: '1', reference: '1:1', text: 'بسم الله'),
      ].cast()
      ..tafsir = <int, String>{};

    await cubit.load('slug', 1);

    expect((cubit.state as MaktabaTafsirLoaded).ayahs.single.tafsir, '');
  });

  test('load restores the offset of the saved surah only', () async {
    repository
      ..quran = <dynamic>[
        testMaktabaPassage(section: '1', reference: '1:1', text: 'بسم الله'),
      ].cast()
      ..tafsir = <int, String>{1: 'تفسير'}
      ..positions['tafsir:slug'] = const MaktabaReadingPositionEntity(
        surah: 2,
        offset: 75,
      );

    await cubit.load('slug', 2);

    expect((cubit.state as MaktabaTafsirLoaded).restoreOffset, 75);

    await cubit.load('slug', 1);

    expect((cubit.state as MaktabaTafsirLoaded).restoreOffset, 0);
  });

  test('savePosition keeps the slug and surah', () async {
    repository
      ..quran = <dynamic>[
        testMaktabaPassage(section: '1', reference: '1:1', text: 'بسم الله'),
      ].cast()
      ..tafsir = <int, String>{1: 'تفسير'};
    await cubit.load('slug', 1);

    await cubit.savePosition(120);

    expect(repository.positions['tafsir:slug']?.surah, 1);
    expect(repository.positions['tafsir:slug']?.offset, 120);
  });

  test(
    'load falls back to the index when the reference is unparsable',
    () async {
      repository
        ..quran = <dynamic>[
          testMaktabaPassage(section: '1', reference: 'bad', text: 'نص'),
        ].cast()
        ..tafsir = <int, String>{1: 'تفسير'};

      await cubit.load('slug', 1);

      final ayah = (cubit.state as MaktabaTafsirLoaded).ayahs.single;
      expect(ayah.number, 1);
      expect(ayah.tafsir, 'تفسير');
    },
  );

  test('load reports a Quran failure without fetching the tafsir', () async {
    repository.failure = const NetworkFailure(message: 'quran down');

    await cubit.load('slug', 1);

    expect(cubit.state, isA<MaktabaTafsirError>());
    expect((cubit.state as MaktabaTafsirError).message, 'quran down');
  });

  test('load reports a tafsir failure', () async {
    repository.quran = <dynamic>[
      testMaktabaPassage(section: '1', reference: '1:1', text: 'بسم الله'),
    ].cast();
    repository.tafsirFailure = const NetworkFailure(message: 'tafsir down');

    await cubit.load('slug', 1);

    expect(cubit.state, isA<MaktabaTafsirError>());
    expect((cubit.state as MaktabaTafsirError).message, 'tafsir down');
  });

  test('retry reloads the last slug and surah', () async {
    repository.quran = <dynamic>[
      testMaktabaPassage(section: '2', reference: '2:1', text: 'الم'),
    ].cast();
    repository.tafsir = <int, String>{1: 'تفسير'};

    await cubit.load('slug-a', 2);
    repository.quranCalls = 0;

    await cubit.retry();

    expect(repository.quranCalls, 1);
    expect((cubit.state as MaktabaTafsirLoaded).surahNumber, 2);
  });

  test('retry without a load is a no-op', () async {
    await cubit.retry();
    expect(cubit.state, isA<MaktabaTafsirInitial>());
  });
}
