import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_book_info_sheet.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_section_sheet.dart';

// Shows the book info sheet.
Future<void> openMaktabaBookInfo(BuildContext context, BookEntity book) =>
    AppBottomSheet.show<void>(
      context: context,
      child: MaktabaBookInfoSheet(book: book),
    );

// Shows the chapter or hadith section picker and applies the selection.
Future<void> openMaktabaReaderSections(
  BuildContext context,
  MaktabaReaderState state,
) async {
  final cubit = context.read<MaktabaReaderCubit>();
  switch (state) {
    case MaktabaReaderOpenitiLoaded(:final content, :final section):
      final entries = <MaktabaSectionEntry>[
        const MaktabaSectionEntry(title: AppStrings.maktabaSectionAll),
        for (final chapter in content.sections)
          if (chapter.name.isNotEmpty)
            MaktabaSectionEntry(title: chapter.name, name: chapter.name),
      ];
      final selected = await AppBottomSheet.show<MaktabaSectionEntry>(
        context: context,
        child: MaktabaSectionSheet(entries: entries, selectedName: section),
      );
      if (selected == null || !context.mounted) return;
      cubit.selectSection(selected.name);
    case MaktabaReaderHadithLoaded(:final sections, :final sectionNumber):
      final entries = <MaktabaSectionEntry>[
        for (final item in sections)
          MaktabaSectionEntry(
            title: item.title.isEmpty ? '${item.number}' : item.title,
            number: item.number,
            isLatin: RegExp(r'[A-Za-z]').hasMatch(item.title),
          ),
      ];
      final selected = await AppBottomSheet.show<MaktabaSectionEntry>(
        context: context,
        child: MaktabaSectionSheet(
          entries: entries,
          selectedNumber: sectionNumber,
          description: AppStrings.maktabaSectionsSheetSubtitle,
        ),
      );
      final number = selected?.number;
      if (number == null || !context.mounted) return;
      await cubit.selectHadithSection(number);
    default:
      return;
  }
}
