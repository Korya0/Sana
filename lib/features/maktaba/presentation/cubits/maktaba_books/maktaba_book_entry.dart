import 'package:sana/features/maktaba/domain/entities/book_entity.dart';

/// A book as one row shows it: the book itself plus how much of it was read.
class MaktabaBookEntry {
  const MaktabaBookEntry({required this.book, this.progress = 0});

  final BookEntity book;

  /// Share of the book already read, from 0 to 1.
  final double progress;
}
