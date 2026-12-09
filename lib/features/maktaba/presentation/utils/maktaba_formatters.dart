import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';

// Size label in kilobytes or megabytes
String maktabaSizeLabel(int kb) {
  if (kb <= 0) return '';
  if (kb < 1024) return AppStrings.maktabaSizeKb(kb);
  return AppStrings.maktabaSizeMb((kb / 1024).toStringAsFixed(1));
}

// Death year when present, otherwise the file size
String maktabaCoverMetadata(BookEntity book) {
  if (book.authorDeathYear > 0) {
    return AppStrings.maktabaAuthorDeath(book.authorDeathYear);
  }
  return maktabaSizeLabel(book.sizeKb);
}

// Author, death year and size, joined for a book row
String maktabaBookSubtitle(BookEntity book, {bool includeCategory = false}) {
  final parts = <String>[
    if (includeCategory) maktabaCategoryTitle(book.categoryKey),
    if (book.author.isNotEmpty) book.author,
    if (book.authorDeathYear > 0)
      AppStrings.maktabaAuthorDeath(book.authorDeathYear),
    if (book.sizeKb > 0) maktabaSizeLabel(book.sizeKb),
  ];
  return parts.join(' · ');
}
