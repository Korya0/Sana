import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_quran_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_tafsir_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_settled_emit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_loaded_builder.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_position.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';

class MaktabaTafsirCubit extends Cubit<MaktabaTafsirState>
    with
        DelayedLoadingMixin<MaktabaTafsirState>,
        MaktabaSettledEmitMixin<MaktabaTafsirState>,
        MaktabaTafsirPositionMixin {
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

  @override
  String? get slug => _slug;

  @override
  int? get surah => _surah;

  @override
  SaveMaktabaReadingPositionUseCase get saveReadingPositionUseCase =>
      _saveReadingPositionUseCase;

  // Loads the ayahs and the tafsir of one surah. When both are already in
  // memory, the surah is shown synchronously, so re-opening it never flashes
  // a skeleton.
  @override
  Future<void> load(String slug, int surah) async {
    _slug = slug;
    _surah = surah;

    final ayahsSnapshot = _getQuranSurahUseCase.snapshot(surah);
    final tafsirSnapshot = _getTafsirSurahUseCase.snapshot(slug, surah);
    if (ayahsSnapshot != null && tafsirSnapshot != null) {
      emitSettled(
        buildMaktabaTafsirLoaded(
          surah: surah,
          ayahs: ayahsSnapshot,
          tafsir: tafsirSnapshot,
          position: _getReadingPositionUseCase.snapshot('tafsir:$slug'),
        ),
      );
      return;
    }

    scheduleLoading(MaktabaTafsirLoading());

    final quranResult = await _getQuranSurahUseCase(surah);
    if (isClosed) return;
    switch (quranResult) {
      case FailureResult(:final failure):
        emitSettled(MaktabaTafsirError(failure.message));
        return;
      case Success(data: final ayahs):
        final tafsirResult = await _getTafsirSurahUseCase(slug, surah);
        if (isClosed) return;
        switch (tafsirResult) {
          case FailureResult(:final failure):
            emitSettled(MaktabaTafsirError(failure.message));
          case Success(data: final tafsir):
            final position = await fetchMaktabaTafsirPosition(
              _getReadingPositionUseCase,
              slug,
            );
            if (isClosed) return;
            emitSettled(
              buildMaktabaTafsirLoaded(
                surah: surah,
                ayahs: ayahs,
                tafsir: tafsir,
                position: position,
              ),
            );
        }
    }
  }
}
