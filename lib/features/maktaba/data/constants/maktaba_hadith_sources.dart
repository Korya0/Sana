/// Source metadata for the open hadith API.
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
