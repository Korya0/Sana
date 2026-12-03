import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_quran_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_tafsir_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_cubit.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_view.dart';

import '../../helpers/fake_maktaba_repository.dart';
import '../../../../helpers/scroll_assertions.dart';
import 'maktaba_view_harness.dart';

void main() {
  late FakeMaktabaRepository repository;

  setUp(() {
    repository = FakeMaktabaRepository()
      ..quran = <PassageEntity>[
        testMaktabaPassage(section: '1', reference: '1:1', text: 'بسم الله'),
        testMaktabaPassage(
          section: '1',
          reference: '1:2',
          text: 'الحمد لله رب العالمين',
        ),
      ]
      ..tafsir = <int, String>{1: 'تفسير الآية الأولى'};
    sl.registerFactory<MaktabaTafsirCubit>(
      () => MaktabaTafsirCubit(
        GetMaktabaQuranSurahUseCase(repository),
        GetMaktabaTafsirSurahUseCase(repository),
        GetMaktabaReadingPositionUseCase(repository),
        SaveMaktabaReadingPositionUseCase(repository),
      ),
    );
  });

  tearDown(() async => sl.reset());

  testWidgets('shows each ayah with its tafsir', (tester) async {
    await pumpMaktabaView(
      tester,
      const MaktabaTafsirView(slug: 'ar-tafsir-muyassar', surah: 1),
    );

    expect(
      find.text(AppStrings.maktabaSurahTitle(maktabaSurahNames.first)),
      findsOneWidget,
    );
    expect(find.text(AppStrings.maktabaAyahNumber(1)), findsOneWidget);
    expect(find.text('بسم الله'), findsOneWidget);
    expect(find.text('تفسير الآية الأولى'), findsOneWidget);
    expect(find.text(AppStrings.maktabaTafsirLabel), findsNWidgets(2));
    expectNoExtraScroll(tester, reason: 'tafsir must not scroll when it fits');
  });

  testWidgets('renders a cached surah without an async read', (tester) async {
    repository
      ..quranSnapshots[1] = repository.quran
      ..tafsirSnapshots['ar-tafsir-muyassar/1'] = repository.tafsir;

    await pumpMaktabaView(
      tester,
      const MaktabaTafsirView(slug: 'ar-tafsir-muyassar', surah: 1),
    );

    expect(find.text('بسم الله'), findsOneWidget);
    expect(find.text('تفسير الآية الأولى'), findsOneWidget);
    expect(repository.quranCalls, 0);
  });

  testWidgets('an ayah without tafsir shows the empty note', (tester) async {
    await pumpMaktabaView(
      tester,
      const MaktabaTafsirView(slug: 'ar-tafsir-muyassar', surah: 1),
    );

    expect(find.text(AppStrings.maktabaTafsirNoText), findsOneWidget);
  });

  testWidgets('reopens at the saved scroll offset', (tester) async {
    repository
      ..quran = <PassageEntity>[
        for (var index = 1; index <= 30; index++)
          testMaktabaPassage(
            section: '1',
            reference: '1:$index',
            text: 'آية رقم $index',
          ),
      ]
      ..tafsir = <int, String>{
        for (var index = 1; index <= 30; index++) index: 'تفسير $index',
      }
      ..positions['tafsir:ar-tafsir-muyassar'] =
          const MaktabaReadingPositionEntity(surah: 1, offset: 800);

    await pumpMaktabaView(
      tester,
      const MaktabaTafsirView(slug: 'ar-tafsir-muyassar', surah: 1),
    );
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.pixels, closeTo(800, 1));
  });

  testWidgets('a failure shows the message and retry', (tester) async {
    repository.failure = const NetworkFailure(message: 'tafsir down');
    await pumpMaktabaView(
      tester,
      const MaktabaTafsirView(slug: 'ar-tafsir-muyassar', surah: 1),
    );

    expect(find.text('tafsir down'), findsOneWidget);
    expect(find.text(AppStrings.tryAgain), findsOneWidget);
    expectNoExtraScroll(tester, reason: 'tafsir error state must not scroll');
  });
}
