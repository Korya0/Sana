import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/entities/tafsir_ayah_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';

// Builds the loaded state of one surah from its ayahs and tafsir.
MaktabaTafsirLoaded buildMaktabaTafsirLoaded({
  required int surah,
  required List<PassageEntity> ayahs,
  required Map<int, String> tafsir,
  MaktabaReadingPositionEntity? position,
}) => MaktabaTafsirLoaded(
  surahNumber: surah,
  restoreOffset: position != null && position.surah == surah
      ? position.offset
      : 0,
  ayahs: <TafsirAyahEntity>[
    for (var index = 0; index < ayahs.length; index++)
      TafsirAyahEntity(
        number:
            int.tryParse(ayahs[index].reference.split(':').last) ?? index + 1,
        text: ayahs[index].text,
        tafsir: tafsir[index + 1] ?? '',
      ),
  ],
);

// Saved scroll position of a tafsir, or null when it was never opened
Future<MaktabaReadingPositionEntity?> fetchMaktabaTafsirPosition(
  GetMaktabaReadingPositionUseCase useCase,
  String slug,
) async {
  final result = await useCase('tafsir:$slug');
  return switch (result) {
    Success(data: final position) => position,
    FailureResult() => null,
  };
}
