import 'package:sana/features/maktaba/domain/entities/book_entity.dart';

abstract interface class MaktabaCatalogDataSource {
  // Loads and parses the bundled OpenITI catalog
  Future<List<BookEntity>> loadCatalog();
}
