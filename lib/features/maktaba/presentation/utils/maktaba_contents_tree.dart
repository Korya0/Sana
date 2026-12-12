import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';

/// One expandable group of the contents tree.
class MaktabaContentsGroup {
  MaktabaContentsGroup({
    required this.title,
    required this.chapters,
    this.activeKey,
  });

  final String title;
  final List<MaktabaReaderChapter> chapters;

  /// Key of the chapter the reader is inside, or null.
  final String? activeKey;

  String get key => title;

  bool get hasActive =>
      activeKey != null && chapters.any((chapter) => chapter.key == activeKey);
}

/// Builds the two-level tree the details sheet shows.
///
/// OpenITI texts mark their headings with «كتاب» and «باب»; a «كتاب» opens a
/// section and the «باب» rows under it are its chapters. Texts without that
/// shape, and hadith collections, get one section named after the book so the
/// tree always has a level to expand.
List<MaktabaContentsGroup> maktabaContentsTree(
  List<MaktabaReaderChapter> chapters, {
  required String bookTitle,
  String? activeKey,
}) {
  final groups = <MaktabaContentsGroup>[];
  final loose = <MaktabaReaderChapter>[];

  for (final chapter in chapters) {
    if (chapter.title.startsWith(AppStrings.maktabaContentsSectionPrefix)) {
      groups.add(MaktabaContentsGroup(title: chapter.title, chapters: []));
      continue;
    }
    if (groups.isEmpty) {
      loose.add(chapter);
      continue;
    }
    groups.last.chapters.add(chapter);
  }

  if (loose.isNotEmpty) {
    groups.insert(
      0,
      MaktabaContentsGroup(
        title: AppStrings.maktabaContentsLooseTitle,
        chapters: loose,
      ),
    );
  }
  if (groups.isEmpty) {
    groups.add(
      MaktabaContentsGroup(title: bookTitle, chapters: chapters),
    );
  }
  final resolved = groups
      .map(
        (group) => MaktabaContentsGroup(
          title: group.title,
          chapters: group.chapters,
          activeKey: activeKey,
        ),
      )
      .toList();
  return resolved;
}
