import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source.dart';
import 'package:sana/features/maktaba/data/parsers/maktaba_parsers.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';

class MaktabaCatalogDataSourceImpl implements MaktabaCatalogDataSource {
  const MaktabaCatalogDataSourceImpl({AssetBundle? bundle}) : _bundle = bundle;

  final AssetBundle? _bundle;

  @override
  Future<List<BookEntity>> loadCatalog() async {
    final text = await (_bundle ?? rootBundle).loadString(
      MaktabaConstants.catalogAsset,
    );
    return compute(parseMaktabaCatalog, text);
  }
}
