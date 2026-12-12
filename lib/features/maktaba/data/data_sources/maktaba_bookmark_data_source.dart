import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';

/// Stores the pages the user marked, in the order they were marked.
abstract interface class MaktabaBookmarkDataSource {
  // Reads every stored bookmark
  List<MaktabaBookmarkEntity> read();

  // Persists the whole bookmark list
  Future<void> write(List<MaktabaBookmarkEntity> bookmarks);
}
