import 'package:sana/features/maktaba/data/constants/maktaba_sources.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';

// Maps an open hadith source to a book
BookEntity hadithSourceBook(MaktabaHadithSource source) => BookEntity(
  id: source.edition,
  title: source.title,
  author: source.author,
  categoryKey: 'hadith',
  kind: BookKind.hadith,
  reference: source.edition,
  source: 'fawazahmed0/hadith-api',
  license: 'مفتوح المصدر (Unlicense)',
  normalized: normalizeMaktabaText('${source.title} ${source.author}'),
);

// Maps an open tafsir source to a book
BookEntity tafsirSourceBook(MaktabaTafsirSource source) => BookEntity(
  id: source.id,
  title: source.title,
  author: '',
  categoryKey: 'tafsir',
  kind: BookKind.tafsir,
  reference: source.slug,
  source: 'spa5k/tafsir_api',
  license: 'مفتوح المصدر (MIT)',
  normalized: normalizeMaktabaText(source.title),
);
