/// Source metadata for the open hadith and tafsir APIs. Titles are content,
/// not UI chrome, so they stay beside the source definitions.
class MaktabaHadithSource {
  const MaktabaHadithSource({
    required this.edition,
    required this.title,
    required this.author,
  });

  final String edition;
  final String title;
  final String author;
}

class MaktabaTafsirSource {
  const MaktabaTafsirSource({required this.slug, required this.title});

  final String slug;
  final String title;

  // Stable id used by the books list and routes
  String get id => 'tafsir-$slug';
}

const List<MaktabaHadithSource> maktabaHadithSources = <MaktabaHadithSource>[
  MaktabaHadithSource(
    edition: 'ara-bukhari',
    title: 'صحيح البخاري',
    author: 'البخاري',
  ),
  MaktabaHadithSource(
    edition: 'ara-muslim',
    title: 'صحيح مسلم',
    author: 'مسلم',
  ),
  MaktabaHadithSource(
    edition: 'ara-abudawud',
    title: 'سنن أبي داود',
    author: 'أبو داود',
  ),
  MaktabaHadithSource(
    edition: 'ara-tirmidhi',
    title: 'جامع الترمذي',
    author: 'الترمذي',
  ),
  MaktabaHadithSource(
    edition: 'ara-nasai',
    title: 'سنن النسائي',
    author: 'النسائي',
  ),
  MaktabaHadithSource(
    edition: 'ara-ibnmajah',
    title: 'سنن ابن ماجه',
    author: 'ابن ماجه',
  ),
  MaktabaHadithSource(
    edition: 'ara-malik',
    title: 'موطأ مالك',
    author: 'مالك بن أنس',
  ),
  MaktabaHadithSource(
    edition: 'ara-nawawi',
    title: 'الأربعون النووية',
    author: 'النووي',
  ),
  MaktabaHadithSource(
    edition: 'ara-qudsi',
    title: 'الأحاديث القدسية',
    author: '',
  ),
];

const List<MaktabaTafsirSource> maktabaTafsirSources = <MaktabaTafsirSource>[
  MaktabaTafsirSource(
    slug: 'ar-tafsir-muyassar',
    title: 'التفسير الميسر',
  ),
  MaktabaTafsirSource(
    slug: 'ar-tafsir-al-jalalayn',
    title: 'تفسير الجلالين',
  ),
  MaktabaTafsirSource(
    slug: 'ar-tafsir-ibn-kathir',
    title: 'تفسير ابن كثير',
  ),
  MaktabaTafsirSource(
    slug: 'ar-tafsir-as-saadi',
    title: 'تفسير السعدي',
  ),
  MaktabaTafsirSource(
    slug: 'ar-tafsir-al-tabari',
    title: 'تفسير الطبري',
  ),
  MaktabaTafsirSource(
    slug: 'ar-tafseer-al-qurtubi',
    title: 'تفسير القرطبي',
  ),
  MaktabaTafsirSource(
    slug: 'ar-tafsir-al-baghawi',
    title: 'تفسير البغوي',
  ),
  MaktabaTafsirSource(
    slug: 'ar-tafsir-al-wasit',
    title: 'التفسير الوسيط',
  ),
];

/// Display order of the library categories.
const List<String> maktabaCategoryOrder = <String>[
  'tafsir',
  'hadith',
  'fiqh',
  'aqeedah',
  'seerah',
  'tarajim',
  'history',
  'language',
  'adab',
  'akhlaq',
  'turath',
];
