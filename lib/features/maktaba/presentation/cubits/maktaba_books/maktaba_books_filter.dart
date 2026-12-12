/// What the books screen is showing: the books the user started, the whole
/// catalog, or one category. One selection at a time.
enum MaktabaBooksScope { started, all, category }

class MaktabaBooksFilter {
  const MaktabaBooksFilter(this.scope, {this.categoryKey});

  const MaktabaBooksFilter.started() : this(MaktabaBooksScope.started);

  const MaktabaBooksFilter.all() : this(MaktabaBooksScope.all);

  const MaktabaBooksFilter.category(String key)
    : this(MaktabaBooksScope.category, categoryKey: key);

  final MaktabaBooksScope scope;

  /// Category key of a category filter, otherwise null.
  final String? categoryKey;

  /// Stable identity of the filter, used for chip selection and keys.
  String get key => categoryKey ?? scope.name;

  bool get isStarted => scope == MaktabaBooksScope.started;

  @override
  bool operator ==(Object other) =>
      other is MaktabaBooksFilter &&
      other.scope == scope &&
      other.categoryKey == categoryKey;

  @override
  int get hashCode => Object.hash(scope, categoryKey);
}
