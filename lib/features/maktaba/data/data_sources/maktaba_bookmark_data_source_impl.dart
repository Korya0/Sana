import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_bookmark_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';

class MaktabaBookmarkDataSourceImpl implements MaktabaBookmarkDataSource {
  const MaktabaBookmarkDataSourceImpl(this._store);

  final AppKeyValueStore _store;

  @override
  List<MaktabaBookmarkEntity> read() {
    // A malformed or half-written entry is dropped instead of failing the
    // whole sheet: one bad row must never hide the other bookmarks.
    final raw = _store.read<List<dynamic>>(AppStorageKeys.maktabaBookmarks);
    if (raw == null) return <MaktabaBookmarkEntity>[];
    final bookmarks = <MaktabaBookmarkEntity>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final bookId = entry['bookId'];
      final bookTitle = entry['bookTitle'];
      final pageNumber = entry['pageNumber'];
      final offset = entry['offset'];
      if (bookId is! String || pageNumber is! int || offset is! num) continue;
      bookmarks.add(
        MaktabaBookmarkEntity(
          bookId: bookId,
          bookTitle: bookTitle is String ? bookTitle : '',
          pageNumber: pageNumber,
          offset: offset.toDouble(),
          section: entry['section'] is String
              ? entry['section'] as String
              : null,
          sectionNumber: entry['sectionNumber'] is int
              ? entry['sectionNumber'] as int
              : null,
        ),
      );
    }
    return bookmarks;
  }

  @override
  Future<void> write(List<MaktabaBookmarkEntity> bookmarks) => _store.write(
    AppStorageKeys.maktabaBookmarks,
    <Map<String, Object?>>[
      for (final bookmark in bookmarks)
        <String, Object?>{
          'bookId': bookmark.bookId,
          'bookTitle': bookmark.bookTitle,
          'pageNumber': bookmark.pageNumber,
          'offset': bookmark.offset,
          'section': bookmark.section,
          'sectionNumber': bookmark.sectionNumber,
        },
    ],
  );
}
