import 'package:flutter/foundation.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/parsers/maktaba_parsers.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';

mixin MaktabaRepositoryContentMixin {
  Map<String, ParsedBookEntity> get parsedBooks;
  Map<String, Future<Result<ParsedBookEntity>>> get contentFutures;

  // Implemented by the files mixin.
  Future<String> loadText(String url, {required bool persist});
  Result<T> downloadFailure<T>(
    String message,
    Object error,
    StackTrace stackTrace,
  );

  // Reads and parses a full OpenITI book: the saved text when it exists,
  // otherwise a fresh online fetch that is not stored on the device
  Future<Result<ParsedBookEntity>> getBookContent(BookEntity book) {
    final cached = parsedBooks[book.id];
    if (cached != null) return Future.value(Result.success(cached));

    // A details page prefetch and the reader can ask at the same time; both
    // await one parse instead of decoding the same book twice.
    final pending = contentFutures[book.id];
    if (pending != null) return pending;
    final future = loadBookContent(book);
    contentFutures[book.id] = future;
    return future.whenComplete(() => contentFutures.remove(book.id));
  }

  Future<Result<ParsedBookEntity>> loadBookContent(BookEntity book) async {
    try {
      if (book.kind != BookKind.openiti) {
        return const Result.failure(
          GeneralFailure(message: AppStrings.maktabaNoContent),
        );
      }
      final text = await loadText(
        MaktabaConstants.openitiUrl(book.reference),
        persist: false,
      );
      final parsed = await compute(parseMaktabaOpeniti, text);
      parsedBooks[book.id] = parsed;
      return Result.success(parsed);
    } on Object catch (error, stackTrace) {
      return downloadFailure(
        'MaktabaRepository: getBookContent failed for ${book.id}',
        error,
        stackTrace,
      );
    }
  }

  // Parsed content already in memory, so a returning reader can render its
  // first frame without an async read.
  ParsedBookEntity? bookContentSnapshot(BookEntity book) =>
      parsedBooks[book.id];
}
