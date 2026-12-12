/// Library categories in display order; the key is the catalog's own tag.
enum MaktabaCategory {
  tafsir('tafsir'),
  hadith('hadith'),
  fiqh('fiqh'),
  aqeedah('aqeedah'),
  seerah('seerah'),
  tarajim('tarajim'),
  history('history'),
  language('language'),
  adab('adab'),
  akhlaq('akhlaq'),
  turath('turath');

  const MaktabaCategory(this.key);

  final String key;

  static final Map<String, MaktabaCategory> _byKey = {
    for (final category in values) category.key: category,
  };

  // Resolves a stored category key
  static MaktabaCategory? fromKey(String key) => _byKey[key];
}
