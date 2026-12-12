import 'package:sana/features/maktaba/domain/entities/book_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';

class ParsedBookEntity {
  const ParsedBookEntity({
    required this.passages,
    required this.sections,
  });

  final List<PassageEntity> passages;
  final List<BookSectionEntity> sections;
}
