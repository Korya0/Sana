import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/tafsir_ayah_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_quran_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_tafsir_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';

class MaktabaTafsirCubit extends Cubit<MaktabaTafsirState> {
  // Creates cubit
  MaktabaTafsirCubit(
    this._getQuranSurahUseCase,
    this._getTafsirSurahUseCase,
    this._getReadingPositionUseCase,
    this._saveReadingPositionUseCase,
  ) : super(MaktabaTafsirInitial());

  final GetMaktabaQuranSurahUseCase _getQuranSurahUseCase;
  final GetMaktabaTafsirSurahUseCase _getTafsirSurahUseCase;
  final GetMaktabaReadingPositionUseCase _getReadingPositionUseCase;
  final SaveMaktabaReadingPositionUseCase _saveReadingPositionUseCase;

  String? _slug;
  int? _surah;

  // Loads the ayahs and the tafsir of one surah
  Future<void> load(String slug, int surah) async {
    _slug = slug;
    _surah = surah;
    emit(MaktabaTafsirLoading());

    final quranResult = await _getQuranSurahUseCase(surah);
    if (isClosed) return;
    switch (quranResult) {
      case FailureResult(:final failure):
        emit(MaktabaTafsirError(failure.message));
        return;
      case Success(data: final ayahs):
        final tafsirResult = await _getTafsirSurahUseCase(slug, surah);
        if (isClosed) return;
        switch (tafsirResult) {
          case FailureResult(:final failure):
            emit(MaktabaTafsirError(failure.message));
          case Success(data: final tafsir):
            final restoreOffset = await _savedOffset(slug, surah);
            if (isClosed) return;
            emit(
              MaktabaTafsirLoaded(
                surahNumber: surah,
                restoreOffset: restoreOffset,
                ayahs: <TafsirAyahEntity>[
                  for (var index = 0; index < ayahs.length; index++)
                    TafsirAyahEntity(
                      number:
                          int.tryParse(
                            ayahs[index].reference.split(':').last,
                          ) ??
                          index + 1,
                      text: ayahs[index].text,
                      tafsir: tafsir[index + 1] ?? '',
                    ),
                ],
              ),
            );
        }
    }
  }

  // Stored scroll offset, but only when it belongs to this very surah
  Future<double> _savedOffset(String slug, int surah) async {
    final result = await _getReadingPositionUseCase('tafsir:$slug');
    return switch (result) {
      Success(data: final position) =>
        position != null && position.surah == surah ? position.offset : 0,
      FailureResult() => 0,
    };
  }

  // Stores where the user stopped in the current surah; best effort, so a
  // storage failure never interrupts reading.
  Future<void> savePosition(double offset) async {
    final slug = _slug;
    final surah = _surah;
    if (slug == null || surah == null) return;
    if (state is! MaktabaTafsirLoaded) return;
    await _saveReadingPositionUseCase(
      'tafsir:$slug',
      MaktabaReadingPositionEntity(surah: surah, offset: offset),
    );
  }

  // Retries the failed download
  Future<void> retry() async {
    final slug = _slug;
    final surah = _surah;
    if (slug == null || surah == null) return;
    await load(slug, surah);
  }
}
