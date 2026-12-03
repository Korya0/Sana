import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/entities/tafsir_ayah_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_quran_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_tafsir_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';

class MaktabaTafsirCubit extends Cubit<MaktabaTafsirState>
    with DelayedLoadingMixin<MaktabaTafsirState> {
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

  // Loads the ayahs and the tafsir of one surah. When both are already in
  // memory, the surah is shown synchronously, so re-opening it never flashes
  // a skeleton.
  Future<void> load(String slug, int surah) async {
    _slug = slug;
    _surah = surah;

    final ayahsSnapshot = _getQuranSurahUseCase.snapshot(surah);
    final tafsirSnapshot = _getTafsirSurahUseCase.snapshot(slug, surah);
    if (ayahsSnapshot != null && tafsirSnapshot != null) {
      _emitLoaded(
        surah,
        ayahsSnapshot,
        tafsirSnapshot,
        _getReadingPositionUseCase.snapshot('tafsir:$slug'),
      );
      return;
    }

    scheduleLoading(MaktabaTafsirLoading());

    final quranResult = await _getQuranSurahUseCase(surah);
    if (isClosed) return;
    switch (quranResult) {
      case FailureResult(:final failure):
        _emit(MaktabaTafsirError(failure.message));
        return;
      case Success(data: final ayahs):
        final tafsirResult = await _getTafsirSurahUseCase(slug, surah);
        if (isClosed) return;
        switch (tafsirResult) {
          case FailureResult(:final failure):
            _emit(MaktabaTafsirError(failure.message));
          case Success(data: final tafsir):
            final position = await _position(slug);
            if (isClosed) return;
            _emitLoaded(surah, ayahs, tafsir, position);
        }
    }
  }

  // Builds the merged ayah list and restores this surah's saved offset
  void _emitLoaded(
    int surah,
    List<PassageEntity> ayahs,
    Map<int, String> tafsir,
    MaktabaReadingPositionEntity? position,
  ) {
    _emit(
      MaktabaTafsirLoaded(
        surahNumber: surah,
        restoreOffset: position != null && position.surah == surah
            ? position.offset
            : 0,
        ayahs: <TafsirAyahEntity>[
          for (var index = 0; index < ayahs.length; index++)
            TafsirAyahEntity(
              number:
                  int.tryParse(ayahs[index].reference.split(':').last) ??
                  index + 1,
              text: ayahs[index].text,
              tafsir: tafsir[index + 1] ?? '',
            ),
        ],
      ),
    );
  }

  // Saved scroll position of a tafsir, or null when it was never opened
  Future<MaktabaReadingPositionEntity?> _position(String slug) async {
    final result = await _getReadingPositionUseCase('tafsir:$slug');
    return switch (result) {
      Success(data: final position) => position,
      FailureResult() => null,
    };
  }

  // Emits a settled state and drops any pending loading timer.
  void _emit(MaktabaTafsirState next) {
    cancelLoading();
    if (!isClosed) emit(next);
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
