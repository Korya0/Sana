import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';

mixin MaktabaTafsirPositionMixin on Cubit<MaktabaTafsirState> {
  String? get slug;
  int? get surah;
  SaveMaktabaReadingPositionUseCase get saveReadingPositionUseCase;

  // Implemented by the cubit.
  Future<void> load(String slug, int surah);

  // Stores where the user stopped in the current surah; best effort, so a
  // storage failure never interrupts reading.
  Future<void> savePosition(double offset) async {
    final currentSlug = slug;
    final currentSurah = surah;
    if (currentSlug == null || currentSurah == null) return;
    if (state is! MaktabaTafsirLoaded) return;
    await saveReadingPositionUseCase(
      'tafsir:$currentSlug',
      MaktabaReadingPositionEntity(surah: currentSurah, offset: offset),
    );
  }

  // Retries the failed download
  Future<void> retry() async {
    final currentSlug = slug;
    final currentSurah = surah;
    if (currentSlug == null || currentSurah == null) return;
    await load(currentSlug, currentSurah);
  }
}
