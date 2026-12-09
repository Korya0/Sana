import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_document_cache.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';

mixin MaktabaReaderStateFields on State<MaktabaReaderContent> {
  bool searching = false;
  MaktabaReaderCubit? cubit;

  // Reader settings load once; failures keep the defaults.
  MaktabaSettingsEntity? settings;

  // Position is stored as an absolute character offset so it survives a font
  // size or page size change. It maps back to a page through the paginator.
  double currentOffset = 0;
  double? pendingJumpOffset;
  double preSearchOffset = 0;

  final PageController pageController = PageController();
  final ScrollController scrollController = ScrollController();

  MaktabaReaderDocument? appliedDocument;
  Size? appliedPageSize;
  MaktabaReaderMode? appliedMode;
  final MaktabaReaderDocumentCache documentCache = MaktabaReaderDocumentCache();

  Object? sectionKey;
  String? lastQuery;

  BookEntity? bookOf(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final book) => book,
    MaktabaReaderHadithLoaded(:final book) => book,
    _ => null,
  };

  bool hasSections(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final content) =>
      content.sections
              .where((sectionItem) => sectionItem.name.isNotEmpty)
              .length >=
          2,
    MaktabaReaderHadithLoaded(:final sections) => sections.length >= 2,
    _ => false,
  };

  String titleOf(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final book) => book.title,
    MaktabaReaderHadithLoaded(:final book) => book.title,
    MaktabaReaderLoading(:final title) => title ?? AppStrings.maktabaFullTitle,
    _ => AppStrings.maktabaFullTitle,
  };

  String runningSectionOf(MaktabaReaderState state) => switch (state) {
    MaktabaReaderOpenitiLoaded(:final section) =>
      section ?? AppStrings.maktabaSectionAll,
    MaktabaReaderHadithLoaded(:final sections, :final sectionNumber) =>
      hadithSectionTitle(sections, sectionNumber),
    _ => '',
  };

  String hadithSectionTitle(List<HadithSectionEntity> sections, int number) {
    for (final sectionItem in sections) {
      if (sectionItem.number == number) {
        return sectionItem.title.isEmpty ? '$number' : sectionItem.title;
      }
    }
    return '$number';
  }
}
