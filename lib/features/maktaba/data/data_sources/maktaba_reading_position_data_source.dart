import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';

// Stores the reading position of one book, keyed by book id (or tafsir slug)
abstract interface class MaktabaReadingPositionDataSource {
  // Reads the stored position, or null when the book was never opened
  MaktabaReadingPositionEntity? read(String key);

  // Persists the position of one book
  Future<void> write(String key, MaktabaReadingPositionEntity position);
}
