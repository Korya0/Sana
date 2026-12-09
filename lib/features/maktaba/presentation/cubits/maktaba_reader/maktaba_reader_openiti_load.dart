import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

mixin MaktabaReaderOpenitiLoadMixin
    on Cubit<MaktabaReaderState>, DelayedLoadingMixin<MaktabaReaderState> {
  BookEntity? get book;
  ParsedBookEntity? get content;
  set content(ParsedBookEntity? value);
  String? get section;
  set section(String? value);
  String get query;
  set query(String value);
  GetMaktabaBookContentUseCase get getBookContentUseCase;

  // Implemented by the position mixin.
  Future<MaktabaReadingPositionEntity?> fetchPosition(String key);
  void emitSettled(MaktabaReaderState next);

  // Loads the full OpenITI text
  Future<void> loadOpeniti(BookEntity book) async {
    scheduleLoading(MaktabaReaderLoading(title: book.title));
    final result = await getBookContentUseCase(book);
    if (isClosed) return;
    switch (result) {
      case Success(data: final loaded):
        content = loaded;
        query = '';
        final position = await fetchPosition(book.readingPositionKey);
        if (isClosed) return;
        // Only resume into a chapter that still exists in the text.
        final savedSection = position?.section;
        section =
            savedSection != null &&
                loaded.sections.any((item) => item.name == savedSection)
            ? savedSection
            : null;
        emitOpeniti(restoreOffset: position?.offset ?? 0);
      case FailureResult(:final failure):
        emitSettled(MaktabaReaderError(failure.message));
    }
  }

  // Rebuilds the visible OpenITI passages
  void emitOpeniti({double restoreOffset = 0}) {
    final currentBook = book;
    final currentContent = content;
    if (currentBook == null || currentContent == null) return;

    var passages = currentContent.passages;
    final currentSection = section;
    if (currentSection != null) {
      passages = passages
          .where((item) => item.section == currentSection)
          .toList();
    }
    if (query.trim().isNotEmpty) {
      final tokens = maktabaSearchTokens(query);
      passages = passages
          .where((item) => matchesAllMaktabaTokens(item.normalized, tokens))
          .take(MaktabaConstants.passageSearchLimit)
          .toList();
    }
    if (isClosed) return;
    emitSettled(
      MaktabaReaderOpenitiLoaded(
        book: currentBook,
        content: currentContent,
        section: currentSection,
        query: query,
        passages: passages,
        restoreOffset: restoreOffset,
      ),
    );
  }
}
