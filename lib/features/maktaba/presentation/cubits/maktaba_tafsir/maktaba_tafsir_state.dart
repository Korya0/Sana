import 'package:sana/features/maktaba/domain/entities/tafsir_ayah_entity.dart';

sealed class MaktabaTafsirState {
  // Creates state
  const MaktabaTafsirState();
}

class MaktabaTafsirInitial extends MaktabaTafsirState {}

class MaktabaTafsirLoading extends MaktabaTafsirState {}

class MaktabaTafsirLoaded extends MaktabaTafsirState {
  // Creates state
  const MaktabaTafsirLoaded({
    required this.surahNumber,
    required this.ayahs,
    this.restoreOffset = 0,
  });

  final int surahNumber;
  final List<TafsirAyahEntity> ayahs;

  /// Scroll offset to restore once, right after the first frame.
  final double restoreOffset;
}

class MaktabaTafsirError extends MaktabaTafsirState {
  // Creates state
  const MaktabaTafsirError(this.message);

  final String message;
}
