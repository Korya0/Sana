import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

mixin MaktabaReaderPositionMixin on Cubit<MaktabaReaderState> {
  BookEntity? get book;
  String? get section;
  int? get hadithSection;
  GetMaktabaReadingPositionUseCase get getReadingPositionUseCase;
  SaveMaktabaReadingPositionUseCase get saveReadingPositionUseCase;

  // Saved reading position of a book, or null when it was never opened;
  // a storage failure simply means "start from the top".
  Future<MaktabaReadingPositionEntity?> fetchPosition(String key) async {
    final result = await getReadingPositionUseCase(key);
    return switch (result) {
      Success(data: final position) => position,
      FailureResult() => null,
    };
  }

  // Persists where the user stopped in the current section; best effort, so
  // a storage failure never interrupts reading.
  Future<void> savePosition(double offset) async {
    final currentBook = book;
    if (currentBook == null) return;
    final position = switch (state) {
      MaktabaReaderOpenitiLoaded() => MaktabaReadingPositionEntity(
        section: section,
        offset: offset,
      ),
      MaktabaReaderHadithLoaded() => MaktabaReadingPositionEntity(
        sectionNumber: hadithSection,
        offset: offset,
      ),
      _ => null,
    };
    if (position == null) return;
    await saveReadingPositionUseCase(currentBook.readingPositionKey, position);
  }
}
