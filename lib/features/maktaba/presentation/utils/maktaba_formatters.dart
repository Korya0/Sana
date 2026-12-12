import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';

// Author and death year, joined for a book row
String maktabaBookAuthorLine(BookEntity book) => <String>[
  if (book.author.isNotEmpty) book.author,
  if (book.authorDeathYear > 0)
    AppStrings.maktabaAuthorDeath(book.authorDeathYear),
].join(' · ');

// Share of a book already read, as a whole percentage
int maktabaProgressPercent(double progress) =>
    (progress.clamp(0, 1) * AppConstants.maktabaProgressPercentScale).round();
