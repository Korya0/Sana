import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_contents_tree.dart';

sealed class MaktabaBookDetailsState {
  const MaktabaBookDetailsState();
}

class MaktabaBookDetailsLoading extends MaktabaBookDetailsState {
  const MaktabaBookDetailsLoading();
}

class MaktabaBookDetailsLoaded extends MaktabaBookDetailsState {
  const MaktabaBookDetailsLoaded({
    required this.book,
    required this.groups,
    this.activeKey,
  });

  final BookEntity book;

  /// Contents tree: sections holding their chapters.
  final List<MaktabaContentsGroup> groups;

  /// Key of the chapter the reader is inside, or null.
  final String? activeKey;

  bool get hasContents => groups.any((group) => group.chapters.isNotEmpty);
}

class MaktabaBookDetailsError extends MaktabaBookDetailsState {
  const MaktabaBookDetailsError(this.message);

  final String message;
}
