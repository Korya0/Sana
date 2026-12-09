/// Source metadata for the open tafsir API.
class MaktabaTafsirSource {
  const MaktabaTafsirSource({required this.slug, required this.title});

  final String slug;
  final String title;

  // Stable id used by the books list and routes
  String get id => 'tafsir-$slug';
}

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
